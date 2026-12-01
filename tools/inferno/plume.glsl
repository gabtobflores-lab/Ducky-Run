// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise, like a real plume).
// Smoke is advected up v with time; two phases cross-fade over a fixed period so noise coordinates stay small and the
// loop never pops. Billows are shaded as soft 3D masses: a normal from the density gradient is lit by the fire below
// (orange-red, strong low, glancing undersides/rims higher) and by the cool dusk sky from the upper left, with soft
// shadow in the folds. Brush texture comes from the shared finish in main.glsl, so none is added here.
float plV(float h){return 5.*log(1.+max(h,0.)/.04);}                  // log-height coordinate
// billow density + gradient for one advection phase: x = density (with fine detail), yz = gradient of the large forms
vec3 plB(vec2 pw,float ph){
  vec2 p=pw-vec2(0.,ph);
  const float E=.28;
  float b0=fbm3(p),bx=fbm3(p+vec2(E,0.)),by=fbm3(p+vec2(0.,E));
  float hi=.09*vn(p*8.3+5.1)+.045*vn(p*16.9+1.3);                     // small cauliflower lumps
  return vec3(b0+hi,(bx-b0)/E,(by-b0)/E);
}
vec4 plumeL(vec2 uv,float asp,float t){
  float h=CRATER.y-uv.y;                                               // height above vent (y up)
  if(h<-.03)return vec4(0.);
  const float SPD=.32;                                                 // rise speed in v units / s
  float hc=max(h,0.);
  float v=plV(hc);
  // centreline: kicks right above the vent, then travelling bends carried up with the smoke + slow wind sway
  float cx=CRATER.x+.05*smoothstep(0.,.1,hc)
          +hc*(.05*sin(.4*v-t*SPD*.4)+.03*sin(.18*v-t*.09+1.7));
  // asymmetric half-widths: left flank leans out gently; right flank balloons to the screen edge
  float g=pow(hc,.8);
  float wl=.07+.42*g+.03*sin(v*.45-t*SPD*.45+2.);
  float wr=.13+1.0*g+.04*sin(v*.35-t*SPD*.35);
  float dxr=uv.x-cx;
  float dx=dxr/(dxr<0.?wl:wr);
  float col=1.-abs(dx);
  // left-spilling arm of the upper column (y~.18-.27, reaching x~.3), slowly breathing / drifting
  vec2 ac=vec2(.47-.02*sin(t*.09),.225+.01*sin(t*.13));
  vec2 ad=vec2((uv.x-ac.x)/.19,(uv.y-ac.y)/.06);
  ad.y+=ad.x*.5;                                                        // tilts up toward the left
  float arm=(1.-length(ad))*.85;
  if(col<-.6&&arm<-.6&&(uv.x<.72||h<.0))return vec4(0.);                                 // early out far from the plume
  float sh=max(col,arm);
  // cross-faded advection (period 2*HP seconds)
  const float HP=40.;
  float a=fract(t/(2.*HP)),ph1=a*2.*HP*SPD,ph2=(fract(a+.5)-.5)*2.*HP*SPD+11.;
  float k=smoothstep(0.,1.,abs(a*2.-1.));
  vec2 q=vec2(dxr/(.05+.7*g),v);                                       // isotropic-ish noise coords
  vec2 p0=vec2(q.x*1.6,q.y)*1.35;
  vec2 cw=vec2(cos(t*.05),sin(t*.05))*1.6;                             // periodic churn of the warp field
  vec2 w=vec2(fbm3(p0*.45+cw+vec2(3.1,0.)),fbm3(p0*.45-cw.yx+vec2(8.7,1.3)))-.5;
  vec2 pw=p0+w*1.3;
  vec3 B=mix(plB(pw,ph1*1.35),plB(pw,ph2*1.35),k);
  float n=B.x;
  float D=(sh+.3)*1.25+(n-.5)*2.4+.6*exp(-hc*10.)*(1.-abs(dx))
         +.45*smoothstep(.72,.95,uv.x)*smoothstep(.01,.1,hc)*step(0.,dxr);  // smoke banked against the right edge
  // soft, gently broken edges
  vec2 P=vec2(uv.x*asp,uv.y);
  float al=smoothstep(.33,.56,D+(vn(P*14.+vec2(0.,-t*.05))-.5)*.14);
  al*=smoothstep(-.03,.02,h);
  float depth=clamp((D-.45)/1.3,0.,1.);                                // 0 at thin edges, 1 deep inside
  // pseudo-3D normal of the billow surface (noise space: x right, y up)
  vec3 N=normalize(vec3(-B.yz*1.6,1.));
  vec3 Lf=normalize(vec3(-clamp(q.x,-1.5,1.5)*.35,-1.,.55));          // fire light comes from the vent below
  vec3 Ls=normalize(vec3(-.6,.75,.75));                                // dusk sky light from the upper left
  float dF=clamp(dot(N,Lf)*.6+.4,0.,1.),dS=clamp(dot(N,Ls)*.5+.5,0.,1.);
  float ao=smoothstep(.25,.7,n)*(1.-depth*.3);                       // soft shadow deep in the folds
  // fire exposure: strongest low and toward the left/centre of the column, the far right flank sits in shadow
  float side=smoothstep(.2,-.02,dxr-.04*hc/.2)*.8+.2;
  float fire=exp(-hc*5.)*side*(.85+.3*vn(vec2(P.x*5.,P.y*5.-t*.8))); // flickering source
  vec3 ash=vec3(.42,.34,.35);
  vec3 ember=vec3(.62,.13,.05),orng=vec3(.96,.36,.09),gold=vec3(1.,.62,.18);
  vec3 skyL=vec3(.85,.75,.80)*(.05+1.05*dS*dS)+vec3(.16,.12,.15);
  vec3 fireL=vec3(1.,.36,.10)*(fire*3.2*dF*dF+.55*pow(dF,6.)*side*exp(-hc*2.));
  vec3 c=ash*(skyL+fireL)*mix(.42,1.,ao);
  c+=vec3(1.,.36,.10)*fire*(1.-depth)*.22;                             // translucent fire glow through thin smoke
  // dense incandescent mass just above the crater: deep red-orange, brighter on the billow faces
  float hot=exp(-hc*8.)*smoothstep(-.3,.9,col)*side;
  c=mix(c,mix(ember,orng,clamp(dF*.8+n*.5-.2,0.,1.)),clamp(hot*1.3,0.,1.));
  // licking flames: a tongue-y fan rising out of the vent, yellow only right at the vent
  float fw=.10+.7*hc;
  float fx=(uv.x-CRATER.x-.03*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*2.2,hc*30.-t*3.6));                             // flame tongues racing up
  float fm=1.15-abs(fx)*1.05-hc*12.+(fn-.5)*1.9;
  fm=smoothstep(0.,.5,fm)*smoothstep(-.02,.01,h);
  float tongue=smoothstep(.35,.75,fn+.25*(1.-hc*8.));
  fm*=.5+.5*tongue;
  float flick=.9+.1*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 flame=mix(ember,mix(orng,gold,smoothstep(.6,1.,fm)*smoothstep(.07,.0,hc)),smoothstep(0.,.6,fm))*flick;
  c=mix(c,flame,fm*.9);
  al=max(al,fm);
  c=pow(c,vec3(1.05))*.95;                                              // a touch darker / moodier
  return vec4(c,clamp(al,0.,1.));
}

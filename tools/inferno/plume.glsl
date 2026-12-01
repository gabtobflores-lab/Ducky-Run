// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise, like a real plume).
// Smoke is advected up v with time; two phases cross-fade over a fixed period so noise coordinates stay small and the
// loop never pops. Look (after reference.png): a broad mass of fire and fire-lit orange-red billows over the lower half,
// dark ash-brown/grey billows with orange-red rims spreading over the whole upper right; palette-knife broken edges.
float plV(float h){return 5.*log(1.+max(h,0.)/.04);}                  // log-height coordinate
float plD(vec2 q,float ph){                                            // billow masses at plume coords q
  vec2 p=vec2(q.x*1.6,q.y-ph)*1.35;
  vec2 w=vec2(fbm3(p*.45+vec2(3.1,ph*.13)),fbm3(p*.45+vec2(8.7,1.3-ph*.11)));  // slow churn / rolling
  return fbm(p+(w-.5)*1.4);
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
  float n=mix(plD(q,ph1),plD(q,ph2),k);
  // density a little lower (toward the fire): positive n-nb means we sit on the underside of a billow
  vec2 qb=q-vec2(0.,.3);
  float nb=mix(fbm3(vec2(qb.x*1.6,qb.y-ph1)*1.35),fbm3(vec2(qb.x*1.6,qb.y-ph2)*1.35),k);
  float D=(sh+.3)*1.25+(n-.5)*2.2+.4*exp(-hc*12.)*(1.-abs(dx))
         +.45*smoothstep(.72,.95,uv.x)*smoothstep(.01,.1,hc)*step(0.,dxr);  // smoke banked against the right edge
  // oil-paint edges: palette-knife flakes (canvas-fixed, stretched sideways) break up every contour
  vec2 P=vec2(uv.x*asp,uv.y);
  float f1=vn(vec2(P.x*26.,P.y*48.)),f2=vn(vec2(P.x*60.,P.y*95.)+3.7);
  float flake=f1*.65+f2*.35;
  float al=smoothstep(.40,.45,D+(flake-.5)*.32);
  al*=smoothstep(-.03,.02,h);
  float depth=clamp((D-.42)/1.2,0.,1.);                                // 0 at rims, 1 deep inside
  float under=smoothstep(-.08,.14,n-nb);                               // lower-facing surfaces
  float up=smoothstep(.16,.38,hc);                                      // 0 fire-lit lower half .. 1 ash column
  // fire exposure: strongest low and toward the left/centre of the column, the far right flank sits in shadow
  float side=smoothstep(.2,-.02,dxr-.04*hc/.2)*.82+.18;
  float fire=exp(-hc*3.2)*side;
  // palette (a touch darker than the painting)
  vec3 ashD=vec3(.17,.13,.14),ash=vec3(.36,.28,.29),ashLt=vec3(.50,.41,.41);
  vec3 blood=vec3(.38,.10,.06),ember=vec3(.76,.20,.06),orng=vec3(.97,.40,.10),gold=vec3(1.,.66,.20);
  // ash body: mauve-brown, darker in the thick interior, lighter on top faces
  vec3 c=mix(ash,ashD,depth*.6);
  c=mix(c,ashLt,(1.-under)*(1.-depth*.7)*.5);
  // fire-lit lower column: red-orange body, orange undersides, dark red crevices
  float lowF=clamp(fire*1.35,0.,1.);
  vec3 lowC=mix(blood,mix(ember,orng,under*(.6+.4*fire)),smoothstep(.15,.75,under*(1.-depth*.5)+fire*.45));
  c=mix(c,lowC,lowF*(1.-up*.6));
  // orange-red rims and lit undersides all the way up
  float rim=smoothstep(.25,.75,(1.-depth)*under)*(.55+.45*side);
  c=mix(c,mix(ember,orng,1.-up*.6),rim*mix(.95,.75,up));
  // overlapping billow contours inside the mass: a painted edge with a dark seam + lit lip (knife-cut layering)
  float e=fract(n*3.4+(flake-.5)*.22);
  float band=smoothstep(.0,.55,e);                                     // each billow layer: dark seam -> lit body
  float lip=smoothstep(.75,.97,e)*(1.-smoothstep(.97,1.,e));
  c*=mix(.84,1.03,band);
  c=mix(c,mix(ashLt,orng,max(fire,rim*.7)),lip*.22*(1.-depth*.5));
  // painterly paint relief: tiny emboss from the flakes, colour variation per stroke
  c*=.86+.26*flake+.6*(f1-vn(vec2(P.x*26.,P.y*48.)+vec2(.15,.2)))*.5;
  c*=.85+.3*vn(vec2(P.x*6.,P.y*6.-t*.9))*lowF+.15*(1.-lowF);            // fire light flickers on the low billows
  // incandescent heart of the column just above the vent (broad, not a pillar)
  float hot=exp(-hc*6.5)*smoothstep(-.3,.9,col)*(.35+.9*n)*side;
  c=mix(c,mix(orng,gold,clamp(hot-.5,0.,1.)),clamp(hot*1.15,0.,1.));
  // licking flames: a broad tongue-y fan, yellow only in its hottest cores
  float fw=.06+.8*hc;
  float fx=(uv.x-CRATER.x-.03*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*2.2,hc*30.-t*3.6));                             // flame tongues racing up
  float fm=1.05-abs(fx)*1.05-hc*11.+(fn-.5)*1.9;
  fm=smoothstep(0.,.5,fm)*smoothstep(-.02,.01,h);
  float tongue=smoothstep(.35,.75,fn+.25*(1.-hc*8.));                  // streaky tongues inside the fan
  fm*=.55+.45*tongue;
  float flick=.9+.1*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 flame=mix(ember,mix(orng,mix(gold,vec3(1.,.86,.5),smoothstep(.85,1.,fm)),smoothstep(.45,.9,fm)*tongue),smoothstep(0.,.6,fm)*(.55+.45*tongue))*flick*(.92+.16*f1);
  c=mix(c,flame,fm*.85);
  al=max(al,fm);
  c=pow(c,vec3(1.05))*.95;                                              // a touch darker / moodier
  return vec4(c,clamp(al,0.,1.));
}

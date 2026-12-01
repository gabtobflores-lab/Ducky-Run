// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise, like a real plume).
// Smoke is advected up v with time; two phases cross-fade over a fixed period so noise coordinates stay small and the
// loop never pops. Painted strictly in 2D: the density field is cut into three overlapping flat billow sheets (soft
// edged); each sheet gets a lighter flat tone on its fire-facing (lower/left) part - found by testing the same sheet
// shifted toward the fire - and a darker flat tone elsewhere. Back sheets and higher billows are hazier and cooler,
// near sheets carry more contrast. Brush texture comes from the shared finish in main.glsl.
float plV(float h){return 5.*log(1.+max(h,0.)/.04);}                  // log-height coordinate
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
  vec2 p0=vec2(q.x*1.6,q.y)*1.6;
  vec2 cw=vec2(cos(t*.05),sin(t*.05))*1.6;                             // periodic churn of the warp field
  vec2 w=vec2(fbm3(p0*.45+cw+vec2(3.1,0.)),fbm3(p0*.45-cw.yx+vec2(8.7,1.3)))-.5;
  vec2 pw=p0+w*1.3;
  vec2 o1=vec2(0.,ph1*1.6),o2=vec2(0.,ph2*1.6);
  float n=mix(fbm(pw-o1),fbm(pw-o2),k);
  // same billows shifted toward the fire (down, and in toward the column axis / lower-left)
  vec2 sf=vec2(.30+.2*clamp(q.x*.5,0.,1.),.55);
  float nf=mix(fbm(pw-sf-o1),fbm(pw-sf-o2),k);
  float shp=(sh+.3)*1.25+.6*exp(-hc*10.)*(1.-abs(dx))
           +.45*smoothstep(.72,.95,uv.x)*smoothstep(.01,.1,hc)*step(0.,dxr);  // smoke banked against the right edge
  float D=shp+(n-.5)*2.4;
  float Df=shp+(nf-.5)*2.4;
  float sE=clamp(shp,0.,1.3)*.35;                                      // layer field: mostly billow noise
  float E=(n-.5)*2.4+sE,Ef=(nf-.5)*2.4+sE;
  vec2 P=vec2(uv.x*asp,uv.y);
  float al=smoothstep(.33,.52,D+(vn(P*12.+vec2(0.,-t*.05))-.5)*.12);
  al*=smoothstep(-.03,.02,h);
  // fire exposure: strongest low and toward the left/centre of the column, the far right flank sits in shadow
  float side=smoothstep(.17,-.03,dxr-.04*hc/.2)*.85+.15;
  float fire=clamp(exp(-hc*hc/.05)*side*(.9+.2*vn(vec2(P.x*5.,P.y*5.-t*.8))),0.,1.);
  float up=smoothstep(.05,.45,hc);                                      // 0 near the crater .. 1 high (hazy, cool)
  // flat tones: lit (fire-facing) and shade, blended from fire-lit low column to ash high up
  vec3 litLo=vec3(1.,.52,.15),shLo=vec3(.68,.17,.06);
  vec3 litHi=mix(vec3(.42,.36,.39),vec3(.86,.31,.12),.32*side*(1.-up*.5)),shHi=vec3(.18,.14,.17);
  vec3 lit=mix(litHi,litLo,fire),shd=mix(shHi,shLo,fire);
  vec3 haze=mix(vec3(.29,.25,.28),vec3(.78,.25,.08),fire);
  // three overlapping sheets (back -> front); a sheet is lit where its shifted copy is absent
  vec3 c=mix(shd,haze,.55);
  float th[3];th[0]=.05;th[1]=.35;th[2]=.65;
  for(int i=0;i<3;i++){
    float fi=float(i);
    float sw=.05+.04*up;                                                // edge softness (higher = softer)
    float inS=smoothstep(th[i]-sw,th[i]+sw,E);
    float inF=smoothstep(th[i]-sw*1.6,th[i]+sw*1.6,Ef+.05);
    float litA=inS*(1.-inF);
    float con=mix(.6,1.,fi/2.)*mix(1.,.7,up);                          // near sheets: more contrast; high: hazier
    vec3 sTone=mix(haze,shd,con),lTone=mix(haze,lit,con);
    c=mix(c,sTone,inS);
    c=mix(c,lTone,litA);
  }
  c=mix(c,vec3(.34,.30,.34),up*.2);                                     // cool aerial haze up high
  // dense fiery mass just above the crater
  float hot=exp(-hc*8.)*smoothstep(-.3,.9,col)*side;
  c=mix(c,mix(vec3(.80,.19,.05),vec3(1.,.47,.12),smoothstep(.35,.7,n)),clamp(hot*1.3,0.,1.));
  // the fan of fire-lit smoke right above the crater is always dense (no see-through glow)
  float fan=smoothstep(1.05,.55,abs(uv.x-CRATER.x-.025*smoothstep(0.,.1,hc))/(.035+.75*hc)+(n-.5)*.6)
           *smoothstep(.16,.07,hc)*smoothstep(-.02,.004,h);
  al=max(al,fan);
  // licking flames: a tongue-y fan rising out of the vent, yellow only right at the vent
  float fw=.10+.7*hc;
  float fx=(uv.x-CRATER.x-.03*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*2.2,hc*30.-t*3.6));                             // flame tongues racing up
  float fm=1.15-abs(fx)*1.05-hc*12.+(fn-.5)*1.9;
  fm=smoothstep(0.,.5,fm)*smoothstep(-.02,.01,h);
  float tongue=smoothstep(.35,.75,fn+.25*(1.-hc*8.));
  fm*=.5+.5*tongue;
  float flick=.9+.1*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 ember=vec3(.70,.16,.05),orng=vec3(.97,.40,.10),gold=vec3(1.,.64,.20);
  vec3 flame=mix(ember,mix(orng,gold,smoothstep(.6,1.,fm)*smoothstep(.07,.0,hc)),smoothstep(0.,.6,fm))*flick;
  c=mix(c,flame,fm*.9);
  al=max(al,fm);
  c=pow(c,vec3(1.05))*.95;                                              // a touch darker / moodier
  return vec4(c,clamp(al,0.,1.));
}

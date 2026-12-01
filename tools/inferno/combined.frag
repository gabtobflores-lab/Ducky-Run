precision highp float;uniform vec2 res;uniform float t;
// shared helpers. uv: 0..1 across the screen, y DOWN (0 top, 1 bottom). P = vec2(uv.x*asp, uv.y). t = seconds.
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float ridged(vec2 p){float v=0.,a=.5;for(int k=0;k<4;k++){v+=a*(1.-abs(vn(p)*2.-1.));p=p*2.1+vec2(3.1,1.7);a*=.5;}return v;}
vec4 over(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
// scene anchors shared by every layer (match the reference): crater top centre, sun, horizon/waterline
const vec2 CRATER=vec2(.685,.50);   // uv of the crater (vent) — x as fraction of width
const vec2 SUN=vec2(.205,.585);     // uv of the setting sun
const float WATER=.765;             // uv.y of the waterline

// OWNER: sky agent. sky + drifting clouds (everything behind the plume and mountains). Must return an opaque colour.
// oil-painted dusk after reference.png: grey-violet zenith, broad orange-gold band (y~.35-.62) around the low sun,
// flat 2D painting: cloud shapes in flat colours with painted lit rims, depth by overlap + atmospheric perspective
// (far streaks fine/faint/slow, near masses big/contrasty/faster). Micro brush texture comes from main.glsl's finish.
// noise budget: fbm x1 + fbm3 x6 (~23 value-noise lookups, under 5 fbm).
vec3 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);
  vec2 S=vec2(SUN.x*asp,SUN.y);
  vec2 dS=P-S;
  float y=uv.y;
  float side=exp(-abs(dS.x)*1.5);                                      // left half + centre warmest
  // ---------- shared shape noise ----------
  float wp=fbm3(P*vec2(2.2,7.)+vec2(t*.008,t*.004));                  // slow warp / evolution
  float brk=fbm3(vec2(P.x*7.-t*.012,P.y*20.)+wp*2.);                   // gentle broken-edge / stroke modulation
  float tex=(brk-.5)*.12;
  // ---------- base gradient ----------
  vec3 c=mix(vec3(.22,.22,.27),vec3(.28,.27,.31),smoothstep(0.,.2,y));
  c=mix(c,mix(vec3(.36,.29,.31),vec3(.45,.34,.33),side),smoothstep(.16,.31,y));
  c=mix(c,mix(vec3(.62,.34,.24),vec3(.76,.44,.27),side),smoothstep(.29,.41,y));
  c=mix(c,mix(vec3(.80,.38,.15),vec3(.90,.47,.15),side),smoothstep(.39,.49,y));
  c=mix(c,mix(vec3(.86,.42,.13),vec3(.97,.58,.17),side),smoothstep(.48,.56,y));
  c=mix(c,mix(vec3(.58,.25,.18),vec3(.70,.30,.19),side),smoothstep(.595,.645,y));
  c=mix(c,vec3(.38,.24,.26),smoothstep(.65,.77,y));
  c*=.95+.1*wp;
  // ---------- sun glow ----------
  float ds=length(dS);
  float glow=exp(-ds*15.)*.5+exp(-abs(dS.y)*20.-abs(dS.x)*2.6)*.25;
  c+=vec3(1.,.58,.2)*glow;
  float ew=mix(.02,.07,smoothstep(.3,.7,wp));                          // gently broken .. lost edges
  float haze=smoothstep(.36,.66,y);                                    // atmospheric perspective toward the horizon
  // Pure 2D layering, back to front. Each cloud is a flat shape: a core colour plus a flat painted rim band of light
  // (density contour just inside the edge). No gradient/offset lighting. Distant = smaller, hazier, slower.
  // ---------- far streaks: fine, faint, slow ----------
  vec2 qf=vec2(P.x*2.2-t*.006,(P.y+dS.x*.05)*62.)+vec2(wp*2.,0.);
  float df=fbm3(qf)+tex*.6;
  float mf=smoothstep(.40,.47,df)*smoothstep(.44,.5,y)*(1.-smoothstep(.62,.67,y))*(1.-.85*exp(-ds*60.));
  vec3 colF=mix(c,mix(vec3(.62,.30,.26),vec3(.80,.36,.22),side),.55);  // only slightly off the sky colour
  c=mix(c,colF,mf*.6);
  // ---------- low haze banks behind the mountains ----------
  vec2 qc=vec2(P.x*3.-t*.008,P.y*30.)+wp*1.5;
  float dc=fbm3(qc)+tex;
  float mc=smoothstep(.41-ew*.3,.43+ew,dc)*smoothstep(.6,.67,y);
  vec3 colC=mix(vec3(.40,.27,.29),vec3(.74,.36,.22),side*(1.-smoothstep(.64,.74,y)));
  c=mix(c,colC,mc*.6);
  // ---------- mid streaks: long soft strokes, dark cores with a flat orange-pink lit rim ----------
  vec2 qb=vec2(P.x*1.2-t*.012,(P.y+dS.x*.07)*40.)+vec2(wp*1.6,wp*.3);
  float db=fbm(qb)+tex*.8;
  float bandB=smoothstep(.2,.32,y)*(1.-smoothstep(.62,.68,y));
  float thB=.475;
  float mb=smoothstep(thB-ew*.3,thB+ew*.8,db)*bandB;
  mb*=1.-.8*exp(-ds*55.);                                              // keep the sun readable
  float hot=smoothstep(.33,.55,y)*(.35+.65*side);
  float rimB=1.-smoothstep(thB+.03,thB+.05,db);                     // flat lit band along the edge
  vec3 coreB=mix(vec3(.40,.29,.31),vec3(.58,.26,.21),hot);
  coreB=mix(coreB,vec3(.62,.20,.20),smoothstep(.53,.6,y)*side);       // crimson banks under the sun
  vec3 litB=mix(vec3(.74,.46,.40),vec3(1.,.62,.27),hot);
  vec3 colB=mix(coreB,litB,rimB*(.6+.4*hot));
  colB=mix(colB,c,haze*.35);                                           // lower = further = hazier, less contrast
  c=mix(c,colB,mb*.92);
  // ---------- near cloud masses: big flat shapes, grey-violet with a flat warm rim, fastest ----------
  vec2 qa=vec2(P.x*1.6-t*.016,P.y*3.8+P.x*.4)+vec2(wp*.6,wp*.25);
  float da=fbm3(qa)+tex*1.2;                                           // 3 octaves: big masses, no small flakes
  float thA=.37-.025*(1.-smoothstep(0.,.3,y));
  float ma=smoothstep(thA-ew*.4,thA+ew,da)*(1.-smoothstep(.2,.42,y));
  float warmA=smoothstep(.06,.4,y)*(.45+.55*side);
  float rimA=(1.-smoothstep(thA+.02,thA+.04,da))*warmA;              // flat warm rim, only where the sunset reaches
  float deepA=smoothstep(thA+.09,thA+.15,da);                         // a darker flat value deep inside the mass
  vec3 bodyA=mix(vec3(.36,.32,.36),vec3(.58,.38,.33),warmA);
  vec3 shadeA=mix(vec3(.28,.26,.30),vec3(.42,.28,.28),warmA);
  vec3 litA=vec3(.92,.54,.34);
  vec3 colA=mix(mix(bodyA,shadeA,deepA*.8),litA,rimA*.45);
  colA*=.96+brk*.08;
  c=mix(c,colA,ma*.93);
  // touch darker grade
  c=mix(c,vec3(dot(c,vec3(.3,.5,.2))),.04)*.93;
  // ---------- sun disc ----------
  float R=.0148;
  float disc=1.-smoothstep(R-.0012,R+.0022,ds);
  vec3 sunC=mix(vec3(1.,.80,.40),vec3(1.,.95,.72),1.-smoothstep(0.,R,ds+dS.y*.6));
  c=mix(c,sunC,disc*(1.-mb*.3));
  return c;
}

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

// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// PURE 2D painting (no lighting/relief): the cone is flat colour patches split along painted ridge lines (warm mauve-
// orange light side, cool mauve-grey shadow side, warm edge bands), lava as bright painted strokes (braided field on the
// right flank) with pulses; ranges are flat silhouettes stacked in depth with haze between (atmospheric perspective).
// noise budget: 3 fbm-class calls per pixel, the rest are single vn()/hash lookups.
float vTop(float x){                       // volcano silhouette (uv.y of the ridge line), y down
  float d=x-CRATER.x,l=-d,r=d;
  float L=.28*clamp(l-.03,0.,.105)+.2*clamp(l-.135,0.,.1)+.06*clamp(l-.235,0.,.05)  // steep top, shoulder,
         +.38*clamp(l-.285,0.,.1)+.1*max(l-.385,0.);                                   // drop, long foot
  float rr=max(r-.025,0.);float R=.52*rr-.35*rr*rr;
  float rim=.006*smoothstep(.05,.0,abs(d+.01))*smoothstep(.0,.03,abs(d+.004))
           +.004*smoothstep(.012,.0,abs(d-.012))-.003*smoothstep(.02,.0,abs(d+.03));
  return CRATER.y+(d<0.?L:R)+rim;
}
float crest(float x,float sd){float n=vn(vec2(x,sd));return 1.-abs(n*2.-1.);}
// one lava river: centre x as a function of depth below the vent
float river(float x,float dy,float a,float b,float sd,float wid,float len,float sn){
  float cx=CRATER.x+a*dy+b*dy*dy+(vn(vec2(dy*26.,sd))-.5)*.04*smoothstep(.0,.05,dy)+(vn(vec2(dy*80.,sd+2.))-.5)*.012*smoothstep(.0,.02,dy);
  float w=wid*(.5+dy*16.)*(.6+.8*vn(vec2(dy*45.,sd+5.)));
  float m=smoothstep(w,w*.5,abs(x-cx)+(sn-.5)*.01*(.3+dy*10.));
  return m*smoothstep(len,len*.7,dy)*(.6+.4*smoothstep(.35,.6,vn(vec2(dy*25.,sd+9.))+(1.-dy/len)*.5));
}
// soft, broken mountain silhouette line (0..~1.4)
float rline(float x,float f,float sd){
  float X=x*f;
  return .85*vn(vec2(X*.8,sd))+.35*crest(X*1.9+.3,sd+1.)+.2*crest(X*4.7,sd+2.)+.08*crest(X*11.,sd+3.);
}
// a flat range silhouette: one body colour, a warm lit band along its crest, haze painted in toward its base
vec3 rangeCol(float x,float y,float top,float sn,float far,float lit,float sd){
  float h=y-top;
  float pt=smoothstep(.35,.65,vn(vec2(x*9.,sd))+(sn-.5)*.6);                 // soft colour patches along the range
  vec3 body=mix(vec3(.17,.11,.14),vec3(.36,.26,.30),far);
  body=mix(body,body*1.18+vec3(.03,.01,0.),pt*.6);
  float bw=mix(.002,.007,vn(vec2(x*14.,sd+4.)))*(.5+lit);                    // warm edge band, uneven width
  float band=smoothstep(bw,bw*.4,h)*smoothstep(.3,.6,vn(vec2(x*6.,sd+8.))+lit*.4);
  vec3 c=mix(body,mix(vec3(.55,.32,.27),vec3(.70,.42,.32),far)*(.85+.3*lit),band*.8);
  vec3 haze=mix(vec3(.34,.24,.27),vec3(.55,.37,.34),far)*(.85+.3*lit);
  return mix(c,haze,smoothstep(.0,.06,h)*(.25+.45*far));
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm3(P*vec2(18.,26.));                         // soft colour-patch variation           [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*20.));             // drifting mist                         [2]
  float m2=vn(vec2(P.x*9.+t*.018,P.y*28.));
  vec3 mistC=mix(vec3(.52,.33,.31),vec3(.72,.43,.32),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*22.,2.7));                        //                                       [3]
  float vtop=vt+(ed-.5)*.016*smoothstep(.0,.07,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float th=atan((x-CRATER.x)*asp,dy+.012);             // direction from the vent: painted ridge lines radiate from it
    // ridge lines every ~.2 rad, hand-jittered, wobbling as they run down the slope
    float T=(th+1.5)/.3+(vn(vec2(dy*9.,th*2.5))-.5)*.9+(vn(vec2(dy*25.,th*6.))-.5)*.25+(sn-.5)*.2;
    float k=floor(T);
    float pk=k+(hs(vec2(k,1.))-.5)*.7;
    if(T<pk){k-=1.;pk=k+(hs(vec2(k,1.))-.5)*.7;}
    float pk1=k+1.+(hs(vec2(k+1.,1.))-.5)*.7;
    float g=mix(pk,pk1,.2+.6*hs(vec2(k,2.)))+(vn(vec2(dy*14.,k))-.5)*.3;            // gully between two ridges
    // right of ridge k (down to the gully): shadow side.  gully up to ridge k+1: light side.
    float litF=smoothstep(g-.05,g+.05,T);
    // some facets carry a second, smaller painted fold
    float g3=mix(g,pk1,.5+.2*hs(vec2(k,6.)));
    litF*=1.-step(hs(vec2(k,7.)),.45)*smoothstep(g3-.04,g3+.04,T)*smoothstep(g3+.25,g3+.15,T)*.6;
    float edge=smoothstep(.2,.06,pk1-T);                // warm band painted along the sunward edge of each ridge
    float sunSide=smoothstep(.25,-.35,th);
    vec3 shC=mix(vec3(.19,.14,.17),vec3(.25,.17,.19),sunSide);
    vec3 liC=mix(vec3(.36,.26,.27),vec3(.56,.35,.30),sunSide);
    float pv=hs(vec2(k,3.))-.5;                          // each facet its own slightly different paint mix
    vec3 c=mix(shC,liC,litF)*(1.+pv*.18);
    c=mix(c,mix(vec3(.46,.31,.30),vec3(.72,.44,.34),sunSide),edge*litF*.5);
    c*=.94+.12*sn;
    // atmospheric: lower slopes lighter and hazier, lower-left darker under the mist
    c=mix(c,vec3(.36,.25,.27),smoothstep(.06,.16,dy)*.25);
    c=mix(c,c*.75,smoothstep(.06,.12,dy)*sunSide*.4);
    c+=vec3(.5,.15,.04)*exp(-dy*45.)*(.3+.7*smoothstep(-.3,.15,th))*(.5+.5*litF); // orange glow near the vent
    // ---- lava: bright painted strokes ----
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    float right=smoothstep(-.05,.25,th);
    float field=smoothstep(.1,.3,th)*smoothstep(1.2,.9,th);      // the braided field on the right flank
    float len=mix(.035,.10,hs(vec2(k,4.)))*(1.+.35*right)+field*.03;
    float has=step(hs(vec2(k,5.)),mix(.35,.9,right));
    float wid=(.002+.035*dy)/(.3*(dy+.015))*(1.+field*.6);   // stroke width in uv -> facet units
    float seg=smoothstep(.3,.5,vn(vec2(dy*28.,k*7.))+(1.-dy/len)*.4); // strokes break up lower down
    float lv=has*smoothstep(wid,wid*.45,abs(T-g))*smoothstep(len,len*.75,dy)*seg;
    // extra strands in the field: a second stroke on the light face, offset and broken
    float g2=mix(g,pk1,.55);
    lv=max(lv,field*smoothstep(wid*.8,wid*.3,abs(T-g2))*smoothstep(.13,.10,dy)*smoothstep(.35,.55,vn(vec2(dy*22.,k*5.+2.))));
    // hand-placed strands of the braided field (right) and the streams on the left, as painted strokes
    float bf=max(max(river(x,dy,1.05,4.,31.,.0045,.125,sn),river(x,dy,1.4,3.,37.,.004,.12,sn)),
                 max(river(x,dy,1.75,1.5,41.,.0042,.115,sn),river(x,dy,.75,5.5,43.,.0035,.11,sn)));
    bf=max(bf,river(x,dy,2.1,.5,47.,.0025,.10,sn)*.9);
    float lf=max(max(river(x,dy,-1.05,-2.5,7.,.0026,.09,sn),river(x,dy,-.45,-1.5,11.,.0022,.075,sn)),
                 max(river(x,dy,-1.7,-3.,13.,.002,.08,sn)*.85,river(x,dy,.15,1.,17.,.0024,.07,sn)));
    lv=max(lv,max(bf,lf));
    lv=max(lv,smoothstep(.03,.0,dy)*smoothstep(.6,.2,abs(th-.2)));    // molten lip at the vent
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.95,.30,.05),vec3(1.,.58,.14),clamp(heat*1.2+fl*.6+.2,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.82+.36*fl;
    float fz=smoothstep(.75,1.35,(x-CRATER.x)/(dy+.01))*smoothstep(2.6,2.0,(x-CRATER.x)/(dy+.01))*smoothstep(.125,.10,dy+(sn-.5)*.02)*smoothstep(.0,.02,dy);
    c=mix(c,vec3(.50,.17,.08)*(.85+.3*fl),fz*.6);                    // flat red-orange glow patch under the braids   // lava light washing the field's rock
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2((x-CRATER.x)*asp,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*40.)*fk*1.3;
    // mist puffs around the lower-left foot
    float pf=smoothstep(.565,.6,y)*smoothstep(.6,.45,x)*smoothstep(.55,.7,m1+m2*.3+(y-.59)*3.);
    c=mix(c,mistC*(.85+.25*m2),pf*.45);
    float a=smoothstep(vtop-.0015,vtop+.003,y);
    o=vec4(c,a);
  }
  if(y<.585)return o;
  // ---------------- mist + ranges (back to front: farther = lighter, hazier, less contrast) ----------------
  float mb=smoothstep(.6,.65,y)*smoothstep(.6,.7,m1+m2*.25+(y-.63)*1.5)*.45;
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mb));
  // range A: left ridges + right foothill ridge
  float tA=.705-.04*rline(x,4.5,31.);
  float fh=.668-.045*smoothstep(.62,.84,x)+.015*smoothstep(.86,1.,x)-.025*rline(x,9.,4.);  // right foothill
  bool useF=fh<tA&&x>.55;
  tA=useF?fh:tA;
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tA,sn,mix(.75,.5,smoothstep(.5,.7,x)),lit,31.),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.56,.66,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mA*.6*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35);
  o=over(o,vec4(vec3(.62,.40,.36)*(.85+.3*m2)*(.9+.25*smoothstep(.55,.8,m1)),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,sn,.4,lit,57.),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistC*(.85+.25*m2),mB*.5*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills (nearest: darkest, most contrast)
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,sn,.08,lit,5.),a));
  }
  return o;
}

vec3 above(vec2 uv){float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));return o.rgb;}
// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// rock silhouettes (static). outcrop: right-side spit rising above the waterline; front: foreground rocks bottom-right.
float wOutTop(float x,float c){return .848-.098*smoothstep(.63,.97,x)-.012*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))+(c-.5)*.05;}
float wOutBot(float x,float c){return .838+(c-.5)*.012;}
float wFrontTop(float x,float c){return 1.003-.035*smoothstep(.2,.5,x)-.058*smoothstep(.6,.86,x)+(c-.5)*.06;}
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // pure 2D painting: flat dark silhouette, a couple of flat facet tones, and a painted warm lit band along the top edge
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 q=vec2(p.x*9.+p.y*5.,p.y*16.-p.x*3.);                         // leaning slab shapes
  float f=vn(q)*.65+vn(q*2.3+7.1)*.35;
  float tone=smoothstep(.51,.53,f)+smoothstep(.65,.67,f);                                // 0,1,2 flat tones
  vec3 c=mix(vec3(.085,.06,.06),vec3(.15,.10,.095),min(tone,1.));
  c=mix(c,vec3(.26,.15,.11),smoothstep(1.3,1.7,tone)*(1.-smoothstep(.03,.12,e))); // warm facet only near the tops
  float bw=.002+.009*vn(vec2(p.x*40.,3.3))*vn(vec2(p.x*9.,1.7));     // band width varies like a loaded brush
  float band=smoothstep(bw+.0015,bw-.0015,e)*smoothstep(.4,.5,vn(vec2(p.x*22.,5.2))+.2);         // broken in places
  c=mix(c,vec3(.62,.32,.17),band*rim);
  c*=1.-smoothstep(.9,1.,uv.y)*.2;
  return c;
}
vec4 waterL(vec2 uv,float asp,float t){
  if(uv.y<.72)return vec4(0.);
  float px=1.6/852.;
  // --- silhouettes (cheap 3-octave profiles)
  float cA=fbm3(vec2(uv.x*15.,3.7)),cB=fbm3(vec2(uv.x*11.,8.3));
  cA=mix(cA,1.-abs(cA*2.-1.),.5)+(abs(vn(vec2(uv.x*34.,1.3))*2.-1.)-.5)*.22;   // sharp crags
  float oT=wOutTop(uv.x,cA),oB=wOutBot(uv.x,cB),fT=wFrontTop(uv.x,cB*.6+cA*.4);
  float inO=smoothstep(oT-px,oT+px,uv.y)*smoothstep(oB+px,oB-px,uv.y)*step(.6,uv.x);
  float inF=smoothstep(fT-px,fT+px,uv.y);
  if(inF>.99){float e=uv.y-fT;return vec4(wRock(uv,asp,e,.75),1.);}
  if(inO>.99){float e=uv.y-oT;return vec4(wRock(uv,asp,e,.9),1.);}
  float d=uv.y-WATER;
  if(d<0.){float a=max(inO,0.);return a>0.?vec4(wRock(uv,asp,uv.y-oT,.9),a):vec4(0.);}
  // --- water plane coordinates: perspective, features grow + spread toward the viewer
  float iz=1./(d+.09);
  float X=(uv.x-.5)*asp*2.2*iz, Q=3.4*iz;
  // large-scale calm/rough patches, slowly drifting
  float m=fbm3(vec2(X*.22+t*.02,Q*.35-t*.12));
  // anisotropic ripple field rolling toward the viewer, domain-warped by m so rows never repeat
  float r=fbm(vec2(X*.22+m*.8,Q*2.6+m*3.1+t*.7));
  float far=smoothstep(.0,.03,d);                        // detail fades right at the horizon
  float h=(r-.5)*mix(.6,1.3,smoothstep(.3,.75,m));
  // fine horizontal streaks: row coordinate with gentle perspective (~2px rows at the horizon, ~7px near the viewer),
  // rows warped by both noises so spacing/length never repeat; rolling toward the viewer
  float iz2=1./(d+.32);
  float R=90.*iz2+m*7.+r*5.+t*2.2, Xs=(uv.x-.5)*asp*9.*iz2+m*2.;
  float sN=vn(vec2(Xs,R))*.62+vn(vec2(Xs*2.3+4.1-t*.08,R*1.7+t*.6))*.38;
  float sL=smoothstep(.6,.72,sN)*far, sD=smoothstep(.4,.28,sN)*far;   // light / dark strokes
  float tw=vn(vec2(Xs*.6+t*.12,R*.8+t*1.7));             // slow twinkle for glints
  // --- reflection: one above() sample, mirrored and wobbled
  float ry=WATER-d*.55+h*(.003+d*.08)*far+(sN-.5)*.006*far;
  float rx=uv.x+(m-.5)*.01+h*.004;
  ry=min(ry,WATER-.002);
  vec3 refl=above(vec2(rx,ry));
  // rocks reflected in the water (outcrop + its dark mirror), broken by the strokes
  float oRef=smoothstep(oT,oT+.015,oB-(uv.y-oB)*1.6+h*.02+(sN-.5)*.02)*smoothstep(oB-.004,oB+.003,uv.y)*smoothstep(.62,.7,uv.x);
  // --- colour: glowing red-orange lake reflecting the sunset sky, cooling to plum-grey toward the viewer (smooth)
  float dn=d/(1.-WATER);
  vec3 base=mix(vec3(.62,.26,.16),vec3(.30,.21,.22),smoothstep(.05,1.,dn));
  float rl=dot(refl,vec3(.3,.5,.2));
  vec3 c=base*(.92+.2*rl)+refl*vec3(.06,.04,.03);
  c+=vec3(.14,.05,.0)*exp(-pow((uv.x-.32)/.15,2.))*(1.-smoothstep(.0,.13,d));    // sky glow beside the sun column
  c*=1.-.2*exp(-pow((uv.x-.5)/.07,2.))*(1.-smoothstep(.0,.12,d));                 // quieter gap between the glows
  float haze=mix(.35,1.,smoothstep(.0,.1,d));             // strokes fainter toward the horizon
  vec3 hiC=mix(vec3(.95,.5,.25),vec3(.62,.5,.55),smoothstep(.25,.9,dn));
  c=mix(c,max(c,hiC*.75),sL*.6*haze);                        // thin light strokes catching the sky
  c=mix(c,c*vec3(.45,.4,.56),sD*.8*haze);                     // thin plum strokes
  c=mix(c,vec3(.22,.14,.13)+refl*.05,oRef*.75);
  // --- sun column: bright, warm, continuous; edges ragged by the strokes; glints twinkle and slide
  float cw=.024+d*.06;
  float cx=SUN.x+(m-.5)*.02+h*.006+(sN-.5)*cw*.9/asp;
  float cq=(uv.x-cx)*asp/cw;float col=exp(-cq*cq*cq*cq);
  float colA=(1.-oRef)*(1.-.7*smoothstep(.12,.21,d));
  vec3 sunB=vec3(1.,.53,.15)*(1.08-sD*.3)+vec3(0.,.14,.08)*sL;
  c=mix(c,sunB,col*colA*.95);
  c+=vec3(1.,.75,.4)*col*colA*sL*smoothstep(.5,.9,tw)*.45;
  c+=vec3(.25,.1,.02)*exp(-cq*cq*.25)*colA*.5;          // warm halo around the column
  // --- lava glow reflected under the volcano: redder, broken by strokes
  float lw=.022+d*.07;
  float lx=.655+d*.3+(m-.5)*.04+h*.015+(sN-.5)*lw*.9/asp;
  float lq=(uv.x-lx)*asp/lw;float lav=exp(-lq*lq*lq*lq)*(1.-oRef*.9)*(1.-.7*smoothstep(.12,.22,d));
  c=mix(c,vec3(.9,.34,.11)*(1.-sD*.35)+vec3(.1,.08,.02)*sL,lav*.82);
  // waterline mist line
  c+=vec3(.3,.16,.13)*exp(-d*400.)*.35;
  c*=.95;
  // outcrop edge pixels blend over water
  float ea=max(inO,inF);
  if(ea>0.){float ee=inF>inO?uv.y-fT:uv.y-oT;c=mix(c,wRock(uv,asp,ee,.8),ea);}
  return vec4(c,1.);
}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);
  vec4 pl=plumeL(uv,asp,t),vo=volcanoL(uv,asp,t);o=over(o,pl);o=over(o,vo);o=over(o,waterL(uv,asp,t));
  vec3 c=o.rgb;vec2 P=vec2(uv.x*asp,uv.y);
  /* one shared oil-paint finish over the whole scene, so every layer carries the same brushwork: strokes follow the forms
     (horizontal in the sky and water, down the slopes on the mountain, upward in the smoke), soft and broad, never scratchy */
  vec2 C=vec2(CRATER.x*asp,CRATER.y);float onCone=vo.a*step(uv.y,WATER); /* only where the mountain actually is */
  float inSmoke=pl.a*(1.-onCone);
  float ang=mix(mix(.04*sin(P.y*9.),atan(uv.y-C.y,P.x-C.x),onCone),1.45+.25*sin(P.y*7.),inSmoke);
  vec2 dir=vec2(cos(ang),sin(ang)),q=vec2(dot(P,dir),dot(P,vec2(-dir.y,dir.x)));
  float st=vn(q*vec2(14.,110.))*.6+vn(q*vec2(30.,220.)+3.7)*.4;                 /* elongated brush strokes */
  float patchy=smoothstep(.3,.8,vn(P*5.));                                      /* stroke texture strong in places, faint elsewhere */
  c*=1.+(st-.5)*mix(.05,.11,patchy);
  float lum=dot(c,vec3(.3,.59,.11));c=mix(vec3(lum),c,1.04);                     /* gentle colour unify: a little richer, */
  c=mix(c,c*vec3(1.035,.985,.95),.6);c=c*.96+.012;                               /* warmer, slightly lower contrast, like varnished oil */
  vec2 g=gl_FragCoord.xy;float weave=(sin(g.x*1.9)*sin(g.y*1.9))*.008;c+=weave;  /* faint canvas weave */
  c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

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
// large soft cloud masses with gently broken edges, soft elongated streaks lit orange-pink from below. Each band drifts at
// its own speed. Micro brush texture is left to the shared oil finish in main.glsl.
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
  // ---------- high cloud masses (grey-violet with warm undersides, slow) ----------
  vec2 qa=vec2(P.x*1.6-t*.010,P.y*3.8+P.x*.4)+vec2(wp*1.,wp*.4);
  float da=fbm3(qa)+tex*1.2;                                            // 3 octaves: big masses, no small flakes
  float dab=fbm3(qa+vec2(0.,.22));                                     // density a little lower: bottom-edge light
  float ew=mix(.02,.08,smoothstep(.3,.7,wp));                          // gently broken .. lost edges
  float thA=.365-.03*(1.-smoothstep(0.,.3,y));
  float ma=smoothstep(thA-ew*.4,thA+ew,da)*(1.-smoothstep(.36,.52,y));
  float la=smoothstep(.0,.9,clamp((da-dab)*7.+.3,0.,1.));
  float warmA=smoothstep(.06,.4,y)*(.45+.55*side);
  vec3 coreA=mix(vec3(.30,.27,.31),vec3(.46,.30,.28),warmA);
  vec3 litA=mix(vec3(.46,.40,.42),vec3(.95,.55,.34),warmA);
  vec3 colA=mix(coreA,litA,la);
  colA*=.95+brk*.1;
  c=mix(c,colA,ma*.93);
  // ---------- sunset streaks: many thin layered banks lit orange-pink from below ----------
  vec2 qb=vec2(P.x*1.1-t*.018,(P.y+dS.x*.07)*30.)+vec2(wp*1.6,wp*.3);
  float db=fbm(qb)+tex*.8;
  float dbb=fbm3(qb+vec2(0.,1.2));
  float bandB=smoothstep(.27,.36,y)*(1.-smoothstep(.62,.68,y));
  float mb=smoothstep(.44-ew*.3,.44+ew*.8,db)*bandB;
  mb*=1.-.8*exp(-ds*55.);                                              // keep the sun readable
  float lb=clamp((db-dbb-.03)*5.+.55,0.,1.);
  lb=smoothstep(.1,.85,lb);
  float hot=smoothstep(.33,.55,y)*(.35+.65*side);
  vec3 coreB=mix(vec3(.36,.25,.27),vec3(.50,.20,.16),hot);
  coreB=mix(coreB,vec3(.62,.20,.20),smoothstep(.53,.6,y)*side);       // crimson banks under the sun
  vec3 litB=mix(vec3(.78,.46,.38),vec3(1.,.62,.26),hot);
  vec3 colB=mix(coreB,litB,lb);
  colB*=.95+brk*.1;
  c=mix(c,colB,mb*.92);
  // ---------- low haze banks behind the mountains ----------
  vec2 qc=vec2(P.x*3.-t*.025,P.y*30.)+wp*1.5;
  float dc=fbm3(qc)+tex;
  float mc=smoothstep(.41-ew*.3,.43+ew,dc)*smoothstep(.6,.67,y);
  vec3 colC=mix(vec3(.40,.27,.29),vec3(.74,.36,.22),side*(1.-smoothstep(.64,.74,y)));
  c=mix(c,colC,mc*.75);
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

// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// painted look: rugged relief lit from the sunset side, posterised into broken flat paint patches; braided lava field
// on the right flank + streams on the left with pulses running down them; hazy ranges with lit mist between.
// noise budget: 6 fbm-class calls (fbm/fbm3/ridged) per pixel max, the rest are single vn()/hash lookups.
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
// soft, broken mountain line (0..~1.4): rounded masses + irregular crests, few clean triangles
float rline(float x,float f,float sd){
  float X=x*f;
  return .9*vn(vec2(X*.8,sd))+.35*crest(X*1.9+.3,sd+1.)+.1*crest(X*4.7,sd+2.)+.04*crest(X*11.,sd+3.);
}
vec3 rangeCol(float x,float y,float top,float f,float sd,float sn,float fa,float lit){
  float h=y-top;
  float xw=x+(vn(vec2(x*25.,h*30.+sd))-.5)*min(h,.05)*1.2+h*.3;   // ragged facet boundaries, leaning
  float sl=(rline(xw+.004,f,sd)-rline(xw,f,sd))*12.;               // >0: face turned toward the sunset
  float p1=smoothstep(.3,.7,vn(vec2(x*18.+h*12.,h*20.)+sn*1.5));    // soft paint patches
  float face=smoothstep(-.3,.6,sl+(p1-.5)*.35)*exp(-h*mix(16.,30.,p1));
  vec3 sh=mix(vec3(.19,.13,.16),vec3(.32,.23,.27),fa);
  vec3 li=mix(vec3(.46,.28,.26),vec3(.58,.38,.34),fa)*(.85+.15*lit);
  vec3 c=mix(sh,li,face*.7);
  c=mix(c,mix(vec3(.28,.19,.22),vec3(.42,.28,.27),lit),smoothstep(.01,.06,h)*(.2+.35*fa)); // haze toward the base
  return c*(.9+.18*sn)*mix(.95,1.05,p1);
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm3(P*vec2(26.,38.));                         // gentle tonal variation (no micro-texture) [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*20.));             // drifting mist                        [2]
  float m2=vn(vec2(P.x*9.+t*.018,P.y*28.));
  vec3 mistC=mix(vec3(.52,.33,.31),vec3(.72,.43,.32),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*22.,2.7));                        //                                      [3]
  float vtop=vt+(ed-.5)*.016*smoothstep(.0,.07,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float dxA=(x-CRATER.x)*asp;
    float u=dxA/pow(dy+.04,.7);                           // fall-line coordinate (radiates from vent)
    float wp=fbm3(vec2(u*1.3+3.,dy*5.));                  // wander                               [4]
    // relief: soft height field, elongated down the slope, lit by its slope across the fall lines
    vec2 hq=vec2(u*6.+wp*2.,dy*9.);
    float H=fbm3(hq);                                     //                                      [5]
    float HB=fbm3(hq+vec2(.1,0.));                       //                                      [6]
    vec2 mq=vec2(u*5.5+wp*2.2,dy*9.+5.);
    float dmj=vn(mq+vec2(.1,0.))-vn(mq);                 // a few clear, uneven ridges
    float sunSide=smoothstep(.2,-.3,dxA);
    float big=smoothstep(-.05,.05,dmj+(H-.5)*.06)*2.-1.;            // clear ridge planes: lit / shadow side
    float sl=big*.42+(HB-H)*6.+(sunSide-.5)*.3+(sn-.5)*.25;
    float Lc=clamp(.5+sl,0.,1.);
    // broad soft-edged paint patches: push tones toward flat areas with soft borders
    float Ls=smoothstep(.25,.75,Lc);
    float L=mix(Lc,Ls,.7);
    vec3 shC=vec3(.14,.10,.12),miC=vec3(.33,.23,.24);
    vec3 liC=mix(vec3(.50,.34,.32),vec3(.62,.40,.34),sunSide);
    vec3 c=mix(mix(shC,miC,smoothstep(.0,.5,L)),liC,smoothstep(.5,1.,L));
    c*=.92+.14*sn;
    float lo=smoothstep(.05,.13,dy);
    c=mix(c,mix(miC*.8,shC*1.15,smoothstep(.35,.65,H)),lo*sunSide*.45);   // darker lower-left slopes
    c=mix(c,vec3(.38,.25,.26),smoothstep(.07,.16,dy)*.3);                // haze at the foot
    float up=exp(-dy*30.);                                                 // orange glow over the upper slopes
    c+=vec3(.6,.18,.04)*up*(.3+.7*smoothstep(-.1,.06,dxA))*(.4+.6*L);
    // ---- lava ----
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    // braided field: a wide glowing band from the vent down-right, a few broad soft strands
    float ac=dxA-(.62*dy+1.6*dy*dy)+(wp-.5)*.03;
    float W=.008+dy*.30;
    float band=smoothstep(W,W*.35,abs(ac))*smoothstep(.135,.10,dy+(sn-.5)*.02);
    float bs=1.-abs(vn(vec2(ac*170./(1.+dy*4.)+wp*4.,dy*12.))*2.-1.);
    float braid=band*(.06+.94*smoothstep(.6,.85,bs+(sn-.5)*.2));
    braid=max(braid,band*smoothstep(.035,.0,dy));           // merged near the vent
    // a few streams on the left / centre: soft crests of noise along the fall lines
    float sc=1.-abs(vn(vec2(u*4.5+wp*2.,dy*3.))*2.-1.);
    float slen=mix(.035,.10,vn(vec2(u*2.,7.)));
    float strm=smoothstep(.78,.95,sc)*smoothstep(slen,slen*.5,dy)*(1.-band)*smoothstep(.15,-.05,dxA-.06);
    float r2=river(x,dy,-1.05,-2.5,7.,.0045,.085,.5);
    float lv=max(max(braid,strm*.85),r2);
    lv*=1.-.35*smoothstep(.55,.75,H)*smoothstep(.04,.09,dy);             // cooler crust lower down
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.86,.22,.04),vec3(1.,.50,.10),clamp(heat*1.2+fl*.6+.15,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.82+.36*fl;
    float glowR=smoothstep(W*2.2,W*.5,abs(ac))*smoothstep(.15,.10,dy);
    c+=vec3(.50,.14,.03)*(glowR*.25+strm*.2)*(.7+.3*fl);           // lava light on the rock
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2(dxA,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*40.)*fk*1.3;
    // mist puffs around the lower-left foot
    float pf=smoothstep(.565,.6,y)*smoothstep(.6,.45,x)*smoothstep(.55,.7,m1+m2*.3+(y-.59)*3.);
    c=mix(c,mistC*(.85+.25*m2),pf*.6);
    float a=smoothstep(vtop-.0015,vtop+.003,y);
    o=vec4(c,a);
  }
  if(y<.585)return o;
  // ---------------- mist + ranges (back to front) ----------------
  float mb=smoothstep(.6,.65,y)*smoothstep(.6,.7,m1+m2*.25+(y-.63)*1.5)*.45;
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mb));
  // range A: left ridges + right foothill ridge
  float tA=.705-.04*rline(x,4.5,31.);
  float fh=.668-.045*smoothstep(.62,.84,x)+.015*smoothstep(.86,1.,x)-.025*rline(x,9.,4.);  // right foothill
  bool useF=fh<tA&&x>.55;
  tA=useF?fh:tA;
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tA,useF?9.:4.5,useF?4.:31.,sn,.7,lit),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.56,.66,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mA*.6*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35+(.69-abs(y-.69))*.0);
  o=over(o,vec4(vec3(.62,.40,.36)*(.85+.3*m2)*(.9+.25*smoothstep(.55,.8,m1)),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,4.,57.,sn,.42,lit),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistC*(.85+.25*m2),mB*.5*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,5.,5.,sn,.15,lit)*.8,a));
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
float wRH(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*(1.-abs(vn(p)*2.-1.));p=p*2.07+vec2(5.3,1.9);a*=.5;}return v;}
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // crisp craggy masses: ridged height field -> sharp creases; faces toward the low sun (up-left) lit warm, others in shadow
  vec2 p=vec2(uv.x*asp,uv.y)*vec2(10.,13.);p.x+=p.y*.35;            // slight skew: slabs lean like the reference
  float H=wRH(p),H2=wRH(p+vec2(.05,.045));
  float lit=smoothstep(-.012,.02,H2-H);                              // crisp lit planes
  float crev=smoothstep(.42,.3,H);                                   // dark crevices between slabs
  float top=1.-smoothstep(.0,.07,e);
  vec3 c=mix(vec3(.09,.065,.065),vec3(.17,.12,.115),smoothstep(.3,.75,H));
  c=mix(c,mix(vec3(.27,.18,.15),vec3(.5,.27,.16),top),lit*(.35+.45*top));
  c*=1.-crev*.55;
  c+=vec3(.75,.36,.15)*rim;                                          // lit silhouette edge
  c*=1.-smoothstep(.88,1.,uv.y)*.25;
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
  if(inF>.99){float e=uv.y-fT;return vec4(wRock(uv,asp,e,smoothstep(.005,0.,e)*.6),1.);}
  if(inO>.99){float e=uv.y-oT;return vec4(wRock(uv,asp,e,smoothstep(.005,0.,e)*.7),1.);}
  float d=uv.y-WATER;
  if(d<0.){float a=max(inO,0.);return a>0.?vec4(wRock(uv,asp,uv.y-oT,smoothstep(.005,0.,uv.y-oT)*.7),a):vec4(0.);}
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
  c*=1.-.12*smoothstep(.1,-.4,h)*far;                    // broad soft swells
  vec3 hiC=mix(vec3(.95,.5,.25),vec3(.62,.5,.55),smoothstep(.25,.9,dn));
  c=mix(c,max(c,hiC*.75),sL*.55);                        // thin light strokes catching the sky
  c=mix(c,c*vec3(.55,.5,.62),sD*.6);                     // thin plum strokes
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
  if(ea>0.){float ee=inF>inO?uv.y-fT:uv.y-oT;c=mix(c,wRock(uv,asp,ee,smoothstep(.005,0.,ee)*.65),ea);}
  return vec4(c,1.);
}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);
  o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));o=over(o,waterL(uv,asp,t));
  vec3 c=o.rgb;vec2 P=vec2(uv.x*asp,uv.y);
  /* one shared oil-paint finish over the whole scene, so every layer carries the same brushwork: strokes follow the forms
     (horizontal in the sky and water, down the slopes on the mountain, upward in the smoke), soft and broad, never scratchy */
  vec2 C=vec2(CRATER.x*asp,CRATER.y);float onCone=smoothstep(.0,.04,uv.y-CRATER.y)*smoothstep(WATER,WATER-.06,uv.y)*smoothstep(.55,.0,abs(P.x-C.x)-(uv.y-C.y)*1.2);
  float inSmoke=smoothstep(.0,-.05,uv.y-CRATER.y)*smoothstep(.45,.0,abs(P.x-C.x-.15*(C.y-uv.y)));
  float ang=mix(mix(.04*sin(P.y*9.),atan(uv.y-C.y,P.x-C.x),onCone),1.45+.25*sin(P.y*7.),inSmoke);
  vec2 dir=vec2(cos(ang),sin(ang)),q=vec2(dot(P,dir),dot(P,vec2(-dir.y,dir.x)));
  float st=vn(q*vec2(14.,110.))*.6+vn(q*vec2(30.,220.)+3.7)*.4;                 /* elongated brush strokes */
  float patchy=smoothstep(.3,.8,vn(P*5.));                                      /* stroke texture strong in places, faint elsewhere */
  c*=1.+(st-.5)*mix(.05,.11,patchy);
  float lum=dot(c,vec3(.3,.59,.11));c=mix(vec3(lum),c,1.04);                     /* gentle colour unify: a little richer, */
  c=mix(c,c*vec3(1.035,.985,.95),.6);c=c*.96+.012;                               /* warmer, slightly lower contrast, like varnished oil */
  vec2 g=gl_FragCoord.xy;float weave=(sin(g.x*1.9)*sin(g.y*1.9))*.008;c+=weave;  /* faint canvas weave */
  c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

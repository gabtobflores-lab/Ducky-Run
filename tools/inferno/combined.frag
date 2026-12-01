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
// many layered horizontal streaks lit orange-pink from below, impasto broken-stroke texture. Each band drifts at its own speed.
// noise budget: fbm x3 + fbm3 x4 + 1 vn tap (~28 value-noise lookups, under 6 fbm).
vec3 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);
  vec2 S=vec2(SUN.x*asp,SUN.y);
  vec2 dS=P-S;
  float y=uv.y;
  float side=exp(-abs(dS.x)*1.5);                                      // left half + centre warmest
  // ---------- shared painterly texture ----------
  float wp=fbm3(P*vec2(2.2,7.)+vec2(t*.008,t*.004));                  // slow warp / evolution
  float br=fbm3(vec2(P.x*24.-t*.012,P.y*80.)+wp*3.);                   // horizontal brush drag
  float fl=vn(P*vec2(130.,240.)+wp*9.);                                // flecks / broken stroke edges
  float tex=(br-.5)*.2+(fl-.5)*.09;
  // ---------- base gradient ----------
  vec3 c=mix(vec3(.25,.24,.29),vec3(.30,.28,.32),smoothstep(0.,.2,y));
  c=mix(c,mix(vec3(.36,.29,.31),vec3(.45,.34,.33),side),smoothstep(.16,.31,y));
  c=mix(c,mix(vec3(.62,.34,.24),vec3(.76,.44,.27),side),smoothstep(.29,.41,y));
  c=mix(c,mix(vec3(.80,.38,.15),vec3(.90,.47,.15),side),smoothstep(.39,.49,y));
  c=mix(c,mix(vec3(.86,.42,.13),vec3(.97,.58,.17),side),smoothstep(.48,.56,y));
  c=mix(c,mix(vec3(.58,.25,.18),vec3(.70,.30,.19),side),smoothstep(.595,.645,y));
  c=mix(c,vec3(.38,.24,.26),smoothstep(.65,.77,y));
  c*=.94+.12*wp+tex*.35;
  // ---------- sun glow ----------
  float ds=length(dS);
  float glow=exp(-ds*15.)*.5+exp(-abs(dS.y)*20.-abs(dS.x)*2.6)*.25;
  c+=vec3(1.,.58,.2)*glow*(1.+tex);
  // ---------- high cloud masses (grey-violet with warm undersides, slow) ----------
  vec2 qa=vec2(P.x*2.0-t*.010,P.y*4.6+P.x*.5)+vec2(wp*1.3,wp*.5);
  float da=fbm(qa)+tex*.55;
  float dab=fbm3(qa+vec2(0.,.2));                                      // density a little lower: bottom-edge light
  float ew=mix(.012,.07,smoothstep(.3,.7,wp));                         // crisp..soft paint edges
  float thA=.45-.04*(1.-smoothstep(0.,.3,y));
  float ma=smoothstep(thA-ew*.3,thA+ew,da)*(1.-smoothstep(.36,.52,y));
  float la=clamp((da-dab)*8.+.25,0.,1.);
  la=smoothstep(.1,.45,la)*.55+smoothstep(.5,.85,la)*.45;
  float warmA=smoothstep(.06,.4,y)*(.45+.55*side);
  vec3 coreA=mix(vec3(.27,.25,.29),vec3(.42,.28,.27),warmA);
  vec3 litA=mix(vec3(.39,.35,.38),vec3(.90,.52,.33),warmA);
  vec3 colA=mix(coreA,litA,la);
  float edgeA=(smoothstep(.44,.46,da)-smoothstep(.46,.51,da))*(1.-smoothstep(.02,.05,ew));
  colA*=(1.-edgeA*.3)*(.88+br*.24);                                    // dark cracked rim at crisp edges
  c=mix(c,colA,ma*.93);
  // ---------- sunset streaks: many thin layered banks lit orange-pink from below ----------
  vec2 qb=vec2(P.x*1.6-t*.018,(P.y+dS.x*.07)*36.)+vec2(wp*2.0,wp*.7);
  float db=fbm(qb)+tex*.8;
  float dbb=fbm3(qb+vec2(0.,1.2));
  float bandB=smoothstep(.27,.36,y)*(1.-smoothstep(.62,.68,y));
  float mb=smoothstep(.465-ew*.2,.475+ew*.6,db)*bandB;
  mb*=1.-.8*exp(-ds*55.);                                              // keep the sun readable
  float lb=clamp((db-dbb)*5.+.25,0.,1.);
  lb=smoothstep(.15,.45,lb)*.5+smoothstep(.5,.8,lb)*.5;
  float hot=smoothstep(.33,.55,y)*(.35+.65*side);
  vec3 coreB=mix(vec3(.36,.25,.27),vec3(.50,.20,.16),hot);
  coreB=mix(coreB,vec3(.62,.20,.20),smoothstep(.53,.6,y)*side);       // crimson banks under the sun
  vec3 litB=mix(vec3(.78,.46,.38),vec3(1.,.62,.26),hot);
  vec3 colB=mix(coreB,litB,lb);
  colB*=.86+br*.28;
  float edgeB=(smoothstep(.44,.455,db)-smoothstep(.455,.49,db))*(1.-smoothstep(.02,.05,ew));
  colB*=1.-edgeB*.25;
  c=mix(c,colB,mb*.92);
  // ---------- low haze banks behind the mountains ----------
  vec2 qc=vec2(P.x*3.-t*.025,P.y*30.)+wp*1.5;
  float dc=fbm(qc)+tex;
  float mc=smoothstep(.46-ew*.3,.48+ew,dc)*smoothstep(.6,.67,y);
  vec3 colC=mix(vec3(.40,.27,.29),vec3(.74,.36,.22),side*(1.-smoothstep(.64,.74,y)));
  c=mix(c,colC,mc*.75);
  // canvas tooth + touch darker grade
  c*=.93+tex*.35;
  c=mix(c,vec3(dot(c,vec3(.3,.5,.2))),.04)*.93;
  // ---------- sun disc ----------
  float R=.0148;
  float disc=1.-smoothstep(R-.001,R+.0022,ds+(fl-.5)*.0016);
  vec3 sunC=mix(vec3(1.,.80,.40),vec3(1.,.95,.72),1.-smoothstep(0.,R,ds+dS.y*.6));
  c=mix(c,sunC,disc*(1.-mb*.3));
  return c;
}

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
  float hot=exp(-hc*11.)*smoothstep(-.3,.9,col)*(.35+.9*n)*side;
  c=mix(c,mix(orng,gold,clamp(hot-.7,0.,1.)*.7),clamp(hot,0.,1.));
  // licking flames: a broad tongue-y fan, yellow only in its hottest cores
  float fw=.13+.9*hc;
  float fx=(uv.x-CRATER.x-.03*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*2.2,hc*30.-t*3.6));                             // flame tongues racing up
  float fm=1.25-abs(fx)*1.05-hc*12.+(fn-.5)*1.9;
  fm=smoothstep(0.,.5,fm)*smoothstep(-.02,.01,h);
  float tongue=smoothstep(.35,.75,fn+.25*(1.-hc*8.));                  // streaky tongues inside the fan
  fm*=.55+.45*tongue;
  float flick=.9+.1*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 flame=mix(ember,mix(orng,mix(gold,vec3(1.,.86,.5),smoothstep(.85,1.,fm)),smoothstep(.45,.9,fm)*tongue),smoothstep(0.,.6,fm)*(.55+.45*tongue))*flick*(.92+.16*f1);
  c=mix(c,flame,fm*.95);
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
  float p1=smoothstep(.40,.60,vn(vec2(x*65.+h*35.,h*55.)+sn*2.));  // broken strokes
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
  float sn=fbm(P*vec2(95.,140.));                         // shared paint-stroke texture         [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*24.));             // drifting mist                        [2]
  float m2=vn(vec2(P.x*13.+t*.018,P.y*55.));
  vec3 mistC=mix(vec3(.52,.33,.31),vec3(.72,.43,.32),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*40.,2.7));                        //                                      [3]
  float vtop=vt+(ed-.5)*.014*smoothstep(.0,.07,abs(x-CRATER.x))-.004*crest(x*22.,8.)*smoothstep(.04,.12,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float dxA=(x-CRATER.x)*asp;
    float u=dxA/pow(dy+.03,.75);                          // fall-line coordinate (radiates from vent)
    float wp=fbm3(vec2(u*1.4+3.,dy*6.));                  // wander                               [4]
    // relief: ridged height field stretched along the fall lines, lit by its slope across them
    vec2 hq=vec2(u*7.+wp*2.2,dy*9.);
    float rg=ridged(hq);                                  //                                      [5]
    float rgB=ridged(hq+vec2(.07,0.));                    //                                      [6]
    vec2 mq=vec2(u*1.7+wp*.8,dy*3.5+5.);
    float dmj=vn(mq+vec2(.05,0.))-vn(mq);                 // a few big uneven ridges
    float sunSide=smoothstep(.2,-.3,dxA);
    float sl=(rgB-rg)*5.+dmj*9.+(sunSide-.5)*.35+(sn-.5)*.5;
    // posterise into flat paint patches with broken edges
    float p1=vn(vec2(u*30.,dy*42.)+sn*2.5);
    float L=clamp(.5+sl,0.,1.);
    float Lq=(floor(L*4.+p1-.5)+.5)/4.;
    L=mix(L,Lq,.65);
    vec3 shC=vec3(.18,.12,.14),miC=vec3(.36,.24,.24);
    vec3 liC=mix(vec3(.48,.31,.28),vec3(.64,.39,.31),sunSide);
    vec3 c=L<.5?mix(shC,miC,L*2.):mix(miC,liC,L*2.-1.);
    c*=.88+.2*sn;
    float lo=smoothstep(.05,.12,dy);
    c=mix(c,mix(miC*.75,shC*1.2,smoothstep(.4,.6,vn(P*vec2(60.,90.)+sn*2.))),lo*sunSide*.55);  // darker, broken lower-left slopes
    c=mix(c,vec3(.38,.25,.26),smoothstep(.07,.16,dy)*.3);               // haze at the foot
    float up=exp(-dy*20.);                                                // orange glow over the upper slopes
    c+=vec3(.55,.17,.04)*up*(.4+.6*smoothstep(-.12,.06,dxA))*(.5+.5*L);
    // ---- lava ----
    float fl=.55*vn(vec2(x*60.,dy*50.-t*2.4))+.45*(.5+.5*sin(dy*85.-t*3.2+x*20.)); // pulses running down
    // braided field: a wide band from the vent down-right, made of many strands
    float ac=dxA-(.62*dy+1.6*dy*dy)+(wp-.5)*.03;
    float W=.008+dy*.32;
    float band=smoothstep(W,W*.5,abs(ac))*smoothstep(.135,.105,dy+(sn-.5)*.02);
    float bs=1.-abs(vn(vec2(ac*160./(1.+dy*6.)+wp*5.+sn*1.5,dy*22.))*2.-1.);
    float bs2=1.-abs(vn(vec2(ac*230./(1.+dy*8.)+5.,dy*30.))*2.-1.);
    float braid=band*max(smoothstep(.72,.9,bs+(sn-.5)*.25),smoothstep(.84,.96,bs2)*.85);
    braid=max(braid,band*smoothstep(.03,.0,dy)*.9);           // merged near the vent
    // streams on the left / centre: irregular crests of noise along the fall lines
    float sc=1.-abs(vn(vec2(u*7.+wp*2.5,dy*4.))*2.-1.);
    float slen=mix(.03,.10,vn(vec2(u*2.5,7.)));
    float strm=smoothstep(.87,.96,sc+(sn-.5)*.06)*smoothstep(slen,slen*.6,dy)*(1.-band)*smoothstep(.15,-.05,dxA-.06);
    float r2=river(x,dy,-1.05,-2.5,7.,.0032,.085,sn);
    float lv=max(max(braid,strm*.9),r2);
    lv*=1.-.5*smoothstep(.6,.8,sn+rg*.3-.15)*smoothstep(.03,.08,dy);    // dark crust on the flow
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.88,.22,.04),vec3(1.,.50,.10),clamp(heat*1.2+fl*.6+.15,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.8+.4*fl;
    c+=vec3(.50,.14,.03)*(band*.3+strm*.2)*(.6+.4*fl);              // lava light on the rock
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2(dxA,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*40.)*fk*1.3;
    // mist puffs around the lower-left foot
    float pf=smoothstep(.565,.6,y)*smoothstep(.6,.45,x)*smoothstep(.55,.7,m1+m2*.3+(y-.59)*3.);
    c=mix(c,mistC*(.8+.35*m2),pf*.6);
    float sharp=mix(.0012,.004,smoothstep(.3,.7,vn(P*vec2(9.,14.)+3.)));   // varied edge softness
    float a=smoothstep(vtop-sharp*.5,vtop+sharp,y+(sn-.5)*.006);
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
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // craggy masses: broad planes (low freq) + fractured detail, lit faces toward the low sun, warm dark browns
  vec2 p=vec2(uv.x*asp,uv.y)*vec2(13.,9.);
  float n=fbm3(p),n2=fbm3(p+vec2(.12,.12));
  float f=vn(p*7.)*.6+vn(p*15.)*.4;                      // fractured detail
  float lit=smoothstep(-.01,.05,n-n2+(f-.5)*.05);        // planes facing the sun (up-left)
  float lv=n+(f-.5)*.25;                                 // tonal planes
  float top=1.-smoothstep(.0,.08,e+(n-.5)*.06);
  vec3 dk=vec3(.08,.055,.055),md=vec3(.22,.15,.14),wm=vec3(.62,.32,.2);
  vec3 c=mix(dk,md,clamp(.3+(lv-.5)*.6+top*.3+(f-.5)*.6,0.,1.));
  c=mix(c,wm*.6,lit*(.2+.45*top)*(.7+.6*f));
  c+=vec3(.6,.25,.1)*rim*lit;                            // warm catch-light on sunward edges
  c*=1.-smoothstep(.86,1.,uv.y)*.25;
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
  if(inF>.99){float e=uv.y-fT;return vec4(wRock(uv,asp,e,smoothstep(.012,0.,e)*smoothstep(.15,.8,uv.x)*.5),1.);}
  if(inO>.99){float e=uv.y-oT;return vec4(wRock(uv,asp,e,smoothstep(.01,0.,e)*.6),1.);}
  float d=uv.y-WATER;
  if(d<0.){float a=max(inO,0.);return a>0.?vec4(wRock(uv,asp,uv.y-oT,smoothstep(.01,0.,uv.y-oT)*.6),a):vec4(0.);}
  // --- water plane coordinates: perspective, features grow + spread toward the viewer
  float iz=1./(d+.09);
  float X=(uv.x-.5)*asp*2.2*iz, Q=3.4*iz;
  // large-scale calm/rough patches, slowly drifting
  float m=fbm3(vec2(X*.22+t*.02,Q*.35-t*.12));
  // anisotropic ripple field rolling toward the viewer, domain-warped by m so rows never repeat
  float r=fbm(vec2(X*.22+m*.8,Q*2.6+m*3.1+t*.7));
  float amp=mix(.55,1.4,smoothstep(.3,.75,m));          // large quiet areas vs rippled patches
  float far=smoothstep(.0,.04,d);                        // detail fades at the horizon (fine streaks only)
  float h=(r-.5)*amp;
  // thin irregular horizontal strokes: phase warped by both noises so spacing/length keep changing
  float tw=vn(vec2(X*2.2+t*.15,Q*6.+t*2.3));
  float sp=Q*(5.+2.*m)+r*9.+m*5.+tw*3.5+t*1.6;
  float stk=smoothstep(.65,.97,sin(sp))*smoothstep(.35,.7,r*.8+tw*.45+m*.3-.1)*far;
  // --- reflection: one above() sample, mirrored and wobbled
  float ry=WATER-d*.55+h*(.003+d*.09)*far;               // compressed mirror (low view angle), wobbled
  float rx=uv.x+(m-.5)*.01+h*.004;
  ry=min(ry,WATER-.002);
  vec3 refl=above(vec2(rx,ry));
  // rocks reflected in the water (outcrop + its dark mirror)
  float oRef=smoothstep(oT,oT+.015,oB-(uv.y-oB)*1.6+h*.03)*smoothstep(oB-.004,oB+.003,uv.y)*smoothstep(.62,.7,uv.x);
  // --- colour: glowing red-orange lake reflecting the sunset sky, cooling to plum-grey toward the viewer
  float dn=d/(1.-WATER);
  vec3 base=mix(vec3(.6,.25,.16),vec3(.27,.20,.22),smoothstep(.1,1.,dn));
  float rl=dot(refl,vec3(.3,.5,.2));
  vec3 c=base*(.9+.25*rl)+refl*vec3(.08,.05,.04);
  // broad horizon glow (sky reflection between sun and volcano)
  c+=vec3(.16,.05,.0)*exp(-pow((uv.x-.32)/.14,2.))*(1.-smoothstep(.0,.13,d));
  c*=1.-.25*exp(-pow((uv.x-.5)/.07,2.))*(1.-smoothstep(.0,.12,d));   // quieter gap between the two glows
  float trough=smoothstep(.0,-.35,h)*far;               // plum troughs
  float crest=smoothstep(.1,.45,h)*far;                 // crests catching the sky
  c=mix(c,c*vec3(.55,.5,.66),trough*.7);
  vec3 hiC=mix(vec3(.28,.1,.03),vec3(.16,.12,.14),smoothstep(.3,.9,dn));
  c+=hiC*(crest+stk);
  c=mix(c,vec3(.24,.15,.14)+refl*.06,oRef*.75);
  // --- sun glitter column: continuous body, meandering, widening, broken by ripples + twinkling glints
  float cx=SUN.x+(m-.5)*.025+h*.008+(tw-.5)*(.012+d*.12);   // ragged streaky edges
  float cq=(uv.x-cx)*asp/(.022+d*.065);float col=exp(-cq*cq*cq*cq);
  float brk=smoothstep(.35,.8,r*.6+tw*.45+(m-.5)*.3)*(.45+stk*1.2);
  float colA=(1.-oRef)*(1.-.75*smoothstep(.1,.2,d));
  vec3 sunB=mix(vec3(1.,.49,.12),vec3(1.,.58,.17),brk);
  c=mix(c,sunB*(1.12+.12*brk)*(1.-trough*.45)*(.85+.25*stk),col*colA*(.88+.12*brk));
  c+=vec3(1.,.8,.45)*col*colA*pow(brk,2.)*smoothstep(.55,.95,tw)*.6;
  // --- lava glow reflected under the volcano: redder, broader, broken
  float lx=.655+d*.3+(m-.5)*.05+h*.02+(tw-.5)*(.015+d*.12);
  float lq=(uv.x-lx)*asp/(.022+d*.08);float lav=exp(-lq*lq*lq*lq)*(1.-oRef*.9)*(1.-.7*smoothstep(.12,.22,d));
  float lbrk=smoothstep(.35,.85,r*.7+tw*.35+m*.3)*(.5+stk*.8);
  c=mix(c,mix(vec3(.82,.3,.1),vec3(1.,.42,.12),lbrk)*(1.-trough*.45)*(.85+.25*stk),lav*(.7+.3*lbrk));
  // waterline mist line
  c+=vec3(.3,.16,.13)*exp(-d*400.)*.4;
  c*=.94;
  // outcrop edge pixels blend over water
  float ea=max(inO,inF);
  if(ea>0.)c=mix(c,wRock(uv,asp,inF>inO?uv.y-fT:uv.y-oT,0.),ea);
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

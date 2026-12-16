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
// Oil-painted dusk after reference.png, a touch darker: slate-violet zenith, broad orange-gold band around the low sun.
// Strictly 2D painting: each cloud is a flat shape (body tone + a darker inner value) whose UNDERSIDE carries a flat band
// of fire/sun light (found by testing the same shape a few pixels lower: lit where the shape ends just below). Edges are
// broken by an elongated dry-brush dab texture that travels with each cloud, so nothing reads as vector art.
// Depth by overlap + atmospheric perspective: far wisps fine/faint/slow, mid streaks longer, near masses big/contrasty/fast.
// Ash and a few embers drift across in two depth layers. Noise budget: ~fbm3 x6 + a few vn (under the old cost).
float skyLin(float x){float i=floor(x);return mix(hs(vec2(i,.5)),hs(vec2(i+1.,.5)),fract(x));}
vec3 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);
  vec2 S=vec2(SUN.x*asp,SUN.y);
  vec2 dS=P-S;
  float y=uv.y,ds=length(dS);
  float side=exp(-abs(dS.x)*1.6);                                       // warmest on the sun's side
  float wp=fbm3(P*vec2(2.,6.)+vec2(t*.01,t*.003));                      // slow warp / evolution of every shape
  // ---------- base gradient (painted in broad horizontal bands) ----------
  vec3 c=mix(vec3(.20,.21,.27),vec3(.27,.27,.32),smoothstep(0.,.18,y));
  c=mix(c,mix(vec3(.34,.28,.31),vec3(.44,.32,.32),side),smoothstep(.15,.30,y));
  c=mix(c,mix(vec3(.60,.33,.24),vec3(.74,.42,.26),side),smoothstep(.28,.41,y));
  c=mix(c,mix(vec3(.78,.37,.15),vec3(.90,.47,.15),side),smoothstep(.39,.49,y));
  c=mix(c,mix(vec3(.84,.41,.13),vec3(.98,.60,.20),side),smoothstep(.48,.565,y));
  c=mix(c,mix(vec3(.56,.23,.17),vec3(.70,.30,.19),side),smoothstep(.60,.65,y));
  c=mix(c,vec3(.34,.22,.25),smoothstep(.65,.77,y));
  c*=.95+.1*wp;
  // ---------- sun glowing through the haze ----------
  float glow=exp(-ds*7.)*.22+exp(-ds*22.)*.38+exp(-ds*70.)*.35+exp(-abs(dS.y)*24.-abs(dS.x)*2.2)*.22;
  c+=vec3(1.,.56,.2)*glow;
  float R=.0155;
  float disc=1.-smoothstep(R-.0012,R+.0025,ds);
  vec3 sunC=mix(vec3(1.,.66,.28),vec3(1.,.88,.55),1.-smoothstep(0.,R,ds+dS.y*.6));
  c=mix(c,sunC,disc);
  // ---------- far wisps: fine glowing gold threads near the horizon, slowest (cross the sun disc) ----------
  if(y>.42&&y<.68){
    vec2 qf=vec2(P.x*5.-t*.025,(P.y+dS.x*.05)*70.)+vec2(wp*2.,0.);
    float dry=vn(vec2(qf.x*11.,qf.y*3.));
    float df=fbm3(qf)+(dry-.5)*.10;
    float mf=smoothstep(.43,.49,df)*smoothstep(.44,.5,y)*(1.-smoothstep(.63,.68,y));
    vec3 colF=mix(vec3(.66,.30,.25),vec3(1.,.66,.33),side*smoothstep(.45,.6,y));
    colF=mix(colF,vec3(.95,.55,.3),disc*.6);
    c=mix(c,colF,mf*(.45+.25*disc));
  }
  // ---------- low haze banks behind the mountains ----------
  if(y>.57){
    vec2 qc=vec2(P.x*3.-t*.009,P.y*30.)+wp*1.5;
    float dc=fbm3(qc);
    float mc=smoothstep(.42,.47,dc)*smoothstep(.6,.67,y);
    vec3 colC=mix(vec3(.38,.25,.28),vec3(.74,.36,.22),side*(1.-smoothstep(.64,.74,y)));
    c=mix(c,colC,mc*.6);
  }
  // ---------- mid streaks: long dabbed strokes, plum bodies, gold/rose light along their undersides ----------
  float bandB=smoothstep(.17,.3,y)*(1.-smoothstep(.6,.67,y));
  if(bandB>0.){
    vec2 qb=vec2(P.x*3.5-t*.032,(P.y+dS.x*.07)*40.)+vec2(wp*1.6,wp*.35);
    float dry=vn(vec2(qb.x*16.,qb.y*5.))*.65+vn(vec2(qb.x*37.,qb.y*11.)+3.7)*.35;   // dry-brush dabs, travel with the cloud
    float brk=(dry-.5)*.10;
    float db=fbm3(qb)+brk;
    float dbU=fbm3(qb+vec2(0.,.44))+brk;                                  // same shape ~.011 lower on screen
    const float thB=.50;
    float mb=smoothstep(thB-.025,thB+.04,db)*bandB*(1.-.8*exp(-ds*45.));
    float under=mb*(1.-smoothstep(thB-.03,thB+.02,dbU));                  // lit where the cloud ends just below
    float deep=smoothstep(thB+.07,thB+.13,db);
    float hot=smoothstep(.30,.56,y)*(.35+.65*side);
    vec3 body=mix(vec3(.36,.27,.30),vec3(.54,.24,.21),hot);
    body=mix(body,vec3(.60,.19,.18),smoothstep(.5,.6,y)*side);           // crimson banks under the sun
    body=mix(body,body*vec3(.78,.76,.84),deep*.7);
    body*=.93+dry*.14;
    vec3 lit=mix(vec3(.80,.48,.42),vec3(1.,.66,.30),hot);
    vec3 colB=mix(body,lit,under*(.75+.25*dry));
    colB=mix(colB,c,.15+smoothstep(.42,.64,y)*.3);                            // lower = further = hazier
    c=mix(c,colB,mb*.88);
  }
  // ---------- near cloud masses: big broken shapes, slate-violet, a flat fire-lit band underneath, fastest ----------
  float bandA=1.-smoothstep(.24,.44,y);
  if(bandA>0.){
    vec2 qa=vec2(P.x*6.-t*.075,P.y*11.+P.x*1.2)+vec2(wp*.9,wp*.4);
    float dry=vn(vec2(qa.x*9.5,qa.y*19.))*.6+vn(vec2(qa.x*22.,qa.y*44.)+5.1)*.4;
    float brk=(dry-.5)*.08;
    float da=fbm3(qa)+brk;
    float daU=fbm3(qa+vec2(0.,.19))+brk;                                  // ~.018 lower on screen
    float daT=fbm3(qa-vec2(0.,.12))+brk;                                  // a little higher: cool top light
    float thA=.37-.03*(1.-smoothstep(0.,.3,y));
    float ma=smoothstep(thA-.03,thA+.035,da)*bandA;
    float under=ma*(1.-smoothstep(thA-.04,thA+.02,daU));
    float topE=ma*(1.-smoothstep(thA-.02,thA+.02,daT))*(1.-under);
    float deep=smoothstep(thA+.08,thA+.15,da);
    float warm=smoothstep(.04,.38,y)*(.4+.6*side);
    vec3 body=mix(vec3(.38,.36,.41),vec3(.55,.39,.36),warm);
    body=mix(body,mix(vec3(.28,.27,.32),vec3(.40,.28,.28),warm),deep*.85);
    body*=.92+dry*.16;
    vec3 litU=mix(vec3(.62,.40,.38),vec3(.98,.56,.32),warm);
    vec3 colA=mix(body,vec3(.50,.48,.53),topE*.4);
    colA=mix(colA,litU,under*(.55+.45*warm)*(.7+.3*dry));
    c=mix(c,colA,ma*.95);
  }
  // touch darker grade
  c=mix(c,vec3(dot(c,vec3(.3,.5,.2))),.04)*.93;
  // ---------- drifting ash, with a few glowing embers near the volcano (two depth layers) ----------
  vec2 Cr=vec2(CRATER.x*asp,CRATER.y);
  for(int i=0;i<2;i++){
    float fi=float(i);
    float N=mix(30.,15.,fi);
    vec2 vel=vec2(-.010-.012*fi,.012+.016*fi);
    vec2 q=(P-vel*t)*N;
    vec2 id=floor(q);
    float h=hs(id+fi*17.3);
    vec2 o=vec2(hs(id+3.1),hs(id+7.7))*.6+.2;
    o+=.12*vec2(sin(t*(.6+h)+h*40.),cos(t*(.5+h)+h*23.));
    float rad=mix(.0013,.0024,fi)*N*(.7+.6*hs(id+9.2));
    float dt=smoothstep(rad,rad*.3,length(fract(q)-o))*step(.6,h);
    float emb=step(.86,hs(id+11.))*exp(-length(P-Cr)*4.);
    float fl=.6+.4*sin(t*(3.+4.*h)+h*60.);
    c=mix(c,c*.55+vec3(.06,.05,.05),dt*(.45+.2*fi)*(1.-emb));
    c+=vec3(1.,.48,.16)*dt*emb*fl*1.2;
  }
  return c;
}

// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise, like a real plume).
// Smoke is advected up v (and downwind, to the right) with time; two phases cross-fade over a fixed period so noise
// coordinates stay small and the loop never pops. The warp field turns slowly, so billows roll as they climb.
// Painted strictly in 2D, the way the reference is: one dense mass with a scalloped outline. Every edge that faces the
// fire (lower-left) carries a bright flat rim - found by testing the same shape shifted toward the fire - and so does each
// billow inside the mass (three overlapping sheets). Interiors are flat smoky tones, warm and fire-lit low down, cool
// grey-violet high up. Embers ride up with the column and drift off downwind. Brush texture: the shared finish in main.glsl.
float plV(float h){return 5.*log(1.+max(h,0.)/.04);}                  // log-height coordinate
// the column's broad shape (before noise) at a screen point: centreline bending downwind, asymmetric flanks, the arm
float plShape(vec2 uv,float t,out float dxr,out float dx,out float hc){
  float h=CRATER.y-uv.y;hc=max(h,0.);
  const float SPD=.32;
  float v=plV(hc);
  float cx=CRATER.x+.05*smoothstep(0.,.1,hc)+.06*smoothstep(.12,.45,hc)
          +hc*(.05*sin(.4*v-t*SPD*.4)+.03*sin(.18*v-t*.09+1.7));
  float g=pow(hc,.8);
  float wl=.07+.42*g+.03*sin(v*.45-t*SPD*.45+2.);
  float wr=.13+1.0*g+.04*sin(v*.35-t*SPD*.35);
  dxr=uv.x-cx;dx=dxr/(dxr<0.?wl:wr);
  float col=1.-abs(dx);
  vec2 ac=vec2(.47-.02*sin(t*.09),.225+.01*sin(t*.13));
  vec2 ad=vec2((uv.x-ac.x)/.19,(uv.y-ac.y)/.06);ad.y+=ad.x*.5;
  float arm=(1.-length(ad))*.85;
  float sh=max(col,arm);
  return (sh+.3)*1.25+.6*exp(-hc*10.)*(1.-abs(dx))
        +.45*smoothstep(.72,.95,uv.x)*smoothstep(.01,.1,hc)*step(0.,dxr);      // smoke banked against the right edge
}
// cauliflower billows: one round billow per cell (random size and depth), the nearest-in-front one wins. Each billow is
// painted with three flat tones: a lit crescent on the side facing the fire, its body, and a shade crescent opposite.
// returns (coverage, lit crescent, shade crescent, depth)
vec4 billow(vec2 p,vec2 L){
  vec2 i=floor(p),f=fract(p);
  float best=-1.,cov=0.,rim=0.,shd=0.;
  for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++){
    vec2 g=vec2(float(xx),float(yy)),cid=i+g;
    vec2 c=g+.5+(vec2(hs(cid),hs(cid+3.3))-.5)*.8;
    float r=.3+.5*hs(cid+7.7)*hs(cid+9.4)+.12*hs(cid+1.3),z=hs(cid+11.1);
    vec2 d=f-c;
    float wv=(vn(p*3.1+cid*1.7)-.5)*.22+(vn(p*7.3)-.5)*.08;          // scalloped, uneven outline
    float inC=smoothstep(r,r-.07,length(d)+wv);
    if(inC>.01&&z>best){
      best=z;cov=max(cov,inC);
      rim=smoothstep(r-.06,r-.01,length(d+L*r*(.1+.14*hs(cid+2.9)))+wv);
      shd=smoothstep(r-.12,r-.02,length(d-L*r*.45)+wv);
    }
  }
  return vec4(cov,rim,shd,best);
}
vec4 plumeL(vec2 uv,float asp,float t){
  float h=CRATER.y-uv.y;
  if(h<-.03)return vec4(0.);
  const float SPD=.32;
  float dxr,dx,hc;
  float shp=plShape(uv,t,dxr,dx,hc);
  if(shp<-.75&&(uv.x<.72||h<.0))return vec4(0.);                        // early out far from the plume
  float v=plV(hc),g=pow(hc,.8);
  // the same shape a little toward the fire (down and left): where the plume ends there, this edge faces the fire
  float d1,d2,d3;
  float shpF=plShape(uv+vec2(-.013,.010)*(.7+.5*smoothstep(.0,.3,hc)),t,d1,d2,d3);
  // cross-faded advection (period 2*HP seconds): up the column and downwind
  const float HP=40.;
  float a=fract(t/(2.*HP)),ph1=a*2.*HP*SPD,ph2=(fract(a+.5)-.5)*2.*HP*SPD+11.;
  float k=smoothstep(0.,1.,abs(a*2.-1.));
  vec2 q=vec2(dxr/(.05+.7*g),v);                                       // isotropic-ish noise coords
  vec2 p0=vec2(q.x*1.6,q.y)*1.6;
  vec2 cw=vec2(cos(t*.06),sin(t*.06))*1.7;                             // the warp field turns: billows roll
  vec2 w=vec2(fbm3(p0*.45+cw+vec2(3.1,0.)),fbm3(p0*.45-cw.yx+vec2(8.7,1.3)))-.5;
  vec2 pw=p0+w*1.25;
  vec2 o1=vec2(-.28,1.)*ph1*1.6,o2=vec2(-.28,1.)*ph2*1.6;               // drift up and downwind
  float n=mix(fbm(pw-o1),fbm(pw-o2),k);
  vec2 P=vec2(uv.x*asp,uv.y);
  float bt=(vn(P*12.+vec2(0.,-t*.05))-.5)*.08;                          // dry-brush edge break-up
  float D=shp+(n-.5)*1.9+bt,DF=shpF+(n-.5)*1.9+bt;
  float al=smoothstep(.40,.50,D)*smoothstep(-.004,.02,h);
  float alF=smoothstep(.36,.50,DF);
  float sil=al*(1.-alF);                                               // fire-facing silhouette rim
  // fire exposure: strongest low and toward the left/centre of the column; the far right flank sits in shadow
  float side=smoothstep(.17,-.03,dxr-.04*hc/.2)*.85+.15;
  float fire=clamp(exp(-hc*hc/.06)*side*(.9+.2*vn(vec2(P.x*5.,P.y*5.-t*.8))),0.,1.);
  float up=smoothstep(.05,.45,hc);                                      // 0 near the crater .. 1 high (hazy, cool)
  // flat tones
  vec3 shLo=vec3(.50,.13,.06),shHi=vec3(.20,.17,.21);
  vec3 shd=mix(shHi,shLo,fire);
  vec3 body=mix(mix(vec3(.30,.27,.31),vec3(.38,.27,.28),side*(1.-up)*.6),vec3(.62,.19,.07),fire);
  vec3 rimC=mix(mix(vec3(.58,.32,.26),vec3(.86,.40,.17),side*(1.-.35*up)),vec3(1.,.62,.22),fire)*mix(1.,.8,up*(1.-side));
  // billows, advected with the smoke (two phases cross-faded like the noise)
  vec2 L=normalize(vec2(-.55,-.85));
  vec2 bp=pw*vec2(.95,.6);
  vec4 b1=billow(bp-o1*vec2(.95,.6),L),b2=billow(bp-o2*vec2(.95,.6)+vec2(5.3,2.1),L);
  vec4 B=mix(b1,b2,k);
  float depth=B.w;
  vec3 c=mix(body,shd,.4);
  vec3 bBody=mix(body,shd,.15+.45*depth);                               // billows further back sit darker in the mass
  c=mix(c,bBody,B.x);
  c=mix(c,mix(bBody,shd*.85,.7),B.z*B.x*.6);                            // shade crescent, away from the fire
  float rv=smoothstep(.3,.65,vn(P*9.+vec2(0.,-t*.04)));                // rims catch the light in places, not everywhere
  c=mix(c,rimC,B.y*B.x*mix(.75,.3,up)*(.1+.9*side)*(.3+.7*rv));                     // lit crescent, facing the fire
  c=mix(c,rimC*1.08,sil*(.5+.5*side)*mix(1.,.5,up)*(.75+.25*vn(P*30.)));                 // the bright outer edge facing the fire
  c=mix(c,vec3(.31,.27,.31),up*.15);                                    // cool aerial haze up high
  // dense fiery mass just above the crater
  float hot=exp(-hc*8.)*smoothstep(-.3,.9,1.-abs(dx))*side;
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
  // embers: sparks thrown up from the vent, carried downwind and fading as they climb; two depth layers
  float cone=smoothstep(.5,.0,abs(dxr)-.02-.5*hc)*smoothstep(.42,.02,hc)*smoothstep(-.005,.01,h);
  if(cone>.001){
    for(int j=0;j<2;j++){
      float fj=float(j),sc=mix(55.,85.,fj),sp=mix(.10,.07,fj);
      vec2 eq=vec2(P.x*sc+hc*hc*sc*.9+sin(uv.y*9.+t*.7+fj)*1.2,(uv.y+t*sp)*sc);
      vec2 ei=floor(eq),ef=fract(eq)-.5;
      float eh=hs(ei+fj*13.1);
      vec2 eo=vec2(hs(ei+3.7),hs(ei+8.1))-.5;
      float ed=length((ef-eo*.6)*vec2(1.,.55));
      float spark=smoothstep(.14,.04,ed)*step(.92,eh)*(.6+.4*sin(t*(9.+eh*7.)+eh*40.));
      vec3 sc2=mix(vec3(1.,.45,.12),vec3(1.,.78,.4),hs(ei+5.));
      float s=spark*cone*(1.-.4*fj);
      c=mix(c,sc2,s);al=max(al,s);
    }
  }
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
// cheap cellular field for palette-knife rock facets: x = distance to the nearest cell point, y = distance to the cell
// border (F2-F1), z = the cell's own random value
vec3 vor(vec2 q){
  vec2 i=floor(q),f=fract(q);float d1=8.,d2=8.,id=0.;
  for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++){
    vec2 g=vec2(float(xx),float(yy)),cid=i+g;
    vec2 r=g+vec2(hs(cid),hs(cid+17.3))-f;float d=dot(r,r);
    if(d<d1){d2=d1;d1=d;id=hs(cid+5.1);}else if(d<d2)d2=d;
  }
  d1=sqrt(d1);return vec3(d1,sqrt(d2)-d1,id);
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
vec3 rangeCol(float x,float y,float top,float sn,float far,float lit,float sd,float f,float sd2,float amp){
  float h=y-top;
  float pt=smoothstep(.35,.65,vn(vec2(x*9.,sd))+(sn-.5)*.6);                 // soft colour patches along the range
  vec3 body=mix(vec3(.12,.085,.105),vec3(.28,.20,.24),far);
  body=mix(body,body*1.18+vec3(.03,.01,0.),pt*.6);
  // peaks painted as two flat faces: the face turned toward the sun (crest rising to the right) lit warm, the other in
  // shade. The split runs down and away from each summit (slope read further up-left the deeper we are)
  float xs=x-h*1.1,e=.006;
  float X1=(xs+e)*f,X0=(xs-e)*f;
  float rise=amp*(.85*(vn(vec2(X1*.8,sd2))-vn(vec2(X0*.8,sd2)))+.35*(crest(X1*1.9+.3,sd2+1.)-crest(X0*1.9+.3,sd2+1.)))/(2.*e);
  float face=smoothstep(-.015,.015,rise+(sn-.5)*.02);
  float near=1.-far*.7,dn=smoothstep(.0,.003,h)*smoothstep(.09,.02,h);
  body=mix(body,body*1.38+vec3(.07,.03,.012)*(.4+lit),face*dn*near*.85);
  body=mix(body,body*.72,(1.-face)*dn*near*.6);
  // a few gullies down the faces, following the same diagonal
  float gq=vn(vec2((x-h*1.1*sign(rise))*70.,sd2));
  body=mix(body,body*.78,smoothstep(.26,.2,gq)*dn*near*.35);
  float bw=mix(.002,.007,vn(vec2(x*14.,sd+4.)))*(.5+lit);                    // warm edge band, uneven width
  float band=smoothstep(bw,bw*.4,h)*smoothstep(.3,.6,vn(vec2(x*6.,sd+8.))+lit*.4);
  vec3 c=mix(body,mix(vec3(.44,.25,.22),vec3(.58,.35,.29),far)*(.85+.3*lit),band*.6);
  vec3 haze=mix(vec3(.26,.19,.22),vec3(.44,.30,.29),far)*(.85+.3*lit);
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
  vec3 mistC=mix(vec3(.40,.27,.28),vec3(.56,.34,.29),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*22.,2.7));                        //                                       [3]
  float vtop=vt+(ed-.5)*.016*smoothstep(.0,.07,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float th=atan((x-CRATER.x)*asp,dy+.012);             // direction from the vent: painted ridge lines radiate from it
    // ridge lines every ~.2 rad, hand-jittered, wobbling as they run down the slope
    float w2=vn(vec2(dy*25.,th*6.));
    float wob=(vn(vec2(dy*9.,th*2.5))-.5)*.9+(w2-.5)*.25+(sn-.5)*.2;
    float sunSide=smoothstep(.25,-.35,th);
    float right=smoothstep(-.05,.25,th);
    // ---- the rock, painted as ribs radiating from the vent. Two sizes: broad facets (~.3 rad) carry the big light/shadow
    // masses, narrow ribs (~.12 rad) the detail. Each rib: a lit face on its sun side, a spine with a warm rim, a darker
    // face, then a dark crease (the gully) before the next rib. Flat tones only, no shading model.
    float T=(th+1.5)/.3+wob;
    float k=floor(T),fT=fract(T);
    float gB=.38+.3*hs(vec2(k,2.))+(vn(vec2(dy*14.,k))-.5)*.25;
    float bigLit=smoothstep(gB+.035,gB-.035,fT);
    float Tf=(th+1.5)/.12+wob*1.1+(vn(vec2(dy*30.,th*11.))-.5)*.3;
    float rowJ=dy*(46.+14.*hs(vec2(floor(Tf),7.)))+hs(vec2(floor(Tf),8.))*3.;
    float rj=floor(rowJ),hj=hs(vec2(rj,floor(Tf)));hj=mix(hj,hs(vec2(rj+1.,floor(Tf))),smoothstep(.75,1.,fract(rowJ)));
    Tf+=(hj-.5)*.28*smoothstep(.02,.06,dy);      // straight runs with sudden kinks: angular, broken rock      // stepped, broken rib edges (rock, not cloth)
    float kf=floor(Tf),ff=fract(Tf);
    float gs=.5+.3*(hs(vec2(kf,2.))-.5)+(vn(vec2(dy*20.,kf*3.))-.5)*.22;
    float fade=smoothstep(.012,.05,dy);                                  // ribs converge at the vent: let them merge there
    float ribLit=smoothstep(gs+.025,gs-.025,ff);
    vec3 shC=mix(vec3(.12,.09,.12),vec3(.16,.12,.15),sunSide);
    vec3 liC=mix(vec3(.27,.19,.22),vec3(.35,.24,.26),sunSide);
    float pv=hs(vec2(kf,3.))-.5;
    vec3 c=mix(shC,liC,clamp(bigLit*.6+ribLit*.4*fade+(1.-fade)*bigLit*.4,0.,1.))*(1.+pv*.14*fade);
    float rim=smoothstep(gs-.2,gs-.05,ff)*smoothstep(gs+.01,gs-.03,ff)*fade;  // warm light catching each spine
    c=mix(c,mix(vec3(.46,.27,.25),vec3(.62,.36,.30),sunSide),rim*(.35+.4*bigLit));
    float crease=max(smoothstep(.08,.0,ff),smoothstep(.92,1.,ff))*fade;
    c=mix(c,c*.55,crease*.7);
    // broken rock: angular palette-knife facets laid along the ribs (elongated downhill). Each facet one flat tone,
    // tilted lighter or darker on its own; thin dark cracks between facets with a lighter lip of paint on the upper side
    vec3 vr=vor(vec2(Tf*2.2,dy*40.));
    float fz=fade*smoothstep(.0,.03,dy);
    c*=1.+(vr.z-.5)*.2*fz;                                               // each knife stroke its own value
    c+=vec3(.12,.06,.035)*smoothstep(.86,.92,vr.z)*smoothstep(.3,.1,vr.x)*ribLit*fz*(.4+.6*sunSide);
    c*=.95+.1*sn;
    // atmospheric: lower slopes sink into the haze, the lower-left falls into shade under the mist
    c=mix(c,vec3(.25,.18,.21),smoothstep(.07,.17,dy)*.2);
    c=mix(c,c*.78,smoothstep(.06,.12,dy)*sunSide*.35);
    c+=vec3(.5,.15,.04)*exp(-dy*45.)*(.3+.7*smoothstep(-.3,.15,th))*(.5+.5*ribLit); // orange glow near the vent
    // ---- lava. It runs where lava would: down the gullies. Broad rivers in the big gullies, thinner tongues in the
    // narrow ones, and on the right flank a whole field where most gullies carry lava and the ledges glow across them.
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    float fM=smoothstep(.05,.3,th)*smoothstep(1.3,.95,th)*smoothstep(.15,.10,dy+(sn-.5)*.035);  // the lava field
    float dB=min(fT,1.-fT);                                              // distance to the big gully (facet units)
    float lenB=mix(.05,.13,hs(vec2(k,4.)))*(1.+.3*right)+fM*.03;
    float hasB=step(hs(vec2(k,5.)),mix(.15,.55,right));
    float wB=(.0007+.010*dy)/(.3*(dy+.015))*(1.+fM*.8);
    float segB=1.;
    float lv=hasB*smoothstep(wB,wB*.7,dB+(vn(vec2(dy*60.,k))-.5)*.03)*smoothstep(lenB,lenB*.72,dy)*segB;
    float dF=min(ff,1.-ff);
    float lenF=mix(.03,.13,hs(vec2(kf,6.)))*(1.+.4*right)+fM*.05;
    float hasF=step(hs(vec2(kf,4.)),mix(.22,.6,right)+fM*.6);
    float wF=(.05+.11*smoothstep(.0,.12,dy))*(1.+fM*.9);
    float segF=1.;
    lv=max(lv,hasF*smoothstep(wF,wF*.65,dF+(vn(vec2(dy*70.,kf))-.5)*.03)*smoothstep(lenF,lenF*.7,dy)*segF*smoothstep(.02,.045,dy));
    // where lava runs wide it carries a cracked crust: dark plates (facet interiors) drifting on glowing seams
    float wide=smoothstep(.4,.9,lv)*smoothstep(.02,.05,dy)*(.35+.65*fM);
    float plate=smoothstep(.56,.74,vn(vec2(Tf*4.5,dy*26.-t*.3)))*wide;      // darker cooling crust streaks riding the flow
    float fc=0.;
    lv=max(lv,smoothstep(.03,.0,dy)*smoothstep(.6,.2,abs(th-.2)));    // molten lip at the vent
    // lava light: the rock around the lava and across the field glows red-orange
    float near=max(hasF*smoothstep(wF*2.,wF,dF)*smoothstep(lenF*1.1,lenF*.6,dy),hasB*smoothstep(wB*1.7,wB,dB)*smoothstep(lenB,lenB*.6,dy));
    c=mix(c,vec3(.46,.11,.06)*(.85+.3*fl),clamp(near*.5+fM*.28,0.,.75));
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.86,.20,.04),vec3(1.,.47,.10),clamp(heat*1.2+fl*.6+.05,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc=mix(lc,vec3(1.,.70,.30),smoothstep(.85,1.,lv)*(.25+.4*fl));       // bright molten core down each stream
    lc*=.82+.36*fl;
    vec3 crust=vec3(.42,.10,.05);
    lc=mix(lc,crust,plate*.75);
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
  // mist is painted as soft cloud banks: a lit warm top where the bank is denser here than just above, cool shade below
  float m1u=fbm3(vec2(P.x*4.5-t*.010,(P.y-.012)*20.));
  float topL=clamp((m1-m1u)*5.+.15,0.,1.);
  vec3 mistL=mix(mix(vec3(.30,.22,.25),vec3(.38,.26,.27),lit),mix(vec3(.62,.38,.35),vec3(.78,.47,.38),lit),topL);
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
    o=over(o,vec4(rangeCol(x,y,tA,sn,mix(.75,.5,smoothstep(.5,.7,x)),lit,31.,4.5,31.,.04),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.56,.66,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistL*(.9+.2*m2),mA*.7*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35);
  o=over(o,vec4(mix(vec3(.46,.32,.32),vec3(.80,.52,.42),topL)*(.9+.2*m2),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,sn,.4,lit,57.,4.,57.,.042),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistL*(.9+.2*m2),mB*.6*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills (nearest: darkest, most contrast)
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,sn,.08,lit,5.,5.,5.,.012),a));
  }
  return o;
}

vec3 above(vec2 uv){float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));return o.rgb;}
// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// Painted strictly in 2D like the reference oil: dark plum water broken by horizontal brush strokes. Strokes sit in rows
// that get taller toward the viewer (perspective) and roll slowly toward it; every stroke has its own start, length,
// thickness and tapered dry tail (hashed per row and cell, so nothing tiles). Where the sun and the lava glow reflect,
// most strokes are bright orange/gold; elsewhere fewer, rose-grey, plus dark plum strokes. Rocks are angular flat-toned
// silhouettes built from stacked boulder rows (overlap = depth) with a painted fire-lit band on edges facing the light.
float wLin(float x){float i=floor(x);return mix(hs(vec2(i,1.3)),hs(vec2(i+1.,1.3)),fract(x));}           // angular 1D noise
float wLin2(vec2 p){vec2 i=floor(p),f=fract(p);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float wCrag(float x,float s){return wLin(x*s)*.55+wLin(x*s*2.3+5.)*.3+wLin(x*s*5.1+9.)*.15;}
const float OUTB=.842;
float wOutTop(float x){return .849-.10*smoothstep(.63,.98,x)-.014*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))
                            -(wCrag(x,12.)-.5)*.055*smoothstep(.6,.74,x);}
float wFrontBase(float x){return 1.008-.04*smoothstep(.2,.5,x)-.062*smoothstep(.6,.88,x)-(wLin(x*8.+3.)*.6+wLin(x*18.4+8.)*.4-.5)*.075*smoothstep(.18,.4,x);}
float wFrontTop(float x){return wFrontBase(x)-((wLin(x*40.8+12.)-.5)*.022+(wLin(x*46.+1.)-.5)*.012)*smoothstep(.18,.4,x);}
float wFR2(float x){return wFrontBase(x)+.026+(wLin(x*13.+7.)*.7+wLin(x*30.+2.)*.3-.5)*.045+.2*smoothstep(.3,.7,wLin(x*7.+2.));}
float wFR3(float x){return wFrontBase(x)+.062+(wLin(x*9.+2.)*.7+wLin(x*21.+5.)*.3-.5)*.06+.2*smoothstep(.4,.75,wLin(x*5.+6.));}
// flat-toned rock: e = depth below this boulder's top edge (uv), sl = screen slope of that edge (<0 faces the sun, left)
vec3 wRock(vec2 uv,float asp,float e,float sl,float rim,float haze){
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 q=vec2(p.x*17.+p.y*12.,p.y*34.-p.x*14.);                        // slanted facet planes
  float f=max(wLin(q.x)*.85,wLin(q.y*.8+7.3))*.8+wLin(q.x*2.6-q.y*1.3+2.1)*.2; // angular 1D profiles: short straight-edged planes
  float t1=smoothstep(.55,.57,f),t2=smoothstep(.68,.70,f);
  vec3 c=mix(vec3(.07,.05,.055),vec3(.098,.068,.07),t1);
  float near=1.-smoothstep(.015,.06,e);                                // upper part of the boulder catches light
  float face=clamp(.25+(-sl)*1.4,0.,1.);                               // edges turned to the sun get the most
  c=mix(c,vec3(.22,.12,.095),t2*near*.65);                      // warm facet planes below the lit edges
  float bw=.003+.011*wLin(p.x*35.+3.)*wLin(p.x*9.+1.);                  // lit band width varies like a loaded brush
  float band=smoothstep(bw*(.35+.65*face),bw*.12,e)*smoothstep(.35,.5,wLin(p.x*28.+5.)+.25);
  float edge=smoothstep(.0028,.0008,e);
  c=mix(c,vec3(.36,.21,.16),band*face*min(rim*1.2,1.));
  c=mix(c,vec3(.86,.44,.20),edge*face*smoothstep(.85,.95,rim)*smoothstep(.3,.6,face)*smoothstep(.4,.55,wLin(p.x*60.+2.)+.2));
  c*=.93+.14*vn(p*vec2(170.,95.));                                     // small dabs of the knife
  c=mix(c,vec3(.30,.18,.18),haze);
  return c;
}
float wSlope(float a,float b,float asp){return (b-a)/.006/asp;}
vec3 wFront(vec2 uv,float asp){
  float x=uv.x,top,sl,hz;
  float r3=wFR3(x),r2=wFR2(x);
  float rim=.6,cr;                                                     // cr: distance to the next boulder's edge below
  if(uv.y>r3){top=r3;sl=wSlope(wFR3(x-.003),wFR3(x+.003),asp);hz=0.;cr=1.;}
  else if(uv.y>r2){top=r2;sl=wSlope(wFR2(x-.003),wFR2(x+.003),asp);hz=.04;cr=r3-uv.y;}
  else{top=wFrontTop(x);sl=wSlope(wFrontTop(x-.003),wFrontTop(x+.003),asp);hz=.1;rim=.92;cr=r2-uv.y;}
  vec3 c=wRock(uv,asp,uv.y-top,sl,rim,hz);
  c*=1.-.55*smoothstep(.008,.0,cr);                                    // dark crevice where a nearer boulder overlaps
  return c*(1.-smoothstep(.92,1.,uv.y)*.25);
}
vec3 wOut(vec2 uv,float asp,float oT){
  float x=uv.x;
  float r2=oT+.014+(wCrag(x+4.,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin(x*9.+4.));
  if(uv.y>r2){float s2=wSlope(wOutTop(x-.003)+(wCrag(x+3.997,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin((x-.003)*9.+4.)),wOutTop(x+.003)+(wCrag(x+4.003,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin((x+.003)*9.+4.)),asp);
    return wRock(uv,asp,uv.y-r2,s2,.6,.06);}
  return wRock(uv,asp,uv.y-oT,wSlope(wOutTop(x-.003),wOutTop(x+.003),asp),.95,.16)*(1.-.5*smoothstep(.006,.0,r2-uv.y));
}
vec4 waterL(vec2 uv,float asp,float t){
  if(uv.y<.70)return vec4(0.);
  float px=1./852.,x=uv.x;
  // --- foreground rocks
  float fT=wFrontTop(x);
  float inF=smoothstep(fT-px,fT+px,uv.y);
  if(inF>.99)return vec4(wFront(uv,asp),1.);
  // --- outcrop on the right
  float oT=x>.6?wOutTop(x):2.;
  float oB=OUTB+(wLin(x*40.)-.5)*.006;
  float inO=smoothstep(oT-px,oT+px,uv.y)*smoothstep(oB+px,oB-px,uv.y);
  if(inO>.99)return vec4(wOut(uv,asp,oT),1.);
  float d=uv.y-WATER;
  if(d<0.)return inO>0.?vec4(wOut(uv,asp,oT),inO):vec4(0.);
  float dn=clamp(d/(1.-WATER),0.,1.);
  // --- perspective rows of strokes: ~2.5px tall at the horizon, ~9px at the bottom; rolling slowly toward the viewer
  const float RB=.309,RA=50.8;
  float Rm=RA/(d+RB)+t*.5;
  float Xs=(x-.5)*asp*4.4/(d+RB);
  float rh=(d+RB)*(d+RB)/RA,sR=px/rh;                                   // one pixel in row units
  float m=fbm3(vec2(Xs*.5+t*.03,Rm*.06-t*.02));                          // slow calm / rough patches
  // --- reflection: one mirrored sample of the scene above, shifted per row so it breaks into strokes
  float ri0=floor(Rm),wob=hs(vec2(ri0,4.))-.5;
  float ry=min(WATER-d*.62+wob*.004*(.3+dn*3.)+(m-.5)*.01*dn,WATER-.002);
  vec3 refl=above(vec2(x+wob*.007*(.25+dn)+(m-.5)*.01,ry));
  float rl=dot(refl,vec3(.3,.5,.2));
  refl=mix(refl,rl*vec3(1.6,.72,.46),.5);                              // the lake warms everything it mirrors
  // the outcrop's dark mirror image under it
  float oR=0.;
  if(x>.6){float ym=oB-(d-(oB-WATER))*1.25+wob*.006;oR=smoothstep(oT-.004,oT+.006,ym)*smoothstep(oB-.001,oB+.002,uv.y)*(1.-smoothstep(.0,.09,uv.y-oB));}
  // --- light map: sun column, lava glow under the volcano, glowing band at the horizon
  float cwS=.026+d*.09,sunX=SUN.x+(m-.5)*.03;
  float cwL=.034+d*.11,lavX=.655+d*.28+(m-.5)*.04;
  float gH=exp(-d*14.)*.42;
  float gS0=exp(-pow((x-sunX)/(cwS*1.5),2.))*(1.-.55*smoothstep(.1,.23,d));
  float gL0=exp(-pow((x-lavX)/(cwL*1.4),2.))*(1.-.5*smoothstep(.1,.23,d));
  // --- base (the gaps between strokes): dark plum, warmed by the reflection and the glows underneath
  vec3 plum=mix(vec3(.30,.15,.15),vec3(.16,.10,.12),dn);
  vec3 c=mix(refl*vec3(.86,.62,.58),plum,.18+.5*dn);
  c+=vec3(.62,.22,.05)*gS0*.65+vec3(.58,.16,.04)*gL0*.55+vec3(.34,.11,.04)*gH;
  c=mix(c,vec3(.10,.07,.08),oR*.8);
  // --- two interleaved passes of strokes (offset half a row, so strokes overlap like paint, never a grid)
  for(int k=0;k<2;k++){
    float fk=float(k);
    float R=Rm+fk*.5,ri=floor(R),fr=fract(R);
    float xs=Xs*(.75+.5*hs(vec2(ri,7.+fk)))+hs(vec2(ri,1.+fk))*40.+t*(hs(vec2(ri,5.+fk))-.5)*.3;
    float ci=floor(xs),fx=fract(xs);
    vec2 id=vec2(ci,ri+fk*131.);
    float a0=hs(id)*.35,len=.3+.65*hs(id+.7);
    float e=(fx-a0)/len;
    float th=.18+.3*hs(id+1.3);                                        // half thickness, row units
    float wv=abs(fr-.5+.1*sin(fx*6.28+hs(id+2.)*6.));
    float cov=(1.-smoothstep(th-sR,th+sR,wv))*smoothstep(0.,.1,e)*(1.-smoothstep(.6,1.,e));
    float v=hs(id+2.9);
    float jit=hs(vec2(ri,2.+fk))-.5;                                    // ragged column edges, row by row
    float gS=exp(-pow((x-sunX-jit*cwS*1.2)/cwS,2.))*(1.-.5*smoothstep(.12,.23,d));
    float gL=exp(-pow((x-lavX-jit*cwL)/cwL,2.))*(1.-.45*smoothstep(.12,.23,d));
    float G=clamp(gS+gL*.85+gH+rl*.35-.12,0.,1.)*(1.-oR*.85);
    float isL=step(v,.3+.65*G);
    float flick=.85+.15*sin(t*(1.2+2.5*hs(id+4.))+v*30.);
    vec3 lc=mix(refl*vec3(1.35,1.1,.9)+vec3(.12,.03,.0),vec3(1.,.42,.12),clamp(max(gS,gL*.85)*1.3,0.,1.));
    lc=mix(lc,vec3(1.,.80,.44),smoothstep(.7,1.,gS)*(.4+.6*v)*(1.-.6*smoothstep(.05,.2,d)));
    lc=mix(lc,vec3(.66,.42,.42),(1.-G)*.4*dn);                         // cool rose-grey strokes away from the light
    vec3 dc=mix(c*vec3(.55,.48,.6),vec3(.20,.13,.17),.3);
    vec3 sc=mix(dc,lc*flick,isL);
    float sa=mix(.55*(1.-G*.7),.92,isL)*mix(.55,1.,smoothstep(.0,.04,d)); // softer right at the horizon
    c=mix(c,sc,cov*sa);
  }
  // waterline: a thin glowing mist line, and a lit sliver where the water meets the outcrop
  c+=vec3(.32,.15,.10)*exp(-d*420.)*.35;
  if(x>.6)c+=vec3(.55,.24,.10)*exp(-abs(uv.y-oB-.002)*700.)*step(oT,oB)*.5;
  c*=.94;
  // rock edge pixels blend over the water
  if(inO>0.)c=mix(c,wOut(uv,asp,oT),inO);
  if(inF>0.)c=mix(c,wFront(uv,asp),inF);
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

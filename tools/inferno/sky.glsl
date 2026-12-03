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

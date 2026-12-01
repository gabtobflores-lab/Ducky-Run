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

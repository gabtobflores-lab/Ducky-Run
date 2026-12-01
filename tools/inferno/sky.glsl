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

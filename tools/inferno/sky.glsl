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

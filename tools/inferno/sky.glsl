// OWNER: sky agent. sky + drifting clouds (everything behind the plume and mountains). Must return an opaque colour.
// painted dusk: grey-violet zenith, orange-gold band around the low sun, streaky impasto cloud banks drifting per depth.
// noise budget: fbm x3 + fbm3 x3 + a few single vn taps.
vec3 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);
  vec2 S=vec2(SUN.x*asp,SUN.y);
  vec2 dS=P-S;
  float y=uv.y;
  // how strongly the sunset warms this column (left side hottest)
  float side=exp(-abs(dS.x)*2.6);
  // ---------- base gradient ----------
  vec3 c=mix(vec3(.21,.20,.25),vec3(.29,.26,.30),smoothstep(0.,.28,y));
  c=mix(c,mix(vec3(.36,.29,.30),vec3(.44,.32,.30),side),smoothstep(.2,.4,y));
  c=mix(c,mix(vec3(.55,.30,.19),vec3(.80,.42,.17),side),smoothstep(.36,.5,y));
  c=mix(c,mix(vec3(.66,.32,.15),vec3(.92,.50,.14),side),smoothstep(.47,.565,y));
  c=mix(c,mix(vec3(.46,.22,.19),vec3(.66,.28,.18),side),smoothstep(.59,.65,y));
  c=mix(c,vec3(.34,.21,.23),smoothstep(.66,.78,y));
  // ---------- shared painterly texture ----------
  float wp=fbm3(P*vec2(2.2,7.)+vec2(t*.008,t*.004));                  // slow warp / evolution
  float br=fbm3(vec2(P.x*26.-t*.01,P.y*95.)+wp*3.);                    // horizontal brush drag
  float fl=vn(P*vec2(140.,260.)+wp*9.);                                // flecks / broken edges
  float tex=(br-.5)*.16+(fl-.5)*.07;
  // ---------- sun glow + disc ----------
  float ds=length(dS);
  float glow=exp(-ds*16.)*.45+exp(-abs(dS.y)*24.-abs(dS.x)*3.5)*.22;
  c+=vec3(1.,.55,.18)*glow*(1.+tex);
  // ---------- high cloud masses (grey-violet, slow) ----------
  vec2 qa=vec2(P.x*2.8-t*.010,P.y*7.5+P.x*.6)+vec2(wp*1.6,wp*.6);
  float da=fbm(qa)+tex;
  float dab=fbm3(qa+vec2(0.,.22));                                     // density a little lower: bottom-edge light
  float ma=smoothstep(.44,.50,da)*(1.-smoothstep(.40,.58,y));
  float la=clamp((da-dab)*5.+.3,0.,1.);
  float warmA=smoothstep(.1,.5,y)*(.4+.6*side);
  vec3 coreA=mix(vec3(.20,.18,.23),vec3(.30,.20,.21),warmA);
  vec3 litA=mix(vec3(.44,.38,.40),vec3(.88,.46,.24),warmA);
  vec3 colA=mix(coreA,litA,la);
  float edgeA=smoothstep(.45,.48,da)-smoothstep(.48,.55,da);          // dark crack line at the paint edge
  colA*=1.-edgeA*.35;
  c=mix(c,colA,ma*.92);
  // ---------- sunset streaks (thin horizontal banks, faster) ----------
  vec2 qb=vec2(P.x*2.2-t*.018,(P.y+dS.x*.08)*36.)+vec2(wp*2.4,wp*.9);
  float db=fbm(qb)+tex*1.2;
  float dbb=fbm3(qb+vec2(0.,1.3));
  float bandB=smoothstep(.24,.34,y)*(1.-smoothstep(.63,.70,y));
  float mb=smoothstep(.47,.53,db)*bandB;
  mb*=1.-.55*exp(-ds*40.);                                             // let the sun read through
  float lb=clamp((db-dbb)*3.+.3,0.,1.);
  float hot=smoothstep(.36,.56,y)*side;
  vec3 coreB=mix(vec3(.30,.20,.22),vec3(.42,.17,.13),hot);
  vec3 litB=mix(vec3(.62,.38,.30),vec3(1.,.58,.20),hot);
  vec3 colB=mix(coreB,litB,lb*(.6+.4*hot));
  c=mix(c,colB,mb*.9);
  // ---------- low haze banks behind the mountains ----------
  vec2 qc=vec2(P.x*3.-t*.025,P.y*30.)+wp*1.5;
  float dc=fbm(qc)+tex;
  float mc=smoothstep(.48,.62,dc)*smoothstep(.6,.68,y);
  vec3 colC=mix(vec3(.30,.19,.21),vec3(.62,.30,.20),side*(1.-smoothstep(.65,.77,y)));
  c=mix(c,colC,mc*.75);
  // canvas tooth + moodier grade
  c*=.9+tex*.5;
  c=mix(c,vec3(dot(c,vec3(.3,.5,.2))),.06)*.92;
  float R=.0148;
  float disc=1.-smoothstep(R-.0015,R+.0035,ds+(fl-.5)*.0016);
  vec3 sunC=mix(vec3(1.,.78,.36),vec3(1.,.93,.66),1.-smoothstep(0.,R,ds+dS.y*.6));
  c=mix(c,sunC,disc*(1.-mb*.5));
  return c;
}

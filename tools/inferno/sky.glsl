// OWNER: sky agent. sky + drifting clouds (everything behind the plume and mountains). Must return an opaque colour.
// painted dusk: grey-violet zenith, orange-gold band around the low sun, streaky impasto cloud banks drifting per depth.
// noise budget: fbm x3 + fbm3 x4 + 2 vn taps (~29 value-noise lookups, under 6 fbm).
vec3 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);
  vec2 S=vec2(SUN.x*asp,SUN.y);
  vec2 dS=P-S;
  float y=uv.y;
  // how strongly the sunset warms this column (left side hottest)
  float side=exp(-abs(dS.x)*3.2);
  // ---------- base gradient ----------
  vec3 c=mix(vec3(.21,.20,.25),vec3(.29,.26,.30),smoothstep(0.,.28,y));
  c=mix(c,mix(vec3(.33,.28,.31),vec3(.39,.30,.31),side),smoothstep(.22,.42,y));
  c=mix(c,mix(vec3(.45,.29,.24),vec3(.66,.36,.20),side),smoothstep(.38,.52,y));
  c=mix(c,mix(vec3(.55,.29,.18),vec3(.88,.48,.15),side),smoothstep(.51,.575,y));
  c=mix(c,mix(vec3(.40,.22,.21),vec3(.56,.26,.19),side),smoothstep(.595,.65,y));
  c=mix(c,vec3(.30,.21,.24),smoothstep(.66,.78,y));
  // ---------- shared painterly texture ----------
  float wp=fbm3(P*vec2(2.2,7.)+vec2(t*.008,t*.004));                  // slow warp / evolution
  float br=fbm3(vec2(P.x*26.-t*.01,P.y*95.)+wp*3.);                    // horizontal brush drag
  float fl=vn(P*vec2(140.,260.)+wp*9.);                                // flecks / broken edges
  float busy=smoothstep(.42,.62,wp);                                   // where the brush is active; elsewhere quiet passages
  float tex=((br-.5)*.13+(fl-.5)*.05)*(.25+.75*busy);
  c*=.93+.14*wp;                                                       // broad, soft value shifts in the open sky (no texture)
  // ---------- sun glow + disc ----------
  float ds=length(dS);
  float glow=exp(-ds*18.)*.6+exp(-abs(dS.y)*24.-abs(dS.x)*3.5)*.22;
  c+=vec3(1.,.55,.18)*glow*(1.+tex);
  // ---------- high cloud masses (grey-violet, slow) ----------
  vec2 qa=vec2(P.x*2.1-t*.010,P.y*5.2+P.x*.5)+vec2(wp*1.0,wp*.45);
  float da=fbm(qa)+tex;
  float dab=fbm3(qa+vec2(0.,.22));                                     // density a little lower: bottom-edge light
  float ew=mix(.015,.13,smoothstep(.35,.65,vn(P*vec2(3.,5.)+7.3)*.6+wp*.4)); // crisp..lost edges
  float cover=smoothstep(.3,.55,wp+.25*(1.-y));                         // clouds gather in a few banks, open sky elsewhere
  float ma=smoothstep(.47-ew*.3,.47+ew,da)*(1.-smoothstep(.40,.56,y))*cover;
  float la=clamp((da-dab)*10.+.15,0.,1.);
  la=smoothstep(.15,.45,la)*.55+smoothstep(.55,.85,la)*.45;              // stepped like laid-in paint values
  float warmA=smoothstep(.15,.46,y)*(.35+.65*side);
  vec3 coreA=mix(vec3(.24,.22,.27),vec3(.31,.22,.24),warmA);
  vec3 litA=mix(vec3(.38,.33,.37),vec3(.82,.45,.28),warmA);
  vec3 colA=mix(coreA,litA,la);
  float edgeA=(smoothstep(.46,.48,da)-smoothstep(.48,.53,da))*(1.-smoothstep(.02,.06,ew));          // dark crack line at the paint edge
  colA*=(1.-edgeA*.12)*(.9+br*.2);
  c=mix(c,colA,ma*.92);
  // ---------- sunset streaks (thin horizontal banks, faster) ----------
  vec2 qb=vec2(P.x*2.2-t*.018,(P.y+dS.x*.08)*36.)+vec2(wp*2.4,wp*.9);
  float db=fbm(qb)+tex*1.2;
  float dbb=fbm3(qb+vec2(0.,1.3));
  float bandB=smoothstep(.33,.45,y)*(1.-smoothstep(.62,.69,y));
  float mb=smoothstep(.47-ew*.2,.48+ew*.5,db)*bandB;
  mb*=1.-.75*exp(-ds*55.);                                             // let the sun read through
  float lb=clamp((db-dbb)*5.+.2,0.,1.);
  lb=smoothstep(.2,.5,lb)*.5+smoothstep(.55,.8,lb)*.5;
  float hot=smoothstep(.44,.57,y)*side;
  vec3 coreB=mix(vec3(.29,.21,.24),vec3(.40,.18,.16),hot);
  vec3 litB=mix(vec3(.52,.36,.33),vec3(.95,.55,.22),hot);
  vec3 colB=mix(coreB,litB,lb*(.6+.4*hot));
  colB*=.88+br*.24;
  c=mix(c,colB,mb*.9);
  // ---------- low haze banks behind the mountains ----------
  vec2 qc=vec2(P.x*3.-t*.025,P.y*30.)+wp*1.5;
  float dc=fbm(qc)+tex;
  float mc=smoothstep(.47-ew*.3,.49+ew,dc)*smoothstep(.6,.67,y);
  vec3 colC=mix(vec3(.36,.25,.28),vec3(.66,.32,.21),side*(1.-smoothstep(.64,.74,y)));
  c=mix(c,colC,mc*.75);
  // canvas tooth + moodier grade
  c*=.92+tex*.4;
  c=mix(c,vec3(dot(c,vec3(.3,.5,.2))),.06)*.92;
  float R=.0148;
  float disc=1.-smoothstep(R-.001,R+.0022,ds+(fl-.5)*.0016);
  vec3 sunC=mix(vec3(1.,.80,.40),vec3(1.,.95,.72),1.-smoothstep(0.,R,ds+dS.y*.6));
  c=mix(c,sunC,disc*(1.-mb*.3));
  return c;
}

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

// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise). Smoke is advected
// up v with time; two phases cross-fade over a fixed period so the noise coordinates stay small and the loop never pops.
float plW(float h){return .022+.62*pow(max(h,0.),.8);}                 // half-width (uv.x units) at height h above vent
float plV(float h){return 2.6*log(1.+max(h,0.)/.035);}                 // log height coordinate
float plD(vec2 q,float ph){                                            // billow noise at plume coords q, advected by ph
  vec2 p=vec2(q.x*1.7,q.y-ph);
  vec2 w=vec2(fbm3(p*.9+vec2(3.1,ph*.21)),fbm3(p*.9+vec2(8.7,1.3-ph*.17)));  // churning domain warp
  return fbm(p*1.25+(w-.5)*1.6);
}
vec4 plumeL(vec2 uv,float asp,float t){
  float h=CRATER.y-uv.y;                                               // height above vent (y up)
  if(h<-.03)return vec4(0.);
  const float SPD=.22;                                                 // rise speed in v units / s
  float hc=max(h,0.);
  float v=plV(hc);
  // snaking centreline: lean right just above the vent, travelling bends carried up with the smoke, slow wind sway
  float cx=CRATER.x+.035*smoothstep(0.,.14,hc)
          +hc*(.07*sin(.9*v-t*SPD*.9)+.04*sin(.43*v-t*.11+1.7))
          -.06*smoothstep(.3,.5,hc)*(.6+.4*sin(t*.07));
  float w=plW(hc);
  // left-curling arm of the upper column (painting: lobe reaching toward the sky at y~.2), slowly breathing/drifting
  vec2 ac=vec2(.50-.02*sin(t*.09),.215+.01*sin(t*.13));
  vec2 ad=vec2((uv.x-ac.x)/.20,(uv.y-ac.y)/.065);
  ad.y+=ad.x*.55;                                                       // tilt: rises to the left
  float arm=1.-length(ad);
  float dx=(uv.x-cx)/w;
  float col=1.-abs(dx);
  if(col<-.75&&arm<-.6)return vec4(0.);                                // early out far from the plume
  // cross-faded advection (period 2*HP seconds)
  const float HP=40.;
  float a=fract(t/(2.*HP)),ph1=a*2.*HP*SPD,ph2=(fract(a+.5)-.5)*2.*HP*SPD+9.;
  float k=abs(a*2.-1.);                                                 // weight of phase 2 (0 when phase1 is mid-cycle)
  k=smoothstep(.0,1.,k);
  vec2 q=vec2(dx,v)+vec2(0.,0.);
  if(arm>col){q=vec2(ad.x*1.1+3.,ad.y*1.4+v);}                         // arm gets its own coords, same advection
  float n=mix(plD(q,ph1),plD(q,ph2),k);
  // lighting: density slightly below (toward the fire) — lower faces of billows catch the glow
  vec2 qb=q-vec2(0.,.35);
  float nb=mix(fbm3(vec2(qb.x*1.7,qb.y-ph1)*1.25),fbm3(vec2(qb.x*1.7,qb.y-ph2)*1.25),k);
  float sh=max(col,arm);
  float D=sh*1.25+(n-.5)*2.1-.05+.25*smoothstep(.25,0.,hc)*(1.-abs(dx));
  // painterly broken edges: canvas-fixed impasto flakes, stretched horizontally like palette-knife strokes
  vec2 P=vec2(uv.x*asp,uv.y);
  float tx=fbm3(vec2(P.x*38.,P.y*70.)+n*3.);
  float al=smoothstep(.30,.42,D+(tx-.5)*.35);
  al*=smoothstep(-.03,.02,h);                                           // hide below vent (volcano covers anyway)
  // top-of-screen: keep reaching the top
  if(al<.003){
    // flames can still extend a touch outside the smoke near the vent
  }
  float depth=clamp((D-.36)/.9,0.,1.);                                 // 0 at rims, 1 deep inside
  float lit=clamp((n-nb*1.0)*2.2+.35,0.,1.);                            // lower-face glow
  float up=smoothstep(.04,.38,hc);                                      // 0 low (fire-lit) .. 1 high (ash)
  // palette
  vec3 ash=mix(vec3(.30,.24,.25),vec3(.36,.31,.32),tx);                 // ash grey / violet
  vec3 deep=vec3(.16,.10,.11);                                          // dark violet-brown body
  vec3 ember=vec3(.78,.22,.07),orng=vec3(1.,.48,.14),gold=vec3(1.,.80,.38);
  vec3 c=mix(ash,deep,depth*.85);
  // fire light from below: strong low down, rims only higher up
  float fl=lit*mix(1.,.45,up)*(1.-depth*mix(.3,.8,up));
  fl+= (1.-depth)*.45*(1.-up*.5);                                       // orange rims everywhere
  fl*=.8+.4*fbm3(vec2(P.x*9.,P.y*9.-t*.6));                            // flickering illumination
  vec3 fcol=mix(ember,orng,clamp(fl*1.2-.2+(1.-up)*.3,0.,1.));
  c=mix(c,fcol,clamp(fl*mix(1.,.65,up),0.,1.));
  // glow of the column interior just above the vent
  float hot=exp(-hc*11.)*smoothstep(-.2,.8,col);
  c=mix(c,mix(orng,gold,hot),clamp(hot*1.3*(.6+.6*n),0.,1.));
  // vent core + licking flames
  float fw=.012+.22*hc;
  float fx=(uv.x-CRATER.x-.02*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*1.4,hc*22.-t*3.2))*1.3;                          // flame tongues racing up
  float fm=1.-abs(fx)*.9-hc*9.5+(fn-.55)*1.6;
  fm=smoothstep(.0,.35,fm)*smoothstep(-.02,.01,h);
  float flick=.85+.15*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 flame=mix(orng,mix(gold,vec3(1.,.95,.7),smoothstep(.5,1.,fm)),fm)*flick;
  c=mix(c,flame,fm);
  al=max(al,fm);
  // painterly colour variation + slightly darker / moodier overall
  c*=.86+.22*tx;
  c=pow(c,vec3(1.08))*.95;
  return vec4(c,clamp(al,0.,1.));
}

// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
vec4 volcanoL(vec2 uv,float asp,float t){float d=abs(uv.x-CRATER.x);float top=CRATER.y+d*.6;return vec4(vec3(.3,.25,.27),step(top,uv.y)*step(uv.y,WATER));}

vec3 above(vec2 uv){float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));return o.rgb;}
// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
vec4 waterL(vec2 uv,float asp,float t){if(uv.y<WATER)return vec4(0.);vec3 r=above(vec2(uv.x,2.*WATER-uv.y));return vec4(r*.7,1.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);
  o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));o=over(o,waterL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.02;gl_FragColor=vec4(c,1.);}

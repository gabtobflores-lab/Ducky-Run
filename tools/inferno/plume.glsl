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

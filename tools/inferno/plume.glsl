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

// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
// Plume space: u = horizontal offset / local width, v = log-height (so billows grow as they rise, like a real plume).
// Smoke is advected up v with time; two phases cross-fade over a fixed period so noise coordinates stay small and the
// loop never pops. Light logic: fire from the vent lights billow undersides low down; higher up the smoke is cool ash,
// darker in its thick body, with warm light only on lower-facing edges.
float plV(float h){return 5.*log(1.+max(h,0.)/.04);}                  // log-height coordinate
float plD(vec2 q,float ph){                                            // big billow masses at plume coords q
  vec2 p=vec2(q.x*1.25,q.y-ph)*1.3;
  vec2 w=vec2(fbm3(p*.45+vec2(3.1,ph*.13)),fbm3(p*.45+vec2(8.7,1.3-ph*.11)));  // slow churn / rolling
  return fbm(p+(w-.5)*1.4);
}
vec4 plumeL(vec2 uv,float asp,float t){
  float h=CRATER.y-uv.y;                                               // height above vent (y up)
  if(h<-.03)return vec4(0.);
  const float SPD=.32;                                                 // rise speed in v units / s
  float hc=max(h,0.);
  float v=plV(hc);
  // centreline: kicks right above the vent, then a travelling bend carried up with the smoke + slow wind sway
  float cx=CRATER.x+.07*smoothstep(0.,.2,hc)
          +hc*(.06*sin(.4*v-t*SPD*.4)+.035*sin(.18*v-t*.09+1.7));
  // asymmetric half-widths: the right flank bellies out, the left stays tighter until the upper column spills left
  float g=pow(hc,.8);
  float wl=.03+.50*g+.04*sin(v*.45-t*SPD*.45+2.);
  float wr=.035+.62*g+.05*sin(v*.35-t*SPD*.35);
  float dxr=uv.x-cx;
  float dx=dxr/(dxr<0.?wl:wr);
  float col=1.-abs(dx);
  // left-spilling arm of the upper column (y~.2), joined to the column, slowly breathing / drifting
  vec2 ac=vec2(.55-.02*sin(t*.09),.225+.012*sin(t*.13));
  vec2 ad=vec2((uv.x-ac.x)/.22,(uv.y-ac.y)/.075);
  ad.y+=ad.x*.45;                                                       // tilts up toward the left
  float arm=(1.-length(ad))*.9;
  if(col<-.6&&arm<-.6)return vec4(0.);                                 // early out far from the plume
  float sh=max(col,arm);
  // cross-faded advection (period 2*HP seconds)
  const float HP=40.;
  float a=fract(t/(2.*HP)),ph1=a*2.*HP*SPD,ph2=(fract(a+.5)-.5)*2.*HP*SPD+11.;
  float k=smoothstep(0.,1.,abs(a*2.-1.));
  vec2 q=vec2(dx,v);
  float n=mix(plD(q,ph1),plD(q,ph2),k);
  // density a little lower (toward the fire): positive n-nb means we sit on the underside of a billow
  vec2 qb=q-vec2(0.,.35);
  float nb=mix(fbm3(vec2(qb.x*1.25,qb.y-ph1)*1.3),fbm3(vec2(qb.x*1.25,qb.y-ph2)*1.3),k);
  float D=(sh+.25)*1.2+(n-.5)*2.1+.3*exp(-hc*14.)*(1.-abs(dx));
  // edges: mostly soft, a few crisp passages (slowly wandering), slight brush breakup
  vec2 P=vec2(uv.x*asp,uv.y);
  float crisp=smoothstep(.45,.7,vn(P*4.+vec2(t*.05,-t*.08)));
  float soft=mix(.13,.015,crisp);
  float br=vn(vec2(P.x*30.,P.y*55.));                                  // brush grain only on the crisp edges
  float al=smoothstep(.40-soft*.5,.40+soft*.5,D+(br-.5)*.12*crisp);
  al*=smoothstep(-.03,.02,h);
  float depth=clamp((D-.4)/1.3,0.,1.);                                  // 0 at rims, 1 deep inside
  float under=smoothstep(-.06,.16,n-nb);
  float topf=smoothstep(.0,-.18,n-nb);                                 // upward-facing surfaces                              // lower-facing surfaces
  float up=smoothstep(.03,.33,hc);                                      // 0 fire-lit base .. 1 ash column
  // palette (moody)
  vec3 ash=vec3(.30,.27,.29),ashLt=vec3(.40,.36,.37),deep=vec3(.13,.09,.10);
  vec3 ember=vec3(.62,.16,.05),orng=vec3(.95,.42,.11),gold=vec3(1.,.76,.34);
  // cool body: lighter grey on rims (sky light from the upper left), dark thick interior
  float sky=(1.-depth)*smoothstep(.2,-.6,dx*.5+ad.x*.0+.0)*.6;
  vec3 c=mix(mix(ash,ashLt,sky),deep,depth*.65);
  c=mix(c,vec3(.42,.37,.39),topf*(1.-depth*.6)*smoothstep(.08,.35,hc)*.55); // sky-lit ash tops, cool
  c=mix(c,deep,under*depth*up*.5);                                     // shadowed bellies up high
  c=mix(c,vec3(.42,.12,.06),(1.-up)*(1.-under*.5)*.55);              // red ambient bounce in the low column
  // fire light: falls off with height and with depth; low down it floods undersides, higher only glancing edges
  float fl=under*under*1.3*exp(-hc*6.)*(1.-depth*.45);
  fl+=smoothstep(.45,1.,(1.-depth)*under)*.55*(1.-up*.45);                // thin warm lip on lower rims                                  // warm lip on lower edges higher up
  fl+=exp(-hc*9.)*.5*(1.-depth*.4);                                    // base of column engulfed in glow
  fl*=.85+.3*vn(vec2(P.x*6.,P.y*6.-t*.9));                             // flicker of the light source
  fl=clamp(fl,0.,1.)*(1.-.25*(1.-under)*(1.-up));               // crevices stay darker
  vec3 fcol=mix(ember,orng,clamp(fl*1.3-.15+(1.-up)*.25,0.,1.));
  c=mix(c,fcol,fl);
  // incandescent interior just above the vent
  float hot=exp(-hc*7.5)*smoothstep(-.2,.8,col)*(.5+.7*n);
  c=mix(c,mix(orng,gold,clamp(hot,0.,1.)),clamp(hot*1.2,0.,1.));
  // vent core + licking flames
  float fw=.05+.45*hc;
  float fx=(uv.x-CRATER.x-.03*smoothstep(0.,.1,hc))/fw;
  float fn=fbm(vec2(fx*1.6,hc*26.-t*3.4));                             // flame tongues racing up
  float fm=1.1-abs(fx)*1.1-hc*8.5+(fn-.5)*1.7;
  fm=smoothstep(0.,.45,fm)*smoothstep(-.02,.01,h);
  float flick=.88+.12*sin(t*17.+hc*40.)*sin(t*6.3);
  vec3 flame=mix(orng,mix(gold,vec3(1.,.86,.5),smoothstep(.7,1.,fm)),fm)*flick;
  c=mix(c,flame,fm*.95);
  al=max(al,fm);
  c=pow(c,vec3(1.06))*.94;                                              // slightly darker / moodier
  return vec4(c,clamp(al,0.,1.));
}

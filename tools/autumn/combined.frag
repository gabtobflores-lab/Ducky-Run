precision highp float;uniform vec2 res;uniform float t;
// shared helpers. uv: 0..1, y DOWN (0 top). P = vec2(uv.x*asp, uv.y). t = seconds.
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
vec4 over(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
const vec2 SUN=vec2(.62,.42);   // uv of the low warm sun, glowing through the trees
const float HORIZON=.58;        // uv.y where the far valley meets the hills

// ---- SKY: late-afternoon anime sky. Luminous gradient, low gold sun with bloom + soft rays,
// painted cumulus built from flat overlapping lobes (painted terminators, lit rims; no 3D shading),
// cirrus wisps & horizontal flecks. ~1 fbm + 1 fbm3 per pixel.
vec3 skyGrad(vec2 uv,vec2 P,vec2 S){
  float y=uv.y;
  vec3 top=vec3(.13,.33,.70), mid=vec3(.33,.58,.88), low=vec3(.70,.78,.88);
  vec3 c=mix(top,mid,smoothstep(.0,.34,y));
  c=mix(c,low,smoothstep(.22,.56,y));
  float d=length((P-S)*vec2(.8,1.2));
  c=mix(c,vec3(.98,.86,.68),exp(-d*5.)*.85*smoothstep(.05,.40,y)); // warm air around the low sun
  c=mix(c,vec3(.95,.80,.72),smoothstep(.40,.70,y)*.45);           // peach haze toward the horizon
  return c;
}
// one cumulus lobe painted flat: soft-crisp billowed silhouette, light/shadow split along a painted
// terminator blended with the cloud's vertical value plan, glowing lining on the sun side.
vec4 lobe(vec2 q,vec2 c,float r,float e,vec2 L,float sunW,float vy,vec3 skyc){
  vec2 v=q-c;float d=length(v)-r+e*(.6+r);
  float a=1.-smoothstep(-.025,.006,d);
  if(a<=0.)return vec4(0.);
  vec2 n=v/r;
  float k=dot(n,L)+.35-.9*vy;
  float lit=smoothstep(-.05,.22,k);
  vec3 sh=mix(vec3(.60,.60,.82),vec3(.84,.68,.74),sunW*.7);       // lavender -> rose shadow
  sh=mix(sh,skyc,.22+.25*vy);                                       // shadow takes sky colour
  vec3 li=mix(vec3(1.,.97,.93),vec3(1.,.90,.72),sunW);              // cream -> gold
  vec3 col=mix(sh,li,lit);
  float rim=smoothstep(-.06,-.004,d)*smoothstep(.0,.6,dot(n,L));
  col=mix(col,mix(vec3(1.,.99,.96),vec3(1.,.93,.75),sunW),rim*.8);
  return vec4(col,a);
}
vec4 cumulus(vec2 p,vec2 o,float s,float sd,vec2 S,float e,vec3 skyc,float W,float H){
  vec2 q=(p-o)/s;                                  // cloud space; base at y=0, towers upward (y<0)
  if(abs(q.x)>W+.6||q.y<-H-.7||q.y>.3)return vec4(0.);
  vec2 L=normalize(vec2((S.x-o.x)*1.5,-1.));
  float sunW=exp(-length(S-o)*2.5);
  vec4 acc=vec4(0.);
  for(int i=0;i<18;i++){float fi=float(i);
    float tier=fi/17.;                              // back/top -> front/bottom
    float x=(hs(vec2(sd,fi))*2.-1.)*W*(.55+.45*tier);
    float prof=max(1.-(x*x)/(W*W),0.);
    float yy=-H*prof*(1.-tier)*(.75+.25*hs(vec2(fi,sd+3.)))-.08;
    float r=(.17+.17*hs(vec2(sd+fi,7.)))*(.7+.6*prof)*(1.-.35*tier);
    float vy=tier*.8+.2*smoothstep(-.4,0.,yy);
    acc=over(acc,lobe(q,vec2(x,yy),r,e,L,sunW,vy,skyc));}
  acc.a*=1.-smoothstep(-.02,.10,q.y+e*.8);         // soft flat base
  return acc;
}
vec4 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  vec3 c=skyGrad(uv,P,S);
  // high cirrus: brushed horizontal veils
  float ci=fbm(vec2(P.x*2.4+t*.005,P.y*14.)+vec2(0.,P.x*2.5));
  float cm=smoothstep(.56,.80,ci)*smoothstep(.03,.10,uv.y)*(1.-smoothstep(.20,.38,uv.y));
  c=mix(c,vec3(.94,.95,1.),cm*.40);
  // small horizontal cloud flecks
  vec2 g=vec2(P.x*8.+t*.010,P.y*30.);vec2 gi=floor(g),gf=fract(g)-.5;float hr=hs(gi);
  float fl=step(.86,hr)*smoothstep(.5,.15,length((gf-vec2((hs(gi+3.)-.5)*.5,0.))*vec2(1.,3.4)/(.35+.6*hs(gi+7.))));
  c=mix(c,vec3(.97,.97,1.),fl*.7*smoothstep(.05,.12,uv.y)*(1.-smoothstep(.20,.30,uv.y)));
  // cumulus with shared billow-edge noise (cauliflower sub-lobes)
  float e=(fbm3(P*26.+vec2(t*.03,0.))-.5)*.22;
  float span=asp+1.4,dr=t*.0035;
  vec4 cl=vec4(0.);
  cl=over(cl,cumulus(P,vec2(mod(.25+dr*.7,span)-.55,.085),.075,8.,S,e,c,1.4,1.1)); // small far
  cl=over(cl,cumulus(P,vec2(mod(1.02+dr,span)-.55,.215),.16,4.,S,e,c,1.3,1.2));   // right mass
  cl=over(cl,cumulus(P,vec2(mod(.50+dr,span)-.55,.30),.17,2.,S,e,c,1.25,1.5));    // left mass
  c=mix(c,cl.rgb,cl.a);
  // sun disc + bloom
  vec2 dv=P-S;float d=length(dv);
  c+=vec3(1.,.70,.35)*exp(-d*9.)*.22+vec3(1.,.88,.62)*exp(-d*30.)*.45;
  c=mix(c,vec3(1.,.99,.95),smoothstep(.026,.020,d));
  // gentle god rays, slow shimmer
  float an=atan(dv.y,dv.x);
  float ry=vn(vec2(an*7.,t*.12))*.6+vn(vec2(an*17.+3.,-t*.17))*.4;
  c+=vec3(1.,.86,.62)*smoothstep(.5,.9,ry)*exp(-d*3.5)*smoothstep(.03,.10,d)*.10;
  return vec4(c,1.);
}

vec4 farL(vec2 uv,float asp,float t){return vec4(0.);}

vec4 nearL(vec2 uv,float asp,float t){return vec4(0.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,farL(uv,asp,t));o=over(o,nearL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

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
// painted cumulus (flat lobes with painted terminators / lit rims; no 3D), cirrus wisps & flecks.
vec3 skyGrad(vec2 uv,vec2 P,vec2 S){
  float y=uv.y;
  vec3 top=vec3(.16,.38,.74), mid=vec3(.38,.62,.90), low=vec3(.80,.82,.86), warm=vec3(1.,.83,.60);
  vec3 c=mix(top,mid,smoothstep(.0,.36,y));
  c=mix(c,low,smoothstep(.26,.62,y));
  float d=length((P-S)*vec2(1.,1.25));
  c=mix(c,warm,exp(-d*3.4)*.9*smoothstep(.0,.45,y));        // warm air around the sun
  c=mix(c,vec3(.93,.74,.70),smoothstep(.42,.75,y)*.35*(1.-exp(-d*2.5))); // rose haze away from sun
  return c;
}
// one cloud lobe painted flat: soft-crisp silhouette, light/shadow split along a painted terminator, lit rim
vec4 lobe(vec2 p,vec2 c,float r,float edge,vec2 L,float sunW,float base){
  vec2 q=(p-c)/r;float d=length(q)-1.+edge;
  float a=1.-smoothstep(-.035,.02,d);
  if(a<=0.)return vec4(0.);
  float k=dot(q,L)+.28-.35*base;                                     // painted terminator line
  float lit=smoothstep(-.10,.18,k);
  vec3 shL=vec3(.62,.60,.80),shW=vec3(.86,.68,.70);                 // lavender -> rose shadow
  vec3 sh=mix(shL,shW,sunW*.6+.25*(1.-base));
  vec3 li=mix(vec3(1.,.97,.92),vec3(1.,.88,.66),sunW);               // cream -> gold light
  vec3 col=mix(sh,li,lit*(1.-.55*base));
  float rim=smoothstep(-.16,-.01,d)*smoothstep(.2,.7,dot(q,L));      // glowing silver/gold lining
  col+=rim*mix(vec3(.10,.09,.07),vec3(.22,.14,.04),sunW)*(.6+sunW);
  return vec4(col,a);
}
vec4 cumulus(vec2 p,vec2 o,float s,float sd,vec2 S,float e){
  vec2 q=(p-o)/s;                                  // cloud space, ~[-1,1] wide, base at y=0 (y down)
  if(abs(q.x)>1.35||q.y<-1.25||q.y>.35)return vec4(0.);
  vec2 L=normalize(vec2(S.x-o.x,(S.y-o.y)*.5-.9*s));    // sun mostly from above-side
  float sunW=exp(-length(S-o)*2.2);
  vec4 acc=vec4(0.);
  // back tier: tall towers
  for(int i=0;i<5;i++){float fi=float(i);
    float x=(fi-2.)*.36+(hs(vec2(sd,fi))-.5)*.16;
    float h=(1.-x*x*.85)*(.42+.35*hs(vec2(fi,sd+3.)));
    float r=.30+.18*hs(vec2(sd+fi,7.))*(1.-abs(x));
    acc=over(acc,lobe(q,vec2(x,-h-.1),r,e,L,sunW,.15));}
  // middle tier
  for(int i=0;i<4;i++){float fi=float(i);
    float x=(fi-1.5)*.45+(hs(vec2(sd+9.,fi))-.5)*.14;
    float r=.24+.08*hs(vec2(fi,sd+11.));
    acc=over(acc,lobe(q,vec2(x,-.16-.12*hs(vec2(sd,fi+5.))),r,e,L,sunW,.45));}
  // flat shadowed base row
  for(int i=0;i<5;i++){float fi=float(i);
    float x=(fi-2.)*.38+(hs(vec2(sd+4.,fi))-.5)*.1;
    float r=.15+.05*hs(vec2(fi,sd+2.));
    acc=over(acc,lobe(q,vec2(x*.9,-.02),r,e,L,sunW,.85));}
  acc.a*=1.-smoothstep(.0,.08,q.y);                // flattened base
  return acc;
}
vec4 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  vec3 c=skyGrad(uv,P,S);
  // high cirrus streaks, drawn as soft brushed horizontals
  float ci=fbm(vec2(P.x*2.2+t*.006,P.y*16.)+vec2(0.,P.x*3.));
  float cm=smoothstep(.55,.78,ci)*smoothstep(.04,.12,uv.y)*(1.-smoothstep(.22,.40,uv.y));
  c=mix(c,vec3(.93,.95,1.),cm*.45);
  // small horizontal cloud flecks
  vec2 g=vec2(P.x*9.+t*.012,P.y*34.);vec2 gi=floor(g),gf=fract(g)-.5;float hr=hs(gi);
  float fl=step(.83,hr)*smoothstep(.5,.2,length((gf-vec2(hs(gi+3.)-.5,0.)*.5)*vec2(1.,3.)/vec2(.9*hr,1.)));
  c=mix(c,vec3(.96,.97,1.),fl*.75*smoothstep(.06,.14,uv.y)*(1.-smoothstep(.22,.32,uv.y)));
  // cumulus: shared billow edge noise
  vec2 w=P*vec2(7.,8.);
  float e=(fbm3(w+vec2(t*.02,0.))-.5)*.32;
  float span=asp+1.1;
  float dr=t*.0035;
  vec4 cl=vec4(0.);
  cl=over(cl,cumulus(P,vec2(mod(.85+dr,span)-.45,.20),.17,4.,S,e));   // right
  cl=over(cl,cumulus(P,vec2(mod(.30+dr*.8,span)-.45,.12),.10,8.,S,e)); // small top-mid (far)
  cl=over(cl,cumulus(P,vec2(mod(.32+dr,span)-.45,.30),.21,1.,S,e));    // big left
  c=mix(c,cl.rgb,cl.a);
  // sun disc + bloom
  vec2 dv=P-S;float d=length(dv);
  c+=vec3(1.,.72,.38)*exp(-d*7.)*.35+vec3(1.,.86,.6)*exp(-d*22.)*.55;
  c=mix(c,vec3(1.,.99,.94),smoothstep(.034,.026,d));
  // gentle god rays, shimmering
  float an=atan(dv.y,dv.x);
  float ry=vn(vec2(an*9.,t*.18))*.6+vn(vec2(an*23.+3.,-t*.25))*.4;
  c+=vec3(1.,.85,.6)*smoothstep(.45,.85,ry)*exp(-d*2.6)*smoothstep(.03,.12,d)*.22;
  return vec4(c,1.);
}

vec4 farL(vec2 uv,float asp,float t){return vec4(0.);}

vec4 nearL(vec2 uv,float asp,float t){return vec4(0.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,farL(uv,asp,t));o=over(o,nearL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

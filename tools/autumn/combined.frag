precision highp float;uniform vec2 res;uniform float t;
// shared helpers. uv: 0..1, y DOWN (0 top). P = vec2(uv.x*asp, uv.y). t = seconds.
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
vec4 over(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
const vec2 SUN=vec2(.62,.42);   // uv of the low warm sun, glowing through the trees
const float HORIZON=.58;        // uv.y where the far valley meets the hills

vec4 skyL(vec2 uv,float asp,float t){return vec4(mix(vec3(.4,.6,.9),vec3(1.,.8,.5),uv.y),1.);}

vec4 farL(vec2 uv,float asp,float t){return vec4(0.);}

vec4 nearL(vec2 uv,float asp,float t){return vec4(0.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,farL(uv,asp,t));o=over(o,nearL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

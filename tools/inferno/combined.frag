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
vec3 skyL(vec2 uv,float asp,float t){return mix(vec3(.25,.22,.26),vec3(1.,.55,.2),smoothstep(.2,.6,uv.y));}

// OWNER: plume agent. the eruption column and its smoke, rising from CRATER. Return straight colour + alpha (0 = see sky).
vec4 plumeL(vec2 uv,float asp,float t){return vec4(0.);}

// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
vec4 volcanoL(vec2 uv,float asp,float t){float d=abs(uv.x-CRATER.x);float top=CRATER.y+d*.6;return vec4(vec3(.3,.25,.27),step(top,uv.y)*step(uv.y,WATER));}

vec3 above(vec2 uv){float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));return o.rgb;}
// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
vec4 waterL(vec2 uv,float asp,float t){if(uv.y<WATER)return vec4(0.);vec3 r=above(vec2(uv.x,2.*WATER-uv.y));return vec4(r*.7,1.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);
  o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));o=over(o,waterL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.02;gl_FragColor=vec4(c,1.);}

precision highp float;
uniform vec2 R;uniform vec4 G;uniform vec4 L;uniform float H,BY,q,d,T,sd,og,pu;uniform vec4 A,B,E,F,C0,C1,C2,C3;uniform sampler2D nz,ta,tb;
/* R: the picture's size; G: from pixels to the game's own measure (x, y, scale); L: the columns (first, step, how many) and the middle of the room; og: how far their dashes have run; q: how far the change has come, 0 to 1; d: 0 the event arrives, 1 it leaves */
#define S(a,b,x) smoothstep(a,b,x)
float sat(float x){return clamp(x,0.,1.);}
float hs(vec2 p){p=fract(p*vec2(.1031,.1030));p+=dot(p,p.yx+33.33);return fract((p.x+p.y)*p.y*7.13);}
vec2 h2(vec2 p){return vec2(hs(p),hs(p+37.7));}
float vn(vec2 p){vec2 i=floor(p),f=p-i;f=f*f*(3.-2.*f);return texture2D(nz,(i+f+.5)/256.).x;}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<4;k++){v+=a*vn(p);p=mat2(1.6,1.2,-1.2,1.6)*p+vec2(1.7,9.2);a*=.5;}return v/.9375;}
float fb3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=mat2(1.6,1.2,-1.2,1.6)*p+vec2(1.7,9.2);a*=.5;}return v/.875;}
vec2 uvO(){return vec2(gl_FragCoord.x,R.y-gl_FragCoord.y)/R.y;} /* measured in heights of the screen, from the top left corner */
float asp(){return R.x/R.y;}
vec3 room(vec2 p){ /* the room itself, exactly as the game paints it: cream, a breath of pink to the left and of teal to the right, the white light round the balls, the line down the middle, the columns' dashes */
  vec2 g=p*R.y*G.z-G.xy;vec3 c=mix(vec3(.9843,.9686,.9490),vec3(.9490,.9255,.8941),sat(g.y/H));
  float x=g.x/L.w;c=x<1.?mix(c,vec3(1.,.4196,.5059),mix(.13,.06,sat(x))):mix(c,vec3(.1804,.7686,.8392),mix(.14,.06,sat(2.-x)));
  float r=length(g-vec2(L.w,BY));c=mix(c,vec3(1.),(.35+pu*.25)*(1.-sat((r-10.)/(H*.7-10.))));
  c=mix(c,vec3(1.),.28*(1.-sat(abs(g.x-L.w)/9.)));float e=G.z*.75;c=mix(c,vec3(.1686,.1765,.2588),.07*(1.-S(1.-e,1.+e,abs(g.x-L.w))));
  float k=clamp(floor((g.x-L.x)/L.y+.5),0.,L.z-1.),gx=abs(g.x-L.x-k*L.y),gy=mod(g.y-og,64.);return mix(c,vec3(.1686,.1765,.2588),.045*(1.-S(1.5-e,1.5+e,gx))*S(0.,1.5,gy)*(1.-S(20.5,22.,gy)));}
vec4 ov(vec4 a,vec4 b){return a+b*(1.-a.a);} /* a in front of b, both already weighed by how solid they are */
vec4 pm(vec3 c,float a){return vec4(c*a,a);}
void put(vec4 c){c+=(hs(gl_FragCoord.xy+T)-.5)/255.*c.a;gl_FragColor=clamp(vec4(min(c.rgb,vec3(c.a)),c.a),0.,1.);}

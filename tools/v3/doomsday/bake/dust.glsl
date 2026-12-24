/* Doomsday: a cloud of dust that swells and rolls, for the moment the leaning tower comes down. Sixteen moments of it, marched offline; the shader fades from
   one to the next and lets the cloud grow. Red: how much sun comes through from behind, green: light from the sky, alpha: cover (colours multiplied by it)
   node ../../aqua/bake/still.js dust.glsl dust.png 1600 640 0 6   (4 x 4 pictures of 400 x 160) */
precision highp float;uniform vec2 res,org;uniform float t,seed;
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float vn(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
const mat3 M=mat3(0.,.8,.6,-.8,.36,-.48,-.6,-.48,.64);
float bil(vec3 p,int n){float a=.5,s=0.;for(int i=0;i<7;i++){if(i>=n)break;s+=a*abs(2.*vn(p)-1.);p=M*p*2.07+1.7;a*=.5;}return s;}
float fbm(vec3 p,int n){float a=.5,s=0.;for(int i=0;i<7;i++){if(i>=n)break;s+=a*vn(p);p=M*p*2.03+3.1;a*=.5;}return s;}
float K;   /* which moment, 0..15 */
float den(vec3 p,int n){float k=K/15.;if(p.y<0.)return 0.;vec3 q=p*vec3(1.,1.05,1.);float sc=1.55+1.1*k;vec3 w=vec3(p.x,p.y-k*.55,p.z)*sc+vec3(0.,0.,k*.8)+9.;vec3 cu=(vec3(fbm(w*.8,3),fbm(w*.8+17.,3),fbm(w*.8+31.,3))-.5)*.9;
  float r=length(vec3(q.x*.98,q.y*1.28,q.z*1.2));float e=.80-r-.10*sin(p.x*3.+1.)*p.y+(.33-bil(w*1.35+cu,n))*1.25+(fbm(w*.9+cu,3)-.5)*.55;return smoothstep(0.,.13,e)*mix(9.,5.,k)*smoothstep(1.12,.85,r);}
void main(){vec2 fc=gl_FragCoord.xy+org;vec2 cell=vec2(400.,160.);vec2 id=floor(fc/cell);K=id.x+(3.-id.y)*4.;vec2 j=fract(vec2(seed*.754877,seed*.569840))-.5;vec2 p=((fc+j)-id*cell)/cell;p=vec2((p.x-.5)*2.36,p.y*.944);
  vec3 ro=vec3(p,-1.25),ld=normalize(vec3(.12,.20,.95)),lu=vec3(-.1,.95,-.3);float T=1.,ds=2.5/72.,s=ds*h3(vec3(fc,seed));vec2 L=vec2(0.);
  for(int i=0;i<72;i++){if(T<.01)break;vec3 q=ro+vec3(0.,0.,s);float n=den(q,6);if(n>.01){float a=1.-exp(-n*ds),o=0.,o2=0.,u=.035;for(int k=0;k<6;k++){o+=den(q+ld*u,4)*u*.8;u*=1.6;}u=.05;for(int k=0;k<4;k++){o2+=den(q+lu*u,3)*u*.8;u*=1.8;}
    L+=T*a*vec2(exp(-o*.85)*.80+exp(-o*.18)*.26,exp(-o2*.55));T*=1.-a;}s+=ds;}
  gl_FragColor=vec4(sqrt(clamp(L,0.,1.)),0.,1.-T);}

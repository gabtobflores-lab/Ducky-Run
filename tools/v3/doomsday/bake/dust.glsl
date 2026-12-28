/* The wall of dust that rolls down the street when the tower hits it: seen straight on, 96 m wide (its left edge meets its right) and 54 m high.
   node ../../aqua/bake/still.js dust.glsl dust.png 1024 576 0 6 ; red: the sun's light on it (from the upper left, a little from the front), green: the sky's light, blue: how much of what is behind it hides */
precision highp float;uniform vec2 res,org;uniform float t,seed;
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float vn(vec3 x,float P){vec3 i=floor(x),f=fract(x);f=f*f*f*(f*(f*6.-15.)+10.);float a=mod(i.x,P),b=mod(i.x+1.,P);return mix(mix(mix(h3(vec3(a,i.yz)),h3(vec3(b,i.yz)),f.x),mix(h3(vec3(a,i.y+1.,i.z)),h3(vec3(b,i.y+1.,i.z)),f.x),f.y),mix(mix(h3(vec3(a,i.y,i.z+1.)),h3(vec3(b,i.y,i.z+1.)),f.x),mix(h3(vec3(a,i.y+1.,i.z+1.)),h3(vec3(b,i.y+1.,i.z+1.)),f.x),f.y),f.z);}
float bil(vec3 p,float P,int n){float a=.5,s=0.;for(int i=0;i<8;i++){if(i>=n)break;float v=abs(2.*vn(p,P)-1.);s+=a*v;p=p*2.+vec3(0.,17.3,9.1);P*=2.;a*=.52;}return s;}   /* round heads with creases between them */
float fb(vec3 p,float P,int n){float a=.5,s=0.;for(int i=0;i<8;i++){if(i>=n)break;s+=a*vn(p,P);p=p*2.+vec3(0.,11.7,5.3);P*=2.;a*=.5;}return s;}
/* p in units of 12 m: x 0..8, y into the wall, z up */
float den(vec3 p,int n){vec3 w=vec3(fb(p+vec3(0.,53.,13.),8.,3)-.5,fb(p+vec3(0.,3.,7.),8.,3)-.5,fb(p*vec3(1.,1.,1.)+vec3(0.,31.,2.),8.,3)-.5);float top=2.75+1.9*(fb(vec3(p.x*.5,p.y*.25,4.),4.,3)-.5)*2.;vec2 q=vec2((p.y-2.4)/2.3,p.z/top);float e=1.-length(q)*(p.y<2.4?1.:.6);
  float b=bil(vec3(p.x,p.y,p.z*1.05)*1.+w*.55,8.,n);e+=(b-.46)*1.05+(vn(p*vec3(.5,.5,.5)+9.,4.)-.5)*.62-.35*smoothstep(.75,1.25,p.z/top);return smoothstep(0.,.13,e);}
void main(){vec2 fc=gl_FragCoord.xy+org;float sd=seed;vec2 j=fract(vec2(sd*.754877,sd*.569840))-.5;vec2 u=(fc+j)/res;vec3 o=vec3(u.x*8.,-1.2,u.y*4.5);float T=1.,s=0.,ds=.045,L=0.,A=0.;s=ds*h3(vec3(fc,sd));
  vec3 ld=normalize(vec3(-.80,-.12,.58));
  for(int i=0;i<110;i++){if(T<.012)break;vec3 q=o+vec3(0.,s,0.);float n=den(q,6);if(n>.001){float a=1.-exp(-n*ds*9.);float k=0.,v=.05;for(int m=0;m<6;m++){k+=den(q+ld*v,4)*v*.8;v*=1.7;}float k2=0.;v=.08;for(int m=0;m<4;m++){k2+=den(q+vec3(0.,-.25,.97)*v,3)*v*.8;v*=1.9;}
      L+=T*a*(exp(-k*9.)*.86+exp(-k*1.6)*.14);A+=T*a*(.10+.90*exp(-k2*3.4));T*=1.-a;}s+=ds;}
  float al=1.-T;al*=smoothstep(1.,.90,u.y);gl_FragColor=vec4(sqrt(clamp(L/max(1.-T,.02),0.,1.)),sqrt(clamp(A/max(1.-T,.02),0.,1.)),al,1.);}

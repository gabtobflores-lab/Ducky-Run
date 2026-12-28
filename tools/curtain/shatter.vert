precision highp float;attribute vec2 p,m;attribute vec4 k;attribute float h;varying vec2 o;varying vec3 n;varying vec4 w;varying vec2 z;uniform vec2 R;uniform float q,d,T;uniform vec4 A;
/* one splinter of the pane. p: a corner, m: its middle, k: on its rim or not, its seed, when the crack reaches this corner, when it comes loose; h: how far its middle is from this side */
float hh(float x){return fract(sin(x*91.7)*4137.3);}
void main(){float a=R.x/R.y,t=(d<.5?q:1.-q)*A.x,s=max(0.,t-k.w);vec2 r=(p-m);float r1=hh(k.y),r2=hh(k.y+1.3),r3=hh(k.y+2.7),an=s*(1.+3.*r1);vec3 ax=normalize(vec3(r2-.5,r3-.5,(r1-.5)*.4)+.001);
  vec3 v=vec3(r,0.),y=vec3(0.,0.,1.);float C=cos(an),Z=sin(an);v=v*C+cross(ax,v)*Z+ax*dot(ax,v)*(1.-C);n=y*C+cross(ax,y)*Z+ax*dot(ax,y)*(1.-C);
  vec2 c=m+vec2((r2-.5)*.30*s,1.9*s*s*(.8+.4*r3)-.10*s*r1);float pz=1./(1.-(v.z+s*.16*r2)*.9);c=vec2(a*.5,.5)+(c-vec2(a*.5,.5))*mix(1.,pz,.5)+v.xy*pz;
  o=p;w=vec4(k.x,k.y,clamp((t-k.z)*22.,0.,1.),s);z=vec2(h,r1);gl_Position=vec4(c.x/a*2.-1.,1.-c.y*2.,0.,1.);}

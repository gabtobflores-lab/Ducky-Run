precision highp float;attribute vec2 c;attribute vec4 i,j;varying vec2 v;varying vec4 w;varying vec2 s;uniform vec2 R;uniform float q,T,d;uniform vec4 A,B,F;
/* one cloud of the many we fly through. i: where it is on the screen when we are halfway, how far off, how large; j: which picture, how it is turned, two dice. A.x: how far we fly, F: the point we fly towards (from the middle, from the top), F.z F.w how far everything drifts */
void main(){float a=R.x/R.y,f=q*.55+.45*q*q*(3.-2.*q),z=i.z+A.x*(.5-f);vec2 C=vec2(a*.5+F.x,F.y),m=vec2(a*.5+i.x*(a*.5+.34),i.y);
  vec2 p=C+(m-C)*i.z/max(z,.02)+F.zw*(f-.5)/max(z,.3);float sz=i.w*A.z/max(z,.02),an=j.y+(j.z-.5)*.16*(f-.5);vec2 k=c*sz*vec2(1.,.66);
  p+=vec2(k.x*cos(an)-k.y*sin(an),k.x*sin(an)+k.y*cos(an));v=vec2(j.z<.5?c.x:-c.x,c.y)*.5+.5;s=p;
  float o=.04+.13*j.w+.05*clamp(z*.4,0.,1.),b=smoothstep(o,o+.24,q)*(1.-smoothstep(.56+.13*j.w,.80+.13*j.w,q)),n=smoothstep(.12,.50,z)*(1.-smoothstep(3.3,4.1,z)); /* b: how far it has billowed out of its core; n: thin where we are inside it */
  w=vec4(j.x,b*n,clamp((z-.4)/2.8,0.,1.),j.w);gl_Position=b*n<.004?vec4(2.,2.,0.,1.):vec4(p.x/a*2.-1.,1.-p.y*2.,0.,1.);}

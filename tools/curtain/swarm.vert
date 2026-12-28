precision highp float;attribute vec2 c;attribute vec4 i,j;varying vec2 v;varying vec4 w;varying vec3 n;uniform vec2 R;uniform float q,T,sd,d;uniform vec4 A,B,C3;
/* one petal, leaf, flake or firefly of the many that cross. i: where along the front, how far behind it, size, seed; j: four more dice; C3.x: it always faces you, C3.y: it leaves a trail of light */
float wob(float u){return .055*sin(u*5.+sd)+.030*sin(u*13.-sd*2.)+.016*sin(u*29.+sd);}
void main(){float a=R.x/R.y;vec2 D=normalize(A.xy),N=vec2(-D.y,D.x);float ln=(abs(D.x)*a+abs(D.y))*.5,sp=(abs(N.x)*a+abs(N.y));float f=mix(q,q*q*(3.-2.*q),.25);
  float s=mix(-ln-A.z,ln+A.z,f),nr=step(.5,j.w-1.);vec2 u=vec2(i.x-.5,i.y);
  float la=u.y*(1.+.5*sin(T*2.+j.x*9.));vec2 p=vec2(a*.5,.5)+D*(s+wob(u.x*sp)+la+nr*(f-.5)*.9)+N*(u.x*sp*1.12+.030*sin(T*(2.+3.*j.y)+j.x*40.)+.05*sin(s*7.+j.z*6.3));
  float sz=i.z*smoothstep(0.,.05,q)*(1.-smoothstep(.93,1.,q)),bl=1.;vec3 m,k;
  if(C3.x>.5){float an=C3.y>.5?atan(-D.x,D.y)+3.1416+(j.y-.5)*1.1+.5*sin(T*(1.+2.*j.z)+j.x*20.):j.x*6.28;vec2 z=c*sz*vec2(B.y,1.);m=vec3(z.x*cos(an)-z.y*sin(an),z.x*sin(an)+z.y*cos(an),0.);k=vec3(0.,0.,1.);bl=C3.y>.5?pow(.5+.5*sin(T*(3.+4.*j.z)+j.x*44.),2.)*.85+.15:1.;}
  else{float ax=j.x*6.28+T*(2.+4.*j.y)*B.x,ay=j.y*6.28+T*(1.5+5.*j.z)*B.x,az=j.z*6.28+T*(j.x-.5)*6.*B.x;
    m=vec3(c*sz*vec2(B.y,1.),sz*B.z*(c.x*c.x*.8+c.y*c.y*.5-.4));k=normalize(vec3(-c.x*1.6*B.z/B.y,-c.y*B.z,1.));
    float C=cos(ax),Z=sin(ax);m=vec3(m.x,m.y*C-m.z*Z,m.y*Z+m.z*C);k=vec3(k.x,k.y*C-k.z*Z,k.y*Z+k.z*C);C=cos(ay);Z=sin(ay);m=vec3(m.x*C+m.z*Z,m.y,-m.x*Z+m.z*C);k=vec3(k.x*C+k.z*Z,k.y,-k.x*Z+k.z*C);C=cos(az);Z=sin(az);m=vec3(m.x*C-m.y*Z,m.x*Z+m.y*C,m.z);k=vec3(k.x*C-k.y*Z,k.x*Z+k.y*C,k.z);}
  p+=m.xy*(1.+m.z*1.5);v=c*.5+.5;n=k;w=vec4(bl,nr,i.w,la);gl_Position=vec4(p.x/a*2.-1.,1.-p.y*2.,0.,1.);}

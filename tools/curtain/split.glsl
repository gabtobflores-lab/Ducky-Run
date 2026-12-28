/* white light through a prism: the room is a sheet of white, it narrows, its edges break into red and gold on one side and into blue and violet on the other, and at last there is only the spectrum, fanning out into the dark. A: x where it gathers (from the middle), y how slanted the light stands */
void main(){vec2 p=uvO();float a=asp(),x=d<.5?q:1.-q;vec2 N=normalize(vec2(1.,A.y));float e=dot(p-vec2(a*.5+A.x*S(0.,.6,x),.5),N);
  float hw=mix(a*.5+.27,.0,pow(S(0.,.80,x),.62)),di=.95*pow(x,1.5);float fan=1.+(p.y-.3)*1.1*S(.2,.9,x);e/=fan;
  vec3 m=vec3(0.),nn=vec3(0.);float so=.006+.05*x;
  for(int i=0;i<20;i++){float l=(float(i)+.5)/20.;vec3 w=vec3(exp(-pow((l-.17)/.17,2.))+.24*exp(-pow((l-.97)/.08,2.)),exp(-pow((l-.45)/.16,2.)),exp(-pow((l-.77)/.16,2.)));nn+=w;float c=(l-.46)*di;m+=w*(1.-S(-so,so,abs(e-c)-hw));}
  m/=nn;float th=S(.45,.85,x);float shi=.86+.28*vn(vec2(e*34.,T*.7+p.y*1.2));m*=mix(1.,1.9*shi,th);m=mix(m,vec3(dot(m,vec3(.34,.42,.24))),.16);m*=1.-S(.66,.90,x);
  vec3 c=room(p);float wh=min(m.r,min(m.g,m.b));c=mix(vec3(1.),c,sat(wh*1.2));vec3 o=c*m;float al=sat(max(m.r,max(m.g,m.b)));al=mix(al,1.,S(.5,1.,wh));
  put(vec4(min(o,vec3(al)),al));}

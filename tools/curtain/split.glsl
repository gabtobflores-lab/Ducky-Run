/* light through cut crystal: a star of light lights up where the event will have its own, the white room parts into rays that fan out from it, every ray breaks into its colours at its edges, narrows to a fine spectrum and goes out; what is left is the star, and the dark. A: where the star stands, in heights of the screen */
vec3 spc(float x){x+=.075*sin(6.2832*(x-.43));vec3 a=cos(6.2832*(x*.80-vec3(-.015,.335,.655)));vec3 c=max(vec3(0.),vec3(.60,.52,.66)+vec3(.50,.43,.46)*a);return c*c*vec3(1.08,.88,1.16);} /* the colours of the event itself */
float cut(float i){return (i+.62*(hs(vec2(i,sd+3.))-.5))*.5236-3.1416;} /* where one ray ends and the next begins, all round the star */
void main(){vec2 p=uvO();float x=d<.5?q:1.-q;vec2 v=p-A.xy;float r=length(v),th=atan(v.y,v.x)+.022*sin(r*4.6-T*.9)*S(.1,.6,x);
  float bl=S(0.,.30,x)*(1.-S(.78,1.,x));vec3 c=room(p);c=mix(c,vec3(.80,.78,.92),.55*S(.02,.5,x)*(1.-exp(-r*1.6)));
  float n0=floor((th+3.1416)/.5236),so=.004/max(r,.05)+.004+.020*x;vec3 m=vec3(0.);float fac=0.;
  for(int k=-1;k<2;k++){float i=n0+float(k),j=mod(i+12.,12.),a=cut(j)+(i-j)*.5236,b=j>10.5?cut(0.)+6.2832+(i-j)*.5236:cut(j+1.)+(i-j)*.5236;
    float hj=hs(vec2(j,sd)),y=S(.10+.24*hj,.74+.20*hj,x),mid=(a+b)*.5,hw=(b-a)*.5*pow(1.-y,1.25),di=(.05+.17*y)*S(0.,.12,y),e=th-mid;
    float li=(1.-S(.80,1.,y))*mix(1.,exp(-r*1.5)*1.45,S(.50,1.,y));fac+=(hj-.5)*step(abs(e),hw);
    for(int s=0;s<14;s++){float l=(float(s)+.5)/14.,f=e-(l-.5)*di;m+=spc(l)*(1.-S(-so,so,abs(f)-hw-.004*y))*li;}}
  m/=vec3(6.4614,4.3371,9.8906);float lu=dot(m,vec3(.30,.52,.18));m=mix(m,vec3(lu),.10+.22*S(.0,.9,lu));m*=mix(1.,.80,S(.5,.9,x)*(1.-S(.6,1.,lu)));
  float g=S(.25,.65,x);c*=1.+fac*.10*S(.04,.2,x);m*=mix(1.,.72+.56*vn(vec2(th*46.,r*1.5-T*.5)),g); /* fine shafts of light in it */
  c=mix(c,vec3(1.,.99,1.),g);m=min(m*mix(1.,1.25,g),vec3(1.));vec3 o=c*m;float al=max(m.r,max(m.g,m.b));
  float st=(exp(-r*r*900.)+.55*exp(-r*13.)+.30*exp(-r*5.))*bl+(exp(-abs(v.y)*120.)*exp(-abs(v.x)*5.))*.55*bl;st=sat(st);
  gl_FragColor=vec4(0.);vec4 z=vec4(o,al);z=ov(pm(vec3(1.,.985,.99),st),z);put(z);}

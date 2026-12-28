/* Doomsday's sky: a heavy lid of smoke lit from the left by a sun nobody sees and from below by a horizon on fire, and black plumes rising from the city behind the towers. Marched once, offline:
   node ../../aqua/bake/still.js smoke.glsl sky.png 1000 780 0 6 ; colour stored as its square root. Same eye as city.py */
precision highp float;uniform vec2 res,org;uniform float t,seed;
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float vn(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*f*(f*(f*6.-15.)+10.);return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
const mat3 M=mat3(0.,.8,.6,-.8,.36,-.48,-.6,-.48,.64);
float fbm(vec3 p,int n){float a=.5,s=0.;for(int i=0;i<8;i++){if(i>=n)break;s+=a*vn(p);p=M*p*2.03+3.1;a*=.5;}return s;}
float bil(vec3 p,int n){float a=.5,s=0.;for(int i=0;i<8;i++){if(i>=n)break;s+=a*abs(2.*vn(p)-1.);p=M*p*2.07+1.7;a*=.5;}return s;}   /* round, puffed-up heads */
const vec3 S=vec3(-.4853,.8405,.2419),G=vec3(.030,.9985,.045);   /* S: the sun, out of the picture; G: the middle of the burning horizon */
float lid(vec3 p,int n){float z=(p.z-430.)/470.;if(z<-.6||z>1.)return 0.;vec3 q=p*vec3(.0030,.0017,.0030);vec3 w=vec3(fbm(q*.6+7.,3),fbm(q*.6+19.,3),0.)-.5;q+=w*1.5;float b=bil(q,n);   /* a ceiling of rolls and heads that hang down */
  float big=fbm(p*vec3(.0011,.0007,.0011)+3.,3);float under=z+.30-(1.-b)*.95+(.5-big)*1.1;return smoothstep(0.,.16,under)*smoothstep(1.,.6,z)*(.35+big)*.034;}
float plume(vec3 p,vec3 b,float r0,float gr,vec2 lean,float s,int n){float h=p.z-b.z;if(h<-10.||h>760.)return 0.;float k=h/400.;vec2 c=b.xy+lean*(h*(.35+.65*k))+vec2(sin(h*.011+s),cos(h*.013+s*2.))*r0*.55*min(k*3.,1.5);float r=r0*(.8+gr*pow(max(k,0.),.8)),d=length(p.xy-c)/r;if(d>1.9)return 0.;
  vec3 q=vec3((p.xy-c)/r0*.42,h/r0*.30)+s;float w=fbm(q*.6+4.,3);float e=1.-d+(fbm(q*.8+w*.6,n)-.5)*1.5+(.30-bil(q*1.7+w*.8,n))*1.75;return smoothstep(0.,.22,e)*.16*mix(1.,.40,clamp(k*.7,0.,1.));}
float den(vec3 p,int n){return lid(p,n)+plume(p,vec3(-128.,430.,30.),30.,2.3,vec2(.34,.05),1.3,n)+plume(p,vec3(84.,960.,20.),34.,2.4,vec2(.40,.04),4.1,n)*.8+plume(p,vec3(330.,700.,30.),30.,2.2,vec2(.30,.05),7.7,n)*.8;}
vec3 clear_(vec3 d){float y=max(d.z,0.),s=clamp(dot(d,S),0.,1.);vec3 c=mix(vec3(.74,.32,.13),vec3(.33,.150,.105),smoothstep(0.,.22,y));c=mix(c,vec3(.105,.105,.125),smoothstep(.12,.50,y));c=mix(c,vec3(.050,.070,.098),smoothstep(.4,.8,y));float g=clamp(dot(d,G),0.,1.);return c+vec3(1.,.50,.20)*pow(s,9.)*.30+vec3(1.,.40,.13)*pow(g,16.)*.20;}
void main(){vec2 fc=gl_FragCoord.xy+org;float sd=seed;vec2 j=fract(vec2(sd*.754877,sd*.569840))-.5;vec2 p=vec2((fc.x+j.x-res.x*.5)/res.x*.78125,(fc.y+j.y)/res.y*.609375);   /* .78125 x .609375 of the picture's height: from the horizon up */
  vec3 d=normalize(vec3(p.x,.75,p.y));vec3 c=clear_(d);float T=1.;vec3 L=vec3(0.);float far=min(5200.,980./max(d.z,.02));float s=230.*(1.+.012*h3(vec3(fc,sd))),ds;float g=clamp(dot(d,S),0.,1.),g2=clamp(dot(d,G),0.,1.);
  vec3 ld=normalize(vec3(-.72,.52,.34)),lf=normalize(vec3(.12,.30,-1.));float ph=.20+1.5*pow(g,16.)+.45*pow(g,4.);
  for(int i=0;i<330;i++){if(s>far||T<.012)break;ds=s*.0125;vec3 q=d*s;float n=den(q,7);if(n>.0002){float a=1.-exp(-n*ds);
      float o=0.,u=9.;for(int k=0;k<6;k++){o+=den(q+ld*u,4)*u*.75;u*=1.75;}float o2=0.;u=14.;for(int k=0;k<4;k++){o2+=den(q+lf*u,3)*u*.7;u*=1.9;}
      vec3 sun=vec3(1.,.40,.13)*(exp(-o*.9)*.80+exp(-o*.16)*.16)*ph*1.15,und=vec3(.66,.20,.07)*exp(-o2*.75)*.22*exp(-max(q.z-150.,0.)/420.)*(.25+.95*pow(g2,3.));vec3 amb=mix(vec3(.010,.011,.016),vec3(.026,.036,.050),clamp(q.z/800.,0.,1.))*(.35+.65*exp(-o2*.3));
      vec3 e=(sun+und)*.46+amb;float hz=1.-exp(-s/3400.);e=mix(e,clear_(normalize(vec3(d.xy,max(d.z*.35,.02))))*.62,hz*.80);L+=T*a*e;T*=1.-a;}
    s+=ds;}
  c=c*T+L;gl_FragColor=vec4(sqrt(clamp(c/1.6,0.,1.)),1.);}

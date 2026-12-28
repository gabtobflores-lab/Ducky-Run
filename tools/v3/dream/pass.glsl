/* Dreamlit: the ribbon of light the butterfly leaves, and everything that glitters. It is added to the picture as light is: it can never burn out */
varying vec2 q;varying vec4 k,c;uniform float tt;
#define S smoothstep
/* pearl: a rounded, glassy thing lit from above on the left. n: which way it faces, c0: its own colour */
vec4 pearl(vec3 n,vec3 c0,float a){vec3 L=normalize(vec3(-.45,.72,.60));float df=.5+.5*dot(n,L),fr=pow(1.-n.z,2.2),sp=pow(max(dot(n,normalize(L+vec3(0.,0.,1.))),0.),46.),lo=S(.2,-.9,n.y);
  vec3 ir=.5+.5*cos(6.2832*(vec3(0.,.33,.62)+n.y*.35+n.x*.22+tt*.03));vec3 c=mix(c0*vec3(.80,.78,.95),mix(c0,vec3(1.),.42),df);c+=(ir-.5)*.10*(.4+fr);c=mix(c,vec3(.86,.84,1.),lo*.38);c=mix(c,vec3(1.,.985,1.),clamp(fr*.95+sp*.95,0.,1.));return vec4(c*a,a);}
float hrt(vec2 p){float x=abs(p.x);return 1.-length(vec2(x*1.06,p.y*1.18-.62*sqrt(x+.012)+.14));} /* a heart, rounded toward its middle */
void main(){vec3 o;float r=length(q);
  if(k.w<-.5){float d=abs(q.y),s=q.x,core=exp(-d*d*210.),mid=exp(-d*d*13.),far=pow(max(1.-d,0.),2.6),g=.72+.28*vn(vec2(s*70.-tt*1.2,1.7)),run=exp(-pow(fract(s*1.15-tt*.12)-.5,2.)*160.); /* light runs along it, away from the door */
    vec2 u=vec2(s*420.,q.y*4.),i=floor(u),e=fract(u)-.5;float h=hs(i+3.1),sp=exp(-dot(e,e)*24.)*step(.74,h)*pow(.5+.5*sin(tt*(2.+h*4.)+h*70.),4.)*exp(-d*d*4.);
    o=vec3(1.,.985,1.)*core*(.80+.5*run)*g+vec3(1.,.88,.97)*mid*(.36+.3*run)*g+vec3(.92,.82,1.)*far*.20+vec3(1.,.97,1.)*sp*.9;o*=c.a;}
  else if(k.w<.5){float g=exp(-r*r*7.)-.0009;o=c.rgb*(g+exp(-r*r*60.)*.9)*c.a*step(r,1.);}
  else if(k.w<1.5){vec2 a=abs(q);float x=exp(-a.y*70./(1.+a.x*0.))*pow(max(1.-a.x,0.),3.2)+exp(-a.x*70.)*pow(max(1.-a.y,0.),2.6);vec2 z=abs(vec2(q.x+q.y,q.x-q.y))*.7071;float y=exp(-z.y*95.)*pow(max(1.-z.x*2.1,0.),2.5)+exp(-z.x*95.)*pow(max(1.-z.y*2.1,0.),2.5);
    o=vec3(1.,.985,.99)*(x*.80+y*.34+exp(-r*r*620.)*1.6)+c.rgb*(exp(-r*9.)*.55+exp(-r*r*7.)*.10);o*=c.a*S(1.,.7,r);}
  else if(k.w<2.5){float a=S(1.,.94,r);o=c.rgb*a*(.55+.45*S(.55,.98,r))*c.a;}
  else if(k.w<3.5)o=c.rgb*(exp(-r*r*5.)-.0067)*c.a*step(r,1.);
  else{vec2 a=abs(q);float x=exp(-a.y*120.)*pow(max(1.-a.x,0.),2.2)+exp(-a.x*130.)*pow(max(1.-a.y*1.9,0.),3.)*.8,l=length(q*vec2(1.,2.1)); /* a light lying on the water: long across it, short up and down */
    o=vec3(1.,.985,.99)*(x*.80+exp(-r*r*520.)*.9+exp(-r*19.)*.60)+vec3(1.,.90,.95)*(exp(-l*6.)*.70+exp(-l*l*5.)*.16);o*=c.a*S(1.,.75,r);}
  if(k.w>4.5){vec4 O=vec4(0.);
    if(k.w<5.5){vec2 p=vec2(q.x,-q.y)*1.12-vec2(0.,.12);float R=.50,w=.205,Lg=.62,l=length(p),up=step(0.,p.y),sx=sign(p.x);float s0=mix((abs(p.x)-R)*sx,l-R,up)/w,e=mix(max(abs(p.x)-R,R-abs(p.x))-w,abs(l-R)-w,up),y=-p.y-Lg; /* a horseshoe magnet: its arch above, its two poles below */
      vec2 z=vec2(e+.045,y+.045);float d=mix(length(max(z,0.))+min(max(z.x,z.y),0.)-.045,e,up),aa=.0042/k.z*.5,al=S(aa,-aa,d);
      vec2 dir=mix(vec2(1.,0.),p/max(l,.001),up);if(up<.5)s0=(abs(p.x)-R)/w,dir.x=sx;vec3 n=vec3(dir*s0,0.);n.z=sqrt(max(1.-s0*s0,0.));n=normalize(n+vec3(0.,-S(-.10,.0,y)*.5,.05));
      float len=mix(R*1.5708-p.y,R*(1.5708-atan(p.y,abs(p.x)+1e-4)),up),tot=R*1.5708+Lg,on=S(0.,.10,c.y*(tot+.12)-min(len,tot)),front=exp(-pow((c.y*(tot+.12)-min(len,tot))*9.,2.))*step(c.y,.995); /* it is drawn by light, from the top down to its poles */
      float tip=S(-.012,.012,-p.y-(Lg-.25))*(1.-up),line=exp(-pow((-p.y-(Lg-.25))*60.,2.))*(1.-up);vec3 cc=mix(vec3(1.,.655,.815),vec3(.955,.940,1.),tip);
      float gone=c.z,ns=vn(q*9.+3.)*.65+vn(q*21.)*.35,ds=gone>0.?S(gone*1.25-.12,gone*1.25,ns):1.,ed=gone>0.?exp(-pow((ns-gone*1.25+.05)*16.,2.))*step(.001,gone):0.; /* and goes as glitter */
      O=pearl(n,cc,al*on*ds*c.a*.90);O.rgb+=vec3(1.,.97,1.)*al*c.a*(line*.35*on*ds+front*.9+ed*.8*on);O.rgb+=(1.-O.a)*vec3(1.,.80,.92)*exp(-max(d,0.)*6.)*.30*c.a*on*(1.-gone)*S(1.,.75,length(q));}
    else if(k.w<6.5){vec2 p=vec2(q.x,-q.y)*1.22;float h=hrt(p),aa=.0032/k.z,al=S(-aa*.3,aa,h);vec2 g=vec2(hrt(p+vec2(.02,0.))-h,hrt(p+vec2(0.,.02))-h)/.02;float ro=S(.0,.42,h);vec3 n=normalize(vec3(-g*(1.-ro)*1.35,.42+ro));
      O=pearl(n,mix(vec3(1.,.640,.800),vec3(.900,.800,1.),c.z),al*c.a*.88);O.rgb+=(1.-O.a)*vec3(1.,.82,.93)*(exp(min(h,0.)*5.5)*.34-.02)*c.a*S(1.,.72,length(q));O.rgb=max(O.rgb,0.);}
    else if(k.w<8.5){vec2 p=vec2(q.x,-q.y),A=p-vec2(-c.y,0.),B=p-vec2(c.y,0.);float la=length(A),lb=length(B),st=A.x/la-B.x/lb,ph=1./la-1./lb;vec2 e=vec2(.004,0.);vec2 A1=A+e,B1=B+e,A2=A+e.yx,B2=B+e.yx;float gr=length(vec2(A1.x/length(A1)-B1.x/length(B1)-st,A2.x/length(A2)-B2.x/length(B2)-st))/.004;
      float f=abs(fract(st*3.5+.5)-.5)/3.5/max(gr,.02),wd=.0052,lv=floor(st*3.5+.5),ln=step(.5,lv)*step(lv,6.5)*(exp(-pow(f/wd,2.))+.30*exp(-f/(wd*3.2))),run=.42+.58*pow(.5+.5*sin(log(la/lb)*3.4*1.+tt*2.6+floor(st*3.5+.5)*1.7),3.); /* the lines run from pole to pole, and light runs along them */
      O=vec4(vec3(1.,.93,.99)*ln*run*c.a*S(1.,.30,length(q))*S(.03,.12,min(la,lb))*step(p.y,.03+0.*la)*S(.03,-.05,p.y),0.);}
    else{float y=q.y,n=vn(vec2(q.x*4.2+tt*.055,y*9.-tt*.02))*.6+vn(vec2(q.x*9.-tt*.08,y*21.+tt*.03))*.4,b=exp(-pow((y-.690)*9.5,2.))*.62+exp(-pow((y-.960)*9.,2.))*.26+exp(-pow((y-.300)*5.,2.))*.16+.05;float al=clamp(b*S(.18,.86,n)*1.05,0.,.62)*c.a;O=vec4(vec3(.905,.865,.960)*al,al);} /* mist that drifts in front of everything */
    gl_FragColor=min(O,vec4(1.2));return;}
  gl_FragColor=vec4(clamp(o,0.,1.),1.);}

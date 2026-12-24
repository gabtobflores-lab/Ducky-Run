/* The Supernova, live, as one film. First the star, so close that its flames stand over us; then the whole system, and along the bottom of the picture a great living world, seas and forests and cities; then the
   star goes. Its cloud is drawn as fourteen torn shells of glowing threads, one inside another (threads.py makes the threads), so that it is as fine as the screen can show and turns with real depth: white-hot,
   then gold and ember, then crimson with a cold teal skin over a blue heart. The planets are taken one after another; and at last the fire comes over the edge of the living world and runs across it to our feet */
(() => { let G = null, D = null, M = null; const NS = 1500;
  const LIB = `precision highp float;uniform sampler2D fx,art;uniform float t;
float ss(float a,float b,float v){return smoothstep(a,b,v);}
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float cl(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(264.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}   /* ready-made cloud */
float rg(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(648.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}   /* and threads */
vec2 oct(vec3 u){u/=abs(u.x)+abs(u.y)+abs(u.z);vec2 p=u.z>=0.?u.xy:(1.-abs(u.yx))*vec2(u.x>=0.?1.:-1.,u.y>=0.?1.:-1.);return p*.5+.5;}   /* where a direction lies on the picture of the threads */
vec3 film(vec3 c){c=1.-exp(-max(c,vec3(0.))*1.22);float l=dot(c,vec3(.2126,.7152,.0722));c=mix(vec3(l),c,1.1);return clamp(mix(c,c*c*(3.-2.*c),.2),0.,1.);}   /* how the film answers to light */
`;
  const CAM = `precision highp float;const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
uniform vec4 cm,cq,tm,md; /* cm: screen shape, zoom for wide screens, height in pixels, parallax; cq: the recoil, eased, the kick, the push-in; tm: seconds since the blast, its radius, the clock, how much moves; md: size, brightness, smallest grain, share */
vec4 cam(vec3 P){vec3 v=P-C0;float z=dot(v,CF);vec2 c0=vec2(-.1385,.165),p=1.370*vec2(dot(v,CR),dot(v,CU))/max(z,.05);p=c0+(p-c0)/cq.z;p=(p-c0)/(1.+.34*cq.x)+mix(c0,vec2(-.012,.120),cq.y);vec2 u=vec2((p.x/cm.y+cm.w)/cm.x+.5,.5-p.y/cm.y);u=(u-vec2(.5,.62))*(1.+.04*cq.w)+vec2(.5,.62);return vec4(u.x*2.-1.,1.-u.y*2.,1.370*cm.z*(1.+.04*cq.w)/(max(z,.05)*(1.+.34*cq.x)*cm.y),z);}
`;
  /* the star itself */
  const ST = LIB + `uniform vec2 res;uniform float T;uniform vec4 st,wd; /* st: centre on screen, its radius (1: the screen's height), how close we are; wd: the world below, which hides it */
vec3 rot(vec3 v,vec3 k,float a){float c=cos(a);return v*c+cross(k,v)*sin(a)+k*dot(k,v)*(1.-c);}
vec3 gas(vec3 u){return texture2D(fx,oct(u)).rgb;}
/* a star: heat is one number, 0 .. 1, and the colour comes from it alone */
vec3 fire(float h){vec3 c=mix(vec3(.10,.006,.002),vec3(.72,.075,.010),ss(.0,.30,h));c=mix(c,vec3(1.9,.44,.05),ss(.24,.52,h));c=mix(c,vec3(3.0,1.42,.42),ss(.46,.74,h));return mix(c,vec3(5.2,3.9,2.6),ss(.70,1.02,h));}
vec4 star(vec2 p){vec2 o=p-st.xy;float r=length(o),R=st.z,cz=st.w,x=r/R,sw=ss(3.,8.6,T),a=atan(o.y,o.x);vec3 col=vec3(0.);float A=0.;
  float px=1.5/(res.y*R);
  if(x<1.+px){vec3 n=vec3(o/R,sqrt(max(0.,1.-x*x))),ax=normalize(vec3(.25,.95,.18)),u=rot(n,ax,t*.035+.8);
    vec2 m=n.xy/(.62+.38*n.z)*mix(1.,1.,cz)+vec2(t*.012,0.);
    /* the plasma flows: two copies of the picture, each carried along and faded out in turn */
    float ph=t*.16,f1=fract(ph),f2=fract(ph+.5),mx=abs(f1-.5)*2.;vec2 fl=(vec2(cl(m*1.6+2.),cl(m*1.6+7.3))-.5);vec3 F=vec3(fl,-dot(fl,n.xy))*.42;
    vec3 g1=gas(normalize(u+F*(f1-.5))),g2=gas(normalize(rot(u,vec3(0.,0.,1.),.0)+F*(f2-.5))),g=mix(g1,g2,mx);
    vec2 w=fl*.5;float d1=mix(rg(m*3.1+w+fl*(f1-.5)*.9),rg(m*3.1+w+fl*(f2-.5)*.9+.0),mx),d2=rg(m*8.3+w*2.+vec2(t*.02,1.7)),gr=mix(cl(m*15.+w*5.+t*.03),cl(m*15.+w*5.-t*.03+3.),.5),g3=cl(m*37.+w*9.+vec2(0.,t*.10));
    float big=cl(m*.62+vec2(3.1,t*.004)),mu=n.z;
    float h=.40+(big-.5)*.55+(g.b-.5)*.36+g.r*.62+g.g*.30+(d1-.42)*mix(.34,.62,cz)+(d2-.42)*mix(.12,.40,cz)+(gr-.5)*mix(.10,.42,cz)+(g3-.5)*.22*cz;
    float dk=ss(.60,.86,rg(m*.80+w*.8+vec2(4.1,.7)))*ss(.62,.40,big);h-=dk*.38;h=mix(h,.16+.10*d2+.10*gr,ss(.22,-.10,h));   /* dark ropes of cooler gas lying across it */
    h+=.20*sw+.10*sw*sin(T*T*.62-1.5708);h=mix(h,h*.62+.21,1.-cz);   /* from afar the eye takes in only the glare */
    h*=.60+.40*pow(mu,mix(.70,.45,cz));col=fire(h)*mix(1.10,.86,cz);
    float ri=pow(1.-mu,2.6);col+=vec3(2.6,.72,.13)*ri*mix(.9,1.15,cz)*(.55+.9*rg(vec2(a*3.2,t*.05+mu)));   /* its thin outer air, seen edge on */
    A=ss(1.+px,1.-px,x);col*=A;}
  float y=max(x-1.,0.),o1=ss(1.-px,1.+px,x);
  if(x<2.6&&o1>0.){vec2 q=vec2(a*R/max(R,.0001),y);float s1=rg(vec2(a*9.,y*5.-t*.10)),s2=cl(vec2(a*34.,y*14.-t*.45)),s3=vn(vec2(a*160.,t*.6));
    col+=o1*(vec3(3.4,1.05,.22)*exp(-y/(.006+.018*s2*s3*mix(.7,1.4,cz)))*1.1+vec3(1.9,.46,.09)*exp(-y/(.020+.055*s1*s1))*.55);   /* a fur of small flames */
    /* curtains of gas hanging on its field: threads torn upward and blown over, tall in a few places, low in the rest */
    if(cz>.02&&y<.55){float lean=(cl(vec2(a*1.1+3.,t*.01))-.5)*1.4,aa=a+y*lean+(cl(vec2(a*4.,y*5.-t*.06))-.5)*.10+(cl(vec2(a*13.+2.,y*13.-t*.12))-.5)*.030;
      float tall=ss(.46,.80,cl(vec2(aa*1.05+5.2,t*.006))),H=.030+.30*tall*tall*(.6+.8*vn(vec2(aa*9.,t*.12))),k=y/H;
      float th=pow(rg(vec2(aa*5.+y*1.5,y*2.4-t*.07)),2.)*1.4+pow(rg(vec2(aa*13.-y*3.,y*6.-t*.13)),2.4)*1.5,ar=1.-abs(2.*fract(aa*2.3)-1.);
      float body=exp(-k*k*1.6)*(.25+1.1*ss(.25,.75,cl(vec2(aa*7.,y*8.-t*.10))));
      col+=o1*cz*mix(vec3(1.5,.24,.035),vec3(3.6,1.55,.46),clamp(th*.6-k*.12,0.,1.))*(th*1.5+.10)*body*(.35+.65*tall)*1.25;}
    }
  /* the corona: fine streamers, and the air round it all alight */
  float r1=rg(vec2(a*1.9+.6,.6+y*.22-t*.010)),r2=rg(vec2(a*5.1,2.+y*.35-t*.016)),r3=vn(vec2(a*60.,y*1.2-t*.2));
  col+=o1*(vec3(1.30,.60,.22)*exp(-y*mix(7.,3.6,cz))*.55*(.45+1.1*r1)+vec3(1.,.50,.22)*exp(-y*mix(2.6,1.5,cz))*.26*(.25+1.5*r2*r1+.25*r3)+vec3(.80,.42,.24)*.055*exp(-y*.8));
  return vec4(col,A);}
void main(){vec2 p=(gl_FragCoord.xy-res*.5)/res.y;gl_FragColor=vec4(0.,0.,0.,1.);if(length(p-wd.xy)<wd.z)return;vec4 s=star(p);gl_FragColor=vec4(sqrt(1.-exp(-s.rgb*.62)),1.-s.a);}`;
  /* its cloud */
  const NB = LIB + `uniform vec2 res;uniform float tb,mv;uniform vec4 st,wd; /* st: centre, radius, how far round we are; tb: seconds since the blast */
vec3 rot(vec3 v,vec3 k,float a){float c=cos(a);return v*c+cross(k,v)*sin(a)+k*dot(k,v)*(1.-c);}
vec3 gas(vec3 u,float i){return texture2D(fx,oct(rot(u,normalize(vec3(sin(i*2.1),cos(i*3.7),sin(i*5.3+1.))),i*2.399+1.+tb*mv*(.016+.012*sin(i*7.))))).rgb;}   /* each layer turns at its own pace: the whole of it is always at work */
vec3 bb(float k){return mix(mix(vec3(.30,.030,.006),vec3(1.55,.36,.055),ss(.0,.42,k)),mix(vec3(2.3,1.20,.38),vec3(3.0,2.75,2.45),ss(.66,1.15,k)),ss(.36,.80,k));}   /* the colour of heat: from soot-red to white */
const vec3 EL=vec3(1.22,.86,.94); /* longer one way than the others, as real ones are */
void main(){vec2 p=(gl_FragCoord.xy-res*.5)/res.y;gl_FragColor=vec4(0.,0.,0.,1.);if(length(p-wd.xy)<wd.z)return;p-=st.xy;float R=st.z,yaw=st.w;float D=2.2;vec3 ro=vec3(0.,0.,D),rd=vec3(p,-D);
  float a0=.62;p=mat2(cos(a0),sin(a0),-sin(a0),cos(a0))*p;rd=vec3(p,-D);
  ro=rot(ro,vec3(1.,0.,0.),yaw);rd=rot(rd,vec3(1.,0.,0.),yaw);
  ro/=EL;rd=normalize(rd/EL);
  float b=dot(ro,rd),dm2=dot(ro,ro)-b*b,hot=exp(-tb*.42),late=ss(4.,9.,tb),fy=1.-ss(2.6,7.5,tb),q=sqrt(dm2)/R;
  vec3 col=vec3(0.),T=vec3(1.),un=normalize(ro-rd*b);
  const float N=6.;
  for(float k=0.;k<12.;k++){
    if(k==N){vec3 hh=normalize(un+rd*sqrt(max(0.,.30-q*q))/1.),gg=gas(hh,3.7),g2=gas(normalize(hh*1.+un*.4),8.2);float st=.35+1.5*gg.r*gg.b+.9*g2.g*g2.g+.35*gg.b;   /* half way: the heart, and the wind of fast particles that fills the inside with blue-white light */
      vec3 w=mix(vec3(.95,.97,1.15),vec3(.20,.36,1.15),ss(.0,.55,q));
      col+=T*(w*(exp(-q*q*11.)*.85+exp(-q*q*3.2)*.40)*st*mix(.5,1.,late)+vec3(1.6,1.15,.70)*exp(-q*q*7.)*2.4*hot+vec3(1.,.97,.92)*mix(.004,.0011,late)/(.0009+q*q));}
    float back=step(N,k),i=back>.5?2.*N-1.-k:k,f=1.-i/(N-1.);
    float rm=R*mix(.34,1.12,f),am=mix(.30,.42,f),c0=b*b-dot(ro,ro),ds=c0+rm*rm;if(ds<=0.)continue;float sg=back*2.-1.;ds=sqrt(ds);
    vec3 u=(ro+rd*(-b+sg*ds))/rm;vec3 g=gas(u,i);float vis=1.,r2=rm;
    for(int j=0;j<2;j++){r2=rm*(1.-am*(1.-g.b)-.10*(1.-g.r));float d2=c0+r2*r2;vis=ss(.004*rm*rm,.10*rm*rm,d2);if(d2<=0.)break;float t=-b+sg*sqrt(d2);if(t<0.){vis=0.;break;}u=(ro+rd*t)/r2;g=gas(u,i);}
    if(vis<=0.)continue;float cs=abs(dot(u,rd)),lm=vis/(.30+.70*cs);
    float web=g.r*g.r,hair=g.g*g.g,soft=ss(.35,.95,g.b),big=ss(.25,.70,gas(u.zxy,i+11.).b);   /* great voids, and great banks */
    vec3 c1=mix(vec3(1.40,.86,.36),vec3(1.32,.33,.085),ss(.15,.70,f+(g.b-.5)*.6));c1=mix(c1,vec3(.95,.10,.13),ss(.65,1.05,f+(.5-g.b)*.5)*.85);
    vec3 c2=mix(vec3(1.5,1.15,.75),vec3(1.35,.50,.22),f);float tl=late*ss(.45,.95,f)*ss(.62,.34,g.b);vec3 teal=vec3(.12,.70,.90);c1=mix(c1,teal,tl*.85);c2=mix(c2,vec3(.50,.95,1.10),tl*.85);
    float w=mix(1.,.62,back)*lm*(.10+1.25*big);
    vec3 e=c1*(web*1.3+pow(g.r,5.)*3.6)+c2*(hair*.55+pow(g.g,4.)*2.2)*(.3+.7*big)+c1*soft*soft*.13;e/=1.+late*.55*max(e.r,max(e.g,e.b))*(1.-back)*ss(.55,1.,f);   /* (the threads nearest us must not turn into white patches) */
    vec3 ab=(web*.34+soft*soft*.30+hair*.10)*lm*(.3+.9*big)*vec3(.80,1.,1.2);
    /* while it is young it is fire: white-hot within, its skin already cooling to dark, torn crust, and the heat shining out through every crack */
    float deep=1.-g.b,ck=pow(clamp(g.r*1.15+g.g*.35-.12,0.,1.),2.2),kh=clamp(1.18*(1.-f)+.62*(deep-.42)+.42*ck+.55*exp(-tb*1.3)-.10*tb*.35,0.,1.3);
    vec3 ef=bb(kh)*(.10+.9*kh*kh+1.5*ck*(.35+.65*kh))*(.55+.75*soft);vec3 af=(.10+.95*ss(.30,.85,g.b)*(.35+.65*f)+.30*g.r)*mix(.8,1.25,clamp(lm*.5,0.,1.))*vec3(.72,1.,1.35)*mix(.30,1.,ss(.15,2.2,tb));
    float fn=rg(u.xy*6.5+u.z*3.7+i*1.7),f3=rg(u.yz*15.+u.x*7.+i*2.3);fn=clamp(fn*.75+f3*.55-.12,0.,1.3);e*=mix(1.,.16+2.5*fn*fn,ss(3.,8.,tb));ab*=mix(1.,.45+1.1*fn,late);   /* as it thins it frays, finer and finer */
    e=mix(e*w*.30,ef*mix(.62,.40,back)*mix(1.,.75,f),fy);ab=mix(ab,af,fy);
    col+=T*e*mix(1.,vis,fy);T*=1.-clamp(ab*mix(1.,.5,back)*mix(1.,vis,fy),0.,.94);
  }
  col+=vec3(1.5,1.28,1.05)*(exp(-q*q*7.)*2.2*exp(-tb*1.1)+exp(-q*q*2.2)*.9*exp(-tb*2.));   /* at first nothing can hold its light back */
  gl_FragColor=vec4(sqrt(1.-exp(-col*.62)),dot(T,vec3(.333)));}`;
  /* the planets, each on a square of its own */
  const PV = `attribute vec2 a;uniform vec4 pc;uniform vec3 pe;varying vec2 o;void main(){o=a*pe.x;gl_Position=vec4((pc.xy+o*pc.z)*vec2(2./pc.w,2.),0.,1.);}`;
  const PP = LIB + `varying vec2 o;uniform vec4 pc,pl,pk,ps;uniform vec3 lt,pe; /* pc: centre, radius, screen shape; pl: where the star is as we see it, which planet; pk: heat, share, its tail's way; ps: the star, if it stands in front */
/* one planet. o: where on it (1: its edge), id: which, L: where the star is, as we see it; lt: its light; ht: how much the blast has done to it; px: a pixel */
vec4 ball(vec2 o,float id,vec3 L,vec3 lt,float ht,float px){float r=length(o);vec4 c=vec4(0.);
  vec3 ax=normalize(id<5.5&&id>4.5?vec3(.40,.88,.26):vec3(.16,.97,.20));   /* which way it is turned */
  if(r<1.+px){vec3 n=vec3(o,sqrt(max(0.,1.-r*r))),e1=normalize(cross(ax,vec3(0.,0.,1.))),e2=cross(e1,ax);float y=dot(n,ax),lo=atan(dot(n,e1),dot(n,e2))+t*.10+id*2.;vec3 u=vec3(cos(lo)*sqrt(max(0.,1.-y*y)),y,sin(lo)*sqrt(max(0.,1.-y*y))),g=texture2D(fx,oct(u.xzy)).rgb,b;vec2 m=vec2(lo*1.4,y*2.2)+id*3.;
    if(id<.5){float h=cl(m*2.);b=mix(vec3(.23,.19,.17),vec3(.58,.50,.44),h)*(.7+.6*g.b)*(.75+.5*rg(m*4.));}
    else if(id<1.5){float s=cl(vec2(lo*.6+y*y*1.2,y*3.)+g.rg*.35);b=mix(vec3(.78,.52,.26),vec3(1.,.88,.66),s);}
    else if(id<2.5){float l=cl(m*1.1+2.)*.65+cl(m*3.)*.35,w=g.b*.6+g.r*.6;b=mix(vec3(.015,.075,.23),mix(vec3(.06,.17,.05),vec3(.32,.25,.12),cl(m*1.7)),ss(.50,.53,l));b=mix(b,vec3(.95),ss(.42,.80,w)*.9);b=mix(b,vec3(.95),ss(.86,.93,abs(y)));}
    else if(id<3.5){float l=cl(m*1.3)*.6+g.b*.5;b=mix(vec3(.30,.095,.045),vec3(.86,.40,.18),ss(.25,.80,l));b*=.8+.45*rg(m*3.);b=mix(b,vec3(.95,.92,.90),ss(.90,.95,abs(y)+.05*g.r));}
    else if(id<4.5){float q=y+.030*(g.b-.5)+.016*sin(lo*7.+g.b*5.)*(1.-y*y),k=vn(vec2(q*11.,3.))*.55+vn(vec2(q*27.,7.))*.45,tb=rg(vec2(lo*2.4,q*9.)+g.rg*.5);b=mix(vec3(.50,.27,.15),vec3(.98,.88,.74),ss(.25,.72,k+(tb-.4)*.35));b=mix(b,vec3(.70,.36,.18),ss(.11,.05,abs(q-.17))*.75);b=mix(b,vec3(.62,.30,.16),ss(.09,.04,abs(q+.20))*.8);b*=.82+.40*tb;   /* belts and zones, torn along their edges */
      vec2 e=vec2((fract((lo-3.2)/6.2832+.5)-.5)*6.2832*.72,(y+.36)*2.0);float d=length(e);b=mix(b,mix(vec3(.86,.34,.16),vec3(.98,.80,.64),ss(.20,.34,d)),ss(.42,.26,d)*.95);b=mix(b,b*vec3(.62,.60,.62),ss(.72,.98,abs(y)));}
    else if(id<5.5){float q=y+.012*(g.b-.5),k=vn(vec2(q*10.,5.))*.6+vn(vec2(q*25.,2.))*.4;b=mix(vec3(.72,.52,.30),vec3(1.,.88,.64),k);b*=.90+.2*g.b;}
    else if(id<6.5)b=mix(vec3(.30,.70,.80),vec3(.62,.93,.98),ss(-.6,.9,y+.2*g.b));
    else{float k=cl(vec2(lo*.7,y*4.)+g.rg*.4);b=mix(vec3(.05,.15,.62),vec3(.16,.40,1.),k);b=mix(b,vec3(.85,.93,1.),ss(.70,.86,rg(vec2(lo*1.3,y*7.)))*.55);}
    float d=dot(n,L),gas=ss(3.5,3.6,id)+ss(1.6,.6,abs(id-1.5)),day=mix(ss(-.02,.40,d),ss(-.16,.85,d),gas*.8)*(.35+.65*max(d,0.)+.25*gas),fr=pow(1.-n.z,mix(3.,2.2,gas));
    if(id>4.5&&id<5.5){float h=dot(n,ax),sh=0.;vec3 p=n;float k=-dot(p,ax)/max(abs(dot(L,ax)),.02)*sign(dot(L,ax));vec3 hit=p+L*k;float rr=length(hit);if(k>0.&&rr>1.3&&rr<2.25)day*=1.-.62*ss(1.3,1.36,rr)*ss(2.25,2.18,rr);}   /* its rings' shadow lies across it */
    vec3 air=id<.5?vec3(.0):id<1.5?vec3(1.,.80,.50):id<2.5?vec3(.25,.55,1.3):id<3.5?vec3(1.,.55,.35):id<4.5?vec3(1.,.80,.60):id<5.5?vec3(1.,.86,.62):id<6.5?vec3(.55,.95,1.1):vec3(.28,.50,1.4);
    c.rgb=b*(lt*day*2.2+vec3(.012,.014,.022))+air*lt*fr*ss(-.35,.65,d)*1.1;
    if(ht>0.){float cr=rg(m*2.3+g.rg*.6),c2=rg(m*5.1+4.),mo=ss(.44,.86,cr*.8+max(d,0.)*.42+.12*ht)+.6*ss(.55,.9,c2)*max(d,0.);vec3 lv=mix(vec3(.7,.07,.02),vec3(2.2,.72,.14),ss(.1,.7,mo));lv=mix(lv,vec3(3.2,2.0,.95),ss(.75,1.3,mo));c.rgb=mix(c.rgb,b*.16*(.3+d)+lv*(.10+mo)+vec3(1.9,.65,.18)*fr*ss(-.4,.5,d),ht);}
    float bk=ss(.15,-.55,L.z);c.rgb+=lt*bk*((id<.5?vec3(.9,.62,.40):air)*(.75*exp(-(1.-r)*16.)+.20*exp(-(1.-r)*4.5))+b*.045);   /* in front of the star: its air alight all round the edge */
    c.a=ss(1.+px,1.-px,r);c.rgb*=c.a;}
  float ay=max(r-1.,0.);if(id>1.5)c.rgb+=(1.-c.a)*lt*(id<2.5?vec3(.25,.55,1.3):id>5.5?vec3(.35,.6,1.2):vec3(.8,.6,.45))*exp(-ay*22.)*.30*ss(-.5,.7,dot(o,L.xy)/max(r,.001));
  if(id>4.5&&id<5.5){float s=sign(ax.z),dn=ax.z;vec3 h=vec3(o,-dot(o,ax.xy)/dn);float q=length(h),bh=step(h.z,0.)*step(r,1.);if(q>1.24&&q<2.30&&bh<.5){float k=vn(vec2(q*34.,1.))*.5+vn(vec2(q*88.,5.))*.3+vn(vec2(q*190.,9.))*.2,a=ss(1.24,1.32,q)*ss(2.30,2.24,q)*mix(.45,1.,ss(1.45,1.55,q))*(1.-.92*ss(.045,.020,abs(q-1.97)))*(.60+.40*k);
      float al=dot(h,L),w=length(h-L*al),sh=1.-.93*ss(1.04,.94,w)*step(al,0.);vec3 rc=mix(vec3(.42,.31,.21),vec3(1.05,.88,.66),k)*lt*sh*1.7;rc+=ht*vec3(1.6,.5,.12)*k*.8;c.rgb=mix(c.rgb,rc,a);c.a=mix(c.a,1.,a);}}
  return c;}
void main(){vec4 c=ball(o,pl.w,pl.xyz,lt,pk.x,pe.y);
  if(pk.x>.01){float s=dot(o,pk.zw),w=abs(o.x*pk.w-o.y*pk.z),k=w/(1.02+.10*max(s,0.)),fl=cl(vec2(s*.8-t*4.5,w*2.2*sign(o.x*pk.w-o.y*pk.z)+pl.w*3.))*1.3-.15,m=exp(-k*k*1.7)*ss(.2,1.3,s)*exp(-max(s,0.)*.42)*ss(.20,.75,fl+.3*exp(-s*.8));c.rgb+=(1.-c.a)*mix(vec3(1.5,.42,.09),vec3(2.4,1.7,1.),exp(-k*k*3.)*exp(-max(s,0.)*.4))*m*pk.x;}   /* what the blast tears off it streams away behind */
  float h=ps.w>.5?ss(.985,1.01,length(pc.xy+o*pc.z-ps.xy)/ps.z):1.;vec2 e=abs(o)/pe.x;h*=ss(1.,.86,max(e.x,e.y))*pk.y;gl_FragColor=vec4(film(c.rgb),c.a)*h;}`;
  const VS_ = CAM + `attribute vec3 d;attribute vec4 q;attribute vec2 e;varying vec4 vc;varying vec2 ve; /* a shard: which way, (speed, when it leaves, its own number, size), and which corner of its streak this is */
void main(){float T=tm.x-q.y,L=1.5+2.*q.z,u=clamp(T/L,0.,1.),dr=1.-exp(-1.15*max(T,0.)),d0=1.-exp(-1.15*max(T-.035-.02*q.z,0.));vec4 a=cam(d*q.x*d0),b=cam(d*q.x*dr);float asp=cm.x;vec2 n=(b.xy-a.xy)*vec2(asp,1.);float l=length(n);n=l>1e-5?n/l:vec2(1.,0.);
  float w=max(q.w*b.z,1.15)/cm.z;vec2 P=mix(a.xy,b.xy,e.x)+(vec2(-n.y,n.x)*e.y+n*(e.x*2.-1.))*w*vec2(1./asp,1.)*2.;gl_Position=vec4(P,0.,1.);if(T<=0.||u>=1.||b.w<.6||a.w<.6)gl_Position=vec4(9.);
  float h=1.-u;vec3 c=mix(vec3(1.2,.30,.08),mix(vec3(1.3,.80,.36),vec3(.85,.96,1.2),smoothstep(.62,.95,h)),smoothstep(.25,.62,h));vc=vec4(c*min(u*14.,1.)*pow(h,1.4)*md.y*min(q.w*b.z/1.15,1.),1.);ve=vec2(e.x,e.y);}`;
  const FS_ = `precision mediump float;varying vec4 vc;varying vec2 ve;void main(){float k=1.-ve.y*ve.y;vec3 c=vc.rgb*k*k*(.10+.90*ve.x*ve.x*ve.x);gl_FragColor=vec4(1.-exp(-c),0.);}`;
  const QV = 'attribute vec2 a;varying vec2 u;void main(){u=a*.5+.5;gl_Position=vec4(a,0.,1.);}';
  const FD = `precision highp float;varying vec2 u;uniform sampler2D x;uniform vec2 st;void main(){gl_FragColor=.25*(texture2D(x,u+st)+texture2D(x,u-st)+texture2D(x,u+vec2(st.x,-st.y))+texture2D(x,u-vec2(st.x,-st.y)));}`;
  const FB = `precision highp float;varying vec2 u;uniform sampler2D x;uniform vec2 st;void main(){vec4 c=texture2D(x,u)*.1964;c+=(texture2D(x,u+st*1.41)+texture2D(x,u-st*1.41))*.2969;c+=(texture2D(x,u+st*3.29)+texture2D(x,u-st*3.29))*.0945;c+=(texture2D(x,u+st*5.18)+texture2D(x,u-st*5.18))*.0104;gl_FragColor=c;}`;
  /* the picture: the dust and the night (drawn on their own, over a few frames when all is calm), the star or its cloud over them, the shock, the flash, the ember it leaves behind, and the world below */
  const FM_ = LIB + `uniform sampler2D pa,pb,va,ba,wx;uniform vec4 cm,cq,tm,mx,fl,ra,rb,sc;uniform float sx0;varying vec2 u; /* va, ba: the star or its cloud, and the glow of it; ra, rb: where the camera was when each picture of the sky was made; sc: how near we are, now and then (sky a, sky b); mx: blend of the two skies, -, is there a cloud, -; fl: flash, dark, seconds since (or until) the blast, -; sx0: where the star stands, across the picture */
const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
float h12(vec2 p){vec3 p3=fract(vec3(p.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
vec2 at(vec2 p,vec4 s,float k){vec2 c0=vec2(-.1385,.165),q=(p-c0)*k/(1.+.34*s.x)+mix(c0,vec2(-.012,.120),s.y),v=vec2((q.x/cm.y+s.w)/cm.x+.5,.5-q.y/cm.y);v=(v-vec2(.5,.62))*(1.+.04*s.z)+vec2(.5,.62);return vec2(v.x,1.-v.y);}   /* that spot of the scene in a picture made a moment ago */
vec3 dec(vec3 c){return -log(1.-min(c*c,vec3(.9985)))/.62;}
float st(vec2 p,vec2 c,float z){vec2 o=(p-c)/z;float q=dot(o,o);if(q>.0484)return 0.;vec2 a=o*.866,b=o*.5;return exp(-q*30000.)*5.+exp(-sqrt(q)*230.)*.8+.7*(exp(-abs(a.x+b.y)*620.-abs(a.y-b.x)*52.)+exp(-abs(o.y)*620.-abs(o.x)*52.)+exp(-abs(b.y-a.x)*620.-abs(a.y+b.x)*52.));}   /* a near star, with the six points a great telescope gives it */
/* the world we stand off, all through the film */
float hg(vec2 g){float a=rg(g*1.7+1.7),b=rg(g*4.3+.6);return cl(g*1.3)*.42+a*.46+b*.26+cl(g*9.7+5.)*.17+rg(g*13.+2.)*.09;}
vec2 mp(vec3 v){vec2 p=vec2(v.x,-v.y)/(1.+v.z)/1.24+.5;return 1.-abs(1.-abs(p));}   /* where a place lies on the picture of its surface */
vec2 wc(float T){float k=clamp((T-2.5)/3.0,0.,1.);k=1.-pow(1.-k,3.);float z=max(T-5.5,0.);return vec2(-.115,mix(-.72,-.196,k)+.0010*z-.78);}
/* the world we stand off, all through the film: alive, green and blue under its clouds, its cities lit where the evening falls; then the light of the blast; then the fire, that comes over the edge and runs across it to our feet; then what is left */
vec3 world(vec3 col,vec2 q,float T,float bl,float sx){float tb=T-9.4,R=.78;vec2 d=q-wc(T);float an=atan(d.x,d.y),r=length(d);if(r>R*1.24)return col;
  float bt=tb-4.75,al=1.-ss(.0,1.7,bt),late=ss(6.,12.,tb),fl=tb>0.?exp(-tb*1.5)*1.6+exp(-tb*.22)*1.25:0.,sw=ss(3.4,8.8,T)*(1.-ss(8.6,9.3,T)),dk=ss(8.55,9.25,T)*(1.-step(0.,tb));
  float Rk=R*(1.+(1.-al)*(.0052*(cl(vec2(an*21.,2.))-.5)+.0024*(cl(vec2(an*67.,4.))-.5)));
  vec3 sun=mix(vec3(1.25,1.05,.82),vec3(1.45,.80,.42),sw)*(1.-.93*dk);if(tb>0.)sun=mix(vec3(1.12,.62,.40),vec3(.62,.60,1.25),late*.75);
  vec3 sky=mix(sun,vec3(1.),0.)+vec3(1.5,1.35,1.15)*(tb>0.?exp(-tb*.8)*1.8:0.);float x0=q.x-sx,away=.18+.95*exp(-x0*x0/.12),o=r-Rk;
  /* its air: a thin blue skin while it lives, torn away and red when it burns */
  float lm=.30+.85*away;vec3 air=mix(sky*vec3(.95,.52,.34),mix(vec3(.16,.48,1.25),vec3(.55,.80,1.2),.25*away)*(.35+.65*dot(sun,vec3(.33)))+sky*.30*fl,al);
  col+=air*(exp(-max(o,0.)*mix(95.,150.,al))*mix(.34,1.05,al)+exp(-max(o,0.)*mix(24.,34.,al))*mix(.10,.34,al)+al*exp(-max(o,0.)*11.)*.06)*lm*(1.+.9*bl)*step(-.003,o);
  if(al<1.&&o>0.){float sk=cl(vec2(an*10.-t*.012,o*13.-t*.05))*.7+cl(vec2(an*27.+t*.02,o*30.-t*.09))*.4;col=mix(col,sky*vec3(.30,.20,.22)*lm+vec3(.10,.028,.008)*lm,(1.-al)*.80*exp(-o*(30.+70.*(1.-sk)))*ss(.25,.75,sk+.4*exp(-o*60.)));}   /* and rises off it in rags */
  if(bt>-.6&&bt<3.&&o>0.){float w=exp(-pow((bt-.5)/.7,2.)),fy=o/(.030+.050*cl(vec2(an*9.,t*.3)));float n1=cl(vec2(an*16.,o*9.-t*1.2))*.6+rg(vec2(an*31.,o*20.-t*1.9))*.6;col+=mix(vec3(1.4,.30,.05),vec3(2.4,1.5,.75),n1*n1)*w*exp(-fy*1.3)*ss(.35,.8,n1)*2.2;}   /* the fire stands up over the edge as it comes */
  if(o<.003){vec3 n=vec3(d/Rk,0.);n.z=sqrt(max(0.,1.-dot(n.xy,n.xy)));float ph=.98+(T-9.4)*.010+.05,cp=cos(ph),sp=sin(ph);vec3 v=vec3(n.x,n.y*cp-n.z*sp,n.y*sp+n.z*cp);vec2 g0=vec2(atan(v.x,v.z),v.y)*3.1,g=g0+(vec2(cl(g0*.8+1.),cl(g0*.8+4.))-.5)*.35;
    float s=1.-n.y,F=max(bt,0.)*.36,fn=(cl(g*1.3+2.)-.5)*.10+(rg(g*3.7)-.5)*.05,fr=F-s*1.25-.02+fn*ss(0.,.3,bt),bu=bt>0.?ss(-.006,.030,fr):0.;   /* how far the fire has come */
    vec3 L=normalize(vec3(-.10-q.x*.55,.80,-.36-.24*al)),w=vec3(0.),live=vec3(0.),dead=vec3(0.);float up=ss(.90,1.,n.y+.03),fre=pow(1.-n.z,5.);
    if(bu<1.){vec3 vc=v;float cr0=T*.0016;vc.xz=mat2(cos(cr0),sin(cr0),-sin(cr0),cos(cr0))*vc.xz;vec2 a0=mp(v),a1=mp(vc);vec4 S0=texture2D(wx,a0),C=texture2D(wx,a1);float E0=S0.b,isl=ss(.496,.504,E0),thk=C.r,shd=texture2D(wx,a1-vec2(-.0015,.0075)).r;   /* its ground, and its weather, that drifts across it (weather.py) */
      float r1=rg(g*6.1+2.),r2=rg(g*17.+5.),dy=E0-texture2D(wx,a0-vec2(0.,.0022)).b,veg=cl(g*4.7+7.)*.6+cl(g*1.6+2.)*.6;
      vec3 gr=mix(vec3(.020,.036,.014),vec3(.075,.078,.038),ss(.35,.75,veg));gr=mix(gr,vec3(.215,.150,.090),ss(.52,.80,cl(g*1.3+9.)+(r1-.4)*.2)*.85);gr*=.62+.55*r1+.35*r2;gr*=clamp(1.-dy*26.,.35,1.8);gr=mix(gr,vec3(.55,.58,.62),ss(.72,.86,E0+(r1-.4)*.2));
      vec3 sea=mix(vec3(.0025,.0125,.040),vec3(.010,.055,.085),ss(.462,.500,E0)*ss(.2,.7,r1));vec3 alb=mix(sea,gr,isl);
      float day=ss(.60,.985,n.y);vec3 li=sky*(.28+.72*away)*(.03+1.05*day)*mix(vec3(1.25,.74,.46),vec3(1.),ss(.10,.75,day));   /* the day, and the warm low light where it ends */
      live=alb*li*2.7*(1.-.72*shd*(1.-thk))+sea*vec3(.10,.22,.42)*(.2+day)*(1.-isl);
      /* the star on the water: a road of light, broken by the waves, cut by the clouds */
      float gx=x0/(.035+.42*(1.-n.y)+.02*r2),wv=cl(g*17.+t*.03)*.55+cl(g*43.-t*.05)*.55;live+=sky*(1.-isl)*(1.-.85*shd)*(exp(-gx*gx*1.2)*(pow(wv,3.)*1.7+.16)+exp(-gx*gx*.18)*.035)*(.10+.90*up)*day*1.5;
      /* the clouds: white on the star's side, blue in the shade of each other */
      float gg=clamp(C.g*1.06+(r2-.42)*.16,0.,1.2),al0=clamp(thk*1.12+(r2-.42)*.35*thk*(1.-thk),0.,1.);vec3 cw=mix(vec3(.055,.090,.170),vec3(.98,.965,.95),gg*gg*.55+gg*.45)*(li*1.28+vec3(.006,.010,.022));live=mix(live,cw,al0);
      /* and in the evening half, lights: whole coasts of them */
      float nt=ss(.55,.12,day),dn=ss(.36,.62,cl(g*2.4+11.))*ss(.66,.52,E0)*isl,ct=pow(rg(g*7.3+4.),3.)*1.0+pow(rg(g*17.+1.),4.)*1.2;float pt=0.;vec2 ci=mat2(.83,.56,-.56,.83)*g*95.;for(int i=0;i<3;i++){vec2 c=floor(ci),o=fract(ci)-.5-(vec2(hs(c+1.3),hs(c+8.1))-.5)*.75;float z=hs(c+4.);pt+=step(.45,z)*ss(.05+.16*z*z,.0,length(o))*(.5+1.6*z*z*z);ci=mat2(.62,.78,-.78,.62)*ci*1.71+7.;}
      ct=ct*.55+pt*(.35+1.9*ct);live+=vec3(1.5,.80,.30)*ct*dn*nt*(1.-al0*.88)*1.9*(1.-.75*min(fl,1.));
      float hz=1.-exp(-.062/max(n.z,.05));live=live*(1.-hz*.85)+air*vec3(.62,.86,1.05)*(.10+.95*day)*hz*mix(1.,.7,fl*.4)*al;live*=1.+.5*bl;}   /* the air between: thin overhead, deep blue towards the edge */
    if(bu>0.){float h0=hg(g),hx=hg(g+vec2(.016,0.)),hy=hg(g+vec2(0.,.016));float E1=texture2D(wx,mp(v)).b,hi=ss(.485,.515,E1),f1=rg(g*23.)-rg(g*23.+vec2(.02,.13)),f2=cl(g*51.)-cl(g*51.+vec2(.03,.16)),sh1=ss(.485,.515,texture2D(wx,mp(v)-vec2(0.,.006)).b);vec3 b=normalize(n+vec3(h0-hx,h0-hy,0.)*vec3(3.0,3.8,0.)*mix(.55,1.15,hi)+vec3(0.,(f1*.55+f2*.40)*mix(.45,1.,hi)+(sh1-hi)*-.55,0.));float gz=dot(b,normalize(vec3(-.10-q.x*.5,.86,-.50))),lit=max(gz,0.),wh=ss(.42,.66,cl(g*.7+2.)),cr=rg(g*1.05+.9),c2=rg(g*2.9+4.),c3=rg(g*7.1+2.),ho=clamp(pow(ss(.56,.90,cr),2.6)+(.85*pow(ss(.58,.92,c2),2.8)+.50*pow(ss(.60,.94,c3),2.8))*(.25+.75*wh),0.,1.2)*mix(1.25,.75,hi);
      vec3 skd=mix(vec3(1.10,.42,.24),vec3(.62,.60,1.25),late*.75);float aw=exp(-pow((q.x+.03)/.30,2.));
      dead=mix(vec3(.045,.034,.034),vec3(.46,.34,.30),ss(.42,1.02,h0+(hi-.5)*.22)*(.72+.56*rg(g*37.+3.)))*(skd*3.6*pow(lit,1.5)*(.38+.95*aw)*(1.+.6*bl)*mix(.60,1.,up)+vec3(.060,.052,.088)*(.6+.8*b.y));
      float ag=max(fr,0.)/.36,fresh=exp(-ag*1.15),ht=.30+.70*exp(-max(tb-6.,0.)*.13);dead=dead*(1.-.75*ho)+(vec3(1.05,.15,.022)*ho+vec3(1.5,.80,.30)*ho*ho*ho)*ht*(.80+.20*sin(tb*1.3+g.x*3.))*mix(.20,1.,ss(.10,.75,n.y))*1.15;
      float em=h0*.6+c2*.5+c3*.35;dead+=(vec3(1.9,.42,.06)*ss(.55,1.05,em+fresh*.35)+vec3(2.6,1.5,.6)*ss(.85,1.2,em+fresh*.30))*fresh*.80;   /* where it has just passed, everything still burns */
      dead+=skd*fre*.75*(.25+.95*aw)*(1.+bl);float hd=1.-exp(-.055/max(n.z,.06));dead=mix(dead,(skd*vec3(.34,.24,.26)+vec3(.30,.085,.02)*ht*.6)*(.30+1.*aw)*(.75+.5*cl(vec2(g0.x*2.-t*.02,n.y*16.))),hd*.80);}   /* smoke lies over it, thicker towards the edge, lit by the cloud beyond */
    w=mix(live,dead,bu);
    if(bt>0.&&bt<2.6){float f1=cl(vec2(g.x*5.,g.y*5.)+vec2(0.,t*.5)),f2=rg(g*11.-vec2(0.,t*.9)),e=fr/.030;w+=(vec3(3.2,2.1,1.1)*exp(-e*e*2.2)+vec3(2.6,.80,.14)*exp(-abs(e)*.55)*(.3+1.5*f1*f2)*step(0.,e)+vec3(1.6,.42,.08)*exp(-abs(e)*.42)*step(e,0.)*.55*f1)*ss(0.,.15,bt);}   /* the front itself */
    col=mix(col,w,ss(.0010,-.0014,o)*ss(2.5,2.7,T));}
  return col;}
void main(){vec2 uv=(vec2(u.x,1.-u.y)-vec2(.5,.62))/(1.+.04*cq.w)+vec2(.5,.62);float tb=fl.z,on=step(0.,tb);float T=tb+9.4;vec2 q0=vec2((uv.x-.5)*cm.x,.5-uv.y);bool hid=mx.w>.5&&T>2.7&&length(q0-wc(T))<.774;   /* the ground covers this spot: nothing behind it need be drawn */
  vec2 p=vec2((uv.x-.5)*cm.x-cm.w,.5-uv.y)*cm.y,c0=vec2(-.1385,.165);p=c0+(p-mix(c0,vec2(-.012,.120),cq.y))*(1.+.34*cq.x);float rk=0.,wd=1.,qs=9.;vec2 ps=p;if(on>0.&&tb<6.6&&tm.w>.5){float Rk=tm.y*1.10+15.*pow(clamp((tb-.5)/5.35,0.,1.),2.2),k0=length(C0)*sc.x,im=min(Rk/k0,.999);rk=im/sqrt(1.-im*im)*k0*.985;wd=.010+.013*rk/4.;vec2 pk=c0+(p-c0)*cq.z;vec3 rq=normalize(CF*1.370+CR*pk.x+CU*pk.y);qs=(length((C0-rq*dot(C0,rq))*sc.x)-rk)/wd;ps-=normalize(p-c0+1e-4)*(.004+.010*min(rk/4.,1.))*exp(-qs*qs*.10)*sign(qs)*(1.-exp(-qs*qs*.8))*smoothstep(.15,.9,tb)*exp(-tb*.18);}   /* where the shock is by now; what lies behind it is seen bent */
  vec4 b=mix(texture2D(pa,at(ps,ra,sc.x/sc.y)),texture2D(pb,at(ps,rb,sc.x/sc.z)),mx.x);vec3 col=-log(1.-min(b.rgb*b.rgb,vec3(.9985)))/.62;p=c0+(p-c0)*cq.z;
  vec3 rd=normalize(CF*1.370+CR*p.x+CU*p.y),np=(C0-rd*dot(C0,rd))*sc.x;float dm=length(np);vec2 sd=vec2(dot(np,CR),dot(np,CU));float sa=atan(sd.y,sd.x);
  float beam=0.,blink=0.,cl=1.;if(mx.z>.5){vec4 V=texture2D(va,u);vec3 g=dec(V.rgb),hz=dec(texture2D(ba,u).rgb);
    if(tb>7.){float k=smoothstep(7.5,10.5,tb),an=tb*(tm.w>.5?2.1:.25);vec3 ax=vec3(.30,.93,.21),bu=normalize(cross(ax,vec3(0.,0.,1.))),bv=cross(ax,bu),bd=ax*.42+(bu*cos(an)+bv*sin(an))*.907;vec2 b2=vec2(dot(bd,CR),dot(bd,CU));float l=max(length(b2),.02),al=dot(sd,b2/l),ac=abs(sd.x*b2.y-sd.y*b2.x)/l,wd=.030+.085*abs(al),bz=-dot(bd,CF)*sign(al);   /* what is left of the star turns, and its two beams sweep the cloud like a lighthouse */
      beam=exp(-pow(ac/wd,2.))*exp(-abs(al)*.30/l)*smoothstep(.0,.10,abs(al))*k*(.68+.32*bz)*(.7+.3*l);blink=pow(abs(dot(bd,CF)),6.)*k;for(int i=0;i<2;i++){float e0=tb-8.6-float(i)*1.9,n0=floor(e0/3.8),ag=e0-n0*3.8;if(e0<0.||hid)continue;float sp1=.75+.42*sin(sd.x*1.9+n0*3.1+1.4*sin(sd.y*1.3+n0*2.))+.30*sin(sd.y*2.7-n0*1.7+1.1*sin(sd.x*2.2+n0)),ro1=ag*1.55*(.72+.40*sp1),dd1=dm-ro1,ec=(.7*exp(-pow(dd1/.17,2.))+.36*exp(min(dd1,0.)*2.2)*smoothstep(.16,-.22,dd1))*exp(-ag*.55)*smoothstep(.12,.75,dm);float lm=dot(g,vec3(.3,.5,.2));g*=1.+2.4*ec/(1.+2.6*lm);g+=vec3(.30,.55,1.)*ec*.10*lm/(1.+lm);}   /* echoes of light: every few seconds a ring of it runs out through the gas, lighting each layer as it gets there */
      g*=1.+.55*beam;g+=vec3(.42,.66,1.16)*beam*(.03+.12*exp(-abs(al)*.8));}
    g+=hz*.46;if(on>0.)g+=vec3(5.,4.2,3.2)*exp(-dm*dm/(.10+tm.y*tm.y*.05))*exp(-tb*1.4)*2.;   /* the glow it gives the air (and the lens), and the fire at its heart */
    float fade=mix(1.,.46,smoothstep(.46,.80,uv.y)*smoothstep(3.,6.5,tb))*mix(1.,.52,smoothstep(.17,.02,uv.y)*smoothstep(1.5,4.,tb));cl=mix(1.,V.a,b.a);col=col*cl+g*fade*b.a;}
  if(on>0.&&tm.w>.5&&abs(tb-5.95)<1.3){float e1=(tb-5.85)/(tb<5.85?.16:.42),ew=length((uv-vec2(.36,.34))*vec2(min(cm.x,1.),1.));col+=vec3(.30,.52,1.05)*exp(-e1*e1)*(.035+.30*smoothstep(.10,.75,ew-.55*(tb-5.85)))*(.75+.5*vn(vec2(sa*7.,tb*1.5)));}   /* and there it goes, past us on every side, as the ground shakes */
  if(on>0.&&tb<6.6&&tm.w>.5){float q=qs,br=.05+1.5*smoothstep(.36,.80,vn(vec2(sin(sa)*1.7+4.3,cos(sa)*1.7+tb*.22)))*(.25+1.4*vn(vec2(sin(sa)*9.+4.,cos(sa)*9.-tb*.4))),e=smoothstep(.15,.9,tb)*exp(-tb*.20)*smoothstep(6.6,5.4,tb);   /* the shock: a thin shell of light that runs on through the dark, and at last over us */
    col+=vec3(.42,.68,1.25)*(exp(-q*q)*.80+exp(-max(-q,0.)*.075)*step(q,0.)*.11+exp(-max(q,0.)*.5)*step(0.,q)*.05)*br*e;}
  if((on>0.||fl.y>0.)&&!hid){float sx=abs(sd.x),sy=abs(sd.y),be=on>0.?(1.+.22*sin(tb*5.2)*smoothstep(3.,5.,tb))*(1.+4.5*exp(-tb*.9))*(1.+1.3*blink):.9*fl.y,sk=vn(vec2(sa*9.,3.))*.6+vn(vec2(sa*23.,9.))*.4;
    float fl0=on>0.?smoothstep(3.,6.5,tb):1.;be*=mix(1.,.55+.45*cl,smoothstep(.6,2.,tb));col+=vec3(.80,.90,1.)*(exp(-dm*38.)*3.+exp(-dm*(11.-4.5*sk)/(.6+.4*be))*.40*be*fl0+fl0*on*.07/(.10+dm*dm*2.))+vec3(.55,.74,1.)*(exp(-sy*58.)*exp(-sx*1.5)+.35*exp(-sx*80.)*exp(-sy*3.2))*.55*be+vec3(1.,.80,.72)*on*exp(-sy*30.)*exp(-sx*.75)*.95*smoothstep(.1,.6,tb)*exp(-tb*.55);}
  if(on>0.&&tb>2.&&!hid){float k0=smoothstep(3.,8.,tb);float g0=1.+tb*.012;col+=(st(p,vec2(0.0604,-0.4762)*g0,0.758)*vec3(1.20,0.85,0.65)*(.8+.2*sin(tb*1.7+0.0))+st(p,vec2(-0.1099,0.3094)*g0,0.484)*vec3(1.20,0.85,0.65)*(.8+.2*sin(tb*1.7+2.4))+st(p,vec2(0.1600,0.0540)*g0,0.701)*vec3(0.50,0.68,1.25)*(.8+.2*sin(tb*1.7+4.8))+st(p,vec2(0.0056,0.4417)*g0,0.741)*vec3(0.50,0.68,1.25)*(.8+.2*sin(tb*1.7+7.2))+st(p,vec2(-0.2752,0.1452)*g0,0.364)*vec3(0.50,0.68,1.25)*(.8+.2*sin(tb*1.7+9.6))+st(p,vec2(-0.2433,0.4112)*g0,0.416)*vec3(1.20,0.85,0.65)*(.8+.2*sin(tb*1.7+12.0))+st(p,vec2(0.1016,0.2864)*g0,0.386)*vec3(0.50,0.68,1.25)*(.8+.2*sin(tb*1.7+14.4)))*k0*(.15+.85*cl);}   /* a few near stars, with the six points a great telescope gives them */
  if(mx.w>.5&&T>2.5){col=world(col,q0,T,blink,sx0);float dp=.78-length(q0-wc(T));if(dp>0.&&mx.z>.5)col+=dec(texture2D(ba,u).rgb)*smoothstep(2.5,3.,T)*(.42+1.5*exp(-dp*11.));}   /* the light beyond spills over its edge, as it does in any lens */
  float flash=fl.x*mix(.20,1.,smoothstep(.03,.24,uv.y));   /* the score stays readable even then */
  if(flash>.002){float sk=vn(vec2(sa*13.,3.))*.40+vn(vec2(sa*37.,9.))*.35+vn(vec2(sa*90.,5.))*.25,d=dm*(1.10-.34*sk*sk),R=4.0*smoothstep(0.,.20,tb)*exp(-max(tb-.2,0.)*.9);   /* one overwhelming burst: a white disc with a fringe of shafts, a long level flare, and the air lit up behind */
    col+=vec3(.93,.97,1.)*flash*(4.4*exp(-pow(d/(R+.05),2.2)*1.1)+1.35*exp(-d*.42)*(.70+.75*sk))+vec3(.62,.80,1.)*flash*exp(-abs(sd.y)*1.6)*exp(-abs(sd.x)*.10)*1.3+vec3(.34,.40,.80)*flash*.55;}
  col*=1.-.72*fl.y*smoothstep(.15,1.6,dm);   /* a breath held: the light goes out of everything but one point */
  col=film(col)*mix(1.,.74,smoothstep(.80,1.,uv.y));col*=mix(vec3(1.),mix(vec3(.30,.24,.22),vec3(1.),smoothstep(.02,.25,uv.y)),1.-smoothstep(1.6,3.2,T));vec2 q=gl_FragCoord.xy+fract(t*7.)*61.;gl_FragColor=vec4(clamp(col,0.,1.)+(h12(q)+h12(q+17.3)-1.)*.75/255.,1.);}`;
  const IMG = ['@asset:n_f0.webp', '@asset:n_f1.webp', '@asset:n_f2.webp', '@asset:n_w0.webp', '@asset:n_w1.webp', '@asset:n_w2.webp'], PIC = []; let kept = 0; // the threads of the cloud, and the weather and lands of the world below: a gray picture for each kind
  const load = () => { if (kept) return; kept = 1; IMG.forEach((u, i) => { const m = new Image(); m.src = u; (m.decode ? m.decode() : new Promise(r => { m.onload = r; })).catch(() => {}).then(() => createImageBitmap(m)).catch(() => m).then(b => { PIC[i] = b; }); }); };
  const ready = () => { load(); if (M) return; let sd = 9176; const R = () => { sd = (sd * 48271) % 2147483647; return sd / 2147483647; }, dir = () => { const z = R() * 2 - 1, a = R() * 6.2832, m = Math.sqrt(1 - z * z); return [m * Math.cos(a), z, m * Math.sin(a)]; };
    const S = new Float32Array(NS * 4 * 9), I = new Uint16Array(NS * 6); for (let i = 0; i < NS; i++) { const d = dir(), z = [2.5 + 15 * Math.pow(R(), 1.7), Math.pow(R(), 2.4) * 2.6, R(), .010 + .022 * R() * R()]; [[0, -1], [0, 1], [1, -1], [1, 1]].forEach((e, j) => S.set([...d, ...z, ...e], (i * 4 + j) * 9)); I.set([0, 1, 2, 2, 1, 3].map(v => v + i * 4), i * 6); }
    M = { S, I }; };
  const init = gl => { G = gl; const sh = (ty, src) => { const o = gl.createShader(ty); gl.shaderSource(o, src); gl.compileShader(o); return o; }, mk = (v, f, at) => { const p = gl.createProgram(), a = sh(gl.VERTEX_SHADER, v), b = sh(gl.FRAGMENT_SHADER, f); gl.attachShader(p, a); gl.attachShader(p, b); at.forEach((n, i) => gl.bindAttribLocation(p, i, n)); gl.linkProgram(p); const L = {}; /* (not asked how it went until its first use: the phone builds it meanwhile) */ return { p, u: n => n in L ? L[n] : (L[n] = gl.getUniformLocation(p, n)) }; };
    D = { sn: mk(QV, ST, ['a']), nb: mk(QV, NB, ['a']), pp: mk(PV, PP, ['a']), st: mk(VS_, FS_, ['d', 'q', 'e']), dn: mk(QV, FD, ['a']), bl: mk(QV, FB, ['a']), mx: mk(QV, FM_, ['a']), T: {}, q: gl.createBuffer(), s: gl.createBuffer(), bk: 0 }; gl.bindBuffer(gl.ARRAY_BUFFER, D.s); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 1, -1, -1, 1, 1, 1]), gl.STATIC_DRAW); gl.bindBuffer(gl.ARRAY_BUFFER, D.q); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); };
  const built = () => { if (D.ok) return true; const x = G.getExtension('KHR_parallel_shader_compile'); return D.ok = !x || [D.sn, D.nb, D.pp, D.dn, D.bl, D.st].every(g => G.getProgramParameter(g.p, x.COMPLETION_STATUS_KHR)); }; // whether the phone has finished building all of it: asking any more than this would make the game wait
  const buf = (o, k, d, t = G.ARRAY_BUFFER) => { if (!o[k]) { o[k] = G.createBuffer(); G.bindBuffer(t, o[k]); G.bufferData(t, d, G.STATIC_DRAW); } G.bindBuffer(t, o[k]); };
  const tgt = (i, w, h) => { const o = D.T[i]; if (o && o.w === w && o.h === h) return o; if (o) { G.deleteTexture(o.tex); G.deleteFramebuffer(o.f); } const tex = G.createTexture(); G.bindTexture(G.TEXTURE_2D, tex); G.texImage2D(G.TEXTURE_2D, 0, G.RGBA, w, h, 0, G.RGBA, G.UNSIGNED_BYTE, null); for (const [q, v] of [[G.TEXTURE_MIN_FILTER, G.LINEAR], [G.TEXTURE_MAG_FILTER, G.LINEAR], [G.TEXTURE_WRAP_S, G.CLAMP_TO_EDGE], [G.TEXTURE_WRAP_T, G.CLAMP_TO_EDGE]]) G.texParameteri(G.TEXTURE_2D, q, v);
    const f = G.createFramebuffer(); G.bindFramebuffer(G.FRAMEBUFFER, f); G.framebufferTexture2D(G.FRAMEBUFFER, G.COLOR_ATTACHMENT0, G.TEXTURE_2D, tex, 0); return D.T[i] = { tex, f, w, h }; };
  const full = (pg, dst) => { G.bindFramebuffer(G.FRAMEBUFFER, dst ? dst.f : null); if (dst) G.viewport(0, 0, dst.w, dst.h); G.useProgram(pg.p); G.bindBuffer(G.ARRAY_BUFFER, D.q); G.enableVertexAttribArray(0); G.vertexAttribPointer(0, 2, G.FLOAT, false, 0, 0); }, off = () => { for (let i = 0; i < 4; i++) G.disableVertexAttribArray(i); };
  const quad = (pg, src, dst, sx, sy) => { full(pg, dst); G.activeTexture(G.TEXTURE0); G.bindTexture(G.TEXTURE_2D, src.tex); G.uniform1i(pg.u('x'), 0); G.uniform2f(pg.u('st'), sx / src.w, sy / src.h); G.drawArrays(G.TRIANGLES, 0, 3); };
  const cams = (pg, v, H) => { G.uniform4f(pg.u('cm'), v.asp, v.Z, H, v.par); G.uniform4f(pg.u('cq'), v.e, v.ee, v.kick, v.push); G.uniform4f(pg.u('tm'), v.tb, v.RN, v.t, v.rm ? .25 : 1); };
  // one of the six gray pictures, into its own channel
  const bake = () => { const i = D.bk; if (i > 5) return true; if (!PIC[i]) return false; const c = i % 3, o = i < 3 ? tgt('fx', 1024, 1024) : tgt('wx', 1280, 1280), x = G.createTexture(); G.activeTexture(G.TEXTURE0); G.bindTexture(G.TEXTURE_2D, x); G.texImage2D(G.TEXTURE_2D, 0, G.LUMINANCE, G.LUMINANCE, G.UNSIGNED_BYTE, PIC[i]); for (const [q, v] of [[G.TEXTURE_MIN_FILTER, G.NEAREST], [G.TEXTURE_MAG_FILTER, G.NEAREST], [G.TEXTURE_WRAP_S, G.CLAMP_TO_EDGE], [G.TEXTURE_WRAP_T, G.CLAMP_TO_EDGE]]) G.texParameteri(G.TEXTURE_2D, q, v);
    G.colorMask(c === 0, c === 1, c === 2, true); quad(D.dn, { tex: x, w: 1, h: 1 }, o, 0, 0); G.colorMask(true, true, true, true); G.deleteTexture(x); D.bk++; return true; };
  // the camera, in numbers: the same one sky.glsl works out for itself. Where a place in the system stands on the screen (from the middle, up; 1: the screen's height), how large a thing is there, and how far off
  const cl01 = x => Math.min(1, Math.max(0, x)), sm = (a, b, x) => { const k = cl01((x - a) / (b - a)); return k * k * (3 - 2 * k); }, dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2], TB = 9.4, B0 = [0, 5.56231, 17.11902], BF = [.08902, -.42640, -.90014], BR = [.99159, -.04734, .12048], BU = [.09399, .90330, -.41860], K0 = [-.1385, .165];
  const aim = (v, s) => { let c = Math.cos(s[2]), d = Math.sin(s[2]); v = [v[0], c * v[1] + d * v[2], c * v[2] - d * v[1]]; c = Math.cos(s[1]); d = Math.sin(s[1]); return [c * v[0] - d * v[2], v[1], d * v[0] + c * v[2]]; };
  const shot = (T, rm) => { if (T >= TB || rm) return [1, 0, 0]; let e = sm(1.55, 4.75, T); e = e + (e * e * (3 - 2 * e) - e) * .35; return [Math.exp(Math.log(.122 + .004 * T) * (1 - e)), -(1.50 - .05 * T) * (1 - sm(1.35, 4.9, T)), -.172 * (1 - sm(1.6, 4.6, T))]; };
  const geo = v => { const T = v.tb + TB, s = shot(T, v.rm), F = aim(BF, s), R = aim(BR, s), U = aim(BU, s), on = v.tb > 0, C = aim(B0, s).map(x => x * (on ? v.d : s[0])), near = 1 - sm(.16, .62, s[0]), Zm = on ? 1 : 1 + (.86 - 1) * sm(1.6, 4.6, T) - .07 * sm(4.4, 8.6, T) - .17 * sm(8.55, 9.4, T) ** 2, zo = on ? 1 / v.kick / (1 + .34 * v.e) : 1 / Zm, k0 = on ? [K0[0] + (-.012 - K0[0]) * v.ee, K0[1] + (.120 - K0[1]) * v.ee] : [K0[0] + .070 * near, K0[1] + .030 * near], pu = 1 + .04 * v.push;
    const at = P => { const q = P.map((x, i) => x - C[i]), z = dot(q, F), k = 1.37 / z, x = ((1.37 * dot(q, R) / z - K0[0]) * zo + k0[0]) / v.Z + v.par, y = ((1.37 * dot(q, U) / z - K0[1]) * zo + k0[1]) / v.Z; return [x * pu, (y + .12) * pu - .12, k * zo / v.Z * pu, z]; };
    return { T, at, near, F, R, U, C }; };
  const wdc = (T, pu) => { const k = 1 - Math.pow(1 - cl01((T - 2.5) / 3), 3), y = -.72 + .524 * k + .0010 * Math.max(T - 5.5, 0) - .78; return [-.115 * pu, (y + .12) * pu - .12, T > 2.7 ? .772 * pu : 0]; }; // the world below
  const beatOf = T => sm(3, 8.6, T) * (1 - sm(8.6, 9.4, T)) * (.5 + .5 * Math.sin(T * T * .62)), starR = T => .558 * (1 + 1.42 * Math.pow(sm(2.4, 8.9, T), 1.35) + .05 * beatOf(T)) * (1 - .94 * sm(8.6, 9.4, T));
  const PLN = [[.902, .498, .023, 1.031], [1.324, -.071, .048, 1.326], [1.374, 1.090, .078, 1.754], [.579, 2.137, .062, 2.214], [2.419, 1.385, .251, 2.787], [3.334, .974, .170, 3.474], [3.987, .642, .103, 4.038], [4.501, .221, .096, 4.507]];
  const texs = (pg, v) => { G.activeTexture(G.TEXTURE1); G.bindTexture(G.TEXTURE_2D, v.art); G.uniform1i(pg.u('art'), 1); G.activeTexture(G.TEXTURE0); G.bindTexture(G.TEXTURE_2D, D.T.fx.tex); G.uniform1i(pg.u('fx'), 0); G.uniform1f(pg.u('t'), v.t); };
  // the star, or its cloud, as it is at v
  const cloud = (o, v, only) => { const g = v.tb > 0 ? D.nb : D.sn, E = geo(v), S = E.at([0, 0, 0]), W = wdc(E.T, 1 + .04 * v.push); full(g, o); if (only) { G.enable(G.SCISSOR_TEST); G.scissor(0, 0, o.w, Math.max(1, o.h >> 5)); } texs(g, v); G.uniform2f(g.u('res'), o.w, o.h); G.uniform4f(g.u('wd'), W[0], W[1], W[2], 0);
    if (v.tb > 0) { G.uniform1f(g.u('tb'), v.tb); G.uniform1f(g.u('mv'), v.rm ? .25 : 1); G.uniform4f(g.u('st'), S[0], S[1], v.Rs, .2 + v.tb * (v.rm ? .012 : .05)); } else { const L = Math.hypot(...E.C), r = starR(E.T); G.uniform1f(g.u('T'), E.T); G.uniform4f(g.u('st'), S[0], S[1], r / Math.sqrt(Math.max(.01, L * L - r * r)) * L * S[2], E.near); }
    G.drawArrays(G.TRIANGLES, 0, 3); G.disable(G.SCISSOR_TEST); };
  // the planets, over it all
  const planets = (v, w, h) => { const E = geo(v), T = E.T, tb = v.tb, on = tb > 0, g = D.pp, S = E.at([0, 0, 0]), sr = on ? 0 : starR(T) * S[2], rs = on ? Math.max(2.15 * Math.pow(tb, .7), v.RN * .97) : 0, rg = on ? v.RN : 0, arc = (T / 26 - .13) * .12, OT = (on ? TB + tb * .45 : T) - 4.2, sw = sm(3, 8.6, T), fall = sm(8.6, 9.4, T), Lm = on ? 2.6 * Math.exp(-tb * .95) + 1.5 * Math.exp(-tb * .12) + .4 : (1 + .35 * sw + .25 * beatOf(T)) * (1 - .93 * fall), wm = on ? [1.15, .85, .62] : [1, .80 - .14 * sw, .58 - .18 * sw];
    G.bindFramebuffer(G.FRAMEBUFFER, null); G.useProgram(g.p); texs(g, v); G.bindBuffer(G.ARRAY_BUFFER, D.s); G.enableVertexAttribArray(0); G.vertexAttribPointer(0, 2, G.FLOAT, false, 0, 0); G.enable(G.BLEND); G.blendFunc(G.ONE, G.ONE_MINUS_SRC_ALPHA);
    const L = PLN.map(([x, y, r, d], i) => { const a = arc + .24 * OT / (d * Math.sqrt(d) + .6), P = [Math.cos(a) * x - Math.sin(a) * y, 0, Math.sin(a) * x + Math.cos(a) * y], q = E.at(P); return { i, P, r, d, q }; }).sort((a, b) => b.q[3] - a.q[3]);
    for (const { i, P, r, d, q } of L) { if (q[3] < .05) continue; const R = r * q[2], ht = on ? sm(-.1, .8, rs - d) * (.45 + .55 * Math.exp(-Math.max(0, rs - d) * .30)) : 0, al = !on ? 1 : i < 4 ? 1 - sm(.1, .9, rg - d) : 1 - .30 * sm(0, 2, rg - d); if (al < .01 || R * h < .35) continue; const ex = ht > .01 ? 7 : i === 5 ? 2.6 : 1.7; if (Math.abs(q[0]) - R * ex > v.asp / 2 || Math.abs(q[1]) - R * ex > .5) continue;
      const u = P.map(x => -x / d), vw = [dot(u, E.R), dot(u, E.U), -dot(u, E.F)], f = .55 * (1 - E.near); vw[2] += f; vw[1] += .10 * f; const l = Math.hypot(...vw), I = 1.75 * Lm / (1 + .014 * d * d), tl = Math.hypot(q[0] - S[0], q[1] - S[1]) || 1;
      G.uniform4f(g.u('pc'), q[0], q[1], R, v.asp); G.uniform3f(g.u('pe'), ex, 1.2 / (R * h), 0); G.uniform4f(g.u('pl'), vw[0] / l, vw[1] / l, vw[2] / l, i); G.uniform4f(g.u('pk'), ht, al, (q[0] - S[0]) / tl, (q[1] - S[1]) / tl); G.uniform4f(g.u('ps'), S[0], S[1], sr || 1, !on && q[3] > S[3] ? 1 : 0); G.uniform3f(g.u('lt'), wm[0] * I, wm[1] * I, wm[2] * I); G.drawArrays(G.TRIANGLE_STRIP, 0, 4); }
    G.disable(G.BLEND); };
  const glow = o => { const w = Math.max(8, o.w >> 2), h = Math.max(8, o.h >> 2), a = tgt('t', w, h), b = tgt('g', w >> 1, h >> 1), c = tgt('u', w >> 1, h >> 1); quad(D.dn, o, a, 1, 1); quad(D.dn, a, b, 1, 1); for (const r of [1, 2.3]) { quad(D.bl, b, c, r, 0); quad(D.bl, c, b, 0, r); } return b; };
  /* v: { tb, RN, Rs, d, t, asp, Z, par, e, ee, kick, push, rm, art }. Draws the star or the cloud (w x h) and its glow, and gives both. st: only that part of what the blast needs, to have it ready; false when there is nothing left to do */
  const draw = (gl, v, w, h, st) => { if (G !== gl || !D) init(gl); ready(); gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND); const end = () => { off(); gl.bindFramebuffer(gl.FRAMEBUFFER, null); };
    if (st !== undefined) { if (!built()) return 'wait'; if (D.bk < 6) { const r = bake(); end(); return r || 'wait'; } if (!D.wm) { D.wm = 1; cloud(tgt('w0', w, h), v, true); end(); return true; } return false; }
    if (!v.art) return null; while (D.bk < 6) if (!bake()) { end(); return null; } const V = tgt('v0', w, h); cloud(V, v); const g = glow(V); end(); return { V, g, v }; };
  /* pic: what draw gave (or null: no cloud yet), pa, pb, m: the two pictures of the sky and how far from one to the other; f: [flash, dark, tb]; A, B: the camera of each */
  const mix = (gl, v, pic, pa, pb, m, f, w, h, A, B) => { if (G !== gl || !D) init(gl); ready(); const g = D.mx; gl.disable(gl.BLEND); full(g, null); gl.viewport(0, 0, w, h);
    [['pa', pa], ['pb', pb], ['va', pic ? pic.V.tex : pa], ['ba', pic ? pic.g.tex : pa], ['art', v.art || pa], ['fx', D.T.fx ? D.T.fx.tex : pa], ['wx', D.T.wx ? D.T.wx.tex : pa]].forEach(([n, x], i) => { gl.activeTexture(gl.TEXTURE0 + i); gl.bindTexture(gl.TEXTURE_2D, x); gl.uniform1i(g.u(n), i); }); gl.activeTexture(gl.TEXTURE0); cams(g, v, h);
    gl.uniform4f(g.u('mx'), m, 1, pic ? 1 : 0, v.art && D.bk > 5 ? 1 : 0); gl.uniform1f(g.u('sx0'), geo(v).at([0, 0, 0])[0]); gl.uniform4f(g.u('fl'), f[0], f[1], f[2], 0); gl.uniform1f(g.u('t'), v.t); gl.uniform4f(g.u('ra'), A.e, A.ee, A.push, A.par); gl.uniform4f(g.u('rb'), B.e, B.ee, B.push, B.par); gl.uniform4f(g.u('sc'), v.d, A.d, B.d, 0); gl.drawArrays(gl.TRIANGLES, 0, 3);
    if (pic) planets(v, w, h); if (pic && v.tb > 0 && v.tb < 6 && !v.rm) { const s = D.st; gl.useProgram(s.p); cams(s, v, h); gl.uniform4f(s.u('md'), 1, 1.5, 1, 0); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_COLOR); buf(M, 'bs', M.S); [[3, 0], [4, 12], [2, 28]].forEach(([n, o], i) => { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, gl.FLOAT, false, 36, o); }); buf(M, 'bi', M.I, gl.ELEMENT_ARRAY_BUFFER); gl.drawElements(gl.TRIANGLES, NS * 6, gl.UNSIGNED_SHORT, 0); gl.disable(gl.BLEND); }
    off(); return true; };
  return { reset() { G = D = null; if (M) for (const k of ['bs', 'bi']) delete M[k]; }, ready, draw, mix, ok: () => !!M && [0, 1, 2, 3, 4, 5].every(i => PIC[i]), has: gl => G === gl && !!D, warm(gl) { if (G !== gl || !D) init(gl); ready(); }, free() { if (!D || !G) return; try { for (const o of Object.values(D.T)) { G.deleteTexture(o.tex); G.deleteFramebuffer(o.f); } } catch (e) {} D.T = {}; D.bk = 0; D.wm = 0; } };
})()

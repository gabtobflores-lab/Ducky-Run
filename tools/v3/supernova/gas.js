/* The Supernova's cloud, live. What a real one is made of is thin: skins of gas thrown out one after another, torn into threads where they were weak and piled up in ridges where they ran into each other.
   So that is what is drawn: a tile of torn gas is painted once (while the solar system still turns quietly), and wrapped round three skins, near side and far side, that swell, bulge and tear in the solar
   system's own space. It opens as a crust of soot over fire with streamers racing out of it and a thin blue shock ahead; the crust tears, the white heart blazes through; it sweeps over the planets and over
   us; and we are left drifting inside the remnant, round the blue wind of what the star became. Every frame is drawn anew. Quick shards of light fly ahead of it in the first seconds */
(() => { let G = null, D = null, M = null; const NS = 1500, TN = 1024, BN = 16; /* TN: the tile's size, BN: how many bands it is painted in */
  const CAM = `precision highp float;const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
uniform vec4 cm,cq,tm,md; /* cm: screen shape, zoom for wide screens, height in pixels, parallax; cq: the recoil, eased, the kick, the push-in; tm: seconds since the blast, its radius, the clock, how much moves; md: size, brightness, smallest grain, share */
vec4 cam(vec3 P){vec3 v=P-C0;float z=dot(v,CF);vec2 c0=vec2(-.1385,.165),p=1.370*vec2(dot(v,CR),dot(v,CU))/max(z,.05);p=c0+(p-c0)/cq.z;p=(p-c0)/(1.+.34*cq.x)+mix(c0,vec2(-.012,.120),cq.y);vec2 u=vec2((p.x/cm.y+cm.w)/cm.x+.5,.5-p.y/cm.y);u=(u-vec2(.5,.62))*(1.+.04*cq.w)+vec2(.5,.62);return vec4(u.x*2.-1.,1.-u.y*2.,1.370*cm.z*(1.+.04*cq.w)/(max(z,.05)*(1.+.34*cq.x)*cm.y),z);}
`;
  const TILE = `precision highp float;varying vec2 u;
/* a tile of torn gas, painted once: r: puffs with sharp creases, g: a web of threads, b: fine broken strands and knots, a: soft clouds. It repeats without a seam */
vec2 h2(vec2 p,float P){p=mod(p,P);vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973)+P*.013);q+=dot(q,q.yzx+33.33);return fract((q.xx+q.yz)*q.zy);}
float gn(vec2 p,float P){vec2 i=floor(p),f=p-i,w=f*f*f*(f*(f*6.-15.)+10.);vec4 r;vec2 a;
  a=h2(i,P)*2.-1.;r.x=dot(a,f);a=h2(i+vec2(1,0),P)*2.-1.;r.y=dot(a,f-vec2(1,0));a=h2(i+vec2(0,1),P)*2.-1.;r.z=dot(a,f-vec2(0,1));a=h2(i+1.,P)*2.-1.;r.w=dot(a,f-1.);
  return mix(mix(r.x,r.y,w.x),mix(r.z,r.w,w.x),w.y)*1.45;}
float fb(vec2 p,float P){float s=0.,a=.5;for(int i=0;i<5;i++){s+=a*gn(p,P);p=p*2.+7.;P*=2.;a*=.5;}return s;}
float wo(vec2 p,float P){vec2 i=floor(p),f=p-i;float a=9.,b=9.;for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 g=vec2(x,y),o=g+h2(i+g+3.,P)*.92+.04-f;float d=dot(o,o);if(d<a){b=a;a=d;}else b=min(b,d);}return sqrt(b)-sqrt(a);}   /* how far from the border between two cells */
void main(){vec2 p=u;
  vec2 w=vec2(fb(p*4.+1.7,4.),fb(p*4.+9.2,4.)),w2=vec2(fb(p*9.+w*1.2+4.4,9.),fb(p*9.+w*1.2+2.8,9.));
  /* puffs */
  vec2 q=p*5.+w*.55;float s=0.,a=.5,P=5.;float up=1.;for(int i=0;i<6;i++){float n=abs(gn(q,P));s+=a*n*up;up=mix(1.,smoothstep(.0,.35,n),.55);q=q*2.+3.1+w2*.10;P*=2.;a*=.52;}float puff=clamp(s*1.9,0.,1.);
  /* the web */
  vec2 e=p*6.+w*1.35+w2*.42;float c1=wo(e,6.);vec2 e2=p*13.+w*1.6+w2*.95;float c2=wo(e2,13.);float v=.5+.5*fb(p*3.+5.5,3.)*1.6,v2=.5+.5*fb(p*7.+3.3,7.)*1.6;
  float rg=0.,g=1.;a=.5;q=p*8.+w*1.8+w2*.7;P=8.;for(int i=0;i<5;i++){float n=1.-abs(gn(q,P))*1.55;n*=n;n*=n;rg+=a*n*g;g=clamp(n*1.5,0.,1.);q=q*2.+5.3;P*=2.;a*=.6;}
  float web=max(exp(-c1*(5.+9.*v2))*(.45+.75*v),exp(-c2*(5.+8.*v))*(.18+.66*v2));web=web*.72+rg*.42;
  /* strands */
  q=p*22.+w*5.+w2*2.6;P=22.;float k=0.;a=.6;for(int i=0;i<3;i++){float n=1.-abs(gn(q*vec2(1.),P))*1.7;n=max(n,0.);n*=n*n;k+=a*n;q=q*2.+1.3;P*=2.;a*=.62;}float kn=.5+.5*fb(p*40.+w2*3.,40.)*1.7;k*=smoothstep(.30,.72,kn);
  float so=.5+.62*fb(p*3.+w*.8+6.1,3.);
  gl_FragColor=vec4(puff,clamp(web,0.,1.),clamp(k*1.15,0.,1.),clamp(so,0.,1.));}`;
  /* the cloud: three torn skins, each thrown out faster than the one inside it, seen from in front, and the far sides of them from within; each bulges where the way out was clear. At first they are a
     burning crust, soot over fire; then they tear into threads that gather in drifts, and only the blue wind of what is left of the star fills the hollow */
  const VO = `precision highp float;uniform vec2 res;uniform vec4 cm,cq,tm;uniform float dd;uniform sampler2D nz;const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
float ss(float a,float b,float v){return smoothstep(a,b,v);}
mediump vec4 tl(vec2 p,float l){return TLOD(nz,p,l);}
mediump vec3 heat(mediump float k){k=clamp(k,0.,1.);mediump vec3 c=mix(vec3(.030,.008,.030),vec3(.30,.020,.050),ss(.02,.26,k));c=mix(c,vec3(.92,.13,.050),ss(.22,.44,k));c=mix(c,vec3(1.7,.56,.11),ss(.41,.62,k));c=mix(c,vec3(2.7,1.55,.60),ss(.60,.80,k));return mix(c,vec3(4.6,4.3,4.1),ss(.79,1.05,k));}   /* soot, crimson, orange, gold, white */
mat3 F;float R,tb;vec3 ro,rd;
/* where the sight line meets a skin, on its near side (sd 1) or its far side (-1), and there its own coordinates; cs: how squarely it is seen there, below 0 a miss */
float skin(float Rk,float sd,vec2 of,float am,float n,out vec2 q,out float lo,out float cs){float b=dot(ro,rd),c=dot(ro,ro),r=Rk*(1.+am*.30),h=b*b-c+r*r,tt=-b-sd*sqrt(max(h,0.)),g=9.;cs=-1.;q=vec2(0.);lo=0.;if(h<0.||tt<.2)return tt;if(n<5.)tt=-b-sd*sqrt(max(b*b-c+Rk*Rk*(1.+am*.10),0.));   /* (the inner ones are almost found already) */
  for(int i=0;i<10;i++){if(float(i)>=n)break;vec3 P=ro+rd*tt;float l=length(P);vec3 d=F*(P/l);q=d.xy/(1.+sd*d.z);vec4 a=tl(q*.30+of,5.5);lo=(a.a+a.r)*.75;r=Rk*(1.+am*(lo-.70));g=l-r;tt+=sd*g*.8;if(abs(g)<.007*Rk)break;}
  if(sd>0.&&g>.10*Rk)return tt;cs=max(sqrt(max(1.-(c-b*b)/(r*r),0.)),.02)*ss(.10*Rk,.02*Rk,g);return tt;}
void main(){tb=tm.x;R=tm.y;float mo=tb*tm.w;vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;uv=(uv-vec2(.5,.62))/(1.+.04*cq.w)+vec2(.5,.62);vec2 c0=vec2(-.1385,.165),p=vec2((uv.x-.5)*cm.x-cm.w,.5-uv.y)*cm.y;p=c0+(p-mix(c0,vec2(-.012,.120),cq.y))*(1.+.34*cq.x);p=c0+(p-c0)*cq.z;
  ro=C0*dd;rd=normalize(CF*1.370+CR*p.x+CU*p.y);
  {vec3 a=normalize(C0);float an=.34*sin(mo*.10),bn=mo*.020;vec3 b=normalize(cross(vec3(0,1,0),a)),c;a=a*cos(an)+b*sin(an);b=normalize(cross(vec3(0,1,0),a));c=cross(a,b);b=b*cos(bn)+c*sin(bn);c=cross(a,b);F=mat3(b.x,c.x,a.x,b.y,c.y,a.y,b.z,c.z,a.z);}   /* the whole cloud turns */
  vec3 np=ro-rd*dot(ro,rd);float rw=length(np),dm=rw/R,px=1024.*cm.y*(1.+.34*cq.x)/(1.37*res.y);vec2 s2=vec2(dot(np,CR),dot(np,CU)),n2=s2/max(rw,1e-3);
  float cool=ss(.2,4.2,tb),open=ss(-1.6,4.6,tb),hot=exp(-tb*.36)*(1.-.94*ss(3.0,5.8,tb)),web=ss(-.5,2.7,tb),late=ss(5.,10.,tb),blue=ss(3.2,6.4,tb);
  mediump vec3 col=vec3(0.),T=vec3(1.);
  for(int i=0;i<6;i++){if(T.r<.03)break;bool nr=i<3;float k=nr?float(i):5.-float(i),sd=nr?1.:-1.;   /* from the outermost in to the heart, and out again on the far side */
    if(i==3){float g=1.-ss(0.,.62,dm);mediump vec3 w0=vec3(5.,4.1,3.2)*(exp(-dm*dm*8.)*2.5+g*g*.8)*hot;   /* the glowing heart; later the blue wind, in slow swirls */
      if(blue>0.){float w=tl(s2*.045/(1.+rw*.05)+vec2(mo*.006,.2),1.).a,v=tl(s2*.10/(1.+rw*.06)+vec2(.3,-mo*.014)+w*.12,1.).r;w0+=vec3(.20,.40,.92)*blue*(exp(-rw*.46)*1.6+exp(-rw*.20)*.30)*(.10+1.5*w*v+1.9*v*v);}
      col+=T*w0;}
    float Rk=R*(1.-k*(.12+.10*open)),am=(.52-.08*k)*mix(.42,1.,ss(1.,5.5,tb)),lo,cs;vec2 q,of=vec2(.02+.37*k,.93+.23*k)+(nr?0.:.5);float tt=skin(Rk,sd,of,am,i==0?8.:2.,q,lo,cs);
    if(cs<=0.||tt<.2)continue;float lim=ss(.02,.14,cs),nf=nr?ss(.6,5.,tt):1.,lv=log2(px*tt/(Rk*max(cs,.30))*.62);
    {float a=mo*(.012+.010*k)*sd,ca=cos(a),sa=sin(a);q=mat2(ca,sa,-sa,ca)*q;}   /* each turns at its own pace */
    vec2 wv=(tl(q*.31+of-vec2(.012,-.009)*mo,2.).ar-.5)*.05*(1.+mo*.05),z=q+wv,za=z*.55+of;
    mediump vec4 A=tl(za,lv-.86),B=tl(z*1.45+of.yx+.3,lv+.54),C=tl(z*3.6+of+wv,lv+1.85);
    mediump float hgt=ss(.10,.62,A.r*.52+B.r*.36+C.r*.20),al=0.;mediump vec3 c=vec3(0.);
    if(web<.999){float sl=A.r-tl(za+normalize(q+1e-4)*.016,lv).r,th=A.g*.45+B.g*.40+C.g*.25,te=mix(.40,.88,hot)+(.46-hgt)*mix(.40,.66,cool)+(lo-.70)*.55-sl*1.2*cool+k*.13+(th-.38)*.75-.22*(1.-ss(0.,.7,cs))*cool-.55*web;   /* the crust: puffs of soot, fire in the creases between them */
      al=ss(-.05,.12,hgt*.55+.60*lo-mix(-.05,1.05,open)+(nr?0.:.12))*(nr?ss(0.,.16,cs*1.5-.42*(1.-th*1.6)*(1.-ss(.0,.45,cs))):1.);c=heat(te)*al;}
    mediump float den=ss(.50-.06*late,.86-.10*late,lo+(A.a-.5)*.6),w1=ss(.44,.92,A.g*.60+B.g*.50),w2=pow(B.g,2.4)*.55+C.g*C.g*C.g*.60,kn=C.b*ss(.30,.8,A.g+B.g*.4);   /* the threads */
    mediump vec3 warm=mix(vec3(1.35,.30,.05),vec3(1.45,1.0,.50),w1)*(1.+2.2*hot*(1.-late))+vec3(1.6,1.1,.6)*hot*w1*(1.-ss(.2,1.1,dm)),rose=mix(vec3(.80,.09,.20),vec3(1.30,.50,.46),w1),tc=mix(warm,rose,ss(.38,.62,B.a-(k-.6)*.20)*mix(.25,1.,ss(2.,7.,tb)));
    mediump vec3 fl=(tc*(w1*w1*3.6+w2*.55)*(mix(.28,.03,late)+1.7*den*den)+vec3(1.4,.34,.22)*kn*1.5*den*den)*(1.+.9*(1.-cs))+vec3(.17,.14,.22)*A.a*A.a*A.a*(1.-den*.5)*.6*blue;
    mediump float fa=clamp((w1*.8+w2*.25)*den+.14*hgt*den,0.,.9);c=mix(c,fl*mix(1.35,.85,late),web);al=mix(al,fa,web);
    col+=T*c*lim*nf;T*=1.-al*lim*nf*mix(vec3(.70,.93,1.),vec3(1.),.5*late);}
  if(tb<6.5){float sa=atan(n2.y,n2.x),o=max(dm-.80,0.),e1=1.-ss(3.8,6.5,tb);float ry=tl(vec2(sa*.31831,dm*.05-mo*.02),1.).r*.7+tl(vec2(sa*.95493+.3,dm*.08-mo*.03),1.).g*.6,
      jet=tl(vec2(sa*.63662,dm*.045-mo*.012+.6),0.).g*.62+tl(vec2(sa*1.59155,dm*.07-mo*.02),0.).g*.5;jet=pow(ss(.42,.95,jet),1.5)*exp(-max(dm-.98,0.)*mix(5.,9.,cool))*ss(.70,.98,dm);   /* streamers racing ahead of it, and the light it throws on the air */
    col+=T*e1*(mix(vec3(2.4,1.2,.5),vec3(1.5,.26,.16),ss(.95,1.35,dm))*jet*1.6*exp(-tb*.30)+(vec3(2.3,.80,.24)*exp(-o*(7.5-4.*ry))*(.25+1.5*ry)*.75*exp(-tb*.38)+vec3(.12,.26,.80)*exp(-o*2.4)*.75*exp(-tb*.5))*ss(.45,.95,dm));
    float r1=1.22+.01*tb,rim=exp(-pow((dm-r1)/.014,2.)),sk=tl(n2*.33+.3,1.).a;col+=vec3(.50,.78,1.4)*(rim*(.10+3.5*sk*sk*tl(n2*.9+dm*.4,1.).g)+.10*ss(1.02,1.22,dm)*step(dm,r1)*tl(s2/R*.4+.1,1.).g)*exp(-tb*.5);}   /* the shock: a thin blue skin of light */
  gl_FragColor=vec4(sqrt(1.-exp(-col*.62)),T.g);}`;
  const VS_ = CAM + `attribute vec3 d;attribute vec4 q;attribute vec2 e;varying vec4 vc;varying vec2 ve; /* a shard: which way, (speed, when it leaves, its own number, size), and which corner of its streak this is */
void main(){float T=tm.x-q.y,L=1.5+2.*q.z,u=clamp(T/L,0.,1.),dr=1.-exp(-1.15*max(T,0.)),d0=1.-exp(-1.15*max(T-.035-.02*q.z,0.));vec4 a=cam(d*q.x*d0),b=cam(d*q.x*dr);float asp=cm.x;vec2 n=(b.xy-a.xy)*vec2(asp,1.);float l=length(n);n=l>1e-5?n/l:vec2(1.,0.);
  float w=max(q.w*b.z,1.15)/cm.z;vec2 P=mix(a.xy,b.xy,e.x)+(vec2(-n.y,n.x)*e.y+n*(e.x*2.-1.))*w*vec2(1./asp,1.)*2.;gl_Position=vec4(P,0.,1.);if(T<=0.||u>=1.||b.w<.6||a.w<.6)gl_Position=vec4(9.);
  float h=1.-u;vec3 c=mix(vec3(1.2,.30,.08),mix(vec3(1.3,.80,.36),vec3(.85,.96,1.2),smoothstep(.62,.95,h)),smoothstep(.25,.62,h));vc=vec4(c*min(u*14.,1.)*pow(h,1.4)*md.y*min(q.w*b.z/1.15,1.),1.);ve=vec2(e.x,e.y);}`;
  const FS_ = `precision mediump float;varying vec4 vc;varying vec2 ve;void main(){float k=1.-ve.y*ve.y;vec3 c=vc.rgb*k*k*(.10+.90*ve.x*ve.x*ve.x);gl_FragColor=vec4(1.-exp(-c),0.);}`;
  const QV = 'attribute vec2 a;varying vec2 u;void main(){u=a*.5+.5;gl_Position=vec4(a,0.,1.);}';
  const FD = `precision highp float;varying vec2 u;uniform sampler2D x;uniform vec2 st;void main(){gl_FragColor=.25*(texture2D(x,u+st)+texture2D(x,u-st)+texture2D(x,u+vec2(st.x,-st.y))+texture2D(x,u-vec2(st.x,-st.y)));}`;
  const FB = `precision highp float;varying vec2 u;uniform sampler2D x;uniform vec2 st;void main(){vec4 c=texture2D(x,u)*.1964;c+=(texture2D(x,u+st*1.41)+texture2D(x,u-st*1.41))*.2969;c+=(texture2D(x,u+st*3.29)+texture2D(x,u-st*3.29))*.0945;c+=(texture2D(x,u+st*5.18)+texture2D(x,u-st*5.18))*.0104;gl_FragColor=c;}`;
  /* the picture: the solar system (drawn on its own, over a few frames when it is calm), the cloud over it, the flash, the ember the star leaves behind, and the film's own response to light */
  const FM_ = `precision highp float;varying vec2 u;uniform sampler2D pa,pb,va,ba;uniform vec4 cm,cq,tm,mx,fl,ra,rb,rc,sc;uniform float t; /* va, ba: the cloud, and its glow; ra, rb, rc: where the camera was when each picture of the sky and that of the cloud was made; sc: how near we are, now and then (sky a, sky b); mx: blend of the two skies, -, is there a cloud, was it made a moment ago; fl: flash, dark, seconds since (or until) the blast, - */
const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float h12(vec2 p){vec3 p3=fract(vec3(p.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
vec2 at(vec2 p,vec4 s,float k){vec2 c0=vec2(-.1385,.165),q=(p-c0)*k/(1.+.34*s.x)+mix(c0,vec2(-.012,.120),s.y),v=vec2((q.x/cm.y+s.w)/cm.x+.5,.5-q.y/cm.y);v=(v-vec2(.5,.62))*(1.+.04*s.z)+vec2(.5,.62);return vec2(v.x,1.-v.y);}   /* that spot of the scene in a picture made a moment ago */
vec3 dec(vec3 c){return -log(1.-min(c*c,vec3(.9985)))/.62;}
void main(){vec2 uv=(vec2(u.x,1.-u.y)-vec2(.5,.62))/(1.+.04*cq.w)+vec2(.5,.62);float tb=fl.z,on=step(0.,tb);
  vec2 p=vec2((uv.x-.5)*cm.x-cm.w,.5-uv.y)*cm.y,c0=vec2(-.1385,.165);p=c0+(p-mix(c0,vec2(-.012,.120),cq.y))*(1.+.34*cq.x);vec4 b=mix(texture2D(pa,at(p,ra,sc.x/sc.y)),texture2D(pb,at(p,rb,sc.x/sc.z)),mx.x);vec2 pv=p;vec3 col=-log(1.-min(b.rgb*b.rgb,vec3(.9985)))/.62;p=c0+(p-c0)*cq.z;
  vec3 rd=normalize(CF*1.370+CR*p.x+CU*p.y),np=(C0-rd*dot(C0,rd))*sc.x;float dm=length(np);vec2 sd=vec2(dot(np,CR),dot(np,CU));float sa=atan(sd.y,sd.x);
  float beam=0.,blink=0.,cl=1.;if(mx.z>.5){vec2 qc=mx.w>.5?at(pv,rc,1.):u;vec4 V=texture2D(va,qc);vec3 g=dec(V.rgb),hz=dec(texture2D(ba,qc).rgb);
    if(tb>7.){float k=smoothstep(7.5,10.5,tb),an=tb*(tm.w>.5?2.1:.25);vec3 ax=vec3(.30,.93,.21),bu=normalize(cross(ax,vec3(0.,0.,1.))),bv=cross(ax,bu),bd=ax*.42+(bu*cos(an)+bv*sin(an))*.907;vec2 b2=vec2(dot(bd,CR),dot(bd,CU));float l=max(length(b2),.02),al=dot(sd,b2/l),ac=abs(sd.x*b2.y-sd.y*b2.x)/l,wd=.030+.085*abs(al),bz=-dot(bd,CF)*sign(al);   /* what is left of the star turns, and its two beams sweep the cloud like a lighthouse */
      beam=exp(-pow(ac/wd,2.))*exp(-abs(al)*.30/l)*smoothstep(.0,.10,abs(al))*k*(.68+.32*bz)*(.7+.3*l);blink=pow(abs(dot(bd,CF)),6.)*k;g*=1.+1.1*beam;g+=vec3(.42,.66,1.16)*beam*(.05+.20*exp(-abs(al)*.8));}
    g+=hz*mix(.20,.12,smoothstep(1.5,4.5,tb));   /* the glow it gives the air (and the lens) */
    float fade=mix(1.,.46,smoothstep(.46,.80,uv.y)*smoothstep(3.,6.5,tb))*mix(1.,.52,smoothstep(.17,.02,uv.y)*smoothstep(1.5,4.,tb));cl=mix(1.,V.a,b.a);col=col*cl+g*fade*b.a;}
  if(on>0.||fl.y>0.){float sx=abs(sd.x),sy=abs(sd.y),be=on>0.?(1.+.22*sin(tb*5.2)*smoothstep(3.,5.,tb))*(1.+4.5*exp(-tb*.9))*(1.+1.3*blink):.9*fl.y,sk=vn(vec2(sa*9.,3.))*.6+vn(vec2(sa*23.,9.))*.4;
    float fl0=on>0.?smoothstep(3.,6.5,tb):1.;be*=mix(1.,.55+.45*cl,smoothstep(.6,2.,tb));col+=vec3(.80,.90,1.)*(exp(-dm*38.)*3.+exp(-dm*(11.-4.5*sk)/(.6+.4*be))*.40*be*fl0+fl0*on*.07/(.10+dm*dm*2.))+vec3(.55,.74,1.)*(exp(-sy*58.)*exp(-sx*1.5)+.35*exp(-sx*80.)*exp(-sy*3.2))*.55*be+vec3(1.,.80,.72)*on*exp(-sy*30.)*exp(-sx*.75)*.95*smoothstep(.1,.6,tb)*exp(-tb*.55);}
  if(on>0.&&tb>2.){float k0=smoothstep(3.,8.,tb);for(int i=0;i<7;i++){float n=float(i);vec2 c=vec2(hs(vec2(n,3.)),hs(vec2(n,8.)))-.5,o=p-c*vec2(.62,1.25)*(1.+tb*.012);float z=.35+.65*hs(vec2(n,5.)),d=length(o)/z;if(d>.22)continue;float a=0.;for(int j=0;j<3;j++){float w=float(j)*1.0472+.52;vec2 e=vec2(cos(w),sin(w));a+=exp(-abs(dot(o,e))/z*620.)*exp(-abs(dot(o,vec2(-e.y,e.x)))/z*52.);}
      col+=mix(vec3(.50,.68,1.25),vec3(1.2,.85,.65),step(.72,hs(vec2(n,6.))))*(exp(-d*d*30000.)*5.+exp(-d*230.)*.8+a*.7)*k0*(.15+.85*cl)*(.8+.2*sin(tb*1.7+n*2.4));}}   /* a few near stars, with the six points a great telescope gives them */
  float flash=fl.x*mix(.20,1.,smoothstep(.03,.24,uv.y));   /* the score stays readable even then */
  if(flash>.002){float sk=vn(vec2(sa*13.,3.))*.40+vn(vec2(sa*37.,9.))*.35+vn(vec2(sa*90.,5.))*.25,d=dm*(1.10-.34*sk*sk),R=4.0*smoothstep(0.,.20,tb)*exp(-max(tb-.2,0.)*.9);   /* one overwhelming burst: a white disc with a fringe of shafts, a long level flare, and the air lit up behind */
    col+=vec3(.93,.97,1.)*flash*(4.4*exp(-pow(d/(R+.05),2.2)*1.1)+1.35*exp(-d*.42)*(.70+.75*sk))+vec3(.62,.80,1.)*flash*exp(-abs(sd.y)*1.6)*exp(-abs(sd.x)*.10)*1.3+vec3(.34,.40,.80)*flash*.55;}
  col*=1.-.72*fl.y*smoothstep(.15,1.6,dm);   /* a breath held: the light goes out of everything but one point */
  col=1.-exp(-col*1.22);col*=mix(1.,.74,smoothstep(.80,1.,uv.y));
  float l=dot(col,vec3(.2126,.7152,.0722));col=mix(vec3(l),col,1.1);col=mix(col,col*col*(3.-2.*col),.2);vec2 q=gl_FragCoord.xy+fract(t*7.)*61.;gl_FragColor=vec4(clamp(col,0.,1.)+(h12(q)+h12(q+17.3)-1.)*.75/255.,1.);}`;
  const ready = () => { if (M) return; let sd = 9176; const R = () => { sd = (sd * 48271) % 2147483647; return sd / 2147483647; }, dir = () => { const z = R() * 2 - 1, a = R() * 6.2832, m = Math.sqrt(1 - z * z); return [m * Math.cos(a), z, m * Math.sin(a)]; };
    const S = new Float32Array(NS * 4 * 9), I = new Uint16Array(NS * 6); for (let i = 0; i < NS; i++) { const d = dir(), z = [2.5 + 15 * Math.pow(R(), 1.7), Math.pow(R(), 2.4) * 2.6, R(), .010 + .022 * R() * R()]; [[0, -1], [0, 1], [1, -1], [1, 1]].forEach((e, j) => S.set([...d, ...z, ...e], (i * 4 + j) * 9)); I.set([0, 1, 2, 2, 1, 3].map(v => v + i * 4), i * 6); }
    M = { S, I }; };
  const init = gl => { G = gl; const sh = (ty, src) => { const o = gl.createShader(ty); gl.shaderSource(o, src); gl.compileShader(o); return o; }, mk = (v, f, at) => { const p = gl.createProgram(), a = sh(gl.VERTEX_SHADER, v), b = sh(gl.FRAGMENT_SHADER, f); gl.attachShader(p, a); gl.attachShader(p, b); at.forEach((n, i) => gl.bindAttribLocation(p, i, n)); gl.linkProgram(p); const L = {}; /* (not asked how it went until its first use: the phone builds it meanwhile) */ return { p, u: n => n in L ? L[n] : (L[n] = gl.getUniformLocation(p, n)) }; };
    const lod = gl.getExtension('EXT_shader_texture_lod'); D = { tl: mk(QV, TILE, ['a']), vo: mk(QV, (lod ? '#extension GL_EXT_shader_texture_lod : enable\n#define TLOD(s,p,l) texture2DLodEXT(s,p,l)\n' : '#define TLOD(s,p,l) texture2D(s,p)\n') + VO, ['a']), st: mk(VS_, FS_, ['d', 'q', 'e']), dn: mk(QV, FD, ['a']), bl: mk(QV, FB, ['a']), mx: mk(QV, FM_, ['a']), T: {}, q: gl.createBuffer(), nz: null, nf: null, bk: 0, i: 0, F: null, S: null }; gl.bindBuffer(gl.ARRAY_BUFFER, D.q); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW); };
  const built = () => { if (D.up) return true; const x = G.getExtension('KHR_parallel_shader_compile'); return D.up = !x || [D.tl, D.vo, D.dn, D.bl, D.st].every(g => G.getProgramParameter(g.p, x.COMPLETION_STATUS_KHR)); }; // whether the phone has finished building all of it: asking any more than this would make the game wait
  const buf = (o, k, d, t = G.ARRAY_BUFFER) => { if (!o[k]) { o[k] = G.createBuffer(); G.bindBuffer(t, o[k]); G.bufferData(t, d, G.STATIC_DRAW); } G.bindBuffer(t, o[k]); };
  const tgt = (i, w, h) => { const o = D.T[i]; if (o && o.w === w && o.h === h) return o; if (o) { G.deleteTexture(o.tex); G.deleteFramebuffer(o.f); } const tex = G.createTexture(); G.bindTexture(G.TEXTURE_2D, tex); G.texImage2D(G.TEXTURE_2D, 0, G.RGBA, w, h, 0, G.RGBA, G.UNSIGNED_BYTE, null); for (const [q, v] of [[G.TEXTURE_MIN_FILTER, G.LINEAR], [G.TEXTURE_MAG_FILTER, G.LINEAR], [G.TEXTURE_WRAP_S, G.CLAMP_TO_EDGE], [G.TEXTURE_WRAP_T, G.CLAMP_TO_EDGE]]) G.texParameteri(G.TEXTURE_2D, q, v);
    const f = G.createFramebuffer(); G.bindFramebuffer(G.FRAMEBUFFER, f); G.framebufferTexture2D(G.FRAMEBUFFER, G.COLOR_ATTACHMENT0, G.TEXTURE_2D, tex, 0); return D.T[i] = { tex, f, w, h }; };
  const full = (pg, dst) => { G.bindFramebuffer(G.FRAMEBUFFER, dst ? dst.f : null); if (dst) G.viewport(0, 0, dst.w, dst.h); G.useProgram(pg.p); G.bindBuffer(G.ARRAY_BUFFER, D.q); G.enableVertexAttribArray(0); G.vertexAttribPointer(0, 2, G.FLOAT, false, 0, 0); }, off = () => { for (let i = 0; i < 4; i++) G.disableVertexAttribArray(i); };
  const quad = (pg, src, dst, sx, sy) => { full(pg, dst); G.activeTexture(G.TEXTURE0); G.bindTexture(G.TEXTURE_2D, src.tex); G.uniform1i(pg.u('x'), 0); G.uniform2f(pg.u('st'), sx / src.w, sy / src.h); G.drawArrays(G.TRIANGLES, 0, 3); };
  const cams = (pg, v, H) => { G.uniform4f(pg.u('cm'), v.asp, v.Z, H, v.par); G.uniform4f(pg.u('cq'), v.e, v.ee, v.kick, v.push); G.uniform4f(pg.u('tm'), v.tb, v.RN, v.t, v.rm ? .25 : 1); };
  // one band of the tile of torn gas; after the last, its smaller copies
  const bake = () => { if (D.bk > BN) return; if (!D.nz) { D.nz = G.createTexture(); G.bindTexture(G.TEXTURE_2D, D.nz); G.texImage2D(G.TEXTURE_2D, 0, G.RGBA, TN, TN, 0, G.RGBA, G.UNSIGNED_BYTE, null); for (const [q, v] of [[G.TEXTURE_MIN_FILTER, G.LINEAR], [G.TEXTURE_MAG_FILTER, G.LINEAR], [G.TEXTURE_WRAP_S, G.REPEAT], [G.TEXTURE_WRAP_T, G.REPEAT]]) G.texParameteri(G.TEXTURE_2D, q, v); D.nf = G.createFramebuffer(); G.bindFramebuffer(G.FRAMEBUFFER, D.nf); G.framebufferTexture2D(G.FRAMEBUFFER, G.COLOR_ATTACHMENT0, G.TEXTURE_2D, D.nz, 0); D.bk = 0; }
    if (D.bk < BN) { full(D.tl, { f: D.nf, w: TN, h: TN }); G.enable(G.SCISSOR_TEST); G.scissor(0, D.bk * TN / BN, TN, TN / BN); G.drawArrays(G.TRIANGLES, 0, 3); G.disable(G.SCISSOR_TEST); } else { G.bindTexture(G.TEXTURE_2D, D.nz); G.generateMipmap(G.TEXTURE_2D); G.texParameteri(G.TEXTURE_2D, G.TEXTURE_MIN_FILTER, G.LINEAR_MIPMAP_LINEAR); } D.bk++; };
  // the cloud as it is at v (from k0 to k1 of the picture's height)
  const cloud = (o, v, k0 = 0, k1 = 1) => { const g = D.vo, Ro = v.RN * 3.3, L = 18 * v.d, a = L > Ro * 1.02 ? 1.37 * Ro / Math.sqrt(L * L - Ro * Ro) / (1 + .34 * v.e) / v.Z * 1.12 + .01 : 9, cy = .5 + (.165 + (.120 - .165) * v.ee) / v.Z, a0 = Math.max(0, cy - a), a1 = Math.min(1, cy + a), y0 = a0 + (a1 - a0) * k0, y1 = a0 + (a1 - a0) * k1; /* only as much of the screen as it lights */
    if (!k0) { G.bindFramebuffer(G.FRAMEBUFFER, o.f); G.clearColor(0, 0, 0, 1); G.clear(G.COLOR_BUFFER_BIT); } full(g, o); G.activeTexture(G.TEXTURE0); G.bindTexture(G.TEXTURE_2D, D.nz); G.uniform1i(g.u('nz'), 0); cams(g, v, o.h); G.uniform2f(g.u('res'), o.w, o.h); G.uniform1f(g.u('dd'), v.d);
    const s0 = Math.floor(o.h * y0), s1 = Math.ceil(o.h * y1); G.enable(G.SCISSOR_TEST); G.scissor(0, s0, o.w, Math.max(1, s1 - s0)); G.drawArrays(G.TRIANGLES, 0, 3); G.disable(G.SCISSOR_TEST); };
  const glow = o => { const w = Math.max(8, o.w >> 2), h = Math.max(8, o.h >> 2), a = tgt('t', w, h), b = tgt('g', w >> 1, h >> 1), c = tgt('u', w >> 1, h >> 1); quad(D.dn, o, a, 1, 1); quad(D.dn, a, b, 1, 1); for (const r of [1, 2.3]) { quad(D.bl, b, c, r, 0); quad(D.bl, c, b, 0, r); } return b; };
  /* v: { tb, RN, d, t, asp, Z, par, e, ee, kick, push, rm, q }. Draws the cloud (w x h) and its glow, and gives both. st: only that part of what it needs, to have it ready; false when there is nothing left to do */
  const draw = (gl, v, w, h, st) => { if (G !== gl || !D) init(gl); ready(); gl.disable(gl.DEPTH_TEST); gl.disable(gl.BLEND); const end = () => { off(); gl.bindFramebuffer(gl.FRAMEBUFFER, null); };
    if (st !== undefined && !built()) return 'wait'; if (st !== undefined) { const k = st - BN - 1; if (k < 0) bake(); else if (k === 0) cloud(tgt('v0', w, h), v, 0, .03); else if (k === 1) glow(tgt('v0', w, h)); else tgt('v1', w, h); D.F = null; end(); return k < 2; }
    while (D.bk <= BN) bake(); if (D.F && (D.F.V.w !== w || D.F.V.h !== h)) D.F = null;
    if (v.tb < 6.3 || !D.F) { const V = tgt('v0', w, h); cloud(V, v); D.F = { V, g: glow(V), v, j: 0 }; D.i = 0; } /* while everything flies: all of it, every frame */
    else { const j = 1 - D.F.j, V = tgt('v' + j, w, h); if (!D.i) { D.S = v; cloud(V, v, 0, .5); D.i = 1; } else { cloud(V, D.S, .5, 1); D.F = { V, g: glow(V), v: D.S, j }; D.i = 0; } } /* once it only drifts: half of the next picture each frame, and what is shown follows the camera meanwhile */
    end(); return { ...D.F, late: D.F.v !== v }; };
  /* pic: what draw gave (or null: no cloud yet), pa, pb, m: the two pictures of the sky and how far from one to the other; f: [flash, dark, tb]; A, B: the camera of each */
  const mix = (gl, v, pic, pa, pb, m, f, w, h, A, B) => { if (G !== gl || !D) init(gl); ready(); const g = D.mx; gl.disable(gl.BLEND); full(g, null); gl.viewport(0, 0, w, h);
    [['pa', pa], ['pb', pb], ['va', pic ? pic.V.tex : pa], ['ba', pic ? pic.g.tex : pa]].forEach(([n, x], i) => { gl.activeTexture(gl.TEXTURE0 + i); gl.bindTexture(gl.TEXTURE_2D, x); gl.uniform1i(g.u(n), i); }); gl.activeTexture(gl.TEXTURE0); cams(g, v, h);
    gl.uniform4f(g.u('mx'), m, 0, pic ? 1 : 0, pic && pic.late ? 1 : 0); if (pic) gl.uniform4f(g.u('rc'), pic.v.e, pic.v.ee, pic.v.push, pic.v.par); gl.uniform4f(g.u('fl'), f[0], f[1], f[2], 0); gl.uniform1f(g.u('t'), v.t); gl.uniform4f(g.u('ra'), A.e, A.ee, A.push, A.par); gl.uniform4f(g.u('rb'), B.e, B.ee, B.push, B.par); gl.uniform4f(g.u('sc'), v.d, A.d, B.d, 0); gl.drawArrays(gl.TRIANGLES, 0, 3);
    if (pic && v.tb < 6 && !v.rm) { const s = D.st; gl.useProgram(s.p); cams(s, v, h); gl.uniform4f(s.u('md'), 1, 1.5, 1, 0); gl.enable(gl.BLEND); gl.blendFunc(gl.ONE, gl.ONE_MINUS_SRC_COLOR); buf(M, 'bs', M.S); [[3, 0], [4, 12], [2, 28]].forEach(([n, o], i) => { gl.enableVertexAttribArray(i); gl.vertexAttribPointer(i, n, gl.FLOAT, false, 36, o); }); buf(M, 'bi', M.I, gl.ELEMENT_ARRAY_BUFFER); gl.drawElements(gl.TRIANGLES, NS * 6, gl.UNSIGNED_SHORT, 0); gl.disable(gl.BLEND); }
    off(); return true; };
  return { reset() { G = D = null; if (M) for (const k of ['bs', 'bi']) delete M[k]; }, ready, draw, mix, ok: () => !!M, has: gl => G === gl && !!D, warm(gl) { if (G !== gl || !D) init(gl); ready(); }, free() { if (!D || !G) return; try { for (const o of Object.values(D.T)) { G.deleteTexture(o.tex); G.deleteFramebuffer(o.f); } if (D.nz) { G.deleteTexture(D.nz); G.deleteFramebuffer(D.nf); } } catch (e) {} D.T = {}; D.nz = D.nf = D.F = null; D.bk = D.i = 0; } };
})()

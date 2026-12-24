#extension GL_OES_standard_derivatives : enable
/* 4.0 Crown, one real place: the Earth at the origin and its ring on the plane y = 0, the camera anywhere (tools/crown/live/scene.js says where) */
uniform vec3 cp,rx,ry,rf,sd;uniform vec4 su,rg,rk,rw; /* where the camera is and which way it looks; sd: where the sun is; su: the sun in the picture, how strong; rg: the lens, how much of the ring there is, how far it has turned, how near the camera still is to its pieces; rk: how far away the camera is, how much the Moon has turned, how much the Earth has turned, how far the event has arrived; rw: a glint that runs round the ring: where, how strong */
uniform vec4 mn;uniform sampler2D em,ec,nm,rp,mm; /* mn: where the Moon is, and how big */
float n3(vec3 p){float i=floor(p.z),f=p.z-i;f=f*f*(3.-2.*f);return mix(vn(p.xy+i*vec2(37.1,17.7)),vn(p.xy+(i+1.)*vec2(37.1,17.7)),f);}
vec2 sph(vec3 v){float a=atan(v.z,v.x)*.1591549,b=fract(a+.5)-.5+.5;a+=.5;b=fract(a+.25)-.25;return vec2(fwidth(a)<=fwidth(b)+1e-5?a:b,asin(clamp(v.y,-1.,1.))*.3183099+.5);}
vec3 stars(vec3 d,float f,float th,float px){vec3 a=abs(d);vec2 g;float s;if(a.x>a.y&&a.x>a.z){g=d.yz/a.x;s=d.x>0.?1.:2.;}else if(a.y>a.z){g=d.xz/a.y;s=d.y>0.?3.:4.;}else{g=d.xy/a.z;s=d.z>0.?5.:6.;}
  g*=f;vec2 i=floor(g);float h=hs(i+s*31.7);if(h<th)return vec3(0.);vec2 q=fract(g)-.5-.6*(vec2(hs(i+3.+s),hs(i+5.+s))-.5);float r=length(q)/f,m=pow(hs(i+11.+s),7.),w=px*(.70+.8*m);return mix(vec3(.72,.83,1.),vec3(1.,.86,.72),hs(i+9.))*(.10+2.2*m)*exp(-r*r/(w*w))*(.8+.2*sin(t*(.8+2.*h)+h*400.));}
vec4 prof(float r){return texture2D(rp,vec2((r-1.235)/1.115,.5));}
float tauAt(float r){float x=(r-1.235)/1.115;float q=texture2D(rp,vec2(clamp(x,0.,1.),.5),1.5).r;return x>0.&&x<1.?q*q*3.:0.;}
/* the ring where a line of sight meets it: its light, and how much it hides (Chandrasekhar's formula for one scattering in a thin layer, from the lit side and from the other) */
vec4 ring(vec3 P,vec3 rd,float px,float tp){float r=length(P.xz);if(r<1.235||r>2.35)return vec4(0.);vec4 T=prof(r);float tau=T.r*T.r*3.,a=atan(P.z,P.x)-rg.z,w=px*tp;
  float om=pow(r,-1.5),aa=a+t*.16*om,cx=cos(aa),sx=sin(aa),cl=n3(vec3(cx*r*9.,sx*r*9.,r*46.)),c2=n3(vec3(cx*r*26.,sx*r*26.,r*110.));float fp=w/max(abs(rd.y),.12);cl=mix(cl,.5,smoothstep(.007,.020,fp));c2=mix(c2,.5,smoothstep(.0018,.0060,fp));float ck=mix(cl,c2,.45); /* (what is finer than a pixel is left out: it would only shimmer) */tau*=.70+.60*ck;                      /* the pieces bunch up along their orbits, and the inner ones run ahead */
  float mu=max(abs(rd.y),.035),m0=max(abs(sd.y),.05),A=1./mu,B=1./m0,ph=dot(rd,sd),lit=step(0.,sd.y*cp.y);
  float bk=.80+.55*pow(max(-ph,0.),3.),g=.80,fw=(1.-g*g)/pow(1.+g*g-2.*g*ph,1.5),f2=.121/pow(1.8836-1.88*ph,1.5),F=mix(bk,.30+.22*fw+.075*f2,T.b*.55+.05);
  float I=lit>.5?m0/(m0+mu)*(1.-exp(-tau*(A+B))):(abs(m0-mu)<.004?tau*A*exp(-tau*A):m0/(m0-mu)*(exp(-tau*B)-exp(-tau*A)));I=max(I,0.)*F+.020*(1.-exp(-tau*A));
  vec3 al=mix(mix(vec3(.62,.47,.36),vec3(1.,.88,.72),smoothstep(.10,.42,T.g)),mix(vec3(.98,.93,.90),vec3(.62,.74,.94),smoothstep(.62,.90,T.g)),smoothstep(.42,.68,T.g));al*=mix(.30,1.18,smoothstep(.22,.80,T.a))*(.80+.40*ck);
  float td=dot(P,sd),ds=length(P-sd*td),sh=td<0.?smoothstep(.945-.012*max(-td,0.),1.020+.022*max(-td,0.),ds):1.;vec3 rim=td<0.?vec3(1.,.42,.16)*exp(-pow((ds-.990)/.050,2.))*.16:vec3(0.);                                    /* the Earth's shadow lies across it, red at the edge like every sunset at once */
  vec3 L=(vec3(1.,.965,.91)*sh+rim)*1.12;vec3 fill=vec3(.050,.082,.150)*(1.-sh)*(.7+.6*ck); /* in the shadow it is still there: the Earth's own blue light lies on it */vec3 n=normalize(vec3(P.x,0.,P.z)),hv=normalize(sd-rd);float an=dot(vec3(-n.z,0.,n.x),hv),me=exp(-an*an/.050)*.95+exp(-an*an/.0045)*.55;L*=.74+me*mix(1.,.35,T.b)*(.55+.9*T.a)*mix(.25,1.,lit);   /* titanium, brushed round and round: it shines along two broad rays, as a turned disc does */
  L+=vec3(.16,.34,.80)*.11*max(.5+.5*dot(-n,sd)*-1.,0.)*pow(1.3/r,2.);
  float wv=rw.y*exp(-pow((fract((a+rg.z-rw.x)*.1591549+.5)-.5)*6.2832/.34,2.));L*=1.+2.6*wv;L+=fill;
  al*=mix(vec3(1.),vec3(1.06,.90,.70),smoothstep(.90,1.,ph)*.8);return vec4(al*L*I,1.-exp(-tau*A))*rg.y;}
/* the card's own backdrop, for the opening: deep blue-black space, its stars, the Earth's dark limb under a thin bright line of air (tools/evcards/crown.glsl) */
uniform vec3 ar,au,af;float cv(vec2 p){vec2 i=floor(p),f=p-i;f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1.,0.)),f.x),mix(hs(i+vec2(0.,1.)),hs(i+vec2(1.,1.)),f.x),f.y);}
float cf(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*cv(p);p=mat2(1.6,1.2,-1.2,1.6)*p+7.3;a*=.5;}return s;}
vec3 card(vec3 rd,float px){vec2 uv=1.75*vec2(dot(rd,ar),dot(rd,au))/max(dot(rd,af),.05);vec3 c=mix(vec3(.004,.005,.010),vec3(.010,.014,.028),smoothstep(-.5,.4,uv.y));float mw=dot(uv-vec2(-.05,.12),normalize(vec2(.55,1.)));c+=vec3(.16,.17,.24)*exp(-mw*mw/.018)*smoothstep(.36,.86,cf(mat2(.8,.6,-.6,.8)*uv*8.+3.))*.24;
  vec2 q0=uv-vec2(.10,-1.92);float r=length(q0)-1.735,lit=smoothstep(-.42,.34,uv.x+.05);
  if(r>-.01)for(int l=0;l<2;l++){float f=l==0?90.:46.;vec2 g=uv*f,i=floor(g);float h=hs(i+float(l)*17.);if(h>.95){vec2 q=fract(g)-.5-.6*(vec2(hs(i+3.),hs(i+5.))-.5);float d=length(q),w=max(l==0?.105:.058,px*f*.9);c+=mix(vec3(.75,.85,1.),vec3(1.,.88,.74),hs(i+9.))*(.16+2.2*pow(hs(i+11.),9.))*exp(-d*d/(w*w))*(.8+.2*sin(t*(1.+3.*h)+h*400.))*smoothstep(-.01,.02,r);}}
  if(r<0.){vec2 q=uv*vec2(5.,16.)+vec2(t*.05,0.);float cl=smoothstep(.45,.78,cf(q+cf(q*2.)*1.2));c=mix(vec3(.004,.012,.035),vec3(.018,.07,.17),exp(r*13.))*(.35+.9*lit)+vec3(.30,.42,.58)*cl*.30*lit*exp(r*7.);}
  c+=mix(vec3(.04,.22,.85),vec3(.35,.72,1.),lit)*exp(-abs(r)*(r>0.?46.:30.))*(.20+1.05*lit)+vec3(.85,.96,1.)*exp(-abs(r)*260.)*(.15+1.4*lit*lit);
  c=c*(1.+c*.10)/(1.+c*.62);return pow(clamp(c*1.16,0.,1.),vec3(.80));}
vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
void main(){float mA=0.;vec2 q0=camUV(UV());float asp=res.x/res.y;vec2 uv=vec2((q0.x-.5)*asp+cam.x*.004,.5-q0.y);float L=rg.x,px=1./(L*res.y);vec3 rd=normalize(rf*L+rx*uv.x+ry*uv.y),S=sd;vec3 cb=rg.w>.004?card(rd,px*1.75):vec3(0.);if(rg.w>.004){float s0=length(uv-su.xy);cb=1.-(1.-cb*mix(.55,1.,su.w))*exp(-(mix(vec3(1.,.46,.16),vec3(1.,.88,.72),su.w)*(4.*exp(-s0*s0*5200.)*smoothstep(.0,.35,su.w)+mix(.20,.30,su.w)*exp(-s0*mix(17.,10.,su.w))+.10*su.w*su.w*exp(-s0*4.2))));} /* before the sun is up the sky is black, with a thin warm glow where it will come */if(rg.w>.996){gl_FragColor=vec4(cb+dith(),1.);return;}
  float b=dot(cp,rd),d=b<0.?length(cp-rd*b):9.,D=length(cp),e=clamp((1.-d)/(px*max(-b,.05)*1.3)+.5,0.,1.);
  vec3 c=vec3(.0010,.0013,.0030);if(e<1.){vec3 nb=texture2D(nm,sph(rd)).rgb;nb*=nb;c+=nb*nb*.30+nb*.030;float sp=max(px,1./(L*1600.));c+=(stars(rd,95.,.86-.10*rg.w,sp*.75)*.55+stars(rd,52.,.88-.08*rg.w,sp*.9)+stars(rd,23.,.93-.05*rg.w,sp*1.4)*1.3)*(.55+1.4*dot(nb,vec3(.4)))*(1.+.8*rg.w);
    vec3 mo=mn.xyz-cp;float mb=dot(mo,rd),mq=length(mo-rd*mb);if(mb>0.&&mq<mn.w*1.5){float ma=clamp((mn.w-mq)/(px*mb*1.2)+.5,0.,1.);vec3 n=normalize(cp+rd*(mb-sqrt(max(0.,mn.w*mn.w-mq*mq)))-mn.xyz),n1=vec3(n.x*.93-n.y*.3676,n.x*.3676+n.y*.93,n.z);float cs=cos(rk.y),sn=sin(rk.y);vec3 q=vec3(n1.x*cs-n1.z*sn,n1.y,n1.x*sn+n1.z*cs),e3=normalize(vec3(-n1.z,0.,n1.x)+1e-5),nt=cross(e3,n1);
      vec4 T=texture2D(mm,sph(q));vec3 S1=vec3(S.x*.93-S.y*.3676,S.x*.3676+S.y*.93,S.z),N=normalize(n1-(e3*(T.g-.5)+nt*(T.b-.5))*2.7);float g0=dot(n1,S1),lt=max(dot(N,S1),0.)*smoothstep(-.10,.10,g0),mv=max(dot(n,-rd),0.),al=T.r*T.r;
      c=mix(c,vec3(1.,.965,.91)*al*lt/(lt+mv*.8+.05)*1.95+vec3(.030,.050,.095)*al*(.5+.5*mv),ma);c+=vec3(.55,.62,.80)*.020*exp(-max(mq-mn.w,0.)/(mn.w*.16))*(1.-ma);mA=ma;}} /* the Moon, far behind: grey, cratered, turning, lit by the same sun; its dark side holds a little of the Earth's light */
  float tE=1e4;if(d<1.)tE=-b-sqrt(max(0.,1.-d*d));float tp=abs(rd.y)>1e-4?-cp.y/rd.y:-1.;vec4 R=vec4(0.);bool bh=tp>-b;if(tp>0.&&rg.y>.003)R=ring(cp+rd*tp,rd,px,tp);
  float ss=length(uv-su.xy),bk=smoothstep(.90,.985,-dot(cp,S)/D);
  float thk=1.+45.*mA; /* against the bright Moon its thin edges must not turn to glass */
  if(bh)c=c*pow(1.-R.a,thk)+R.rgb;
  /* the air just outside its edge */
  if(b<0.){vec3 up=normalize(cp-rd*b);float al=max(d-1.,0.),dy=dot(up,S),lt=smoothstep(-.30,.35,dy),nk=1.-.62*rg.w,A=exp(-al/(.0095*nk)),A2=exp(-al/(.032*nk));
    vec3 bl=mix(vec3(.95,.36,.10),vec3(.17,.42,1.),smoothstep(-.20,.04,dy));vec3 o=bl*lt*(A*1.55+A2*.16)+vec3(.55,.80,1.)*lt*A*A*.75+vec3(.80,.94,1.)*exp(-al/.0016)*rg.w*(.35+1.1*lt);o+=mix(vec3(1.,.36,.10),vec3(1.,.82,.56),exp(-ss*8.))*(A*3.0+A2*.34)*(exp(-ss*6.5)*(1.+2.2*su.w)*1.6*(1.-.8*rg.w)+.30*bk)*su.z+vec3(.16,.38,1.)*A2*.20*bk*su.z;o+=vec3(.05,.20,.11)*exp(-abs(al-.018)/.004)*.05*(1.-lt);c+=o*(1.-e);}
  if(e>0.){float tt=d<1.?tE:-b;vec3 n=normalize(cp+rd*tt),m=vec3(n.x*cos(rk.z)-n.z*sin(rk.z),n.y,n.x*sin(rk.z)+n.z*cos(rk.z)),mc=vec3(n.x*cos(rk.z-t*.0035)-n.z*sin(rk.z-t*.0035),n.y,n.x*sin(rk.z-t*.0035)+n.z*cos(rk.z-t*.0035));
    float mu=max(dot(n,-rd),0.),m0=dot(n,S);vec2 u=sph(m),uc=sph(mc);vec4 M=texture2D(em,u);vec3 g=M.rgb*M.rgb;vec4 C=texture2D(ec,uc);float cl=C.r;if(rg.w>.01){float d1=n3(mc*70.)-.5,d2=n3(mc*230.+d1*4.)-.5;cl=clamp(cl+(d1*.60+d2*.58)*smoothstep(.02,.40,cl)*rg.w*1.5,0.,1.);} /* from close by, its clouds have a grain of their own */
    vec3 ts=S-n*m0,sc=vec3(ts.x*cos(rk.z)-ts.z*sin(rk.z),ts.y,ts.x*sin(rk.z)+ts.z*cos(rk.z));vec2 of=sph(normalize(mc+sc*.012))-uc;if(abs(of.x)>.1)of=vec2(0.);float cs=texture2D(ec,uc+of).r,cr=texture2D(ec,uc+of*.45).r;                                                              /* what lies toward the sun: shadows under the clouds, and light and dark on them */
    float day=smoothstep(-.02,.10,m0)*max(m0,0.)+.012*smoothstep(-.16,.04,m0);vec3 sun=vec3(1.,.975,.93)*2.5*exp(-vec3(.012,.040,.105)/(max(m0,0.)+.060));
    float hh=S.y!=0.?-n.y/S.y:-1.,rs=1.;if(hh>0.)rs=exp(-tauAt(length((n+S*hh).xz))/max(abs(S.y),.12))*.93+.07;rs=mix(1.,rs,rg.y);                                                                                                 /* the ring's own shadow, line for line */
    vec3 lt=sun*day*rs;float wa=M.a;vec3 G=g*lt*(1.-.62*cs);vec3 h=normalize(S-rd);float nh=max(dot(n,h),0.),fr=.02+.98*pow(1.-max(dot(h,-rd),0.),5.);G+=sun*rs*wa*(pow(nh,60.)*.085+pow(nh,14.)*.035)*(.35+fr*3.)*(.55+.9*n3(m*90.))*smoothstep(0.,.12,m0)*(1.-cs*.7);
    vec3 K=vec3(.90,.94,1.)*lt*(.62+.40*clamp((cl-cr)*2.6+.35,0.,1.))*mix(1.,.72,smoothstep(.55,1.,cl)*(1.-smoothstep(.0,.5,m0)));c=mix(c,vec3(0.),e);vec3 o=mix(G,K,cl*.94);
    float hz=1.-exp(-.052*(1.-.55*rg.w)/max(mu,.045));vec3 sky=(vec3(.17,.42,1.)*smoothstep(-.14,.24,m0)+vec3(1.,.40,.15)*exp(-pow((m0+.005)/.050,2.))*.30*(1.-.85*rg.w))*mix(1.,rs,.6);o=o*(1.-hz*.82)+sky*hz*1.05;
    float ng=1.-smoothstep(-.16,.03,m0);o+=(vec3(1.,.62,.27)*C.g+vec3(1.,.40,.12)*C.g*C.g*.8)*ng*(1.-.72*cl)*1.15;o+=vec3(.010,.014,.026)*ng*(.4+cl)*.5+vec3(.02,.03,.045)*ng*(M.r*.25)*.35;
    o+=vec3(1.,.55,.25)*exp(-ss*5.)*pow(1.-mu,7.)*su.z*1.5;c+=o*e;}
  if(!bh){float ra=1.-pow(1.-R.a,mix(7.,1.,1.-rg.y)*thk);c=c*(1.-ra)+R.rgb;} /* in front of the Earth it is thick enough to hide what lies behind: no line of air shines through it */
  /* the sun, as it clears the edge: a point too bright to look at, its corona, a few fine rays */
  if(su.z>.001){vec2 v=uv-su.xy;float r=ss,an=atan(v.y,v.x),k=su.z*su.w,st=vn(vec2(an*5.+1.3,r*2.2-t*.05))*.6+vn(vec2(an*13.+7.,r*5.-t*.09))*.4;st=smoothstep(.10,1.05,st);
    float ry=pow(abs(cos(an*3.+.42)),220.)*(.55+.45*sin(an*2.+1.))+.35*pow(abs(cos(an*4.+1.1)),320.)*step(0.,sin(an*3.));c+=k*mix(vec3(1.,.66,.36),vec3(1.,.95,.86),exp(-r*14.))*(30.*exp(-r*r*52000.)*(1.-e)+.00130/(r*r+.00022)*exp(-r*4.2)*mix(1.,.45,e)+.20*exp(-r*7.)*mix(1.,.22,e)+ry*.40*exp(-r*10.)*(1.-rg.w)*mix(1.,.30,e)+.42*exp(-abs(v.y)*520.)*exp(-abs(v.x)*8.));
    c+=mix(vec3(1.,.84,.62),vec3(.55,.70,1.),smoothstep(.02,.30,r))*su.z*(.35+.65*su.w)*(st*.26*exp(-r*7.6)*(1.-.75*rg.w)+.10*exp(-r*10.))*(1.-e);}
  c=aces(c*1.12);c=pow(c,vec3(1./2.2));c=mix(c,cb,rg.w);gl_FragColor=vec4(c+dith(),1.);}

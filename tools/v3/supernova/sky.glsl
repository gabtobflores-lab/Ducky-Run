/* 1.9 Supernova. A young solar system: the star on the left, a thick turning disk of dust and broken rock, the eight planets in their true order, each cutting a long dark shaft
   of shadow through the cloud. The star swells, falls in on itself and explodes; the blast ploughs out through the dust and reaches the planets one after another, and what is
   left is a glowing remnant round a neutron star. One real space (the star at the origin, the disk on the plane y = 0): light, shadow and blast all agree. The dust is a true
   volume, marched through; its wisps and the surfaces come from our own atlas (tools/v3/supernova/atlas.py). ev.y runs 0..1 over DUR seconds */
uniform vec2 sp,ev;uniform float bk,fla;uniform sampler2D art;
const float DUR=26.,TB=9.4;const vec3 B0=vec3(0.00000,5.56231,17.11902),BF=vec3(0.08902,-0.42640,-0.90014),BR=vec3(0.99159,-0.04734,0.12048),BU=vec3(0.09399,0.90330,-0.41860);vec3 C0,CF,CR,CU; /* where the wide shot is taken from; and where the camera is now */
/* the film before the blast. It opens in the dark, right in front of the star: its edge, its fires, a small black world going by. Then the camera is drawn back and round, out past the planets, until the whole system lies there.
   It comes slowly nearer as the star swells, and is pulled in with everything else when it falls. shot: how far out (1: the wide shot), how far round, how high */
vec3 shot(float T){float e=smoothstep(1.55,4.75,T);e=mix(e,e*e*(3.-2.*e),.35);return vec3(exp(mix(log(.122+.004*T),0.,e)),-(1.50-.05*T)*(1.-smoothstep(1.35,4.9,T)),-.172*(1.-smoothstep(1.6,4.6,T)));}
vec3 aim(vec3 v,vec3 s){float c=cos(s.z),d=sin(s.z);v=vec3(v.x,c*v.y+d*v.z,c*v.z-d*v.y);c=cos(s.y);d=sin(s.y);return vec3(c*v.x-d*v.z,v.y,d*v.x+c*v.z);}
vec4 PL(int i){return i==0?vec4(0.902,0.498,0.018,1.031):i==1?vec4(1.324,-0.071,0.037,1.326):i==2?vec4(1.374,1.090,0.060,1.754):i==3?vec4(0.579,2.137,0.048,2.214):i==4?vec4(2.419,1.385,0.193,2.787):i==5?vec4(3.334,0.974,0.134,3.474):i==6?vec4(3.987,0.642,0.079,4.038):vec4(4.501,0.221,0.074,4.507);} /* x, z, size, distance from the star */
float dustT(float r,float a){r=r>12.8?25.6-r:r;return texture2D(art,vec2(a/6.28318,sqrt(clamp(r,0.,12.9)/13.)*.4985+.0008)).r;}
float starT(vec2 q){return texture2D(art,vec2(q.x,.5042+clamp(q.y,0.,1.)*.2178)).r;}
vec3 jupT(vec2 q){return texture2D(art,vec2(q.x,.7270+clamp(q.y,0.,1.)*.0811)).rgb;}
vec3 marsT(vec2 q){return texture2D(art,vec2(.006+clamp(q.x,0.,1.)*.238,.8145+clamp(q.y,0.,1.)*.1015)).rgb;}
float cl(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(264.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}                    /* ready-made cloud noise */
float cl_(vec2 p){return cl(p);}
float ridged(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(648.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}                /* and threads */
void main(){
  vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp-cam.x*.006,.5-uv.y);p*=max(1.,asp*1.55);
  float tq=ev.y*DUR-TB,T=tq+TB;vec3 sh0=tq>0.||fla<.5?vec3(1.,0.,0.):shot(T);float near=1.-smoothstep(.16,.62,sh0.x);C0=aim(B0,sh0);CF=aim(BF,sh0);CR=aim(BR,sh0);CU=aim(BU,sh0);
  if(tq<0.)p=vec2(-.1385,.165)+(p-vec2(-.1385,.165)-vec2(-.105,.030)*near)*(mix(1.,.86,smoothstep(1.6,4.6,T))-.07*smoothstep(4.4,8.6,T)-.17*pow(smoothstep(8.55,9.4,T),2.));if(tq>0.){float e=1.-exp(-tq*.85),e2=e+1.15*smoothstep(1.5,16.6,tq);p=vec2(-.1385,.165)+(p-mix(vec2(-.1385,.165),vec2(-.012,.120),e*e*(3.-2.*e)))*(1.+.34*e2);}   /* the blast throws the camera back: it recoils and turns to face the star, so all of it can be seen */
  if(tq>0.){vec2 k0=p-vec2(-.1385,.165);if(fla>.5)p=k0*(1.-.05*exp(-tq*3.2)*sin(tq*15.))+vec2(-.1385,.165);}   /* the blast gives the whole view one short kick */
  vec3 rd=normalize(CF*1.370+CR*p.x+CU*p.y),ro=C0*(tq>0.?1.-.20*smoothstep(3.,16.,tq):sh0.x);   /* once it has burst, we drift in toward it */
  float tb=T-TB,sw=smoothstep(3.0,8.6,T),big=pow(smoothstep(2.4,8.9,T),1.35),fall=smoothstep(8.6,9.4,T),on=step(0.,tb),Rs=tb>0.?2.15*pow(tb,.70):0.;
  float beat=sw*(1.-fall)*(.5+.5*sin(T*T*.62));float R0=.558*(1.+1.42*big+.05*beat)*(1.-.94*fall)*(1.-on)+.012*on;
  
  float Lm=(1.+.35*sw+.25*beat)*(1.-.93*fall)*(1.-on)+on*(2.6*exp(-tb*.95)+1.5*exp(-tb*.12)+.55);
  vec3 warm=mix(vec3(1.,.80,.56),vec3(1.,.62,.36),sw*(1.-on));warm=mix(warm,mix(vec3(.80,.90,1.10),vec3(.86,.70,1.02),smoothstep(.6,4.,tb)),on);
  float arc=(ev.y-.13)*.12,ca=cos(arc),sa0=sin(arc);                                                     /* the camera's slow arc round the star */
  float OT=(T<TB?T:TB+(T-TB)*.45)-4.2;   /* the planets go round, the nearer the faster, as the dust does; at 4.2 s they stand in line */
  vec4 W[8];for(int i=0;i<8;i++){vec4 q=PL(i);float an=arc+.24*OT/(q.w*sqrt(q.w)+.6),co=cos(an),si=sin(an);if(i<4)q.z*=1.-on*smoothstep(.35,2.6,Rs-q.w);W[i]=vec4(co*q.x-si*q.y,si*q.x+co*q.y,max(q.z,.0004),q.w);}   /* (the small ones do not outlast the blast) */
  /* the night beyond */
  vec3 col=vec3(.006,.006,.010)+vec3(.014,.014,.022)*smoothstep(.35,.8,cl(p*3.1+4.));
  float rq=rd.y<-.02?length((ro-rd*ro.y/rd.y).xz):99.;if(rq>9.5||rq<Rs){vec2 g=(p-vec2(sh0.y,sh0.z)*1.37)*46.;for(int k=0;k<2;k++){vec2 c=floor(g),o=fract(g)-.5;float h=hs(c+float(k)*17.);vec2 q=o-(vec2(hs(c+3.1),hs(c+7.7))-.5)*.7;col+=mix(vec3(1.,.86,.72),vec3(.76,.85,1.),hs(c+5.))*smoothstep(.10*h+.02,.0,length(q))*step(.86,h)*(.55+.25*sin(t*(1.+2.*h)+h*30.));g=g*1.9+11.;}}
  float bb=dot(ro,rd);vec3 np=ro-rd*bb;float dm=length(np);vec2 sd=vec2(dot(np,CR),dot(np,CU));float sa=atan(sd.y,sd.x);
  /* the nearest solid thing */
  float ts=1e5;int id=-1;vec3 N=vec3(0.);vec4 Q=vec4(0.);float aa=1.;
  if(dm<R0){ts=-bb-sqrt(R0*R0-dm*dm);id=9;N=(ro+rd*ts)/R0;}
  for(int i=0;i<8;i++){vec4 q=W[i];vec3 o=ro-vec3(q.x,0.,q.y);float b=dot(o,rd),c=dot(o,o)-q.z*q.z,h=b*b-c;if(h>0.){float d=-b-sqrt(h);if(d<ts){ts=d;id=i;N=(o+rd*d)/q.z;Q=q;aa=smoothstep(0.,min(.8,sqrt(-b*2.2/(res.y*q.z))),sqrt(h)/q.z);}}}
  {vec4 e=W[2];vec3 mc=vec3(e.x+.19*cos(t*.55+.6),.035,e.y+.19*sin(t*.55+.6)),o=ro-mc;float b=dot(o,rd),h=b*b-dot(o,o)+.0007;if(h>0.&&W[2].z>.03){float d=-b-sqrt(h);if(d<ts){ts=d;id=8;N=(o+rd*d)/.0265;Q=vec4(mc.xz,.0265,e.w);aa=smoothstep(0.,.3,sqrt(h)/.0265);}}}   /* the Moon */
  float an_=T*T*.62-1.5708,b0=floor(an_/6.28318),ag0=T-sqrt(max(1.5708+b0*6.28318,0.)/.62),ag1=T-sqrt(max(1.5708+(b0-1.)*6.28318,0.)/.62),pu=(1.-on)*(1.-fall)*smoothstep(3.4,6.,T);   /* the star's heart beats, faster and faster: how long since the last, and the one before */
  /* the dust: a march through a real, flaring cloud, lit by the star through the dust in front of it, with the planets' shadows cut out of it */
  vec3 dc=vec3(0.);float tr=1.,tp=rd.y<-.02?-ro.y/rd.y:1e5;vec3 dB=vec3(0.);float tB=1.;
  if(tp<34.&&!(id==9&&ts<tp*.86&&near>.5&&N.y>.25)){vec3 P0=ro+rd*tp;float r0=length(P0.xz),hh=.014+.017*r0,ds=min(hh*1.9/-rd.y,1.4),jt=h12(gl_FragCoord.xy)-.5;
    float wd=.60/(r0*sqrt(r0)+.6),ph=t*.057,f1=fract(ph),f2=fract(ph+.5),mx=abs(f1-.5)*2.,an0=atan(P0.z,P0.x)-arc;
    float pull=1.5*fall*fall*(1.-on),ou=13.4+3.8*on;if(r0<ou&&tb<4.4&&(on>0.||r0>R0*mix(.72,1.10,near))){   /* (by then the blast has cleared it all away) */
      float sh=1.,pk=1.;for(int i=0;i<8;i++){vec4 q=W[i];vec2 e=P0.xz-q.xy,u=q.xy/q.w;float s2=dot(e,u);if(i>1)pk*=.10+.90*smoothstep(1.,i==5?3.1:1.9,length(e)/q.z);if(s2<0.)continue;float w=abs(e.x*u.y-e.y*u.x),kk=q.z*1.04+(i<4?.0:.045)*s2,pn=q.z*(.22+.30*s2)+.012+(i<4?.05:.03)*s2;sh*=1.-.92*smoothstep(kk+pn,kk-pn,w)*smoothstep(0.,q.z,s2)*exp(-s2*(i<3?.95:i<4?.75:.05));}   /* the shadows; and each big planet has swept its own path clear */
      sh=mix(sh,1.,on*smoothstep(0.,1.2,tb)*.6);
      float ed=pow(smoothstep(R0*mix(.72,1.10,near),R0+mix(.28,.66,near),r0),1.1)*smoothstep(ou,9.+3.4*on,r0)*(1.-on*max(.55*smoothstep(.15,1.6,tb),max(smoothstep(-1.5,2.,Rs-r0),smoothstep(1.1,3.2,tb)))),gp=1.-.45*exp(-pow((r0-3.45)/.17,2.))-.35*exp(-pow((r0-5.75)/.16,2.)),fw=.5+.5*dot(P0.xz,C0.xz)/(r0*length(C0.xz)),fx=dot(P0.xz,CR.xz)/r0,fl=(1.62/(1.+.070*pow(r0,2.75))+.022)*mix(.46,1.18,fw)*(1.-.95*fx*(fw*2.-1.)*smoothstep(1.,2.2,r0)*mix(1.,.15,smoothstep(3.0,5.0,r0)))+mix(.085,.044,on)*fw*fw*smoothstep(2.6,5.0,r0)*smoothstep(13.2,6.0,r0);
      vec3 alb=mix(vec3(.98,.84,.70),vec3(.765,.765,.76),smoothstep(1.3,4.0,r0)),lt=alb*mix(warm,vec3(.97,.96,.95),(.10+.80*smoothstep(1.4,3.8,r0))*(1.-on))*Lm*fl*sh*(1.-.84*near*smoothstep(.75,1.7,r0));if(pu>0.){float q0=(r0-R0-ag0*6.5)/(.30+.10*r0),q1=(r0-R0-ag1*6.5)/(.30+.10*r0),pl=exp(-q0*q0)*exp(-ag0*.8)+exp(-q1*q1)*exp(-ag1*.8);lt*=1.+pu*pl*(2.2+.35*r0)*vec3(1.25,.95,.66);}   /* and every beat runs out through the dust as a ring of light */
      vec3 gw=vec3(0.);if(on>0.){float g0=smoothstep(.5,3.4,tb)*(.16+.84*exp(-max(tb-1.5,0.)*.20)),nr0=smoothstep(13.5,4.,r0),kk=cl_(P0.xz*.30+vec2(3.1,t*.012)),kr=ridged(P0.xz*vec2(.34,.62)+(vec2(kk,cl_(P0.xz*.21+7.))-.5)*1.3+vec2(t*.010,0.));gw=(mix(vec3(.07,.13,.40),vec3(.66,.27,.20),clamp(nr0*nr0+(kk-.5)*1.3,0.,1.))*(.62+.55*nr0)+vec3(.05,.12,.30)*exp(-tb*.18))*g0*(.55+1.2*smoothstep(.30,.75,kk)+3.4*pow(kr,3.5))*(.75+.45*fw)*mix(1.,.30,smoothstep(5.,9.5,tb));}   /* the cloud overhead lights the dust below: ember close to it, night blue further out */
      float cl=1.,fr0=0.,wE=0.;if(on>0.){cl=smoothstep(Rs-.8,Rs+.2,r0);fr0=(r0-Rs)/(.07+.035*Rs);wE=exp(-tb*.09)*(1.-smoothstep(2.2,4.4,tb));}
      float nr=smoothstep(1.2,4.2,r0),rw=sqrt(r0)*3.55;rw=abs(fract(rw*.5)*2.-1.)*.94+.03;                                              /* the finest streaks, drawn along the orbits */
      float fa=mix(dustT(rw*rw*13.,an0*2.-wd*(f1-.5)*14.+.7+pull*2.),dustT(rw*rw*13.,an0*2.+2.9-wd*(f2-.5)*14.),mx),fine=(fa-.42)*mix(.60,.34,nr)*(1.-.5*smoothstep(4.,7.,r0));
      float jw=mix(.45,.10,smoothstep(2.6,4.6,r0));for(int k=0;k<6;k++){float s=(float(k)+.5+jt*jw)/6.*2.-1.,tk=tp+s*ds;vec3 P=ro+rd*tk;float r=length(P.xz),an=an0+(dot(P.xz-P0.xz,vec2(-P0.z,P0.x))/(r0*r0)),y=P.y/hh,ln=y*.020;
        float n1=dustT(r+ln*r+pull,an-wd*(f1-.5)*7.),n2=dustT(r+ln*r+pull,an+2.2-wd*(f2-.5)*7.),n=mix(n1,n2,mx);n=clamp((n-.5)*(1.28+.42*(1.-abs(2.*mx-1.)))*(1.-.66*nr)+.49,0.,1.);
        n=clamp(n*(1.-.22*nr)+fine*(.40+.8*n),0.,1.);
        float up=mx<.5?dustT(r*.965,an-wd*(f1-.5)*7.):dustT(r*.965,an+2.2-wd*(f2-.5)*7.);                 /* what stands between this wisp and the star */
        float dn=exp(-y*y*1.4)*(.42+1.7*n*n)*ed*gp*pk;vec3 em=lt*(.34+.92*exp(-up*up*1.5))*(mix(.22,.36,nr)+mix(1.10,.86,nr)*n)+gw*(.26+6.0*n*n*n);
        if(on>0.){float wv=exp(-fr0*fr0)*(.04+1.9*n*n)+exp(-max(-fr0,0.)*.55)*step(fr0,0.)*.36*n*n;wv*=wE;dn=dn*mix(.62,1.,cl)+wv*.5*exp(-y*y);em=mix(em,mix(vec3(1.,.30,.09),vec3(1.,.90,.74),exp(-fr0*fr0*2.2)*exp(-tb*.10)*n)*3.4,clamp(wv*1.6,0.,1.));float q0=(r0-Rs*(1.+.035*(n-.5)))/(.045+.010*Rs);em+=(vec3(2.6,1.35,.46)*exp(-q0*q0)+vec3(1.5,.34,.16)*exp(-max(-q0,0.)*.42)*step(q0,0.)*.30)*(.08+3.2*n*n*n)*wE*smoothstep(.5,2.5,tb);}   /* the blast ploughing through: a burning front, the dust behind it swept thin */
        float al=1.-exp(-dn*(1.15+.10*r)),fr=clamp((tk-ts)/(ds*.33)+.5,0.,1.);if(id>=0&&id<9)al*=mix(mix(1.,.30,aa),1.,fr);if(id==9)al*=mix(mix(1.,.03+.30*n*n*smoothstep(1.2,2.4,r),smoothstep(.05,.50,-dot(N,rd))),1.,fr);                             /* in front of the solid thing, or behind it */
        dc+=tr*em*al*(1.-fr);tr*=1.-al*(1.-fr);dB+=tB*em*al*fr;tB*=1.-al*fr;}}
  }
  /* solids */
  vec3 so=vec3(0.);float sA=0.;
  if(id==9){vec3 n=vec3(dot(N,CR),dot(N,CU),-dot(N,CF));vec2 m=n.xy/(.60+.40*n.z)+vec2(t*.006,0.);
    vec2 w=vec2(cl(m*1.7+vec2(2.1,t*.010)),cl(m*1.7+vec2(5.3-t*.009,.7)))-.5;float A=cl(m*1.75+w*1.9+vec2(3.4,1.1)),G=cl(m*4.2+w*2.6-t*.012),H=cl(m*11.+w*4.+t*.02),f=starT(vec2(m.x*.12+.4,m.y*.26+.5)+w*.05);   /* broad mottles, granules in them, and fine threads over all */
    float cz=near,fi=0.,nt=0.,gr=.5;if(cz>.01){float H2=cl(m*25.+w*7.+t*.03),r1=ridged(m*3.7+w*1.7+vec2(t*.004,1.3)),r2=ridged(m*9.5+w*3.+4.7);nt=(r1-.5)*.75+(r2-.5)*.60+(H2-.5)*.50;gr=cl(m*17.+w*9.-t*.02)*.55+H2*.45;fi=pow(smoothstep(.62,.93,ridged(m*1.15+w*1.1+vec2(6.1,2.2+t*.003))),1.5);}   /* from close by: a net of bright threads, and dark ropes of cooler gas hanging over it */
    float k=clamp(.58-.10*cz+(A-.5)*mix(1.40,1.75,cz)+(G-.5)*.95+(H-.5)*.42+(f-.5)*.30+nt*cz*.95+.10*smoothstep(-.1,-.8,n.y),0.,1.);
    so=mix(vec3(1.85,.80,.31),vec3(2.2,1.06,.44),smoothstep(.10,.36,k));so=mix(so,vec3(2.55,1.34,.62),smoothstep(.34,.52,k));so=mix(so,vec3(3.0,1.76,.93),smoothstep(.50,.70,k));so=mix(so,vec3(4.2,2.8,1.8),smoothstep(.66,.88,k));
    so=mix(so,vec3(3.1,1.80,.95),.55*(1.-cz)*smoothstep(-.05,-.85,n.y));if(cz>.01){float kc=clamp(.56+(A-.5)*1.15+(G-.5)*.95+(H-.5)*.80+nt*.95+(gr-.5)*.55,0.,1.),mu0=clamp(n.z,0.,1.);vec3 sc=mix(vec3(.42,.040,.006),vec3(1.30,.27,.034),smoothstep(.10,.44,kc));sc=mix(sc,vec3(2.3,.92,.20),smoothstep(.40,.66,kc));sc=mix(sc,vec3(4.2,2.7,1.25),smoothstep(.64,.98,kc));sc*=.62+.80*gr;sc*=mix(vec3(.62,.44,.30),vec3(1.12),pow(mu0,.55));so=mix(so,sc*(1.-.80*fi),cz);}   /* deep red in the hollows, gold on the crests, white where it is hottest; darker toward its edge, as a real star is */so*=1.+.25*beat;so=mix(so,so*vec3(1.05,.72,.50),sw*(1.-fall)*.6);so=mix(so,so*vec3(1.05,.60,.36),big*.55*(1.-fall));{float cr=ridged(m*1.35+w*.5+vec2(1.7,.4)),c2=ridged(m*3.1+w*.9+4.),k0=smoothstep(6.2,8.8,T);so+=vec3(5.2,4.3,3.4)*(pow(smoothstep(.80-.42*k0,1.02-.30*k0,cr),2.)+.55*pow(smoothstep(.90-.38*k0,1.05-.22*k0,c2),2.))*k0*(.75+.25*sin(T*T*1.9));}so=mix(so,vec3(1.,.95,.88)*1.7,smoothstep(.55,1.,fall));so=mix(so,mix(vec3(4.4,2.45,1.75),vec3(3.6,1.70,.70),cz),mix(.90,.62,cz)*smoothstep(mix(.58,.42,cz),mix(.20,.0,cz),n.z));sA=smoothstep(0.,mix(.42,.10,cz),n.z);}
  else if(id>=0){vec3 c=vec3(Q.x,0.,Q.y),L=normalize(-c/Q.w-(CF*(id==3?.05:.42)+CR*.34-CU*(id==4?-.22:.10))*(1.-near));float day=dot(N,L),lit=smoothstep(-.10,.85,day);vec3 n=vec3(dot(N,CR),dot(N,CU),-dot(N,CF));vec2 m=mat2(.94,.34,-.34,.94)*n.xy;float mz=n.z,roll=t*.030;vec2 g=vec2(atan(m.x,mz)/6.28318+roll,.5-asin(clamp(m.y,-1.,1.))/3.14159);vec3 b=vec3(.5);
    float ht=on*smoothstep(-.10,.8,Rs-Q.w)*(.30+.70*exp(-max(0.,Rs-Q.w-1.)*.30)),hot=ht*(.55+.45*exp(-max(0.,Rs-Q.w)*.22));                 /* the blast has reached it */
    float fb=cl(vec2(g.x*9.+Q.x*7.,g.y*6.+Q.y*3.));
    if(id==0)b=vec3(.60,.50,.43)*(.55+.8*fb);
    else if(id==1)b=mix(vec3(.80,.56,.32),vec3(1.,.88,.66),fbm3(vec2(g.x*8.+fb,g.y*14.)));
    else if(id==2){b=mix(vec3(.05,.17,.42),vec3(.24,.38,.18),smoothstep(.52,.60,fb));b=mix(b,vec3(.95),smoothstep(.52,.75,fbm3(vec2(g.x*13.+3.,g.y*16.)))*.85);b=mix(b,vec3(.52,.48,.56)*(.6+.8*fb),.42);}
    else if(id==8)b=vec3(.60,.58,.56)*(.6+.7*fb);
    else if(id==3){vec3 a=marsT(vec2(.5,.52)+m/(.62+.52*mz)*vec2(.41,-.42)+vec2(sin(t*.05)*.03,0.));float l=dot(a,vec3(.35,.5,.15));                /* Mars, painted with our own volcano's rock */
      b=mix(mix(vec3(.20,.070,.050),vec3(.72,.27,.13),smoothstep(.08,.50,l)),vec3(1.,.62,.34),smoothstep(.46,.80,l));b=mix(b,a*1.05,.35+.65*ht);b=mix(vec3(.62,.36,.20)*(.55+.7*l),b,.35+.65*ht);b*=.84+.32*fb;}
    else if(id==4){b=jupT(vec2(g.x,g.y));b=mix(vec3(dot(b,vec3(.3,.6,.1))),b,.42);float k=vn(vec2(g.y*19.+.35*(fb-.5),9.))*.7+vn(vec2(g.y*47.+.5*fb,3.))*.3;vec3 bd=mix(vec3(.44,.29,.21),vec3(.94,.82,.69),smoothstep(.22,.74,k));bd=mix(bd,vec3(.56,.27,.17),smoothstep(.022,.008,abs(g.y-.52))*.8);bd=mix(bd,vec3(.95,.87,.78),smoothstep(.56,.70,g.y)*.75);b=mix(b,bd,.72);b=mix(vec3(dot(b,vec3(.34))),b,.44)*mix(1.15,.60,smoothstep(.70,.34,g.y))*vec3(1.05,.95,.94);}
    else if(id==5){float k=vn(vec2(g.y*26.+.2*fb,4.));b=mix(vec3(.76,.58,.45),vec3(1.08,.93,.80),k);}
    else if(id==6)b=mix(vec3(.24,.74,.96),vec3(.46,.92,1.08),vn(vec2(g.y*9.,1.)));
    else b=mix(vec3(.02,.14,.95),vec3(.08,.32,1.35),vn(vec2(g.y*12.+fb,3.)));
    float I=(1.75*Lm/(1.+.014*Q.w*Q.w))*lit;so=b*((id==6||id==7?vec3(1.):warm)*min(I,2.4)+vec3(.040,.038,.046)+vec3(.060,.045,.032)*(1.-on)+vec3(.08,.04,.025)*on);
    float fr=pow(1.-max(n.z,0.),3.);so+=b*warm*fr*smoothstep(-.25,.6,day)*.6*min(Lm,2.);if(id==2||id==6||id==7)so+=vec3(.22,.48,.95)*fr*(.10+lit*.8);
    if(id==5)so*=1.-.6*smoothstep(.09,.02,abs(dot(N,normalize(vec3(.16,.95,.26)))-.16));               /* the ring's shadow on Saturn */
    if(ht>0.){float cr=ridged(m*(id==3?1.5:id==4?3.4:2.1)/(.65+.45*mz)+Q.x*5.+fb*.4),mol=smoothstep(.42,.95,cr*.75+day*.45+.25*hot);                                                  /* the ground breaking open and melting, first where it faces the blast */
      vec3 lv=mix(vec3(.55,.07,.03),vec3(1.,.42,.10),smoothstep(.1,.6,mol));lv=mix(lv,vec3(1.,.86,.50),smoothstep(.62,1.,mol));
      if(id==3){float gg=smoothstep(.20,.75,dot(b,vec3(.5,.4,.1)));so=mix(so,b*(.42+1.15*lit+.55*hot)+lv*.35*gg*hot,ht);}else so=mix(so,so*.45+lv*(.45+1.1*dot(b,vec3(.34)))*(.30+.9*lit+.5*hot),ht*.95);so+=vec3(1.,.45,.15)*fr*(.5+.8*smoothstep(-.3,.6,day))*hot;so=mix(so,so*vec3(1.75,.95,.55)+vec3(.55,.13,.03)*(.35+mol),ht*.85);}
    sA=aa;}
  /* Saturn's rings */
  vec4 ri=vec4(0.);{vec4 q=W[5];vec3 c=vec3(q.x,0.,q.y),ax=normalize(vec3(.16,.95,.26));float dn=dot(rd,ax),tt=dot(c-ro,ax)/dn;vec3 h=ro+rd*tt-c;float r=length(h)/q.z;if(r>1.32&&r<2.22){float k=vn(vec2(r*26.,1.))*.6+vn(vec2(r*61.,5.))*.4,a=smoothstep(1.32,1.40,r)*smoothstep(2.22,2.15,r)*(.70+.30*k)*(1.-.80*smoothstep(.040,.018,abs(r-1.95)));
      vec3 u=c/q.w;float s=dot(h,u),w=length(h-u*s);float sh=1.-.9*smoothstep(q.z*1.03,q.z*.94,w)*step(0.,s),ht=on*smoothstep(0.,.8,Rs-q.w);ri=vec4(mix(vec3(.46,.34,.26),vec3(.98,.80,.62),k)*warm*min(1.35*Lm,2.2)*sh,a*(1.-ht*.75));ri.rgb+=vec3(1.,.4,.1)*ht*k*1.4;if(id>=0&&ts<tt)ri.a=0.;}}
  /* by depth: the dust behind, the solid thing, the dust in front */
  if(tp<34.)col*=mix(1.,.04,smoothstep(13.4,10.,length((ro+rd*tp).xz))*(1.-.9*on*smoothstep(-.5,.5,Rs-length((ro+rd*tp).xz))));  /* no star shines through the disk */
  col=col*tB+dB;
  col=mix(col,so,sA);col=mix(col,ri.rgb,ri.a);
  col=col*tr+dc;
  /* broken rock in the belts: dark, jagged, a lit edge toward the star */
  if(tp<ts){vec3 P=ro+rd*tp;float r=length(P.xz),bl=exp(-pow((r-1.63)/.075,2.))*3.0+exp(-pow((r-2.42)/.12,2.))*3.0+.016*smoothstep(1.,2.,r)*smoothstep(7.5,5.,r);if(bl>.03){float gone=on*smoothstep(0.,.4,Rs-r);
    vec2 er=P.xz/r,ei=normalize(vec2(er.x,er.y*.36));
    for(int k=0;k<2;k++){float den=k==0?10.5:20.,ring=floor(r*den),rr=(ring+.5)/den,cn=floor(6.28318*rr*den),av=(atan(P.z,P.x)-arc)/6.28318-t*.0382/(rr*sqrt(rr)+.6)+hs(vec2(ring,3.)),cx=av*cn;vec2 c=vec2(ring,mod(floor(cx),cn)+float(k)*77.),o=vec2(fract(r*den)-.5,fract(cx)-.5);float h=hs(c);
      if(h<bl*(k==0?.95:1.7)*(.12+2.1*smoothstep(.38,.68,vn(vec2(cx*.21+ring*.08,ring*.5))))){vec2 z=o-(vec2(hs(c+2.),hs(c+9.))-.5)*.36,e=er*z.x+vec2(-er.y,er.x)*z.y;e.y*=.36;float a=atan(e.y,e.x),sz=(.030+.100*pow(hs(c+4.),2.6))*(k==0?1.:1.15),jag=1.+.26*(vn(vec2(a*1.6+h*90.,h*30.))-.5)*2.+.14*sin(a*3.+h*50.),m=smoothstep(sz,sz*.74,length(e)*jag);   /* solid lumps, as round from here as from above */
        vec3 rc=mix(vec3(.022,.016,.013),vec3(.46,.34,.24)*Lm*1.5/(r*.55+.6),smoothstep(-.15*sz,-1.0*sz,dot(e,ei)+(vn(e*4./sz+h*9.)-.5)*sz*.7)*.75);col=mix(col,rc,m*(1.-gone)*.92);}}}}
  /* the star's light in the air */
  {float d=max(dm-R0,0.),g=exp(-d*30.)*1.75+exp(-d*3.5)*.48+exp(-d*.55)*.065,ry=on>0.?0.:vn(vec2(sa*5.,t*.10))*.6+vn(vec2(sa*13.,t*.16+4.))*.4;g*=.86+.30*ry*smoothstep(0.,.8,d);
    col+=mix(vec3(1.,.66,.42),vec3(1.,.69,.52),exp(-d*7.))*g*(1.-.9*(id==9?sA:0.))*((id>=0&&id<9&&ts<-bb)?1.-(dm<R0?1.:aa)*(.55+.42*exp(-d*9.)):1.)*(1.-on)*(1.-.75*fall)*(1.+.35*sw+.35*beat);}
  /* its fires: great arches of glowing gas standing on its edge, woven of threads that stream along them; the more it swells, the higher they throw */
  if(on<.5&&fall<.9){float rr=dm/R0,th=smoothstep(1.9,1.,rr);if(rr>.985&&th>0.){vec3 pr=vec3(0.);for(int i=0;i<5;i++){float fi=float(i),a0=-2.05+fi*1.02+.22*sin(fi*7.3)+t*.006,wd=.12+.075*hs(vec2(fi,3.)),hg=(.15+.22*hs(vec2(fi,8.)))*(1.+.9*sw+.18*sin(t*.5+fi*2.)),x=(fract((sa-a0)/6.28318+.5)-.5)*6.28318,y=rr-1.;if(abs(x)>wd*2.||y>hg*2.3)continue;
      vec2 wb=(vec2(cl(vec2(x*5.+fi,y*5.-t*.05)),cl(vec2(x*5.+fi+3.,y*5.+t*.04)))-.5);vec2 e=vec2(x/wd,y/hg)+wb*.55;float l=length(e),al=atan(e.y,e.x),nz=ridged(vec2(al*.42+t*.045*(hs(vec2(fi,1.))>.5?1.:-1.)+fi,l*1.5+fi*2.1)),band=smoothstep(.42,.86,l)*smoothstep(1.22,.96,l),ft=smoothstep(.30,.0,y/hg);
      float n9=ridged(vec2(al*1.1+t*.08+fi*3.,l*3.4+fi)),st=pow(nz,2.2)*1.6+pow(n9,3.)*1.5;pr+=mix(vec3(1.,.17,.035),vec3(1.,.60,.24),clamp(st*.55,0.,1.))*band*(.16+2.5*st)*(1.+1.4*ft);pr+=vec3(1.,.20,.05)*exp(-l*l*1.2)*.22;}
    float sp=vn(vec2(sa*95.,t*.25))*.6+vn(vec2(sa*230.,t*.4+3.))*.4;pr+=vec3(1.,.34,.10)*exp(-max(rr-1.,0.)/(.010+.022*sp*sp))*1.4;   /* and a short fur of flame all the way round */
    float hid=(id>=0&&id<9)?1.-aa:1.;col+=pr*smoothstep(.985,1.004,rr)*th*hid*(1.-fall)*mix(.75,1.5,near)*(.45+.55*tr);}}
  if(on<.5)for(int i=0;i<2;i++){vec4 q=W[i];vec3 w0=vec3(q.x,0.,q.y)-ro;float d=length(w0-rd*dot(w0,rd)),k=smoothstep(.16,.0,q.w-R0)*smoothstep(-.42,-.02,q.w-R0)*(1.-fall);col+=(vec3(1.,.86,.66)*exp(-d*d*150.)*2.6+vec3(1.,.52,.22)*exp(-d*7.)*.8)*k;}   /* a planet taken in: a splash of light */
  /* the blast itself is drawn live over this picture (gas.js): here, how far it has come */
  float RN=4.05*(1.-exp(-.80*pow(max(tb,0.),.85)))+.055*max(tb,0.);
  float in0=(id>=0&&id<9&&ts<-bb+1.)?mix(0.,mix(1.,.10,smoothstep(6.5,9.,tb)),smoothstep(-.25,.35,RN*.9-Q.w)):1.;   /* a planet the blast has not reached yet stands dark against it; then the cloud hides it; and when that has cleared, there it is again, scorched */
  /* what the blast tears off each planet, streaming away from the star */
  if(on>0.)for(int i=0;i<8;i++){vec4 q=W[i];float h=smoothstep(0.,.7,Rs-q.w)*exp(-max(0.,Rs-q.w)*.16);if(h<.01)continue;vec3 c=vec3(q.x,0.,q.y),u=c/q.w,w0=ro-c;float b=dot(rd,u),d=dot(rd,w0),e=dot(u,w0),D=1.-b*b,s=(e-b*d)/D,tc=(b*e-d)/D;if(s<-q.z||tc>ts+q.z)continue;
      vec3 g=w0+rd*tc-u*s;float k=length(g)/(q.z*(1.02+.077*max(s,0.)/q.z)),sg=dot(g,CR)*.8+dot(g,CU);float Ls=s/q.z,fl=cl(vec2(Ls*.9-t*5.5,sg/q.z*3.5+float(i)*9.))*1.3-.15;
      float m=exp(-k*k*1.7)*smoothstep(.55,1.5,Ls)*exp(-max(Ls,0.)*.24)*smoothstep(.22,.75,fl+.25*exp(-Ls*.8));col+=mix(vec3(1.,.30,.08),vec3(1.,.82,.50),exp(-k*k*3.)*exp(-max(Ls,0.)*.35))*m*h*1.5;}
  /* its light on everything round it, and the shock: a thin, broken skin of light running ahead of the fire */
  if(on>0.){float o0=max(dm-RN*.80,0.)/(.35+RN*.62);col+=(vec3(.10,.26,.80)*exp(-o0*2.6)*.8*exp(-tb*1.1)+vec3(.05,.07,.24)*exp(-o0*1.1)*.30*exp(-tb*.10))*mix(1.,.6,smoothstep(.45,.8,uv.y));}   /* the air, faintly lit round it (its shock is gas.js's) */
  if(on<.5&&fla>.5)col*=smoothstep(.30,1.75,T)*mix(1.,.80,near);   /* it comes up out of black */
  col=sqrt(1.-exp(-max(col,vec3(0.))*.62));gl_FragColor=vec4(col+dith(),in0);}   /* light, kept fine in the dark parts; gas.js adds the blast and the flash and turns it into the picture */

/* 1.9 Supernova. A young solar system: the star on the left, a thick turning disk of dust and broken rock, the eight planets in their true order, each cutting a long dark shaft
   of shadow through the cloud. The star swells, falls in on itself and explodes; the blast ploughs out through the dust and reaches the planets one after another, and what is
   left is a glowing remnant round a neutron star. One real space (the star at the origin, the disk on the plane y = 0): light, shadow and blast all agree. The dust is a true
   volume, marched through; its wisps and the surfaces come from our own atlas (tools/v3/supernova/atlas.py). ev.y runs 0..1 over DUR seconds */
uniform vec2 sp,ev;uniform float bk,fla;uniform sampler2D art,blast;
const float DUR=26.,TB=9.4;const vec3 C0=vec3(0.00000,5.56231,17.11902),CF=vec3(0.08902,-0.42640,-0.90014),CR=vec3(0.99159,-0.04734,0.12048),CU=vec3(0.09399,0.90330,-0.41860);
vec4 PL(int i){return i==0?vec4(0.902,0.498,0.018,1.031):i==1?vec4(1.324,-0.071,0.037,1.326):i==2?vec4(1.374,1.090,0.060,1.754):i==3?vec4(0.579,2.137,0.048,2.214):i==4?vec4(2.419,1.385,0.193,2.787):i==5?vec4(3.334,0.974,0.134,3.474):i==6?vec4(3.987,0.642,0.079,4.038):vec4(4.501,0.221,0.074,4.507);} /* x, z, size, distance from the star */
float dustT(float r,float a){r=r>12.8?25.6-r:r;return texture2D(art,vec2(a/6.28318,sqrt(clamp(r,0.,12.9)/13.)*.4985+.0008)).r;}
float starT(vec2 q){return texture2D(art,vec2(q.x,.5042+clamp(q.y,0.,1.)*.2178)).r;}
vec3 jupT(vec2 q){return texture2D(art,vec2(q.x,.7270+clamp(q.y,0.,1.)*.0811)).rgb;}
vec3 marsT(vec2 q){return texture2D(art,vec2(.006+clamp(q.x,0.,1.)*.238,.8145+clamp(q.y,0.,1.)*.1015)).rgb;}
float cl(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(264.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}                    /* ready-made cloud noise */
float cl_(vec2 p){return cl(p);}
float ridged(vec2 p){p=fract(p/6.)*368.;return texture2D(art,vec2(648.+p.x,1672.+p.y)/vec2(1024.,2048.)).r;}                /* and threads */
/* the blast's own layers (tools/v3/supernova/blast.py): x, y, size of a tile; what comes back is light, unsqueezed */
float bq(vec2 q,vec3 T){q=clamp(q/1.42,-.985,.985)*vec2(.5,-.5)+.5;return texture2D(blast,(T.xy+q*T.z)/vec2(2048.,1024.)).r;}
float bl(vec2 q,vec3 T){float v=bq(q,T);return -log(1.-min(v*sqrt(v)*1.02,.9965));}
const vec3 WEB=vec3(0.,0.,1024.),FL0=vec3(1024.,0.,512.),FL1=vec3(1536.,0.,512.),HRT=vec3(1024.,512.,512.),HRO=vec3(1536.,512.,512.);
float rid3(vec3 q){float i=floor(q.z),f=q.z-i;f=f*f*(3.-2.*f);return mix(ridged(q.xy+i*vec2(1.37,2.61)),ridged(q.xy+(i+1.)*vec2(1.37,2.61)),f);}   /* the same threads as a volume */
void main(){
  vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp-cam.x*.006,.5-uv.y);p*=max(1.,asp*1.55);
  float tq=ev.y*DUR-TB;if(tq>0.){float e=1.-exp(-tq*.85);p=vec2(-.1385,.165)+(p-mix(vec2(-.1385,.165),vec2(-.012,.120),e*e*(3.-2.*e)))*(1.+.34*e);}   /* the blast throws the camera back: it recoils and turns to face the star, so all of it can be seen */
  if(tq>0.){vec2 k0=p-vec2(-.1385,.165);float k1=length(k0),k2=.1445*pow(tq,.62),kw=.010+.016*tq/(1.+tq*.3);p-=k0/max(k1,.001)*.030*exp(-pow((k1-k2)/kw,2.))*exp(-tq*.30);if(fla>.5)p=k0*(1.-.05*exp(-tq*3.2)*sin(tq*15.))+vec2(-.1385,.165);}   /* the shock wave bends the light it passes, and the blast gives the whole view one short kick */
  vec3 rd=normalize(CF*1.370+CR*p.x+CU*p.y),ro=C0;
  float T=ev.y*DUR,tb=T-TB,sw=smoothstep(3.5,8.5,T),fall=smoothstep(8.6,9.4,T),on=step(0.,tb),Rs=tb>0.?2.15*pow(tb,.70):0.;
  float beat=sw*(1.-fall)*(.5+.5*sin(T*T*.62));float R0=.558*(1.+.26*sw+.045*beat)*(1.-.94*fall)*(1.-on)+.012*on;
  float dark=smoothstep(8.5,9.25,T)*(1.-on),flash=fla*on*(smoothstep(0.,.07,tb)*exp(-max(tb-.16,0.)*2.3));
  float Lm=(1.+.35*sw+.25*beat)*(1.-.93*fall)*(1.-on)+on*(2.6*exp(-tb*.95)+1.5*exp(-tb*.12)+.55);
  vec3 warm=mix(vec3(1.,.80,.56),vec3(1.,.62,.36),sw*(1.-on));warm=mix(warm,mix(vec3(.80,.90,1.10),vec3(.86,.70,1.02),smoothstep(.6,4.,tb)),on);
  float arc=(ev.y-.13)*.12,ca=cos(arc),sa0=sin(arc);                                                     /* the camera's slow arc round the star */
  vec4 W[8];for(int i=0;i<8;i++){vec4 q=PL(i);W[i]=vec4(ca*q.x-sa0*q.y,sa0*q.x+ca*q.y,q.z,q.w);}
  /* the night beyond */
  vec3 col=vec3(.006,.006,.010)+vec3(.014,.014,.022)*smoothstep(.35,.8,cl(p*3.1+4.));
  float rq=rd.y<-.02?length((ro-rd*ro.y/rd.y).xz):99.;if(rq>9.5||rq<Rs){vec2 g=p*46.;for(int k=0;k<2;k++){vec2 c=floor(g),o=fract(g)-.5;float h=hs(c+float(k)*17.);vec2 q=o-(vec2(hs(c+3.1),hs(c+7.7))-.5)*.7;col+=mix(vec3(1.,.86,.72),vec3(.76,.85,1.),hs(c+5.))*smoothstep(.10*h+.02,.0,length(q))*step(.86,h)*(.55+.25*sin(t*(1.+2.*h)+h*30.));g=g*1.9+11.;}}
  float bb=dot(ro,rd);vec3 np=ro-rd*bb;float dm=length(np);vec2 sd=vec2(dot(np,CR),dot(np,CU));float sa=atan(sd.y,sd.x);
  /* the nearest solid thing */
  float ts=1e5;int id=-1;vec3 N=vec3(0.);vec4 Q=vec4(0.);float aa=1.;
  if(dm<R0){ts=-bb-sqrt(R0*R0-dm*dm);id=9;N=(ro+rd*ts)/R0;}
  for(int i=0;i<8;i++){vec4 q=W[i];vec3 o=ro-vec3(q.x,0.,q.y);float b=dot(o,rd),c=dot(o,o)-q.z*q.z,h=b*b-c;if(h>0.){float d=-b-sqrt(h);if(d<ts){ts=d;id=i;N=(o+rd*d)/q.z;Q=q;aa=smoothstep(0.,min(.8,sqrt(-b*2.2/(res.y*q.z))),sqrt(h)/q.z);}}}
  {vec4 e=W[2];vec3 mc=vec3(e.x+.19*cos(t*.10+.6),.035,e.y+.19*sin(t*.10+.6)),o=ro-mc;float b=dot(o,rd),h=b*b-dot(o,o)+.0007;if(h>0.){float d=-b-sqrt(h);if(d<ts){ts=d;id=8;N=(o+rd*d)/.0265;Q=vec4(mc.xz,.0265,e.w);aa=smoothstep(0.,.3,sqrt(h)/.0265);}}}   /* the Moon */
  /* the dust: a march through a real, flaring cloud, lit by the star through the dust in front of it, with the planets' shadows cut out of it */
  vec3 dc=vec3(0.);float tr=1.,tp=rd.y<-.02?-ro.y/rd.y:1e5;vec3 dB=vec3(0.);float tB=1.;
  if(tp<34.){vec3 P0=ro+rd*tp;float r0=length(P0.xz),hh=.014+.017*r0,ds=min(hh*1.9/-rd.y,1.4),jt=h12(gl_FragCoord.xy)-.5;
    float wd=.60/(r0*sqrt(r0)+.6),ph=t*.030,f1=fract(ph),f2=fract(ph+.5),mx=abs(f1-.5)*2.,an0=atan(P0.z,P0.x)-arc;
    float ou=13.4+3.8*on;if(r0<ou){
      float sh=1.,pk=1.;for(int i=0;i<8;i++){vec4 q=W[i];vec2 e=P0.xz-q.xy,u=q.xy/q.w;float s2=dot(e,u);if(i>1)pk*=.10+.90*smoothstep(1.,i==5?3.1:1.9,length(e)/q.z);if(s2<0.)continue;float w=abs(e.x*u.y-e.y*u.x),kk=q.z*1.04+(i<4?.0:.045)*s2,pn=q.z*(.22+.30*s2)+.012+(i<4?.05:.03)*s2;sh*=1.-.92*smoothstep(kk+pn,kk-pn,w)*smoothstep(0.,q.z,s2)*exp(-s2*(i<3?.95:i<4?.75:.05));}   /* the shadows; and each big planet has swept its own path clear */
      sh=mix(sh,1.,on*smoothstep(0.,1.2,tb)*.6);
      float ed=pow(smoothstep(R0*.72,R0+.28,r0),1.1)*smoothstep(ou,9.+3.4*on,r0),gp=1.-.45*exp(-pow((r0-3.45)/.17,2.))-.35*exp(-pow((r0-5.75)/.16,2.)),fw=.5+.5*dot(P0.xz,C0.xz)/(r0*length(C0.xz)),fx=dot(P0.xz,CR.xz)/r0,fl=(1.62/(1.+.070*pow(r0,2.75))+.022)*mix(.46,1.18,fw)*(1.-.95*fx*(fw*2.-1.)*smoothstep(1.,2.2,r0)*mix(1.,.15,smoothstep(3.0,5.0,r0)))+.044*fw*fw*smoothstep(2.6,5.0,r0)*smoothstep(13.2,6.0,r0);
      vec3 alb=mix(vec3(.98,.84,.70),vec3(.765,.765,.76),smoothstep(1.3,4.0,r0)),lt=alb*mix(warm,vec3(.97,.96,.95),(.10+.80*smoothstep(1.4,3.8,r0))*(1.-on))*Lm*fl*sh;
      vec3 gw=vec3(0.);if(on>0.){float g0=smoothstep(.5,3.4,tb)*(.42+.58*exp(-tb*.05)),nr0=smoothstep(13.5,4.,r0),kk=cl_(P0.xz*.30+vec2(3.1,t*.012)),kr=ridged(P0.xz*vec2(.34,.62)+(vec2(kk,cl_(P0.xz*.21+7.))-.5)*1.3+vec2(t*.010,0.));gw=(mix(vec3(.20,.13,.62),vec3(.80,.20,.52),clamp(nr0*nr0+(kk-.5)*1.5,0.,1.))*(.62+.55*nr0)+vec3(.05,.12,.34)*exp(-tb*.18))*g0*(.55+1.2*smoothstep(.30,.75,kk)+3.4*pow(kr,3.5))*(.75+.45*fw);}   /* the cloud overhead lights the dust below: rose close to it, violet and blue further out */
      float cl=1.,fr0=0.,wE=0.;if(on>0.){cl=smoothstep(Rs-.8,Rs+.2,r0);fr0=(r0-Rs)/(.07+.035*Rs);wE=exp(-tb*.09);}
      float nr=smoothstep(1.2,4.2,r0),rw=sqrt(r0)*3.55;rw=abs(fract(rw*.5)*2.-1.)*.94+.03;                                              /* the finest streaks, drawn along the orbits */
      float fa=mix(dustT(rw*rw*13.,an0*2.+wd*(f1-.5)*14.+.7),dustT(rw*rw*13.,an0*2.+2.9+wd*(f2-.5)*14.),mx),fine=(fa-.42)*mix(.60,.34,nr)*(1.-.5*smoothstep(4.,7.,r0));
      float jw=mix(.45,.10,smoothstep(2.6,4.6,r0));for(int k=0;k<6;k++){float s=(float(k)+.5+jt*jw)/6.*2.-1.,tk=tp+s*ds;vec3 P=ro+rd*tk;float r=length(P.xz),an=an0+(dot(P.xz-P0.xz,vec2(-P0.z,P0.x))/(r0*r0)),y=P.y/hh,ln=y*.020;
        float n1=dustT(r+ln*r,an+wd*(f1-.5)*7.),n2=dustT(r+ln*r,an+2.2+wd*(f2-.5)*7.),n=mix(n1,n2,mx);n=clamp((n-.5)*(1.28+.42*(1.-abs(2.*mx-1.)))*(1.-.66*nr)+.49,0.,1.);
        n=clamp(n*(1.-.22*nr)+fine*(.40+.8*n),0.,1.);
        float up=mx<.5?dustT(r*.965,an+wd*(f1-.5)*7.):dustT(r*.965,an+2.2+wd*(f2-.5)*7.);                 /* what stands between this wisp and the star */
        float dn=exp(-y*y*1.4)*(.42+1.7*n*n)*ed*gp*pk;vec3 em=lt*(.34+.92*exp(-up*up*1.5))*(mix(.22,.36,nr)+mix(1.10,.86,nr)*n)+gw*(.26+6.0*n*n*n);
        if(on>0.){float wv=exp(-fr0*fr0)*(.04+1.9*n*n)+exp(-max(-fr0,0.)*.55)*step(fr0,0.)*.36*n*n;wv*=wE;dn=dn*mix(.62,1.,cl)+wv*.5*exp(-y*y);em=mix(em,mix(vec3(1.,.30,.09),vec3(1.,.90,.74),exp(-fr0*fr0*2.2)*exp(-tb*.10)*n)*3.4,clamp(wv*1.6,0.,1.));float q0=(r0-Rs*(1.+.035*(n-.5)))/(.045+.010*Rs);em+=(vec3(2.6,1.35,.46)*exp(-q0*q0)+vec3(1.5,.34,.16)*exp(-max(-q0,0.)*.42)*step(q0,0.)*.30)*(.08+3.2*n*n*n)*wE*smoothstep(.5,2.5,tb);}   /* the blast ploughing through: a burning front, the dust behind it swept thin */
        float al=1.-exp(-dn*(1.15+.10*r)),fr=clamp((tk-ts)/(ds*.33)+.5,0.,1.);if(id>=0&&id<9)al*=mix(mix(1.,.30,aa),1.,fr);if(id==9)al*=mix(mix(1.,.03+.30*n*n*smoothstep(1.2,2.4,r),smoothstep(.05,.50,-dot(N,rd))),1.,fr);                             /* in front of the solid thing, or behind it */
        dc+=tr*em*al*(1.-fr);tr*=1.-al*(1.-fr);dB+=tB*em*al*fr;tB*=1.-al*fr;}}
  }
  /* solids */
  vec3 so=vec3(0.);float sA=0.;
  if(id==9){vec3 n=vec3(dot(N,CR),dot(N,CU),-dot(N,CF));vec2 m=n.xy/(.60+.40*n.z)+vec2(t*.006,0.);
    vec2 w=vec2(cl(m*1.7+vec2(2.1,t*.010)),cl(m*1.7+vec2(5.3-t*.009,.7)))-.5;float A=cl(m*1.75+w*1.9+vec2(3.4,1.1)),G=cl(m*4.2+w*2.6-t*.012),H=cl(m*11.+w*4.+t*.02),f=starT(vec2(m.x*.12+.4,m.y*.26+.5)+w*.05);   /* broad mottles, granules in them, and fine threads over all */
    float k=clamp(.58+(A-.5)*1.40+(G-.5)*.95+(H-.5)*.42+(f-.5)*.30+.10*smoothstep(-.1,-.8,n.y),0.,1.);
    so=mix(vec3(1.85,.80,.31),vec3(2.2,1.06,.44),smoothstep(.10,.36,k));so=mix(so,vec3(2.55,1.34,.62),smoothstep(.34,.52,k));so=mix(so,vec3(3.0,1.76,.93),smoothstep(.50,.70,k));so=mix(so,vec3(4.2,2.8,1.8),smoothstep(.66,.88,k));
    so=mix(so,vec3(3.1,1.80,.95),.55*smoothstep(-.05,-.85,n.y));so*=1.+.25*beat;so=mix(so,so*vec3(1.05,.72,.50),sw*(1.-fall)*.6);so=mix(so,vec3(1.,.95,.88)*1.7,smoothstep(.55,1.,fall));so=mix(so,vec3(4.4,2.45,1.75),.90*smoothstep(.58,.20,n.z));sA=smoothstep(0.,.42,n.z);}
  else if(id>=0){vec3 c=vec3(Q.x,0.,Q.y),L=normalize(-c/Q.w-CF*(id==3?.05:.42)-CR*.34+CU*(id==4?-.22:.10));float day=dot(N,L),lit=smoothstep(-.10,.85,day);vec3 n=vec3(dot(N,CR),dot(N,CU),-dot(N,CF));vec2 m=mat2(.94,.34,-.34,.94)*n.xy;float mz=n.z,roll=t*.012;vec2 g=vec2(atan(m.x,mz)/6.28318+roll,.5-asin(clamp(m.y,-1.,1.))/3.14159);vec3 b=vec3(.5);
    float ht=on*smoothstep(-.10,.8,Rs-Q.w),hot=ht*(.55+.45*exp(-max(0.,Rs-Q.w)*.22));                 /* the blast has reached it */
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
    for(int k=0;k<2;k++){float den=k==0?10.5:20.,ring=floor(r*den),rr=(ring+.5)/den,cn=floor(6.28318*rr*den),av=(atan(P.z,P.x)-arc)/6.28318+t*.012/(rr*sqrt(rr))+hs(vec2(ring,3.)),cx=av*cn;vec2 c=vec2(ring,mod(floor(cx),cn)+float(k)*77.),o=vec2(fract(r*den)-.5,fract(cx)-.5);float h=hs(c);
      if(h<bl*(k==0?.95:1.7)*(.12+2.1*smoothstep(.38,.68,vn(vec2(cx*.21+ring*.08,ring*.5))))){vec2 z=o-(vec2(hs(c+2.),hs(c+9.))-.5)*.36,e=er*z.x+vec2(-er.y,er.x)*z.y;e.y*=.36;float a=atan(e.y,e.x),sz=(.030+.100*pow(hs(c+4.),2.6))*(k==0?1.:1.15),jag=1.+.26*(vn(vec2(a*1.6+h*90.,h*30.))-.5)*2.+.14*sin(a*3.+h*50.),m=smoothstep(sz,sz*.74,length(e)*jag);   /* solid lumps, as round from here as from above */
        vec3 rc=mix(vec3(.022,.016,.013),vec3(.46,.34,.24)*Lm*1.5/(r*.55+.6),smoothstep(-.15*sz,-1.0*sz,dot(e,ei)+(vn(e*4./sz+h*9.)-.5)*sz*.7)*.75);col=mix(col,rc,m*(1.-gone)*.92);}}}}
  /* the star's light in the air */
  {float d=max(dm-R0,0.),g=exp(-d*30.)*1.75+exp(-d*3.5)*.48+exp(-d*.55)*.065,ry=on>0.?0.:vn(vec2(sa*5.,t*.10))*.6+vn(vec2(sa*13.,t*.16+4.))*.4;g*=.86+.30*ry*smoothstep(0.,.8,d);
    col+=mix(vec3(1.,.66,.42),vec3(1.,.69,.52),exp(-d*7.))*g*(1.-.9*(id==9?sA:0.))*(1.-on)*(1.-.75*fall)*(1.+.35*sw+.35*beat);}
  /* the blast, as the best films of one show it: first only light, a white-hot ball with a blue edge; as it cools its body appears, tongues of blue gas peeling off a rose and violet heart; and round
     it all the shell, a crumpled skin of gold and red threads, which thins and drifts on for ever round the blue ember. Three layers made beforehand (blast.py), each growing at its own pace */
  float RN=4.75*(1.-exp(-.60*pow(max(tb,0.),.78)))+.050*tb;
  float fade=mix(1.,.50,smoothstep(.50,.80,uv.y))*(1.-.30*smoothstep(10.,16.6,tb));
  if(on>0.&&dm<RN*1.5+.2){vec2 s=sd/max(RN,.02);float x=dm/max(RN,.02);vec2 w=vec2(cl(s*1.1+vec2(2.2,5.1+tb*.020)),cl(s*1.1+vec2(4.7-tb*.020,.6)))-.5;
    float old=smoothstep(1.0,6.0,tb),X=34.*exp(-tb*2.05)+2.3*exp(-tb*.42),in0=(id>=0&&id<9&&ts<-bb)?mix(.0,.20,smoothstep(-.25,.35,RN-Q.w)):1.;   /* a planet the blast has not reached yet stands dark against it */
    vec2 qf=s*(1.10-.06*old)+w*.13*(.4+old),qh=s*(1.16+.05*old+.05*old*sin(tb*.55))+w*.09+(vec2(cl(s*.8+vec2(tb*.10,1.1)),cl(s*.8+vec2(3.9,tb*.09)))-.5)*.22*old;float f=0.,sm=.085*exp(-tb*1.6),k1=smoothstep(.9,4.6,tb);
if(tb<1.9){for(int j=0;j<5;j++){float k=1.+(float(j)-2.)*sm;f+=mix(bl(qf*k,FL0),bl(qf*k*1.02,FL1),k1);}f*=.2;}   /* rushing outward: smeared along its flight */
    else{float fp=tb*.115,p1=fract(fp),p2=fract(fp+.5),m1=abs(p1-.5)*2.;vec2 cu=vec2(cl(s*2.3+vec2(1.1,6.3)),cl(s*2.3+vec2(3.7,.4)))-.5;float st=smoothstep(1.9,3.4,tb);vec2 qa=qf*(1.-(p1-.5)*.15*st)+cu*(p1-.5)*.16*st,qb=qf*(1.-(p2-.5)*.15*st)+cu*(p2-.5)*.16*st;
      f=mix(mix(bl(qa,FL0),bl(qa*1.02,FL1),k1),mix(bl(qb,FL0),bl(qb*1.02,FL1),k1),m1);}   /* then it goes on streaming away, curling as it goes: two copies half a beat apart, one fading in as the other fades out */
    /* the shell never stands still: its threads stream outward and curl as they go (two copies in turn, each place at its own moment, so nothing pulses as one), the whole skin billows and turns, and
       light runs out along it in waves */
    float wb,wi,wr,wa=smoothstep(1.2,3.6,tb),tu=tb*.150+cl(s*.55+vec2(1.7,2.9))*.9,u1=fract(tu),u2=fract(tu+.5),wm=smoothstep(.12,.88,abs(u1-.5)*2.),ro_=.030*tb*wa;vec2 cw_=vec2(cl(s*1.35+vec2(5.2,1.4+tb*.030)),cl(s*1.35+vec2(2.6-tb*.030,4.8)))-.5,bw=(vec2(cl(s*.62+vec2(tb*.085,3.3)),cl(s*.62+vec2(5.7,-tb*.075)))-.5)*.30*wa;
    vec2 sr=mat2(cos(ro_),sin(ro_),-sin(ro_),cos(ro_))*s+bw,sa1=sr*(1.-(u1-.5)*.30*wa)+cw_*(u1-.5)*.26*wa,sa2=sr*(1.-(u2-.5)*.30*wa)+cw_*(u2-.5)*.26*wa;
    wb=mix(bl(sa1+w*.020,WEB),bl(sa2+w*.020,WEB),wm);wr=mix(bl(sa1*.988+w*.020,WEB),bl(sa2*.988+w*.020,WEB),wm);vec2 si=mat2(cos(ro_*1.7),-sin(ro_*1.7),sin(ro_*1.7),cos(ro_*1.7))*vec2(s.y,-s.x);wi=bl(si*(1.30-.22*(u2-.5)*wa)+bw*1.6+w*.05,WEB);
    float run=pow(.5+.5*sin(x*8.5-tb*2.1+cl(s*1.1+vec2(tb*.05,.9))*9.),3.),glint=smoothstep(.48,.80,cl(s*2.4+vec2(-tb*.16,tb*.13)));wb*=1.+wa*(.75*run+.55*glint-.30);
    float h=bl(qh,HRT),ho=bq(qh,HRO),fill=smoothstep(1.02,.45,x+.5*(w.x+w.y))*exp(-tb*1.5)*1.6;
    vec3 fc=mix(vec3(.42,.78,1.10),vec3(.08,.46,1.25),smoothstep(.7,2.6,tb));fc=mix(fc,vec3(.055,.15,.80),smoothstep(3.2,9.,tb));
    vec3 hc=mix(vec3(1.35,.20,.30),vec3(.42,.20,1.05),smoothstep(.10,.60,x+w.x*.7));hc=mix(vec3(1.35,.46,.24),hc,smoothstep(-.05,.26,x+w.y*.4));hc=mix(hc,vec3(.62,.80,1.10),exp(-tb*1.1));
    float rim=smoothstep(.62,1.0,x),wt=wb*(.45+wb)*3.0/(1.+wb*.9),kn=smoothstep(.45,.62,cl(s*1.7+vec2(.7,3.9)));vec3 wc=mix(vec3(1.,.60,.20),vec3(1.,.17,.06),smoothstep(.45,.62,cl(s*1.25+vec2(4.1,1.3)))*.85);wc=mix(wc,vec3(.16,.78,.62),kn*(1.-rim)*.55*old);
    float wo=smoothstep(.55,1.9,tb)*(.30+.70*exp(-max(tb-1.9,0.)*.12));
    float wk=clamp(wt*wo*(rim*1.1-.05),0.,1.);   /* a second, slightly larger print of the shell: its red outer edge */
    vec3 g=(fc*f*(.75+X))*(1.-.80*wk)+vec3(1.,.10,.05)*max(wr*1.3-wb*.8,0.)*mix(.05,.80,rim)*wo+vec3(.62,.86,1.10)*fill*X+hc*h*sqrt(h+.02)*(1.-.7*wk)*(.40+.42*X+.26*exp(-tb*.22))+wc*(wt*mix(.16,1.35,rim*rim)*wo+wi*.12*wo*old)+vec3(1.,.70,.26)*pow(max(wt-1.1,0.),1.3)*mix(.04,.40,rim)*wo;
    float cv=1.-exp(-(ho*1.35*(1.-.35*old)+f*(.35+X*.5)+fill*X));
    col=mix(col,col*(1.-cv),fade*in0)+g*fade*in0;}
  /* what the blast tears off each planet, streaming away from the star */
  if(on>0.)for(int i=0;i<8;i++){vec4 q=W[i];float h=smoothstep(0.,.7,Rs-q.w)*exp(-max(0.,Rs-q.w)*.16);if(h<.01)continue;vec3 c=vec3(q.x,0.,q.y),u=c/q.w,w0=ro-c;float b=dot(rd,u),d=dot(rd,w0),e=dot(u,w0),D=1.-b*b,s=(e-b*d)/D,tc=(b*e-d)/D;if(s<-q.z||tc>ts+q.z)continue;
      vec3 g=w0+rd*tc-u*s;float k=length(g)/(q.z*(1.02+.077*max(s,0.)/q.z)),sg=dot(g,CR)*.8+dot(g,CU);float Ls=s/q.z,fl=cl(vec2(Ls*.9-t*5.5,sg/q.z*3.5+float(i)*9.))*1.3-.15;
      float m=exp(-k*k*1.7)*smoothstep(.55,1.5,Ls)*exp(-max(Ls,0.)*.24)*smoothstep(.22,.75,fl+.25*exp(-Ls*.8));col+=mix(vec3(1.,.30,.08),vec3(1.,.82,.50),exp(-k*k*3.)*exp(-max(Ls,0.)*.35))*m*h*1.5;}
  /* its light on everything round it, and the shock: a thin, broken skin of light running ahead of the fire */
  if(on>0.){float o0=max(dm-RN*.80,0.)/(.35+RN*.62);col+=(vec3(.10,.62,1.05)*exp(-o0*5.5)*2.1*smoothstep(.1,.5,tb)*exp(-tb*.80)+vec3(.16,.38,1.)*exp(-o0*1.5)*1.25*exp(-tb*.75)+vec3(.10,.16,.52)*exp(-o0*1.1)*.30*exp(-tb*.10))*mix(1.,.6,smoothstep(.45,.8,uv.y));
    float n=cl(sd/max(dm,.01)*1.9+vec2(2.,tb*.03)),n2=cl(sd/max(dm,.01)*5.2+vec2(5.,1.)),x=dm/(Rs*(1.+.030*(n-.5))),w=.007+.020*smoothstep(0.,5.,tb),e=exp(-pow((x-1.)/w,2.))+.22*smoothstep(.72,1.,x)*step(x,1.);
    col+=vec3(.60,.80,1.)*e*smoothstep(.40,.72,n*.7+n2*.3)*1.25*exp(-tb*.46)*mix(1.,.5,smoothstep(.5,.8,uv.y));}
  /* the flash: a burst thrown out in shafts, never a flat white screen; and the ember the star leaves behind */
  if(on>0.||dark>0.){float sx=abs(sd.x),sy=abs(sd.y),be=on>0.?(1.+.22*sin(tb*5.2)*smoothstep(3.,5.,tb))*(1.+4.5*exp(-tb*.9)):.9*dark,sk=vn(vec2(sa*9.,3.))*.6+vn(vec2(sa*23.,9.))*.4;
    col+=vec3(.80,.90,1.)*(exp(-dm*38.)*3.+exp(-dm*(11.-4.5*sk)/(.6+.4*be))*.40*be)+vec3(.55,.74,1.)*(exp(-sy*58.)*exp(-sx*1.5)+.35*exp(-sx*80.)*exp(-sy*3.2))*.55*be+vec3(1.,.80,.72)*on*exp(-sy*30.)*exp(-sx*.75)*.95*smoothstep(.1,.6,tb)*exp(-tb*.55);}
  flash*=mix(.20,1.,smoothstep(.03,.24,uv.y));   /* the score stays readable even then */
  if(flash>.002){float sk=vn(vec2(sa*13.,3.))*.40+vn(vec2(sa*37.,9.))*.35+vn(vec2(sa*90.,5.))*.25,d=dm*(1.10-.34*sk*sk),R=4.0*smoothstep(0.,.20,tb)*exp(-max(tb-.2,0.)*.9);   /* one overwhelming burst: a white disc with a fringe of shafts, a long level flare, and the air lit up behind */
    col+=vec3(.93,.97,1.)*flash*(4.4*exp(-pow(d/(R+.05),2.2)*1.1)+1.35*exp(-d*.42)*(.70+.75*sk))+vec3(.62,.80,1.)*flash*exp(-abs(sd.y)*1.6)*exp(-abs(sd.x)*.10)*1.3+vec3(.34,.40,.80)*flash*.55;}
  col*=1.-.72*dark*smoothstep(.15,1.6,dm);   /* a breath held: the light goes out of everything but one point */
  col=1.-exp(-col*1.22);
  col*=mix(1.,.74,smoothstep(.80,1.,uv.y));
  gl_FragColor=vec4(grade(col)+dith(),1.);}

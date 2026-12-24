/* 1.9 Supernova. A young solar system: a star on the left and a thick turning disk of dust and broken rock, with the long dark shafts of shadow that the eight planets cut through it. This is the dust and the
   night only, one real space (the star at the origin, the disk on the plane y = 0); the star, its planets, the blast and the world below are drawn live over it (gas.js). The dust is a true volume, marched
   through; its wisps come from our own atlas (atlas.py). ev.y runs 0..1 over DUR seconds */
uniform vec2 sp,ev;uniform float bk,fla;uniform sampler2D art;
const float DUR=26.,TB=9.4;const vec3 B0=vec3(0.00000,5.56231,17.11902),BF=vec3(0.08902,-0.42640,-0.90014),BR=vec3(0.99159,-0.04734,0.12048),BU=vec3(0.09399,0.90330,-0.41860);vec3 C0,CF,CR,CU; /* where the wide shot is taken from; and where the camera is now */
/* the film before the blast. It opens in the dark, right in front of the star: its edge, its fires, a small black world going by. Then the camera is drawn back and round, out past the planets, until the whole system lies there.
   It comes slowly nearer as the star swells, and is pulled in with everything else when it falls. shot: how far out (1: the wide shot), how far round, how high */
vec3 shot(float T){float e=smoothstep(.85,4.05,T),u=1.-clamp(T/4.05,0.,1.);e=mix(e,e*e*(3.-2.*e),.35);e=mix(e,1.-u*u,.15);return vec3(exp(-2.52*(1.-e)),-(1.62-.13*T)*(1.-smoothstep(.95,4.2,T)),-.172*(1.-smoothstep(1.,3.95,T)));}
vec3 aim(vec3 v,vec3 s){float c=cos(s.z),d=sin(s.z);v=vec3(v.x,c*v.y+d*v.z,c*v.z-d*v.y);c=cos(s.y);d=sin(s.y);return vec3(c*v.x-d*v.z,v.y,d*v.x+c*v.z);}
vec4 PL(int i){return i==0?vec4(0.902,0.498,0.023,1.031):i==1?vec4(1.324,-0.071,0.048,1.326):i==2?vec4(1.374,1.090,0.078,1.754):i==3?vec4(0.579,2.137,0.062,2.214):i==4?vec4(2.419,1.385,0.251,2.787):i==5?vec4(3.334,0.974,0.170,3.474):i==6?vec4(3.987,0.642,0.103,4.038):vec4(4.501,0.221,0.096,4.507);} /* x, z, size, distance from the star */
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
  if(tq<0.)p=vec2(-.1385,.165)+(p-vec2(-.1385,.165)-vec2(.070,.030)*near)*(1.-.15*smoothstep(4.4,8.6,T)-.17*pow(smoothstep(8.55,9.4,T),2.));if(tq>0.){float e=1.-exp(-tq*.85),e2=e+1.15*smoothstep(1.5,16.6,tq);p=vec2(-.1385,.165)+(p-mix(vec2(-.1385,.165),vec2(-.012,.120),e*e*(3.-2.*e)))*(1.+.34*e2);}   /* the blast throws the camera back: it recoils and turns to face the star, so all of it can be seen */
  if(tq>0.){vec2 k0=p-vec2(-.1385,.165);if(fla>.5)p=k0*(1.-.05*exp(-tq*3.2)*sin(tq*15.))+vec2(-.1385,.165);}   /* the blast gives the whole view one short kick */
  vec3 rd=normalize(CF*1.370+CR*p.x+CU*p.y),ro=C0*(tq>0.?1.-.20*smoothstep(3.,16.,tq):sh0.x);   /* once it has burst, we drift in toward it */
  float tb=T-TB,sw=smoothstep(4.7,8.5,T),big=pow(smoothstep(4.5,8.9,T),1.25),fall=smoothstep(8.6,9.4,T),on=step(0.,tb),Rs=tb>0.?max(2.15*pow(tb,.70),2.9*pow(tb,.45)):0.;
  float beat=sw*(1.-fall)*(.5+.5*sin(T*T*.62));float R0=.558*(1.+3.*big+.05*beat)*(1.-.94*fall)*(1.-on)+.012*on;
  
  float Lm=(1.+.35*sw+.25*beat)*(1.-.93*fall)*(1.-on)+on*(2.6*exp(-tb*.95)+1.5*exp(-tb*.12)+.55);
  vec3 warm=mix(vec3(1.,.80,.56),vec3(1.,.58,.29),sw*(1.-on));warm=mix(warm,mix(vec3(.80,.90,1.10),vec3(.86,.70,1.02),smoothstep(.6,4.,tb)),on);
  float arc=(ev.y-.13)*.12,ca=cos(arc),sa0=sin(arc);                                                     /* the camera's slow arc round the star */
  float OT=(T<TB?T:TB+(T-TB)*.45)-4.2;   /* the planets go round, the nearer the faster, as the dust does; at 4.2 s they stand in line */
  vec4 W[8];for(int i=0;i<8;i++){vec4 q=PL(i);float an=arc+.24*OT/(q.w*sqrt(q.w)+.6),co=cos(an),si=sin(an);if(i<4)q.z*=(1.-step(8.6,T))*smoothstep(1.,1.06,q.w/R0);W[i]=vec4(co*q.x-si*q.y,si*q.x+co*q.y,max(q.z,.0004),q.w);}   /* (the small ones the star takes in as it swells, for good) */
  /* the night beyond */
  vec3 col=vec3(.006,.006,.010)+vec3(.014,.014,.022)*smoothstep(.35,.8,cl(p*3.1+4.));
  float rq=rd.y<-.02?length((ro-rd*ro.y/rd.y).xz):99.;if(rq>9.5||rq<Rs){vec2 g=(p-vec2(sh0.y,sh0.z)*1.37)*46.;for(int k=0;k<2;k++){vec2 c=floor(g),o=fract(g)-.5;float h=hs(c+float(k)*17.);vec2 q=o-(vec2(hs(c+3.1),hs(c+7.7))-.5)*.7;col+=mix(vec3(1.,.86,.72),vec3(.76,.85,1.),hs(c+5.))*smoothstep(.10*h+.02,.0,length(q))*step(.86,h)*(.55+.25*sin(t*(1.+2.*h)+h*30.));g=g*1.9+11.;}}
  float bb=dot(ro,rd);vec3 np=ro-rd*bb;float dm=length(np);vec2 sd=vec2(dot(np,CR),dot(np,CU));float sa=atan(sd.y,sd.x);
  float an_=T*T*.62-1.5708,b0=floor(an_/6.28318),ag0=T-sqrt(max(1.5708+b0*6.28318,0.)/.62),ag1=T-sqrt(max(1.5708+(b0-1.)*6.28318,0.)/.62),pu=(1.-on)*(1.-fall)*smoothstep(4.9,6.4,T);   /* the star's heart beats, faster and faster: how long since the last, and the one before */
  /* the dust: a march through a real, flaring cloud, lit by the star through the dust in front of it, with the planets' shadows cut out of it */
  vec3 dc=vec3(0.);float tr=1.,tp=rd.y<-.02?-ro.y/rd.y:1e5;
  if(tp<34.){vec3 P0=ro+rd*tp;float r0=length(P0.xz),hh=.014+.017*r0,ds=min(hh*1.9/-rd.y,1.4),jt=h12(gl_FragCoord.xy)-.5;
    float wd=.60/(r0*sqrt(r0)+.6),ph=t*.057,f1=fract(ph),f2=fract(ph+.5),mx=abs(f1-.5)*2.,an0=atan(P0.z,P0.x)-arc;
    float pull=1.5*fall*fall*(1.-on),ou=12.4;if(r0<ou&&tb<3.6&&(on>0.||r0>R0*mix(.72,1.10,near))){   /* (by then the blast has cleared it all away) */
      float sh=1.,pk=1.;for(int i=0;i<8;i++){vec4 q=W[i];vec2 e=P0.xz-q.xy,u=q.xy/q.w;float s2=dot(e,u);if(i>1)pk*=.10+.90*smoothstep(1.,i==5?3.1:1.9,length(e)/q.z);if(s2<0.)continue;float w=abs(e.x*u.y-e.y*u.x),kk=q.z*1.04+(i<4?.0:.045)*s2,pn=q.z*(.22+.30*s2)+.012+(i<4?.05:.03)*s2;sh*=1.-.92*smoothstep(kk+pn,kk-pn,w)*smoothstep(0.,q.z,s2)*exp(-s2*(i<3?.95:i<4?.75:.05));}   /* the shadows; and each big planet has swept its own path clear */
      sh=mix(sh,1.,on*smoothstep(0.,1.2,tb)*.6);
      float ed=pow(smoothstep(R0*mix(.72,1.10,near),R0+mix(.28,.66,near),r0),1.1)*smoothstep(12.4,5.5,r0)*(1.-on*max(.45*smoothstep(.15,1.6,tb),max(smoothstep(-1.2,1.2,Rs-r0),smoothstep(1.2,3.4,tb)))),gp=(.50+.95*smoothstep(.22,.78,vn(vec2(r0*1.9+.55*sin(an0+1.)+T*.02,7.3))*.65+vn(vec2(r0*5.3+.9*sin(an0*2.),2.1))*.35))-.45*exp(-pow((r0-3.45)/.17,2.))-.35*exp(-pow((r0-5.75)/.16,2.)),fw=.5+.5*dot(P0.xz,C0.xz)/(r0*length(C0.xz)),fx=dot(P0.xz,CR.xz)/r0,fl=(1.85/(1.+.080*pow(r0,2.45))+.012)*mix(.46,1.18,fw)*(1.-.95*fx*(fw*2.-1.)*smoothstep(1.,2.2,r0)*mix(1.,.15,smoothstep(3.0,5.0,r0)))+mix(.060,.030,on)*fw*fw*smoothstep(2.6,5.0,r0)*smoothstep(9.6,4.8,r0);
      vec3 alb=mix(vec3(1.10,.86,.62),mix(vec3(.98,.78,.60),vec3(.74,.72,.76),smoothstep(4.6,8.5,r0)),smoothstep(1.3,4.0,r0)),lt=alb*mix(warm,vec3(1.05,.96,.86),(.10+.80*smoothstep(1.4,3.8,r0))*(1.-on)*(1.-.45*sw))*Lm*(1.-(1.-on)*(.30+.30*sw)*smoothstep(2.6,.9,r0))*fl*sh*(1.+.42*(1.-on)*smoothstep(1.4,3.4,r0))*(1.-.80*near*smoothstep(.30,1.0,r0))*(1.-.35*near);if(pu>0.){float q0=(r0-R0-ag0*6.5)/(.30+.10*r0),q1=(r0-R0-ag1*6.5)/(.30+.10*r0),pl=exp(-q0*q0)*exp(-ag0*.8)+exp(-q1*q1)*exp(-ag1*.8);lt*=1.+pu*pl*(2.2+.35*r0)*vec3(1.25,.95,.66);}   /* and every beat runs out through the dust as a ring of light */
      vec3 gw=vec3(0.);if(on>0.){float g0=smoothstep(.5,3.4,tb)*(.16+.84*exp(-max(tb-1.5,0.)*.20)),nr0=smoothstep(13.5,4.,r0),kk=cl_(P0.xz*.30+vec2(3.1,t*.012)),kr=ridged(P0.xz*vec2(.34,.62)+(vec2(kk,cl_(P0.xz*.21+7.))-.5)*1.3+vec2(t*.010,0.));gw=(mix(vec3(.07,.13,.40),vec3(.66,.27,.20),clamp(nr0*nr0+(kk-.5)*1.3,0.,1.))*(.62+.55*nr0)+vec3(.05,.12,.30)*exp(-tb*.18))*g0*(.55+1.2*smoothstep(.30,.75,kk)+3.4*pow(kr,3.5))*(.75+.45*fw)*.26*exp(-tb*.30);}   /* the cloud overhead lights the dust below: ember close to it, night blue further out */
      float cl=1.,fr0=0.,wE=0.;if(on>0.){cl=smoothstep(Rs-.8,Rs+.2,r0);fr0=(r0-Rs)/(.07+.035*Rs);wE=.42*exp(-tb*.30)*(1.-smoothstep(1.4,3.4,tb));}
      float nr=smoothstep(1.2,4.2,r0),rw=sqrt(r0)*3.55;rw=abs(fract(rw*.5)*2.-1.)*.94+.03;                                              /* the finest streaks, drawn along the orbits */
      float fa=mix(dustT(rw*rw*13.,an0*2.-wd*(f1-.5)*14.+.7+pull*2.),dustT(rw*rw*13.,an0*2.+2.9-wd*(f2-.5)*14.),mx),fine=(fa-.42)*mix(.60,.34,nr)*(1.-.5*smoothstep(4.,7.,r0));
      float jw=mix(.45,.10,smoothstep(2.6,4.6,r0));for(int k=0;k<6;k++){float s=(float(k)+.5+jt*jw)/6.*2.-1.,tk=tp+s*ds;vec3 P=ro+rd*tk;float r=length(P.xz),an=an0+(dot(P.xz-P0.xz,vec2(-P0.z,P0.x))/(r0*r0)),y=P.y/hh,ln=y*.020;
        float n1=dustT(r+ln*r+pull,an-wd*(f1-.5)*7.),n2=dustT(r+ln*r+pull,an+2.2-wd*(f2-.5)*7.),n=mix(n1,n2,mx);n=clamp((n-.5)*(1.28+.42*(1.-abs(2.*mx-1.)))*(1.-.66*nr)+.49,0.,1.);
        n=clamp(n*(1.-.22*nr)+fine*(.40+.8*n),0.,1.);
        float up=mx<.5?dustT(r*.965,an-wd*(f1-.5)*7.):dustT(r*.965,an+2.2-wd*(f2-.5)*7.);                 /* what stands between this wisp and the star */
        float dn=exp(-y*y*1.4)*(.42+1.7*n*n)*ed*gp*pk;vec3 em=lt*(.34+.92*exp(-up*up*1.5))*(mix(.22,.36,nr)+mix(1.10,.86,nr)*n)+gw*(.26+6.0*n*n*n);
        if(on>0.){float wv=exp(-fr0*fr0)*(.04+1.9*n*n)+exp(-max(-fr0,0.)*.55)*step(fr0,0.)*.36*n*n;wv*=wE;dn=dn*mix(.62,1.,cl)+wv*.5*exp(-y*y);em=mix(em,mix(vec3(1.,.30,.09),vec3(1.,.90,.74),exp(-fr0*fr0*2.2)*exp(-tb*.10)*n)*3.4,clamp(wv*1.6,0.,1.));float q0=(r0-Rs*(1.+.035*(n-.5)))/(.045+.010*Rs);em+=(vec3(2.6,1.35,.46)*exp(-q0*q0)+vec3(1.5,.34,.16)*exp(-max(-q0,0.)*.42)*step(q0,0.)*.30)*(.08+3.2*n*n*n)*wE*smoothstep(.5,2.5,tb);}   /* the blast ploughing through: a burning front, the dust behind it swept thin */
        float al=1.-exp(-dn*(1.15+.10*r));
        dc+=tr*em*al;tr*=1.-al;}}
  }
  /* by depth: the dust behind, the solid thing, the dust in front */
  if(tp<34.)col*=mix(1.,.04,smoothstep(8.,4.6,length((ro+rd*tp).xz))*(1.-.9*on*smoothstep(-.5,.5,Rs-length((ro+rd*tp).xz))));  /* no star shines through the disk */
  col=col*tr+dc;
  /* broken rock in the belts: dark, jagged, a lit edge toward the star */
  if(tp<34.){vec3 P=ro+rd*tp;float r=length(P.xz),bl=exp(-pow((r-1.63)/.075,2.))*3.0+exp(-pow((r-2.42)/.12,2.))*3.0+.016*smoothstep(1.,2.,r)*smoothstep(7.5,5.,r);bl*=1.-near;if(bl>.03){float gone=on*smoothstep(0.,.4,Rs-r);
    vec2 er=P.xz/r,ei=normalize(vec2(er.x,er.y*.36));
    for(int k=0;k<2;k++){float den=k==0?10.5:20.,ring=floor(r*den),rr=(ring+.5)/den,cn=floor(6.28318*rr*den),av=(atan(P.z,P.x)-arc)/6.28318-t*.0382/(rr*sqrt(rr)+.6)+hs(vec2(ring,3.)),cx=av*cn;vec2 c=vec2(ring,mod(floor(cx),cn)+float(k)*77.),o=vec2(fract(r*den)-.5,fract(cx)-.5);float h=hs(c);
      if(h<bl*(k==0?.95:1.7)*(.12+2.1*smoothstep(.38,.68,vn(vec2(cx*.21+ring*.08,ring*.5))))){vec2 z=o-(vec2(hs(c+2.),hs(c+9.))-.5)*.36,e=er*z.x+vec2(-er.y,er.x)*z.y;e.y*=.36;float a=atan(e.y,e.x),sz=(.030+.100*pow(hs(c+4.),2.6))*(k==0?1.:1.15),jag=1.+.26*(vn(vec2(a*1.6+h*90.,h*30.))-.5)*2.+.14*sin(a*3.+h*50.),m=smoothstep(sz,sz*.74,length(e)*jag);   /* solid lumps, as round from here as from above */
        vec3 rc=mix(vec3(.022,.016,.013),vec3(.46,.34,.24)*Lm*1.5/(r*.55+.6),smoothstep(-.15*sz,-1.0*sz,dot(e,ei)+(vn(e*4./sz+h*9.)-.5)*sz*.7)*.75);col=mix(col,rc,m*(1.-gone)*.92);}}}}
  /* the star's light in the air */
  {float d=max(dm-R0,0.)*(1.+2.4*near),g=exp(-d*30.)*1.15+exp(-d*3.5)*.50+exp(-d*.55)*.065,ry=on>0.?0.:vn(vec2(sa*5.,t*.10))*.6+vn(vec2(sa*13.,t*.16+4.))*.4;g*=.86+.30*ry*smoothstep(0.,.8,d);
    col+=mix(vec3(1.,.70,.42),vec3(1.,.46,.17),sw)*g*(1.-on)*(1.-.75*fall)*(1.+.35*beat);}
  if(on<.5)for(int i=0;i<2;i++){vec4 q=W[i];vec3 w0=vec3(q.x,0.,q.y)-ro;float d=length(w0-rd*dot(w0,rd)),k=smoothstep(.16,.0,q.w-R0)*smoothstep(-.42,-.02,q.w-R0)*(1.-fall);col+=(vec3(1.,.86,.66)*exp(-d*d*150.)*2.6+vec3(1.,.52,.22)*exp(-d*7.)*.8)*k;}   /* a planet taken in: a splash of light */
  /* its light on everything round it, and the shock: a thin, broken skin of light running ahead of the fire */
  if(on>0.){float o0=max(dm-Rs*.80,0.)/(.35+Rs*.62);col+=(vec3(.10,.26,.80)*exp(-o0*2.6)*.8*exp(-tb*1.1)+vec3(.05,.07,.24)*exp(-o0*1.1)*.30*exp(-tb*.10))*mix(1.,.6,smoothstep(.45,.8,uv.y));}   /* the air, faintly lit round it (its shock is gas.js's) */
  if(on<.5&&fla>.5)col*=smoothstep(.30,1.75,T)*mix(1.,.80,near);   /* it comes up out of black */
  col=sqrt(1.-exp(-max(col,vec3(0.))*.62));gl_FragColor=vec4(col+dith(),1.);}   /* light, kept fine in the dark parts; gas.js adds the blast and the flash and turns it into the picture */

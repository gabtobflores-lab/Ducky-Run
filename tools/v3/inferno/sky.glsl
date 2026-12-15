/* 1.2 Inferno's live sky, one night lit by two lights. The aurora: the game's own volumetric curtains (the Aurora event's layers), graded
   vivid, emerald at the hem to magenta at the crown, clashing with the fire's orange, over a deep indigo night. And the eruption:
   the ash column rising out of the crater behind its glowing lip, a cauliflower of lobes at several scales laid back to front (see plume),
   dense and fire-lit low, pale and sky-lit at its tops, its glow warming the air round it.
   bk: 1 while the scenery layers are drawn (the sky then leaves its own plain cone out). cam.x: the parallax, so the column stays on the
   crater as the cone layer shifts. */
uniform vec2 sp,ev;uniform float bk;
const float Y0=.445,HS=.16;                                       /* the cone's summit and height on screen, as the scenery has them */
float sat1(float x){return clamp(x,0.,1.);}
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float tri(float x){return clamp(abs(fract(x)-.5),.01,.49);}
vec2 tri2(vec2 p){return vec2(tri(p.x)+tri(p.y),tri(p.y+tri(p.x)));}
float tnoise(vec2 p){float z=1.8,z2=2.5,rz=0.;p*=rot(p.x*.06);vec2 bp=p;
  for(int i=0;i<5;i++){vec2 dg=tri2(bp*1.85)*.75;dg*=rot(t*.15);p-=dg/z2;bp*=1.3;z2*=.45;z*=.42;p*=1.21+(rz-1.)*.02;rz+=tri(p.x+tri(p.y))*z;p*=-mat2(.95534,.29552,-.29552,.95534);}
  return clamp(1./pow(rz*29.,1.64),0.,.68);}
vec3 pal(float i){vec3 a=vec3(.2,1.,.6),b=vec3(.2,.75,1.),c=vec3(.35,.4,1.),d=vec3(.7,.35,1.);i=clamp(i*1.3,0.,1.);return i<.33?mix(a,b,i*3.):i<.66?mix(b,c,(i-.33)*3.):mix(c,d,(i-.66)*3.);} /* green at the hem, cyan, blue, violet higher up */
vec3 sheetsA(vec2 q,float hd,float sd){vec3 ro=vec3(sd*1.7+t*.028,0.,-6.7+t*.012),rd=normalize(vec3(q*vec2(1.1,.5),1.3));rd.yz*=rot(.16);rd.xz*=rot(hd); /* looking up into the sky */
  vec3 acc=vec3(0.),avg=vec3(0.);
  if(rd.y>0.){for(int i=0;i<34;i++){float fi=float(i)*1.18,of=.014*fract(52.9829189*fract(dot(gl_FragCoord.xy+sd*17.,vec2(.06711056,.00583715))))*smoothstep(0.,15.,fi);
      float pt=((.8+pow(fi,1.4)*.0022)-ro.y)/(rd.y*2.+.4)-of;vec3 bp=ro+pt*rd;float n=tnoise(bp.zx);
      vec3 c2=pal(fi/40.)*n;avg=mix(avg,c2,.5);acc+=avg*exp2(-fi*.065-2.5)*smoothstep(0.,5.,fi)*1.2;}
    acc*=smoothstep(0.,.2,rd.y);}
  return acc;}
/* the eruption column, painted the way a painter builds cumulus: a cauliflower of rounded lobes at several scales, laid from the back to the
   front. Billows ride up a path out of the crater (bending away downwind at the top), each carrying smaller rounded heads that roll outward as
   it rises. The higher lobes are laid first and the lower ones over them, so each shows its rounded top with a crisp lit edge, and each casts
   a soft shadow round itself onto the lobes behind: the creases. Lit orange from below by the fire, lavender from above by the night sky */
vec3 axisP(float f){                                                /* the column's path by f (0 in the crater, 1 far downwind): x, height, radius */
  float s=.285*(1.-pow(1.-f,2.2));float x=.025*f+.33*pow(max(f-.42,0.)/.58,1.6);
  float R=.026+.06*smoothstep(0.,.6,f)+.012*smoothstep(.55,.85,f)-.016*smoothstep(.82,1.,f);return vec3(x,s,R);}
const float NB=34.;
void billow(float i,out vec2 c,out float r,out float rl){   /* billow i: centre, radius, its roll */
  float f=fract(i/NB+t*.0042);
  vec3 A=axisP(f),A2=axisP(f+.01);vec2 tg=normalize(vec2(A2.x-A.x,A.y-A2.y)+vec2(0.,-1e-4)),nr=vec2(-tg.y,tg.x);   // tangent (screen, y down) and the column's cross direction
  float m=mod(i,3.);float th=(m<.5?1.2+.75*hs(vec2(i,2.)):m<1.5?.1+.55*hs(vec2(i,2.)):2.5+.55*hs(vec2(i,2.)))+.15*sin(t*.11+i*1.7);   // front, left edge, right edge in turn
  c=vec2(A.x,-A.y)+nr*cos(th)*A.z*.5;
  r=A.z*(.5+.36*hs(vec2(i,5.)))*(.92+.08*sin(t*.23+i*2.3))*smoothstep(0.,.05,f)*(1.+.5*(1.-smoothstep(.05,.35,f)));rl=.1*cos(th)+.015;}
float FL,MT;vec3 NT;
vec3 ash(vec2 p,vec3 n,float l){                                     /* the ash's colour at p, turned to n (l: how near its own lobe's edge) */
  float s=max(-p.y,0.),hi=smoothstep(.04,.25,s);
  vec3 alb=mix(vec3(.27,.22,.22),vec3(.6,.58,.62),hi);
  alb*=MT;               // dense, dark ash low in the column, paler ash in the tops
  vec3 Lf=normalize(vec3(-p.x,.016-p.y,.007));float df=length(vec2(p.x,.016-p.y));
  float If=FL*(2.6/(1.+pow(df/.09,2.))+.5*exp(-s/.17)+1.2*exp(-s/.03));
  float dfire=sat1((dot(n,Lf)+.3)/1.3);dfire*=dfire;
  vec3 Ls=normalize(vec3(-.45,-.8,.45));float ks=dot(n,Ls);float dsky=smoothstep(-.15,.75,ks);   // soft two-tone light, as painted
  vec3 col=alb*vec3(.1,.075,.19);                                     // shade: deep violet, never black
  vec3 skyL=mix(vec3(.6,.66,.95),vec3(.92,.7,.95),smoothstep(.1,.28,s));
  col+=alb*skyL*dsky*(.3+1.4*hi*hi);                                  // the night's cool light on every top and left face
  col+=alb*skyL*smoothstep(.55,1.,l)*smoothstep(.3,.9,dot(normalize(n.xy+1e-5),normalize(Ls.xy)))*(.2+.6*hi);   // a crisp lit edge on the side toward the sky
  float fI=dfire*If;vec3 fireC=mix(vec3(.9,.14,.13),vec3(1.,.5,.14),smoothstep(.1,.9,fI));
  col+=alb*fireC*fI*3.6;                                               // the fire's light on every underside
  col+=alb*vec3(1.,.3,.12)*If*.55*(1.-hi*.7)*(.4+.6*dfire);                        // and glowing through the dense ash low in the column
  col+=vec3(1.,.4,.1)*If*(.04+.25*exp(-s/.08))*(.12+.88*dfire);         // the glow scattered inside the ash, strongest in the neck
  float lo=exp(-s/.115);vec3 hotC=mix(vec3(.75,.07,.06),vec3(1.,.5,.12),exp(-s/.05));   /* the eruption's underlight on the lower third: hot orange low, deep red higher, fading out with height */
  float und=sat1(n.y*1.2+.25);col+=hotC*lo*FL*(.45+2.2*und*und);
  vec2 vd=normalize(vec2(-p.x,.016-p.y));col+=mix(vec3(1.,.3,.08),vec3(1.,.62,.25),lo)*smoothstep(.5,1.,l)*smoothstep(.2,.9,dot(normalize(n.xy+1e-5),vd))*(.12+1.3*lo)*FL;   // a warm rim on every lobe's edge turned to the vent
  return col;}
void lobe(vec2 p,vec2 c,float r,inout vec4 acc,inout float dU){     /* one lobe laid over what is already there: its soft shadow round it on the lobes behind, then the lobe, lit */
  vec2 q=(p-c)/r;float l=length(q);dU=min(dU,(l-1.)*r);
  { float k=.5*exp(-max(l-1.,0.)*r/.005)*acc.a;float s=max(-p.y,0.);acc.rgb=acc.rgb*(1.-k)+mix(vec3(.8,.08,.05),vec3(1.,.42,.08),exp(-s/.05))*k*FL*2.4*exp(-s/.12); }   // the crease: a soft shadow on what lies behind (low down, the fire glowing through the gaps instead)
  if(l<1.){float cov=smoothstep(1.,1.-(.0012+.0025*smoothstep(.12,.3,-p.y))/r,l);vec3 n=normalize(mix(normalize(vec3(q*.85,sqrt(max(1.-l*l,0.))+.12)),NT,.4));acc=acc*(1.-cov)+vec4(ash(p,n,l),1.)*cov;}}
vec4 plume(vec2 P,float asp,out float rimO){rimO=0.;
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.024);   /* its foot set down inside the crater, hidden behind the rim, so the column rises out of the volcano itself */
  vec2 D=P-C;if(D.y>.04||D.y<-.42||D.x<-.16||D.x>.5)return vec4(0.);
  float s=max(-D.y,0.);MT=.9+.2*vn(D*vec2(50.,34.)+vec2(0.,t*.05))*(.6+.4*vn(D*140.+vec2(3.,t*.08)));FL=.86+.09*sin(t*1.1)+.06*sin(t*2.6+1.);
  vec2 p=D+(.0025+.0035*smoothstep(.1,.3,s))*(vec2(vn(vec2(D.x,D.y+t*.004)*70.),vn(vec2(D.x,D.y+t*.004)*70.+5.))-.5)*smoothstep(.0,.05,s);   // a little turbulence in every outline
  vec4 acc=vec4(0.);float dU=1.;
  { vec2 a0=vec2(0.,.02);float r0=.02;float bd=1.,bR=.02;vec2 bc=a0;           /* the dense body of the column, behind its lobes: a tube along its path */
    for(int k=1;k<=9;k++){vec3 A=axisP(float(k)/9.);vec2 a1=vec2(A.x,-A.y);vec2 ab=a1-a0;float u=clamp(dot(p-a0,ab)/dot(ab,ab),0.,1.);vec2 cc=a0+ab*u;float dd=length(p-cc);if(dd<bd){bd=dd;bR=mix(r0,A.z,u);bc=cc;}a0=a1;r0=A.z;}
    float l=bd/(bR*.8);dU=(l-1.)*bR*.8;{vec2 tq=(p-bc)/(bR*1.4);NT=vec3(tq,sqrt(max(1.-dot(tq,tq),.05)));NT=normalize(NT);}if(l<1.){vec3 n=NT;float cov=smoothstep(1.,1.-.0012/bR,l);acc=vec4(ash(p,n,l)*.8,1.)*cov;} }
  float tf=fract(t*.0042),i0=ceil(NB*(1.-tf))-1.;                    // the highest billow first, the lowest last (nearest)
  for(int kk=0;kk<34;kk++){float i=mod(i0-float(kk)+NB,NB);vec2 c;float r,rl;billow(i,c,r,rl);if(r<.002)continue;
    vec2 q=p-c;if(dot(q,q)>r*r*4.)continue;
    for(int k=0;k<5;k++){float fk=float(k);float a=6.2832*(fk+.35*hs(vec2(i,fk+11.)))/5.+i*2.3+rl*t;   // its heads, breaking its outline, rolling outward as it rises
      float rho=.62+.26*hs(vec2(i,fk+17.));float rk=r*(.3+.24*hs(vec2(i,fk+23.)))*(1.+.07*sin(t*.37+fk*2.1+i));
      lobe(p,c+vec2(cos(a),sin(a))*rho*r,rk,acc,dU);}
    lobe(p,c,r*.86,acc,dU);}                                           // and the billow's body over them
  for(int k=0;k<7;k++){float fk=float(k);float u=(fk-3.)/3.;u=k==0?-.7:k==1?.75:k==2?-.25:k==3?.3:k==4?-.95:k==5?.98:0.;   /* the ash boiling up over the whole crater behind its lip, outer heaps first */
    float fr=(.011+.006*hs(vec2(fk,41.)))*(1.-.25*abs(u))*(1.+.12*sin(t*.45+fk*1.9));vec2 fc=vec2(u*.05,-.019-.006*(1.-abs(u))+.004*sin(t*.33+fk*2.3));
    if(dot(p-fc,p-fc)>fr*fr*5.)continue;
    for(int j=0;j<3;j++){float fj=float(j);float a=-1.5708+(fj-1.)*1.1+.3*sin(t*.2+fk+fj)+(hs(vec2(fk,fj+50.))-.5)*.6;lobe(p,fc+vec2(cos(a),sin(a))*fr*.75,fr*(.38+.18*hs(vec2(fk,fj+60.))),acc,dU);}
    lobe(p,fc,fr,acc,dU);}
  if(acc.a<.001)return vec4(0.);
  acc.rgb+=mix(vec3(1.,.75,.4),vec3(1.,.38,.08),smoothstep(.0,.04,s))*exp(-s/.026-abs(D.x)/.045)*FL*1.9*acc.a;   // gold fire welling up from the vent into the foot
  rimO=exp(min(dU,0.)/.0035)*smoothstep(.04,.12,s);
  float a=acc.a*smoothstep(-.012,.006,-D.y+.022);
  return vec4(acc.rgb/acc.a,a);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float cut=1.-smoothstep(.46,.64,y);                              /* the aurora fades out toward the horizon, behind the cone and the cloud */
  vec3 acc=vec3(0.);
  if(cut>.001){vec2 q=vec2((x-.5)*asp,(1.-y)-.32);   /* the display lowered a little, so its curtains stand behind the summit */              /* the ray march is skipped entirely below, where the scenery covers the sky */
    float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3);
    acc=sheetsA(q+vec2(.02*sin(t*.11),hw),.3+.035*sin(t*.06)+.012*sin(t*.17),0.)*cut;   /* held steadily across the upper sky, behind the volcano */
    if(y<.42)acc+=sheetsA(q+vec2(-.42+.02*sin(t*.09),.05+hw*.6),.85+.03*sin(t*.05),3.)*smoothstep(.42,.2,y)*.32;}   /* and a fainter second display across the upper right, so the sky above is never empty */
  /* the night itself: deep indigo overhead, blue-violet lower, the blue hour's last teal along the horizon behind the cone (the aurora brings the colour) */
  vec3 sky=mix(vec3(.05,.06,.19),vec3(.012,.016,.07),smoothstep(.42,0.,y));
  sky+=vec3(.04,.1,.2)*smoothstep(.3,.58,y)+vec3(.05,.11,.17)*smoothstep(.48,.64,y);
  sky+=vec3(.1,.05,.14)*smoothstep(.36,.58,y)*(1.-smoothstep(.62,.7,y));   /* a soft violet band low behind the volcano, so its skyline reads against light */
  /* the aurora, as asked for: emerald at the hem, magenta at the crown, clashing with the fire's orange */
  acc*=2.7;   /* a fuller display: the scene's own source of light and colour in the night sky */
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2;
  { float fx=x*asp*130.+sin(y*3.1+t*.28)*1.6+7.*vn(vec2(x*asp*2.6,y*1.7+t*.04));
    float fil=.6*vn(vec2(fx,y*2.2-t*.16))+.4*vn(vec2(fx*2.3+3.,y*3.1-t*.22));float pat=smoothstep(.3,.75,vn(vec2(x*asp*4.+t*.02,y*1.4-t*.03)+3.));
    acc*=mix(1.,mix(.93,1.08,smoothstep(.25,.8,fil)),smoothstep(.015,.11,L)*(.35+.65*pat)*0.); }   // (no fine rays here: in this painted scene they read as scan lines)
  { float La=dot(acc,vec3(.33));vec3 hem=vec3(.25,1.35,.6),crown=vec3(1.2,.35,1.05);float m=smoothstep(.36,.16,y);acc=mix(acc,La*mix(hem,crown,m)*(1.-1.6*m*(1.-m))*1.25,.8); }   /* the two colours meet in a narrow, dimmer seam, never a grey-white wash */   /* vivid: emerald at the hem, magenta at the crown, clashing with the fire's orange */   /* graded to the scene: green-teal at the hem (against the fire's orange), rose-violet higher up (with the sea of cloud and the red glow) */
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.;
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(x*asp*2.2+t*.015,y*1.3-t*.01)+7.));
    float xr=x*asp*38.+sin(y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(xr,y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(xr*.35,y*.7+t*.05)));
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*.06; }
  col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5;
  { float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=(starfield(P,1.)*1.3+starfield(vec2(x*asp*1.7+3.1,y*1.7),.8)*.55)*dk*(1.-smoothstep(.3,.5,y)); }
  /* the eruption's light in the air: a tight warm halo round the crater, a wide low rose glow over the sky round the column */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);float fl=.9+.06*sin(t*1.1)+.04*sin(t*2.6+1.);
  { vec2 g=(P-C)*vec2(1.,1.4);col+=vec3(1.,.35,.1)*.3/(1.+pow(length(g)/.035,2.))*fl;
    vec2 g2=(P-C-vec2(.06,-.12))*vec2(1.,.8);col+=vec3(.42,.11,.12)*.32/(1.+pow(length(g2)/.18,2.))*fl; }
  col=1.-exp(-col*1.25);col*=auroraCalm(UV().y);
  { float up=1.-smoothstep(.3,.55,UV().y);col=max(mix(vec3(dot(col,vec3(.3,.59,.11))),col,1.+.3*up),0.); }   /* the aurora kept vivid (no grey wash), the cloud sea left cool */
  if(bk<.5){float v=(x-.5)*asp/HS;v*=1.+.85*exp(-v*v*2.2);float h=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float sk=Y0+(1.-h)*HS;   /* a plain cone and cloud until the painted ones are ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}}
  float rim;vec4 pc=plume(P,asp,rim);vec3 bg=col;col=mix(col,1.-exp(-pc.rgb*1.3),pc.a);col+=bg*bg*rim*pc.a*.9;      // the column lit in the same light, tone-mapped the same way
  gl_FragColor=vec4(col+dith(),1.);}

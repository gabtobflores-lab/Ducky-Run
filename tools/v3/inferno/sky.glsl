/* 1.2 Inferno's live sky, one night lit by two lights. The aurora: the game's own volumetric curtains (the Aurora event's layers), graded
   vivid, emerald at the hem to magenta at the crown, clashing with the fire's orange, over a deep indigo night. And the eruption: the ash
   column boiling up out of the crater, sculpted into great rounded billows (each a dome, creased where they meet, small heads boiling on
   them), lit orange from below by the fire and cool lavender from above by the sky, its glow warming the air round it.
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
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float footCore(vec2 D){                                          /* the column's foot boiling up out of the crater and over its near rim: the part seen in front of the cone (scene.glsl opens the cone to it) */
  float d=length((D-vec2(-.012,-.014))*vec2(.7,1.))-.011;d=smin(d,length(D-vec2(.016,-.015))-.011,.007);
  d=smin(d,length(D-vec2(-.036,-.019))-.007,.006);d=smin(d,length(D-vec2(.038,-.021))-.007,.006);return d;}
vec3 colPath(float f){                                             /* the column's path by f (0 at the crater, 1 at the far end of the head): x, height, billow radius */
  float s=.3*f;float x=.04*s+.95*s*s;float r=.03+.13*s+.25*s*s;
  if(f>.74){float g=(f-.74)/.26;x+=.17*g;s+=.012*sin(g*3.14);r*=1.-.3*g*g;}   // the head spreading away downwind in rounded heaps
  return vec3(x,s,r);}
vec3 bil(float k,out float r){float f=fract(k/32.+t*.0028);vec3 c=colPath(f);float h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.));
  r=c.z*(.58+.45*h1)*smoothstep(0.,.06,f)*(1.-smoothstep(.9,1.,f)*.6);return vec3(c.x+(h2-.5)*1.2*c.z,-c.y-(hs(vec2(k,3.))-.5)*.6*c.z,f);}
/* one billow as a dome: its height and slope, blended into the mass by a soft maximum (a crease where two meet) */
void dome(vec2 q,float r,float T,inout float W,inout float Hs,inout vec2 G,inout float Rs){
  if(r<.001)return;float h=r*(1.-dot(q,q)/(r*r));float w=exp(clamp(h/T,-30.,30.));W+=w;Hs+=w*h;G+=w*(-2.*q/r);Rs+=w*r;}
vec4 plume(vec2 P,float asp,out float rimO){rimO=0.;                                     /* the eruption column: a cauliflower of great rounded billows rising out of the crater and bending away downwind */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.024);   /* its foot set down inside the crater, hidden behind the rim, so the column rises out of the volcano itself */
  vec2 D=P-C;if(D.y>.035||D.y<-.37||D.x<-.14||D.x>.46)return vec4(0.);
  float d=1.,W=0.,Hs=0.,Rs=0.;vec2 G=vec2(0.);
  for(int i=0;i<32;i++){float r;vec3 b=bil(float(i),r);vec2 q=D-b.xy;d=smin(d,length(q)-r,.012+.0075*b.z);dome(q,r,.0016+.005*b.z,W,Hs,G,Rs);}
  d=smin(d,footCore(D)-.008,.008);                                 // a broad boiling heap at its foot, over the crater
  dome((D-vec2(-.012,-.014))*vec2(.7,1.),.019,.002,W,Hs,G,Rs);dome(D-vec2(.016,-.015),.019,.002,W,Hs,G,Rs);
  dome(D-vec2(-.036,-.019),.015,.002,W,Hs,G,Rs);dome(D-vec2(.038,-.021),.015,.002,W,Hs,G,Rs);
  float s=max(-D.y,0.);
  float ns=smoothstep(.02,.06,-D.y);vec2 cq=D*46.+vec2(0.,t*.05);
  float cb=1.-abs(vn(cq)*2.-1.);
  float cb2=1.-abs(vn(D*24.+vec2(3.,t*.03))*2.-1.);
  d-=(.005*(cb-.5)+.008*(cb2-.5)+.004*(vn(D*11.-vec2(0.,t*.02))-.5))*ns;   // a cauliflower edge, small heads on the big ones
  if(d>.012)return vec4(0.);
  float H=Hs/max(W,1e-6),R=Rs/max(W,1e-6);vec2 g=G/max(W,1e-6);
  { float cs=.018+.06*s;vec2 cq2=mat2(.83,.56,-.56,.83)*(D+vec2(0.,t*.0035))/cs;vec2 ci=floor(cq2),cf=fract(cq2);float sw=0.,sh=0.;vec2 sg=vec2(0.);   /* small heads boiling on every billow */
    for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 o=vec2(float(i),float(j));vec2 c=o+.1+.8*vec2(hs(ci+o),hs(ci+o+7.3))-cf;float rr=.5+.5*hs(ci+o+3.1);
      float h=rr*(1.-dot(c,c)/(rr*rr));float w=exp(clamp(h/.12,-30.,30.));sw+=w;sh+=w*h;sg+=w*(2.*c/rr);}
    sh/=sw;sg/=sw;sg=mat2(.83,-.56,.56,.83)*sg;H+=sh*cs*.1*ns;g+=sg*.16*ns*smoothstep(-.03,.3,H/max(R,.005)); }
  { vec2 nq=D*13.+vec2(0.,t*.02);float n0=vn(nq),n1=vn(nq+vec2(.35,0.)),n2=vn(nq+vec2(0.,.35));g+=vec2(n0-n1,n0-n2)*2.2*ns; }   /* the billows' broad irregular relief: no two alike, no perfect spheres */
  vec3 n=normalize(vec3(-g*.8,1.));                                  // the surface: x right, y down the screen, z toward us
  float fl=.86+.09*sin(t*1.1)+.06*sin(t*2.6+1.);
  vec3 Lf=vec3(-D.x,.015-D.y,.03);float df=length(Lf);Lf/=df;        // the fire, down in the crater
  float If=fl*(2.6/(1.+pow(df/.11,2.))+.6*exp(-s/.2));           // its light falling off up the column
  float dfire=sat1((dot(n,Lf)+.2)/1.2);dfire*=dfire;
  vec3 Ls=normalize(vec3(-.4,-.85,.4));float dsky=sat1((dot(n,Ls)+.1)/1.1);   // the night sky and the aurora, above and to the left
  float ao=mix(.4,1.,smoothstep(-.05,.5,H/max(R,.005)));            // deep creases where the billows meet
  float hi=smoothstep(.03,.2,s);
  vec3 alb=mix(vec3(.55,.45,.44),vec3(.5,.48,.58),hi);               // warm grey ash low down, cooler higher up
  alb*=.92+.1*vn(D*38.+vec2(0.,t*.03))+.06*vn(D*95.+vec2(4.,t*.05));   // a quiet painterly mottling in the ash
  vec3 col=alb*vec3(.11,.08,.21)*ao;                                // shade: deep violet, never black, never brown
  vec3 skyL=mix(vec3(.58,.66,1.),vec3(.92,.64,1.),smoothstep(.08,.26,s));   // the night's cool light: lavender on the column, orchid on the head (never green on the ash: green and fire make mud)
  col+=alb*skyL*dsky*dsky*ao*(.55+1.3*hi);                          // cool light on every top and left face
  float fI=dfire*If;vec3 fireC=mix(vec3(.95,.16,.14),vec3(1.,.48,.12),smoothstep(.1,.85,fI));   // weak firelight rose-red, strong firelight orange-gold
  col+=alb*fireC*fI*3.*mix(.5,1.,ao);                               // the fire's light on every underside
  col+=vec3(1.,.4,.1)*If*(.08+.3*exp(-s/.07))*ao*(.3+.7*dfire);     // the glow scattered inside the ash, strongest in the neck, on the faces turned to the vent
  col+=skyL*smoothstep(-.008,.004,d)*dsky*hi*.5;                     // the sky catching the upper edges
  col+=mix(vec3(1.,.75,.4),vec3(1.,.38,.08),smoothstep(.0,.04,s))*exp(-s/.014-abs(D.x)/.03)*fl*1.3*(.5+.5*dfire);   // gold fire welling up from the vent into the foot
  rimO=exp(min(d,0.)/.0035)*(.35+.65*dsky)*smoothstep(.04,.12,s);   // back-lit: the sky behind glowing through the thin outline
  float a=smoothstep(.0013,-.0013,d)*smoothstep(-.012,.006,-D.y+.022);
  return vec4(col,a);}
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

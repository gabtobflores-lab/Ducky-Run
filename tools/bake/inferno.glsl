// Inferno, baked offline: a stratovolcano erupting at sunset over a dark crater lake, raymarched for real.
// Eroded heightfield terrain (radial gullies, distant ridged ranges, columnar basalt in the foreground), emissive lava rivers
// and a crusted lava field, a volumetric ash plume lit by the low sun from behind and by the lava from below, a sunset cloud
// deck, aerial perspective, reflections on the lake, ACES tonemap.
// variant 0: colour.  variant 1: mask RGB = water, rising smoke/steam, drifting cloud/ash.  variant 2: mask R = lava emission.
const float ASP=1800./2600.;
const vec3 RO=vec3(0.,.8,0.);
const vec2 CV=vec2(.6,34.);          // volcano centre (x,z)
const float VH=12.5;                 // volcano height
const vec2 FLD=vec2(3.6,19.8);      // lava field at the right foot
const vec3 STM=vec3(3.1,0.,17.3);   // where the lava meets the lake: steam
const vec3 SUNC=vec3(5.4,2.5,1.05); // low sun, warm
const mat2 M2=mat2(.8,-.6,.6,.8);
vec3 L;                              // sun direction (set in main)

float h2(vec2 p){vec3 p3=fract(vec3(p.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);vec2 u=f*f*(3.-2.*f);
  return mix(mix(h2(i),h2(i+vec2(1,0)),u.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),u.x),u.y);}
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
// value noise with derivatives, for erosion-style fbm (slopes damp the finer octaves, so valleys stay smooth and ridges sharp)
vec3 n2d(vec2 p){vec2 i=floor(p),f=fract(p);vec2 u=f*f*f*(f*(f*6.-15.)+10.),du=30.*f*f*(f*(f-2.)+1.);
  float a=h2(i)*2.-1.,b=h2(i+vec2(1,0))*2.-1.,c=h2(i+vec2(0,1))*2.-1.,d=h2(i+vec2(1,1))*2.-1.;
  float k1=b-a,k2=c-a,k4=a-b-c+d;return vec3(a+k1*u.x+k2*u.y+k4*u.x*u.y,du*(vec2(k1,k2)+k4*u.yx));}
float efbm(vec2 p,int oct){float a=0.,b=.5;vec2 d=vec2(0.);for(int i=0;i<9;i++){if(i>=oct)break;vec3 n=n2d(p);d+=n.yz;a+=b*n.x/(1.+dot(d,d));b*=.5;p=M2*p*2.03;}return a;}
float ridged(vec2 p,int oct){float s=0.,a=.5,w=1.;for(int i=0;i<7;i++){if(i>=oct)break;float n=1.-abs(n2(p)*2.-1.);n*=n;s+=n*a*w;w=clamp(n*1.6,0.,1.);a*=.5;p=M2*p*2.05;}return s;}
float fbm3(vec3 p,int oct){float s=0.,a=.5;for(int i=0;i<6;i++){if(i>=oct)break;s+=a*n3(p);p=p*2.07+vec3(1.7,9.2,3.1);a*=.5;}return s;}
float smax(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(a,b,h)+k*h*(1.-h);}

// ---------------------------------------------------------------- terrain
const float A1=-1.14, A2=-1.95;     // the two lava channels' directions from the crater (toward the camera, right and left)
float meander(float r,float s){return .10*sin(r*.42+s)+.05*sin(r*1.13+2.*s);}
float chan(vec2 p,float a0,float s,float r0,float r1,float w,out float lat){vec2 d=p-CV;float r=length(d);float an=atan(d.y,d.x);
  float da=an-(a0+meander(r,s));lat=da*r;float wr=w*(.75+.5*smoothstep(r0,r1,r));
  float x=abs(lat+(n2(p*2.7+s)-.5)*wr*.6)/wr;return exp(-x*x*3.2)*smoothstep(r0,r0+.8,r)*smoothstep(r1,r1-2.5,r);}   // soft-edged, wandering
float volcano(vec2 p,int q){vec2 d=p-CV;float r=length(d);vec2 dir=d/max(r,.001);
  float lob=1.+.32*(n2(dir*1.3+1.7)-.5)+.12*(n2(dir*3.1+5.)-.5);float re=r/lob;
  float h=VH*(1./(1.+pow(re/6.3,1.8))-.075);
  h+=2.6*exp(-pow(length(p-(CV+vec2(-6.,2.5)))/3.4,2.))+1.4*exp(-pow(length(p-(CV+vec2(5.5,4.)))/2.6,2.));   // an older summit on the left shoulder, a parasitic cone on the right
  float rimR=2.1+.5*(n2(dir*2.3+3.1)-.5);
  h-=3.8*smoothstep(rimR,rimR*.3,r);                                            // the crater
  h+=.5*exp(-pow((r-rimR*1.02)/.45,2.))*(.6+.8*n2(dir*5.+2.));                     // a ragged raised rim
  float an=atan(d.y,d.x);h-=1.3*exp(-pow((an-A1)/.32,2.))*smoothstep(4.5,1.3,r);  // breached on the side the lava pours out
  float a=smoothstep(1.3,5.,r)*smoothstep(32.,9.,r);
  if(a>0.){float g1=n3(vec3(dir*3.3,r*.28)),v1=abs(g1*2.-1.);float e=(1.25*(v1-.5));
    if(q>0){float g2=n3(vec3(dir*8.5,r*.7)+5.);e+=.5*(abs(g2*2.-1.)-.5);}
    if(q>1){float g3=n3(vec3(dir*21.,r*1.8)+11.);e+=.2*(abs(g3*2.-1.)-.5);}
    h+=a*e*(.95+.05*r);}
  float l1,l2;h-=.22*chan(p,A1,0.,1.9,16.5,.55,l1)+.15*chan(p,A2,1.7,2.4,11.,.4,l2);  // the channels sit a little below their levees
  return h;}
float land(vec2 p,int q){float sh=(n2(p*.07)-.5)*9.;
  float shore=smoothstep(20.+sh,27.+sh,p.y+.1*abs(p.x-4.));
  float low=-1.8+shore*(1.95+efbm(p*.11,q>1?7:q>0?5:3)*1.8);
  float dist=length(p);float far=smoothstep(46.,95.,dist);
  if(far>0.){float rg=ridged(p*.028+vec2(3.,1.),q>1?7:5);low+=rg*rg*10.*far+efbm(p*.05,3)*2.*far;}
  return low;}
float field(vec2 p){return smoothstep(1.,.15,length((p-FLD)/vec2(8.,4.4)+vec2(.15*sin(p.y*.6),0.)));}
// columnar basalt outcrops at the bottom corners: voronoi cells, flat tops, grooved joints
vec3 vor(vec2 g){vec2 i=floor(g);float d1=9.,d2=9.;vec2 id=vec2(0.);for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 c=i+vec2(x,y);vec2 o=c+.5+.4*(vec2(h2(c),h2(c+7.3))-.5);float d=length(g-o);
  if(d<d1){d2=d1;d1=d;id=c;}else if(d<d2)d2=d;}return vec3(h2(id+3.1),d2-d1,h2(id+9.7));}
float rocks(vec2 p,out float edge){edge=1.;if(p.y>10.5||abs(p.x)<.6)return -9.;
  float eL=1.-length((p-vec2(-2.25,5.0))/vec2(1.1,1.5)),eR=1.-length((p-vec2(2.15,6.6))/vec2(1.25,1.8)),eR2=1.-length((p-vec2(3.2,8.6))/vec2(1.2,1.3));
  float env=max(eL,max(eR*.9,eR2*.7));if(env<-.05)return -9.;
  vec3 v=vor(p*2.6);edge=v.y;
  return -.75+clamp(env,0.,1.)*1.25+(v.x-.5)*.28*clamp(env*2.,0.,1.)-.07*smoothstep(.09,0.,v.y);}
float terrain(vec2 p,int q){float h=smax(land(p,q),volcano(p,q),1.2);
  if(q>1)h+=.10*efbm(p*1.7+9.,5)*smoothstep(-.5,1.,h);                            // fine scree and outcrops, only in the shading
  float f=field(p);if(f>0.)h=mix(h,max(h,.35)+.12*n2(p*2.),f*.85);
  float e;h=max(h,rocks(p,e));return h;}

// ---------------------------------------------------------------- lava
float lavaHeat(vec2 p,float h){vec2 d=p-CV;float r=length(d);float k=0.;
  float l1,l2;float c1=chan(p,A1,0.,1.9,16.5,.36,l1),c2=chan(p,A2,1.7,2.4,11.,.26,l2);
  float b=chan(p,A1+.16,4.,6.5,13.,.28,l1),b2=chan(p,A2-.14,2.5,5.5,9.5,.22,l2),b3=chan(p,-1.5,5.,2.3,6.5,.2,l2),b4=chan(p,A1-.2,7.,9.,15.,.24,l2);   // branches and short upper tongues
  float rv=max(max(c1,c2*.85),max(max(b*.8,b2*.7),max(b3*.65,b4*.7)));
  if(rv>0.){vec2 cq=vec2(r*2.4,l1*3.2)+vec2(n2(p*1.3),n2(p*1.3+4.))*.9;vec3 cv=vor(cq);float cracks=smoothstep(.13,.0,cv.y)*(.6+.4*cv.z);   // black crust split by glowing cracks
    float plate=smoothstep(.45,.72,n2(vec2(r*1.5,l1*4.)+3.)*.6+n2(p*6.)*.4);                                   // crust plates rafting on the open flow
    float core=pow(rv,1.6)*(1.-.75*plate);float hot=.86+.14*smoothstep(15.,3.,r);           // yellow-white in the middle of the flow, red at its edges
    k=max(k,max(core*hot*(.92+.08*n2(p*4.)),cracks*smoothstep(.02,.4,rv)*smoothstep(1.,.5,rv)*.55));}
  float rimR=1.75;float crat=smoothstep(rimR*.85,rimR*.35,r);k=max(k,crat*(.82+.18*n2(p*4.)));
  k=max(k,smoothstep(.8,.95,n2(p*6.5+4.))*smoothstep(.4,.7,n2(p*1.7))*smoothstep(4.8,2.,r)*.9);                     // incandescent spots on the upper cone
  float f=field(p);if(f>0.){vec2 wq=p+vec2(n2(p*.8),n2(p*.8+5.))*1.4;vec3 v=vor(wq*1.5);float cracks=smoothstep(.10,.0,v.y)*smoothstep(.25,.75,n2(wq*1.1+v.z*3.))*(.4+.6*v.z);vec3 v2=vor(wq*4.3+3.);cracks=max(cracks,smoothstep(.06,0.,v2.y)*.45*smoothstep(.4,.8,n2(wq*2.3)));
    float front=smoothstep(.0,.45,f);float brk=smoothstep(.70,.86,n2(p*2.3+1.))*smoothstep(.3,.7,n2(p*.6+8.))*.95;   // breakouts of fresh lava through the crust
    k=max(k,front*max(cracks*.7,brk*smoothstep(.2,.8,f)));}
  return clamp(k,0.,1.);}
vec3 lavaCol(float k){ // as in eruption photographs: black crust, deep red, orange, a yellow-white core
  vec3 c=mix(vec3(0.),vec3(.55,.03,.0),smoothstep(.04,.3,k));c=mix(c,vec3(1.,.24,.02),smoothstep(.3,.6,k));
  c=mix(c,vec3(1.,.60,.17),smoothstep(.6,.85,k));c=mix(c,vec3(1.,.92,.72),smoothstep(.86,1.,k));return c*(k*k*k*10.+k*.7);}
// light from the lava on its surroundings (crater, rivers, field), as a smooth field
vec3 lavaGlow(vec3 p){vec2 d=p.xz-CV;float r=length(d);
  float g=20./(1.+pow(length(p-vec3(CV.x,9.,CV.y))*.85,2.));
  float l1,l2;g+=3.5*chan(p.xz,A1,0.,1.9,16.5,2.6,l1)/(1.+max(p.y-volcano(p.xz,0),0.)*2.)+2.*chan(p.xz,A2,1.7,2.4,11.,2.,l2);
  g+=9.*smoothstep(1.,0.,length((p.xz-FLD)/vec2(10.,6.)))/(1.+max(p.y,0.)*.5);
  return vec3(1.,.36,.10)*g;}

// ---------------------------------------------------------------- sky
vec3 sky(vec3 rd){float e=max(rd.y,0.);float mu=dot(rd,L);
  vec3 zen=vec3(.035,.045,.11),mid=vec3(.24,.11,.19),hor=vec3(1.35,.50,.18);
  vec3 c=mix(hor,mid,smoothstep(0.,.13,e));c=mix(c,zen,smoothstep(.07,.5,e));
  float sw=pow(max(mu,0.),4.);c+=vec3(1.5,.60,.16)*sw*(1.-smoothstep(0.,.3,e))*.9;
  c*=mix(.5,1.,pow(mu*.5+.5,1.6));
  float sd=acos(clamp(mu,-1.,1.));
  c+=vec3(1.,.80,.55)*26.*smoothstep(.0125,.0095,sd)+vec3(1.,.52,.20)*(exp(-sd*90.)*7.+exp(-sd*26.)*1.6+exp(-sd*7.)*.45+exp(-sd*2.2)*.12);
  return c;}
float ashSky(vec3 rd){return max(smoothstep(-.1,.5,rd.x+.1)*smoothstep(.06,.4,rd.y),smoothstep(.22,.5,rd.y)*.7);}   // the ash spreading downwind darkens that part of the sky
vec4 cloudDeck(vec3 rd){if(rd.y<.004)return vec4(0.);float tt=(46.-RO.y)/rd.y;vec2 q=(RO.xz+rd.xz*tt)*.0085;q.x*=.8;
  vec2 w=vec2(fbm3(vec3(q*1.4,1.),3),fbm3(vec3(q*1.4,5.),3));q+=w*.5;
  float f=fbm3(vec3(q*vec2(1.,2.4),2.),5);float d=smoothstep(.50,.80,f)*.8*(1.-.85*smoothstep(.985,.999,dot(rd,L)));if(d<=.001)return vec4(0.);
  float fl=fbm3(vec3((q+L.xz*.05)*vec2(1.,2.4),2.),4);float lit=exp(-max(fl-.42,0.)*6.);
  float mu=dot(rd,L);vec3 sl=vec3(2.6,1.05,.42)*(pow(max(mu,0.),3.)*1.8+.22)*lit;
  sl*=.35+.65*smoothstep(.4,.06,rd.y);vec3 c=vec3(.085,.06,.10)*(1.-.4*d)+sl*(.55+.45*(1.-d));
  vec2 vd=normalize(vec2(CV.x,CV.y)-RO.xz);float tow=pow(max(dot(normalize(rd.xz),vd),0.),40.);c+=vec3(1.4,.32,.08)*tow*smoothstep(.45,.1,rd.y)*.8;   // the eruption lights the clouds above it
  c=mix(c,c*vec3(.30,.27,.30),ashSky(rd));
  return vec4(c,d*smoothstep(.004,.05,rd.y));}

// ---------------------------------------------------------------- plume
const vec3 PB=vec3(.6,10.2,34.);
float plume(vec3 p,int oct,out float wc){wc=1.;float h=p.y-PB.y;if(h<-.6)return 0.;
  vec2 ax=vec2(PB.x+.06*h+.009*h*h,PB.z-.05*h);float rad=1.5+.40*h+.005*h*h;
  float col=1.-length(p.xz-ax)/rad;
  float uy=(p.y-29.5)/4.6;float ux=p.x-ax.x;
  float umb=(1.-uy*uy)-max(0.,-ux-9.)/4.-max(0.,ux-34.)/7.-abs(p.z-ax.y-2.)/12.;umb=p.y>20.?umb:-1.;
  float shp=max(col,umb);
  float st=-9.;vec3 sp=p-STM;if(sp.y<9.&&abs(sp.z)<6.){float sh=max(sp.y,0.);vec2 sa=vec2(.25*sh+.03*sh*sh,0.);st=1.-length(sp.xz-sa)/(.9+.45*sh);st-=sh*.06;}
  float shp2=max(shp,st*.9);if(shp2<-.45)return 0.;
  float sc=.5/(1.+.05*max(h,0.));vec3 q=p*sc;                                   // billows grow as the column rises
  vec3 w=vec3(fbm3(q*.5+vec3(3.,1.,0.),2),fbm3(q*.5+vec3(7.,4.,2.),2),fbm3(q*.5+vec3(1.,8.,5.),2))-.5;q+=w*1.3;
  float B=0.,ab=.55;vec3 qq=q;for(int i=0;i<6;i++){if(i>=oct)break;B+=ab*abs(n3(qq)*2.-1.);qq=qq*2.1+vec3(1.3,7.7,2.9);ab*=.5;}   // billow noise: rounded puffs, creased between
  float fs=fbm3(q*1.3+vec3(5.,2.,7.),oct>3?4:2);float dn=clamp((shp2*1.05+(mix(B,fs,.45)-.43)*1.9)*1.9,0.,1.);   // soft, natural smoke: puffs blended with smooth turbulence
  wc=clamp((max(col,st)+.5)/(max(col,st)+.5+max(umb,0.)*1.5+.001),0.,1.);
  return dn*smoothstep(-.6,.4,h)*(st>shp?.55:1.);}

// ---------------------------------------------------------------- tracing helpers
float marchT(vec3 ro,vec3 rd,float tmax,int q,int steps){float t=.3;float lh=0.,ly=0.;
  for(int i=0;i<360;i++){if(i>=steps)break;vec3 p=ro+rd*t;float h=terrain(p.xz,q);float d=p.y-h;
    if(d<.0015*t){float a=t-max(.02,.0015*t*4.),b=t;for(int k=0;k<8;k++){float m=(a+b)*.5;vec3 r=ro+rd*m;if(r.y-terrain(r.xz,q)<0.)b=m;else a=m;}return b;}
    t+=max(d*.42,.004*t+.004);if(t>tmax)break;}return -1.;}
float sshadow(vec3 p){float res=1.,t=.15;for(int i=0;i<40;i++){vec3 q=p+L*t;float d=q.y-terrain(q.xz,0);res=min(res,10.*d/t);if(res<.01||q.y>14.)break;t+=clamp(d*.6,.1,2.5);}return clamp(res,0.,1.);}
vec3 nrm(vec2 p,float t,int q){float e=.012+t*.0022;float c=terrain(p,q);return normalize(vec3(c-terrain(p+vec2(e,0.),q),e,c-terrain(p+vec2(0.,e),q)));}
vec3 haze(vec3 rd,float d,vec3 p){float mu=max(dot(rd,L),0.);
  vec3 hc=mix(vec3(.13,.095,.15),vec3(1.5,.62,.25),pow(mu,60.)*.9+pow(mu,6.)*.12)*mix(1.,.65,ashSky(rd));
  float g=smoothstep(.85,0.,length((p.xz-vec2(5.,21.5))/vec2(14.,8.)));hc+=vec3(.75,.16,.04)*g*.9;   // the glow of the lava hangs in the low haze
  return hc;}
vec3 shadeTerrain(vec3 p,vec3 rd,float t,int q,bool sh,out float heat){
  vec3 n=nrm(p.xz,t,q);vec2 d=p.xz-CV;float r=length(d);
  heat=lavaHeat(p.xz,p.y);
  float e;float rk=rocks(p.xz,e);bool isRock=rk>=p.y-.02;
  vec3 alb=vec3(.050,.046,.047);
  float slope=n.y;alb=mix(alb,vec3(.10,.094,.092),smoothstep(.75,.95,slope)*smoothstep(3.,8.,r)*(.6+.4*n2(p.xz*1.3)));   // ash settled on the gentler slopes
  alb*=.75+.5*n2(vec2(p.y*7.,r*.15+n2(p.xz*.5)*2.));                                     // layered strata in the walls
  alb=mix(alb,vec3(.12,.055,.035),smoothstep(5.,2.,r)*.7);                                // oxidised red scoria around the crater
  alb*=.8+.4*n2(p.xz*9.);
  if(isRock){alb=vec3(.06,.055,.056)*(.75+.5*n2(p.xz*18.));alb*=1.-.6*smoothstep(.07,0.,e);}
  float f=field(p.xz);alb=mix(alb,vec3(.03,.026,.025),f);
  float dif=clamp((dot(n,L)+.06)/1.06,0.,1.)*.85;float s=sh?sshadow(p+n*.02):.6;
  vec3 c=alb*SUNC*dif*s;
  vec3 amb=mix(vec3(.085,.08,.13),vec3(.21,.20,.30),pow(n.y*.5+.5,2.));float ao=clamp(.45+.55*n.y,0.,1.);
  if(q>1){float h0=terrain(p.xz,0);float occ=0.;for(int k=0;k<4;k++){float a=float(k)*1.5708+.4;vec2 o=vec2(cos(a),sin(a))*(.8+t*.01);occ+=max(terrain(p.xz+o,0)-h0,0.);}ao*=clamp(1.-occ*.35,.25,1.);}
  c+=alb*amb*ao*1.4;
  vec3 gl=lavaGlow(p);c+=alb*gl*(.55+.45*clamp(dot(n,vec3(0.,1.,0.)),0.,1.))*ao;
  float fr=pow(1.-clamp(dot(n,-rd),0.,1.),3.);c+=fr*sky(reflect(rd,n))*.02*ao;c+=alb*SUNC*fr*max(dot(n,L)+.15,0.)*s*1.4;   // the sunward silhouette catches the low sun                 // backlit rims catching the sky
  c+=lavaCol(heat)*(1.-.25*float(isRock));
  return c;}

// volume: the plume, the umbrella of ash and the steam
float aEm;
vec4 volume(vec3 ro,vec3 rd,float tmax,int steps,bool full,out float aCol,out float aUmb){aCol=0.;aUmb=0.;aEm=0.;
  vec3 bmin=vec3(-9.,-.3,10.),bmax=vec3(48.,34.,56.);vec3 iv=1./rd;vec3 t0=(bmin-ro)*iv,t1=(bmax-ro)*iv;vec3 tn=min(t0,t1),tf=max(t0,t1);
  float ta=max(max(tn.x,tn.y),max(tn.z,0.)),tb=min(min(tf.x,tf.y),tf.z);tb=min(tb,tmax);if(ta>=tb)return vec4(0.,0.,0.,1.);
  vec3 col=vec3(0.);float T=1.;float mu=dot(rd,L);float hg1=(1.-.36)/pow(1.+.36-1.2*mu,1.5)*.08,hg2=(1.-.04)/pow(1.04+.4*mu,1.5)*.08;float ph=mix(hg2,hg1,.6);
  float dt=(tb-ta)/float(steps);float t=ta+dt*h2(gl_FragCoord.xy+ro.xz*7.);
  for(int i=0;i<160;i++){if(i>=steps||T<.01||t>tb)break;vec3 p=ro+rd*t;float wc;float d=plume(p,full?5:3,wc);
    {float fh=p.y-PB.y+.8;float fz=length(p.xz-PB.xz-vec2(.1*fh,0.));float jet=smoothstep(.9+.32*fh,0.,fz)*smoothstep(4.2,.3,fh)*step(0.,fh);   // the lava fountain: a jet of incandescent spatter
      if(jet>0.){float cl=smoothstep(.5,.85,n3(p*3.3+11.))*.8+.2;float tk=clamp(1.-fh/4.2,0.,1.);vec3 Ej=lavaCol(.7+.28*tk)*jet*cl*1.6;col+=T*Ej*dt;aEm+=T*jet*cl*dt*1.2;}}
    if(d>.003){float ls=0.;if(full){for(int j=0;j<6;j++){float wj;ls+=plume(p+L*(.5+float(j*j)*.55),2,wj)*(.5+float(j)*.5);}}else ls=2.;
      float tr=exp(-ls*2.8);float hh=p.y-PB.y;
      vec3 S=SUNC*tr*ph*1.05+SUNC*tr*.02;                                                // silver-gold edges toward the sun, deep shade elsewhere
      float pd=plume(p-vec3(0.,1.2,0.),2,wc);float below=exp(-pd*1.6);
      vec3 G=vec3(1.,.26,.06)*(6.5*exp(-max(hh,0.)*.3)*below*below+lavaGlow(p).x*.1);              // lit from below by the lava
      vec3 st=p-STM;G+=vec3(1.,.32,.08)*10.*exp(-max(st.y,0.)*.5)*smoothstep(4.,0.,length(st.xz));
      vec3 A=mix(vec3(.16,.10,.11),vec3(.15,.155,.20),smoothstep(4.,18.,hh));
      vec3 E=vec3(1.,.30,.06)*7.*exp(-max(hh,0.)*1.1)*smoothstep(1.4,0.,length(p.xz-PB.xz))*step(-.4,hh);   // incandescent spatter in the vent
      float alb=.24;vec3 Ld=(S+G+A)*alb+E;
      float ext=d*1.8*dt;float ab=1.-exp(-ext);col+=T*Ld*ab;aCol+=T*ab*wc;aUmb+=T*ab*(1.-wc);T*=exp(-ext);}
    t+=dt;}
  return vec4(col,T);}

float segD(vec3 ro,vec3 rd,vec3 a,vec3 b,out float tr,out float sp){vec3 ba=b-a,w=ro-a;float B=dot(rd,ba),C=dot(ba,ba),D=dot(rd,w),E=dot(ba,w);
  float den=max(C-B*B,1e-6);float s=clamp((E-B*D)/den,0.,1.);tr=B*s-D;sp=s;return length(ro+rd*max(tr,0.)-a-ba*s);}
vec3 ejecta(vec3 ro,vec3 rd,float tmax,out float em){vec3 c=vec3(0.);em=0.;
  for(int i=0;i<12;i++){float fi=float(i);float az=h2(vec2(fi,1.7))*6.283,el=1.18+.3*h2(vec2(fi,3.1)),v=4.2+2.6*h2(vec2(fi,5.9));   // bombs thrown from the vent: short glowing arcs (as in a long exposure)
    vec3 dir=vec3(cos(az)*cos(el),sin(el),sin(az)*cos(el));vec3 p0=vec3(PB.x,PB.y-.4,PB.z);vec3 prev=p0;float ttot=2.*dir.y*v/9.8*(.75+.35*h2(vec2(fi,7.7)));float br=.4+.6*h2(vec2(fi,9.3));
    for(int k=1;k<=12;k++){float tt=ttot*float(k)/12.;vec3 pk=p0+dir*v*tt-vec3(0.,.5*9.8*tt*tt,0.);
      float tr,sp;float d=segD(ro,rd,prev,pk,tr,sp);if(tr>0.&&tr<tmax){float wdt=.016+tr*.0005;float age=(float(k-1)+sp)/12.;
        float g=exp(-d*d/(wdt*wdt))*pow(1.-age,1.6)*br;c+=lavaCol(.95-.5*age)*g*.4;em+=g*.6;}
      prev=pk;}}
  return c;}
vec3 lightning(vec3 ro,vec3 rd,float tmax){vec3 c=vec3(0.);vec3 a=vec3(5.5,28.,35.);float glow=0.,core=0.;
  for(int k=0;k<7;k++){float fk=float(k);vec3 b=a+vec3((h2(vec2(fk,8.1))-.6)*1.6,-1.1-.5*h2(vec2(fk,2.2)),(h2(vec2(fk,4.4))-.5)*.6);
    float tr,sp;float d=segD(ro,rd,a,b,tr,sp);if(tr>0.&&tr<tmax){core+=exp(-d*d/.0016);glow+=exp(-d/1.8);}a=b;}
  return vec3(.75,.80,1.)*(core*.45+glow*.03);}   // faint volcanic lightning deep in the ash
vec3 aces(vec3 x){return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
vec3 camRay(vec2 uv){float pt=.175;vec3 fw=vec3(0.,sin(pt),cos(pt)),rt=vec3(1.,0.,0.),up=vec3(0.,cos(pt),-sin(pt));
  return normalize(fw+(uv.x-.5)*ASP*1.04*rt+(.5-uv.y)*1.04*up);}

vec4 render(vec2 uv){vec3 rd=camRay(uv);
  float tW=rd.y<0.?-RO.y/rd.y:1e9;
  float tT=marchT(RO,rd,min(tW,220.),2,360);
  vec3 c;float dist;vec3 hp;float heat=0.,water=0.,cldA=0.;
  if(tT>0.){hp=RO+rd*tT;c=shadeTerrain(hp,rd,tT,2,true,heat);dist=tT;}
  else if(tW<1e8){water=1.;hp=RO+rd*tW;dist=tW;
    vec2 wp=hp.xz;float am=.012/(1.+tW*.025);
    vec2 g=vec2(0.);float fa=1.;vec2 pp=wp*vec2(.7,2.2);for(int k=0;k<4;k++){vec3 nd=n2d(pp);g+=nd.yz*fa*vec2(.7,2.2)*pow(2.,float(k));pp=M2*pp*2.;fa*=.45;}   // a calm lake: long low swells
    vec3 n=normalize(vec3(-g.x*am*.25,1.,-g.y*am*.25));
    vec3 rr=reflect(rd,n);if(rr.y<.002)rr.y=.002;rr=normalize(rr);
    float tr=marchT(hp+vec3(0.,.01,0.),rr,200.,0,160);vec3 rc;float h2_;
    if(tr>0.){vec3 q=hp+rr*tr;rc=shadeTerrain(q,rr,tr,0,false,h2_);float fd=tr+tW;float fg=1.-exp(-fd*.021*exp(-max(q.y,0.)*.045)*.62);rc=mix(rc,haze(rr,tr,q),fg);
      float lm=1.-exp(-fd*.022*exp(-max(q.y,0.)*.8));rc=mix(rc,haze(rr,tr,q)*vec3(.95,.9,1.),lm*.3);}
    else{rc=sky(rr);vec4 cd=cloudDeck(rr);rc=mix(rc,cd.rgb,cd.a);}
    float a1,a2;vec4 vr=volume(hp+vec3(0.,.01,0.),rr,tr>0.?tr:300.,56,false,a1,a2);rc=rc*vr.a+vr.rgb;
    float F=.05+.95*pow(1.-max(dot(n,-rd),0.),3.5);
    vec3 body=vec3(.004,.005,.007)+lavaGlow(hp+vec3(0.,.3,0.))*.012;
    c=mix(body,rc,F);}
  else{dist=400.;hp=RO+rd*dist;c=sky(rd);vec4 cd=cloudDeck(rd);c=mix(c,cd.rgb,cd.a);cldA=cd.a;}
  if(dist<399.){float fd=dist;float fg=1.-exp(-fd*.021*exp(-max(hp.y,0.)*.045)*.62);c=mix(c,haze(rd,fd,hp),fg);
    float lm=1.-exp(-fd*.022*exp(-max(hp.y,0.)*.8));c=mix(c,haze(rd,fd,hp)*vec3(.95,.9,1.),lm*.3);}       // low mist lying on the lake and in the valleys
  if(dist<399.&&hp.y<3.){float vm=(1.-exp(-max(dist-14.,0.)*.11*exp(-max(hp.y,0.)*1.1)));c=mix(c,haze(rd,dist,hp)*1.25+lavaGlow(hp+vec3(0.,.5,0.))*.03,vm*.55);}   // luminous mist at the foot of the cone: it stands clear of the dark hills in front
  float aC,aU;vec4 v=volume(RO,rd,dist,150,true,aC,aU);c=c*v.a+v.rgb;float emF=aEm;
  float emA;c+=ejecta(RO,rd,dist,emA)*(.45+.55*v.a);c+=lightning(RO,rd,dist)*(.12+.3*sqrt(v.a));
  if(variant>.5&&variant<1.5)return vec4(water*v.a,clamp(aC*1.3,0.,1.),clamp(max(aU*1.2,cldA*v.a),0.,1.),1.);
  if(variant>1.5)return vec4(vec3(clamp(heat*v.a+emF+emA,0.,1.)),1.);
  // grade: exposure, ACES, a touch of warmth in the highs and cool in the lows
  c*=.72;c=aces(c);c=pow(c,vec3(1.02,1.0,.98));c=c*.94+vec3(.012,.010,.018);
  float l=dot(c,vec3(.2126,.7152,.0722));c=mix(c,c*vec3(.92,.95,1.08),(1.-smoothstep(.0,.25,l))*.35);
  c=mix(vec3(l),c,1.04);
  c+=(h2(gl_FragCoord.xy*1.37+variant)+h2(gl_FragCoord.xy*.73+5.1)-1.)*.014;   // triangular dither: no banding
  return vec4(clamp(c,0.,1.),1.);}

void main(){L=normalize(camRay(vec2(.255,.475)));
  vec4 acc=vec4(0.);int n=int(SS);
  for(int j=0;j<3;j++)for(int i=0;i<3;i++){if(i>=n||j>=n)continue;vec2 o=(vec2(float(i),float(j))+.5)/SS;vec2 fc=gl_FragCoord.xy-.5+o;
    vec2 uv=vec2(fc.x/res.x,1.-fc.y/res.y);acc+=render(uv);}
  gl_FragColor=acc/(SS*SS);}

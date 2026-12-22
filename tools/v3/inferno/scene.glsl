/* 1.7 Inferno, our own, laid out and painted as an anime background: rendered once on the phone. No outlines here (only the animated smoke has them).
     variant 0 the volcano in dry brush strokes laid coarse to fine down its fall lines, with channels cut through it for the live lava; 1 mist round its foot,
     baked wide so it drifts; 2 near-black ridges and pines in front. The eruption, the night and its clouds are live (sky.glsl) */
float sca(float th,float sd){float n=6.+floor(hs(vec2(sd,41.))*3.),w=th+.42*sin(th*2.+sd*3.1)+.20*sin(th*3.+sd*5.7),f=abs(fract(w*n/6.2832)-.5)*2.,g=abs(fract(w*n*2./6.2832+.3)-.5)*2.;
  return .76+.18*sqrt(1.-.92*f*f)*(.75+.25*sin(th*2.+sd))+.045*sqrt(1.-.9*g*g);}   /* the outline of a billow, as it is drawn: round lobes of uneven size that meet in sharp nicks */
const float XS=.025,YS=.255;                                      /* the crater, in height units from the screen's middle (X=(uv.x-.5)*asp, Y=uv.y) */
float sat(float x){return clamp(x,0.,1.);}
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float volSky(float X){                                             /* the volcano's skyline: a long, even left flank; the right one steep, broken by a shoulder */
  float d=X-XS,y;
  if(d<0.){float e=-d;y=e<.034?pl(e,vec2(0.,.013),vec2(.034,-.004)):e<.05?pl(e,vec2(.034,-.004),vec2(.05,.022)):e<.1?pl(e,vec2(.05,.022),vec2(.1,.108)):e<.18?pl(e,vec2(.1,.108),vec2(.18,.205)):e<.28?pl(e,vec2(.18,.205),vec2(.28,.300)):pl(e,vec2(.28,.300),vec2(.4,.37));}
  else{y=d<.030?pl(d,vec2(0.,.013),vec2(.030,-.010)):d<.05?pl(d,vec2(.030,-.010),vec2(.05,.026)):d<.075?pl(d,vec2(.05,.026),vec2(.075,.080)):d<.1?pl(d,vec2(.075,.080),vec2(.1,.096)):d<.15?pl(d,vec2(.1,.096),vec2(.15,.172)):d<.21?pl(d,vec2(.15,.172),vec2(.21,.236)):pl(d,vec2(.21,.236),vec2(.3,.305));}
  y+=(.012*(vn(vec2(X*34.,7.))-.5)+.007*(vn(vec2(X*80.,1.))-.5)+.003*(vn(vec2(X*190.,3.))-.5))*smoothstep(.02,.06,abs(d));      // a broken, rocky edge
  y+=.006*smoothstep(.03,.06,d)*(ridge(vec2(X*38.,5.),2)-.5);              // jagged outcrops down the right
  return YS+y;}
vec3 palV(float L,float cl){                                                /* the volcano's ramp: near-black maroon, volcanic red #A71918, fiery orange #FF4A16, molten yellow #FFD45A, white heat */
  L=clamp(L,0.,1.2);
  vec3 c=mix(vec3(.055,.035,.06),vec3(.17,.05,.075),smoothstep(0.,.14,L));
  c=mix(c,vec3(.38,.06,.075),smoothstep(.1,.26,L));
  c=mix(c,vec3(.655,.098,.094),smoothstep(.24,.4,L));
  c=mix(c,vec3(.9,.19,.08),smoothstep(.38,.53,L));
  c=mix(c,vec3(1.,.29,.086),smoothstep(.5,.63,L));
  c=mix(c,vec3(1.,.43,.12),smoothstep(.62,.75,L));
  c=mix(c,vec3(1.,.6,.19),smoothstep(.73,.86,L));
  c=mix(c,vec3(1.,.83,.353),smoothstep(.85,.98,L));
  c=mix(c,vec3(1.,.97,.82),smoothstep(.98,1.12,L));
  return mix(c,mix(vec3(.075,.066,.1),vec3(.2,.15,.22),smoothstep(0.,.3,L))+vec3(.35,.04,.02)*smoothstep(.25,.5,L),cl*(1.-smoothstep(.35,.55,L)));}   // in the far face's shadow: charcoal-violet
float postz(float L,float n){float q=L*n;return (floor(q)+smoothstep(.3,.7,fract(q)))/n;}   /* posterised value bands with soft, hand-like transitions */
float thR(float r){return .27+.06*sin(r*17.+1.)+.05*(vn(vec2(r*11.,2.))-.5);}   /* the ridge's angle from the crater (0 = straight down): it wanders */
float rivD(int i,float r,float th,out float w,out float lim){float fi=float(i),r0=i==0?.006:i==1?.010:i==2?.030:i==3?.130:.17,r1=i==0?.46:i==1?.42:i==2?.30:i==3?.33:.40;
  float base=i==0?.16+.10*sin(r*13.):i==1?-.16-.26*r+.10*sin(r*17.+1.):i==2?-.52-.45*r:i==3?-.20-.26*r-1.15*(r-r0):.27-.05*sin(r*13.)+1.05*(r-r0);
  float off=(.030*(vn(vec2(r*13.,fi*7.+2.))-.5)+.014*(vn(vec2(r*41.,fi*3.+5.))-.5)+.006*(vn(vec2(r*120.,fi+8.))-.5))*smoothstep(.01,.10,r);
  w=(i==0?.0060+.0200*r:i==1?.0045+.0120*r:.0026+.0075*r)*(.35+1.3*vn(vec2(r*27.,fi*3.+1.)))+.0016*(vn(vec2(r*150.,fi+2.))-.5);w*=smoothstep(r1+.01,r1-.12,r)*smoothstep(r0-.005,r0+.03,r);if(r<r0)w=0.;lim=smoothstep(r1,r1-.14,r)*smoothstep(r0-.01,r0+.05,r);
  return abs((th-base)*r-off);}
vec2 volB(vec2 Q){                                                 /* the light value of the rock at Q (x), and how cool its shadow is (y): what every stroke is mixed from. Near-black rock in hard planes; only what stands next to the lava is lit */
  vec2 d=Q-vec2(XS,YS);float r=length(d)+1e-4,th=atan(d.x,max(d.y,.002));
  vec2 g=vec2(th*7.+1.3*fbm3(vec2(th*4.,r*7.)),r*5.5);float a=fbm3(g),b=fbm3(g+vec2(.16,.03)),pln=smoothstep(-.015,.015,b-a),a2=fbm3(g*vec2(2.7,2.2)+7.),b2=fbm3(g*vec2(2.7,2.2)+7.+vec2(.20,.04)),pl2=smoothstep(-.02,.02,b2-a2);   /* buttresses: each has a face turned to the light and one in shade, met along a hard edge */
  float glow=0.,w,lim;for(int i=0;i<5;i++){float dl=rivD(i,r,th,w,lim);glow=max(glow,exp(-max(dl-w,0.)/(.010+.030*r))*lim);}
  float up=exp(-r/.085),v=.035+.085*pln+.045*pl2+up*(.10+.26*pln+.10*pl2);
  v+=glow*(.10+.34*pln+.14*pl2);v+=.05*(fbm3(Q*26.)-.5);
  return vec2(v,(1.-pln*.6)*(1.-up)*(1.-glow));}
float SH;
float PRI;
vec4 strokesV(vec2 Q,float k,float hl,float hw,float dens,float jit,float sd){   /* one layer of brush strokes in log-polar space round the crater, so they run down the fall lines and
                                                                   grow with the slope: fine near the summit, broad and sweeping toward the foot. Each stroke is a tapered dab of one flat colour */
  vec2 d=Q-vec2(XS,YS-.02);float r=length(d);vec2 g=vec2(atan(d.x,d.y)*k,log(r+.03)*k);vec2 id=floor(g);float bp=-1.;vec4 res=vec4(0.);
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 c=id+vec2(float(i),float(j));
    float h0=hs(c+sd);if(h0>dens)continue;
    float h1=hs(c+sd+1.7),h2=hs(c+sd+4.3),h3=hs(c+sd+8.1),h4=hs(c+sd+2.9);
    vec2 cg=c+vec2(h1,h2);float an=(h3-.5)*.5;vec2 fd=vec2(sin(an),cos(an));
    vec2 dd=g-cg;float a=dot(dd,fd),b=dot(dd,vec2(-fd.y,fd.x));
    float L=hl*(.55+.5*h4),Wd=hw*(.6+.7*h3);
    float ta=clamp(a,-L,L),tp=1.-.6*pow(abs(ta)/L,2.5)-.2*(ta/L);  // tapered, heavier where the brush landed
    float dist=length(vec2(a-ta,b))/(Wd*max(tp,.15));
    dist+=.35*(vn(vec2(a*7.,b*14.)+c*3.1)-.5);                      // a dry, ragged edge
    float cov=smoothstep(1.,.82,dist);
    if(cov>0.){float pr=hs(c+sd+5.5);if(pr>bp){bp=pr;float rc=exp(cg.y/k)-.03,tc=cg.x/k;vec2 ctr=vec2(XS,YS-.02)+rc*vec2(sin(tc),cos(tc));
      vec2 B=volB(ctr);B.x+=(h0/dens-.5)*jit;
      vec3 col=palV(postz(B.x,9.),B.y);col*=1.+.07*(vn(vec2(a*3.,b*30.)+c)-.5);   // bristle streaks along the stroke
      res=vec4(col,cov);}}}
  return res;}
vec4 volcano(vec2 uv,vec2 P){
  float X=(uv.x-.5)*asp,Y=uv.y;vec2 Q=vec2(X,Y);
  float sk=volSky(X);if(Y<sk-.004)return vec4(0.);
  vec2 d=Q-vec2(XS,YS);float r=length(d),th=atan(d.x,max(d.y,.002));
  /* the underpainting: the value field in soft posterised bands */
  vec2 B=volB(Q);vec3 col=palV(postz(B.x,7.),B.y);
  /* strokes, coarse to fine */
  vec4 s1=strokesV(Q,4.,.95,.2,.9,.14,1.);col=mix(col,s1.rgb,s1.a);
  vec4 s2=strokesV(Q,8.,.95,.18,.75,.18,7.);col=mix(col,s2.rgb,s2.a);
  vec4 s3=strokesV(Q,16.,.95,.16,.5,.22,13.);col=mix(col,s3.rgb,s3.a);
  /* the rivers: channels cut right through, the live lava beneath; a flat orange bank, then their light on the rock */
  float ch=0.,cr=0.,gw=0.,w,lim;for(int i=0;i<5;i++){float dl=rivD(i,r,th,w,lim);cr=max(cr,smoothstep(w+.0022+px,w+.0022-px,dl)*step(.0005,w));ch=max(ch,smoothstep(w+px*.6,w-px*.6,dl)*step(.0005,w));gw=max(gw,(exp(-dl/.008)*.55+exp(-dl/.034)*.34)*lim);}
  col+=vec3(1.,.26,.05)*gw*.80;col=mix(col,vec3(1.,.420,.070),cr);
  /* the crater: a lip of white heat, and its glow over the summit's rock */
  col+=vec3(1.,.42,.10)*exp(-r/.045)*.55;col+=vec3(1.,.36,.10)*exp(-max(Y-sk,0.)/.0030)*(.25+.75*exp(-r/.16))*.85;   /* its skyline rimmed by the burning sky */
  col=mix(col,vec3(1.,.93,.7),smoothstep(.006,.0,abs(Y-sk-.003))*exp(-abs(X-XS)/.022));
  /* the foot lost in salmon mist, which the sea of cloud below then covers */
  {float br=.10*(fbm3(vec2(X*9.,Y*26.))-.5),m=smoothstep(.50,.70,Y+br);col=mix(col,vec3(.760,.245,.110),m*.62);}   /* its foot softening into warm haze */
  float a=smoothstep(sk-.0015,sk+.0015,Y);
  return vec4(col,a)*(1.-ch*smoothstep(.66,.56,Y));}
/* ---- smoke rolling round the mountain's foot, drawn like the column: dark scalloped billows in flat tones, their crowns burning where the lava lights them ---- */
vec4 mists(vec2 P){vec4 o=vec4(0.);for(int j=0;j<4;j++){float fj=float(j),st=.074+.022*fj,yb=.668+.042*fj,x=P.x+fj*.61;if(P.y<yb-st*1.6)continue;float g0=floor(x/st);
    float w=exp(-abs(P.x-.5*asp-XS)/.17)*(1.-.24*fj);
    vec3 li=mix(vec3(.330,.090,.090),vec3(1.,.470,.150),w),bo=mix(vec3(.135,.042,.066),vec3(.430,.095,.062),w),de=mix(vec3(.072,.027,.054),vec3(.170,.040,.056),w);
    for(int k=0;k<6;k++){float g=g0+float(k)-2.5+.5,h=hs(vec2(g,fj+3.)),h2=hs(vec2(g,fj+19.)),r=st*(.50+.72*h*h2+.18*h);vec2 m=(vec2(x,P.y)-vec2((g+.5+.7*(h2-.5))*st,yb+st*(.16-.50*h*h2)))/r;float e=length(m);if(e>1.)continue;
      float R=sca(atan(m.y,m.x),g+fj*13.);if(e>R)continue;float aa=px/r;vec2 L=normalize(vec2((XS+.5*asp-P.x)*1.6,-1.)),q=m+L*.20,d=m-L*.36;
      float lt=smoothstep(-aa,aa,length(q)-sca(atan(q.y,q.x),g+5.)*1.04),dp=smoothstep(-aa,aa,length(d)-sca(atan(d.y,d.x),g+9.)*1.06);
      for(int u=0;u<3;u++){float fu=float(u),z=hs(vec2(g+fu*7.,fj+31.));vec2 v=m-L*(.34-.26*fu)-vec2(-L.y,L.x)*(z-.5)*1.1;float ru=.18+.16*z,ev=length(v);if(ev<ru)lt=max(lt,smoothstep(ru,ru-2.*aa,ev)*smoothstep(-aa,aa,length(v+L*ru*.36)-ru*.92)*(1.-dp));}
      vec3 c=mix(mix(bo,de,dp),li,lt);o=over(o,vec4(c,smoothstep(R,R-2.*aa,e)));}
    o=over(o,vec4(de,smoothstep(yb+st*.30,yb+st*.30+px*2.,P.y)));}
  return o;}
/* ---- in front of everything: near-black ridges with wind-shaped pines, threads of ember light in their cracks; quiet, so the game reads over them ---- */
float pine(vec2 q,float sd){                                             /* a pine's silhouette, one unit tall: a leaning trunk carrying flat, layered pads of needles */
  if(q.y<-.05||q.y>1.12||abs(q.x)>.6)return 0.;float ln=(hs(vec2(sd,1.))-.5)*.35,x=q.x-ln*q.y*q.y,a=step(abs(x),.030*(1.15-q.y))*step(q.y,.98);
  for(int i=0;i<5;i++){float fi=float(i),h=hs(vec2(sd,fi+3.)),cy=.36+.15*fi+.03*h,wd=(.34-.050*fi)*(.60+.8*h),cx=((h-.5)*.20+.16*(mod(fi,2.)-.5)+.10)*(1.-.12*fi)*sign(ln+.001);float u=(x-cx)/wd;if(abs(u)>1.)continue;
    float tp=cy+.085*sqrt(1.-u*u)*(.65+.55*vn(vec2(x*34.,sd+fi))),bt=cy-.012-.030*vn(vec2(x*46.,sd+fi+9.))+.02*u*u;a=max(a,smoothstep(-.012,.012,min(tp-q.y,q.y-bt)));}
  return a;}
float rdg(float X,float k){float v=abs(X-.02);return (k<.5?.775-.115*smoothstep(.04,.25,v):.895-.130*smoothstep(.06,.27,v))+.045*(ridge(vec2(X*5.+k*7.,k),4)-.62)+.006*(vn(vec2(X*90.,k))-.5);}
vec4 front(vec2 uv,vec2 P){float X=(uv.x-.5)*asp,Y=uv.y;vec4 o=vec4(0.);
  for(int j=0;j<2;j++){float fj=float(j),sk=rdg(X,fj);vec3 body=j==0?vec3(.050,.024,.050):vec3(.022,.014,.032);
    float st=j==0?.034:.060,g0=floor(X/st),tr=0.;for(int k=-1;k<=2;k++){float g=g0+float(k),h=hs(vec2(g,fj+5.)),h2=hs(vec2(g,fj+8.)),cx=(g+.5+.6*(h-.5))*st;if(h2>smoothstep(.10,.22,abs(cx-.02))*.80)continue;float H=(j==0?.040:.082)*(.60+.75*h);tr=max(tr,pine((vec2(X-cx,rdg(cx,fj)+.004-Y))/H,g+fj*31.));}
    float d=Y-sk,m=max(tr,smoothstep(-px,px,d));if(m<=0.)continue;vec3 c=body;
    if(d>0.){float gq=X*26.-d*22.*clamp(X/.12,-1.,1.),g=fbm3(vec2(gq,Y*7.+fj*3.));c=mix(c,body*1.75+vec3(.012,.004,.006),smoothstep(.50,.54,g)*exp(-d/.10));c=mix(c,vec3(.330,.110,.120),smoothstep(.56,.60,g)*exp(-d/.018)*(1.-.6*fj));   /* planes of rock turned to the light */
c+=mix(vec3(.62,.16,.07),vec3(.20,.045,.045),fj)*exp(-d/.0028);}   /* their crests catching the fire behind them */
    c=mix(c,vec3(.110,.042,.062),j==0?smoothstep(.02,.15,d)*.55:0.);o=over(o,vec4(c,m));}
  o.rgb*=1.-.35*smoothstep(.88,1.,Y);return o;}
vec4 scene(vec2 uv,vec2 P){if(variant<.5)return volcano(uv,P);if(variant<1.5)return mists(P);return front(uv,P);}

/* 1.8 Inferno: our own painting, set in motion. It is laid out in parts on one sheet (tools/v3/inferno/art.webp, made by paint/art.py): the night and its clouds, the
   great plume, the column, the mountain, the pale smoke off its shoulder, the mist and the near ridges. Here every part moves the way it would: the plume rolls away
   on the wind, the column climbs, lava creeps down between its crusts, the mist drifts, the fire surges and lights the clouds. Units: the painting's own, 1080 x 2337 */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D art;
vec4 pt(vec2 u,vec4 b,vec3 a){return texture2D(art,(a.xy+(clamp(u,b.xy+1.6/a.z,b.zw-1.6/a.z)-b.xy)*a.z)/2048.);}   /* one part of the sheet (premultiplied) */
vec2 wob(vec2 u,float l,vec2 v,float sd){vec2 q=u/l-v*t+sd;return vec2(vn(q),vn(q+vec2(37.2,11.7)))*2.-1.;}         /* a push that travels with the wind */
vec3 ov(vec3 c,vec4 l){return c*(1.-l.a)+l.rgb;}
/* 1.9 the eruption itself: heads of smoke born in the crater, one after another, each rolling, swelling and climbing away on the wind, so the column is always being made. Painted as
   a background artist lays it down: a crisp outline of lobes, three or four flat tones, lit from the fire beneath. Drawn nearest (newest) first, so hidden heads cost nothing */
vec3 lob(vec2 q){vec2 i=floor(q),f=fract(q);float w=0.,m=0.;vec2 v=vec2(0.);                                         /* the round lobes near this point, melted softly into one another: which way they face, and how proud they stand */
  for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 g=vec2(float(x),float(y)),h=vec2(hs(i+g),hs(i+g+19.7)),o=f-g-.2-.6*h;float d=dot(o,o),e=exp(-10.*d);w+=e;v+=o*e;m+=d*e;}
  return vec3(v/w*1.5,sqrt(max(0.,1.-m/w*1.7)));}
vec4 eruption(vec2 u,vec2 S,float su){
  vec3 C=vec3(0.);float A=0.,T=t*.62,f0=floor(T),fr=T-f0;
  for(int j=0;j<12;j++){float id=f0-float(j),a=(float(j)+fr)/12.,s1=pow(a,.80);
    float hz=hs(vec2(mod(id,83.),4.4));float R=(30.+225.*pow(a,.90))*(.84+.34*hs(vec2(mod(id,71.),9.1)));vec2 P=S+vec2(26.*s1+430.*s1*s1+(hz-.5)*R*.75*smoothstep(.05,.3,a),26.-985.*s1);
    if(abs(u.x-P.x)>R*2.5||abs(u.y-P.y)>R*2.2)continue;
    for(int k=0;k<3;k++){float h=hs(vec2(mod(id,97.),float(k)*7.3)),h2=hs(vec2(float(k)*3.1+1.7,mod(id,89.)));
      float r=R*(k==0?1.:.62+.32*h),sd=k==1?-1.:1.;vec2 c=P+(k==0?vec2((h-.5)*.5,(h2-.5)*.3):vec2(sd*(.72+.35*h2),(h-.5)*.9))*R*smoothstep(-.03,.10,a);
      vec2 d=(u-c)/r;float dd=dot(d,d);if(dd>1.75)continue;
      float an=h*6.28+sd*(1.2*a*6.+.05*t),ca=cos(an),sa=sin(an);mat2 M=mat2(ca,-sa,sa,ca);                             /* each head turns as it climbs: outward and over */
      vec2 q=M*d;vec3 l=lob(q*1.38+h2*40.+id);float l2=vn(q*7.+h*30.),e=sqrt(dd)*(1.36-.42*l.z-.07*l2);
      float al=smoothstep(1.,1.-3./r-.10*a*a,e)*smoothstep(1.,.88,a);if(al<.004)continue;
      vec2 L=normalize(S+vec2(0.,60.)-c+vec2(-.45,-.1)*r),Lq=M*L;
      float br=vn(vec2(dot(u,vec2(.8,.6))/30.,dot(u,vec2(-.6,.8))/8.))-.5;                                              /* the brush */
      float W=.50+.50*dot(d,L)-.16*(u.x-P.x)/R*(1.-a*.5),tm=exp(-pow((W-.50)/.24,2.));                                  /* the whole head first: plain light, plain shadow; its lobes show where the one turns into the other */
      float w=W+dot(l.xy,Lq)*(.10+.34*tm)+(l.z-.6)*.10+.09*br+.03*(l2-.5)+.10*(su-.5)*(1.-a);
      float s2=smoothstep(.14,.30,w),s3=smoothstep(.38,.54,w),s4=smoothstep(.62,.86,w),g=smoothstep(.10,.48,a+.08*(h-.5)),o=smoothstep(.55,1.05,a);
      vec3 k0=mix(vec3(.80,.42,.34),vec3(.55,.19,.27),g),k1=mix(vec3(.98,.70,.48),vec3(.86,.33,.31),g),k2=mix(vec3(1.,.88,.64),vec3(.97,.47,.36),g),k3=mix(vec3(1.,.97,.83),vec3(1.,.66,.46),g);
      k0=mix(k0,vec3(.24,.12,.21),o);k1=mix(k1,vec3(.52,.21,.29),o);k2=mix(k2,vec3(.76,.31,.35),o);k3=mix(k3,vec3(.92,.45,.41),o);
      vec3 c3=mix(mix(mix(k0,k1,s2),k2,s3),k3,s4);
      C+=(1.-A)*al*c3;A+=(1.-A)*al;if(A>.985)return vec4(C,A);}}
  return vec4(C,A);}
/* the fountain of fire: tongues thrown up out of the crater, hard-edged, white-hot at the heart, yellow, orange, and a thin red rim, leaping higher with every surge */
vec4 fire(vec2 u,vec2 S,float su){vec2 e=u-S-vec2(2.,12.);float h=-e.y;if(h<-26.||h>520.||abs(e.x)>260.)return vec4(0.);
  float hp=max(h,0.),q=-1.;
  for(int i=0;i<3;i++){float k=float(i),s=k==0.?0.:k==1.?-1.:1.,p=fract(t*(.55+.13*k)+k*.37),H=(k==0.?190.+250.*su*su:(105.+120.*su)*(.45+.75*sin(p*3.14)));    /* one great tongue, and one leaping to either side of it */
    float x=e.x-s*(9.+hp*.34)-hp*hp*.00045+(vn(vec2(hp/120.-t*2.3,3.+k*5.))-.5)*hp*.34,w=(k==0.?19.:12.)+hp*(k==0.?.15:.10);
    float n=vn(vec2(x/15.+k*9.,hp/125.-t*3.6))*.65+vn(vec2(x/7.+k*4.,hp/60.-t*6.))*.35,b=1.-hp/(H*(.50+.85*n))-x*x/(w*w)*.62;q=max(q,b);}
  q=min(q,.9-max(0.,-h)/26.*.9);
  vec3 c=mix(vec3(.80,.12,.07),vec3(1.,.38,.10),smoothstep(.05,.09,q));c=mix(c,vec3(1.,.70,.22),smoothstep(.18,.23,q));c=mix(c,vec3(1.,.97,.80),smoothstep(.36,.44,q));
  float a=smoothstep(.0,.03,q);return vec4(c*a,a);}
void main(){
  vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 u=vec2(540.+(uv.x-.5)*asp*2337.,uv.y*2337.);float cx=cam.x*2337.*asp*.03;
  float su=.45+.30*sin(t*.83)+.25*pow(.5+.5*sin(t*.41+.6),6.)+.10*sin(t*1.97+1.3);                                                                      /* the fire surging */
  vec2 S=vec2(604.,770.);
  if(bk<.5){vec3 c=mix(vec3(.045,.042,.060),vec3(.20,.16,.22),smoothstep(300.,1500.,u.y))*(1.-smoothstep(1500.,1900.,u.y)*.85);gl_FragColor=vec4(c+dith(),1.);return;}
  /* (each part is worked out only where it can be seen: the black foot of the picture, the night behind the smoke and the slopes under it cost nothing) */
  if(u.y>2012.){gl_FragColor=vec4(vec3(.022,.020,.028)+dith(),1.);return;}
  vec2 k=u+vec2(cx*.30,0.);vec4 l,E=vec4(0.);if(k.y<S.y+120.)E=eruption(k,S,su);vec3 col=vec3(0.);
  if(E.a<.985){
  /* the night, and the banks of cloud turning over slowly */
  vec2 n=u+vec2(cx*.12,0.),f=n-S;float cl=smoothstep(760.,980.,n.y);
  if(cl>0.)n+=cl*(wob(n,210.,vec2(.030,-.045),0.)*13.+wob(n,84.,vec2(.05,-.09),5.)*4.);
  col=pt(n,vec4(-340.,0.,1420.,1700.),vec3(0.,1272.,.45)).rgb;
  if(u.y<900.){vec2 g=u*.021+vec2(3.,7.),c=floor(g);float h=hs(c);vec2 o=fract(g)-.2-.6*vec2(hs(c+3.1),hs(c+7.7));float up=smoothstep(900.,300.,u.y);   /* a few stars, where the night is clear */
    col+=vec3(.86,.84,.92)*smoothstep(.055*(.5+.5*h),.0,length(o))*step(.80,h)*up*(.35+.35*sin(t*(1.+h*2.)+h*40.));}
  float lum=dot(col,vec3(.3,.5,.2));f=(u-vec2(604.,1000.))/vec2(1.,1.15);
  col+=vec3(.95,.26,.12)*exp(-dot(f,f)/230000.)*(su-.35)*(.10+.75*lum)*cl;                                             /* the clouds catch each surge */
  /* the eruption, climbing out of the crater and away on the wind */
  }col=ov(col,E);
  l=fire(k,S,su);col=ov(col,l);
  /* the mountain: lava creeping down between its crusts, and the bright cracks pulsing */
  vec2 q=u+vec2(cx*.36,0.);if(q.y>740.){vec4 B=vec4(-200.,760.,1200.,1700.);vec3 A=vec3(0.,0.,.85);l=pt(q,B,A);
  {vec2 e=q-S;float d=length(e);vec2 dr=normalize(e+vec2(0.,60.));float hot=smoothstep(.20,.62,l.r-l.b*.8)*smoothstep(1660.,1500.,q.y),ln=smoothstep(.62,.86,l.b)*step(.5,l.a);
    float ph=t*.105+.35*vn(q/130.),a=fract(ph),b=fract(ph+.5);float am=78.*smoothstep(20.,260.,d);
    vec4 fa=pt(q-dr*am*(a-.5),B,A),fb=pt(q-dr*am*(b-.5),B,A),fl=mix(fa,fb,abs(a-.5)*2.);fl.rgb=mix(fl.rgb,min(fl.rgb,vec3(1.,.70,.28)),.8);
    l.rgb=mix(l.rgb,fl.rgb,.62*hot*(1.-ln)*smoothstep(.93,1.,l.a)*smoothstep(.9,1.,fl.a));
    float g=fbm3(vec2(e.x/(40.+d*.16),d/120.-t*.42)),ps=pow(.5+.5*sin(d*.017-t*2.1+1.5*vn(e/60.)),3.);
    l.rgb*=1.+hot*(.42*(g-.48)+.16*(su-.5));l.rgb+=l.a*hot*vec3(.30,.11,.02)*smoothstep(.58,.82,g);
    l.rgb=mix(l.rgb,mix(vec3(1.,.66,.26),vec3(1.,.985,.88),.30+.70*ps),ln*.85);}
  col=ov(col,l);}
  /* the pale smoke spilling off its shoulder */
  if(k.x>290.&&k.x<665.&&k.y>670.&&k.y<945.){float sw=clamp((604.-k.x)/260.,0.,1.);vec2 s1=wob(k,74.,vec2(-.34,.14),2.);l=pt(k+s1*vec2(9.,15.)*sw+vec2(0.,10.*sin(t*.5-sw*4.)*sw*sw),vec4(316.,700.,640.,915.),vec3(1572.,460.,.85));col=ov(col,l*(.92+.08*s1.x));}
  /* heat and light over the summit */
  {vec2 e=(u+vec2(cx*.33,0.)-S)/vec2(1.,.9);float d2=dot(e,e);col+=vec3(1.,.50,.16)*exp(-d2/5200.)*(.10+.22*su)+vec3(1.,.26,.08)*exp(-sqrt(d2)/210.)*(.05+.10*su);}
  /* the mist in the valley, and the near ridges */
  if(u.y>1220.){vec2 v=u+vec2(cx*.6+22.*sin(t*.061),0.);v+=wob(v,230.,vec2(.040,-.030),4.)*vec2(24.,17.)+wob(v,90.,vec2(.09,-.05),9.)*6.;
  l=pt(v,vec4(-340.,1270.,1420.,1870.),vec3(1412.,803.,.35));l.rgb*=.95+.12*su;col=ov(col,l);}
  if(u.y>1422.){vec2 y=u+vec2(cx,0.);l=pt(y,vec4(-340.,1424.,1420.,2004.),vec3(0.,803.,.8));{float h=smoothstep(.30,.75,l.r-l.b)*l.a;l.rgb*=1.+h*(.35*sin(y.x*.02-t*1.7)+.25*(su-.5));}col=ov(col,l);}
  col=mix(col,vec3(.022,.020,.028),smoothstep(1900.,2010.,u.y));
  gl_FragColor=vec4(col+dith(),1.);}

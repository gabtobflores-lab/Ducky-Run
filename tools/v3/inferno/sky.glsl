/* 1.8 Inferno: our own painting, set in motion. It is laid out in parts on one sheet (tools/v3/inferno/art.webp, made by paint/art.py): the night and its clouds, the
   great plume, the column, the mountain, the pale smoke off its shoulder, the mist and the near ridges. Here every part moves the way it would: the plume rolls away
   on the wind, the column climbs, lava creeps down between its crusts, the mist drifts, the fire surges and lights the clouds. Units: the painting's own, 1080 x 2337 */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D art;
vec4 pt(vec2 u,vec4 b,vec3 a){return texture2D(art,(a.xy+(clamp(u,b.xy+1.6/a.z,b.zw-1.6/a.z)-b.xy)*a.z)/2048.);}   /* one part of the sheet (premultiplied) */
vec2 wob(vec2 u,float l,vec2 v,float sd){vec2 q=u/l-v*t+sd;return vec2(vn(q),vn(q+vec2(37.2,11.7)))*2.-1.;}         /* a push that travels with the wind */
vec3 ov(vec3 c,vec4 l){return c*(1.-l.a)+l.rgb;}
void main(){
  vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 u=vec2(540.+(uv.x-.5)*asp*2337.,uv.y*2337.);float cx=cam.x*2337.*asp*.03;
  float su=.5+.30*sin(t*.83)+.20*sin(t*1.97+1.3);                                                                      /* the fire surging */
  vec2 S=vec2(604.,770.);
  if(bk<.5){vec3 c=mix(vec3(.045,.042,.060),vec3(.20,.16,.22),smoothstep(300.,1500.,u.y))*(1.-smoothstep(1500.,1900.,u.y)*.85);gl_FragColor=vec4(c+dith(),1.);return;}
  /* the night, and the banks of cloud turning over slowly */
  vec2 n=u+vec2(cx*.12,0.),f=n-S;float cl=smoothstep(760.,980.,n.y);
  n+=cl*(wob(n,210.,vec2(.030,-.045),0.)*13.+wob(n,84.,vec2(.05,-.09),5.)*4.);
  vec3 col=pt(n,vec4(-340.,0.,1420.,1700.),vec3(0.,1272.,.45)).rgb;
  {vec2 g=u*.021+vec2(3.,7.),c=floor(g);float h=hs(c);vec2 o=fract(g)-.2-.6*vec2(hs(c+3.1),hs(c+7.7));float up=smoothstep(900.,300.,u.y);   /* a few stars, where the night is clear */
    col+=vec3(.86,.84,.92)*smoothstep(.055*(.5+.5*h),.0,length(o))*step(.80,h)*up*(.35+.35*sin(t*(1.+h*2.)+h*40.));}
  float lum=dot(col,vec3(.3,.5,.2));f=(u-vec2(604.,1000.))/vec2(1.,1.15);
  col+=vec3(.95,.26,.12)*exp(-dot(f,f)/230000.)*(su-.35)*(.10+.75*lum)*cl;                                             /* the clouds catch each surge */
  /* the great plume, rolling away on the wind */
  vec2 m=u+vec2(cx*.22,0.);m=(m-vec2(860.,420.))/(1.+.016*sin(t*.23))+vec2(860.,420.);
  vec2 w1=wob(m,150.,vec2(.13,-.075),1.),w2=wob(m,58.,vec2(.24,-.15),8.);
  vec4 l=pt(m+w1*19.+w2*6.5,vec4(490.,0.,1420.,650.),vec3(1194.,0.,.7));
  float r=fbm3(m/165.-vec2(.13,-.085)*t+w1*.25);l.rgb*=.86+.30*r+.10*(su-.5)*smoothstep(700.,250.,length(m-vec2(690.,560.)));col=ov(col,l);
  /* the column, climbing out of the crater */
  vec2 k=u+vec2(cx*.30,0.);float hh=clamp((784.-k.y)/330.,0.,1.);vec2 c1=wob(k,96.,vec2(.12,-.50),3.),c2=wob(k,40.,vec2(.25,-1.05),6.);
  l=pt(k+(c1*17.+c2*6.)*smoothstep(.02,.55,hh),vec4(540.,400.,980.,800.),vec3(1194.,460.,.85));
  r=fbm3(k/84.-vec2(.12,-.52)*t+c1*.3);l.rgb*=mix(vec3(1.),mix(vec3(.93,.84,.86),vec3(1.06,1.05,1.05),r),.75);l.rgb+=l.a*vec3(1.,.55,.18)*.34*su*smoothstep(.45,.0,hh);col=ov(col,l);
  /* the mountain: lava creeping down between its crusts, and the bright cracks pulsing */
  vec2 q=u+vec2(cx*.36,0.);vec4 B=vec4(-200.,760.,1200.,1700.);vec3 A=vec3(0.,0.,.85);l=pt(q,B,A);
  {vec2 e=q-S;float d=length(e);vec2 dr=normalize(e+vec2(0.,60.));float hot=smoothstep(.20,.62,l.r-l.b*.8)*smoothstep(1660.,1500.,q.y),ln=smoothstep(.62,.86,l.b)*step(.5,l.a);
    float ph=t*.105+.35*vn(q/130.),a=fract(ph),b=fract(ph+.5);float am=78.*smoothstep(20.,260.,d);
    vec4 fa=pt(q-dr*am*(a-.5),B,A),fb=pt(q-dr*am*(b-.5),B,A),fl=mix(fa,fb,abs(a-.5)*2.);fl.rgb=mix(fl.rgb,min(fl.rgb,vec3(1.,.70,.28)),.8);
    l.rgb=mix(l.rgb,fl.rgb,.62*hot*(1.-ln)*smoothstep(.93,1.,l.a)*smoothstep(.9,1.,fl.a));
    float g=fbm3(vec2(e.x/(40.+d*.16),d/120.-t*.42)),ps=pow(.5+.5*sin(d*.017-t*2.1+1.5*vn(e/60.)),3.);
    l.rgb*=1.+hot*(.42*(g-.48)+.16*(su-.5));l.rgb+=l.a*hot*vec3(.30,.11,.02)*smoothstep(.58,.82,g);
    l.rgb=mix(l.rgb,mix(vec3(1.,.66,.26),vec3(1.,.985,.88),.30+.70*ps),ln*.85);}
  col=ov(col,l);
  /* the pale smoke spilling off its shoulder */
  float sw=clamp((604.-k.x)/260.,0.,1.);vec2 s1=wob(k,74.,vec2(-.34,.14),2.);l=pt(k+s1*vec2(9.,15.)*sw+vec2(0.,10.*sin(t*.5-sw*4.)*sw*sw),vec4(316.,700.,640.,915.),vec3(1572.,460.,.85));col=ov(col,l*(.92+.08*s1.x));
  /* heat and light over the summit */
  {vec2 e=(u+vec2(cx*.33,0.)-S)/vec2(1.,.9);float d2=dot(e,e);col+=vec3(1.,.50,.16)*exp(-d2/5200.)*(.10+.22*su)+vec3(1.,.26,.08)*exp(-sqrt(d2)/210.)*(.05+.10*su);}
  /* the mist in the valley, and the near ridges */
  vec2 v=u+vec2(cx*.6+22.*sin(t*.061),0.);v+=wob(v,230.,vec2(.040,-.030),4.)*vec2(24.,17.)+wob(v,90.,vec2(.09,-.05),9.)*6.;
  l=pt(v,vec4(-340.,1270.,1420.,1870.),vec3(1412.,803.,.35));l.rgb*=.95+.12*su;col=ov(col,l);
  vec2 y=u+vec2(cx,0.);l=pt(y,vec4(-340.,1424.,1420.,2004.),vec3(0.,803.,.8));{float h=smoothstep(.30,.75,l.r-l.b)*l.a;l.rgb*=1.+h*(.35*sin(y.x*.02-t*1.7)+.25*(su-.5));}col=ov(col,l);
  col=mix(col,vec3(.022,.020,.028),smoothstep(1900.,2010.,u.y));
  gl_FragColor=vec4(col+dith(),1.);}

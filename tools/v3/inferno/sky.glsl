/* 1.2 Inferno's live sky: the game's own aurora (the volumetric curtains of the Aurora event, unchanged: the same layers, colours, fine rays
   and ribbons of light), cut to the scenery: only its main display is traced, filling the sky above and behind the volcano and fading out
   toward the horizon, where the cone and the sea of cloud stand in front and the air turns blue-hour blue so the cone's skyline reads.
   And the eruption's ash column: a heavy, dark, turbulent column billowing out of the crater, lit deep red and orange by the fire below,
   twisting as it climbs and curling up and to the right on the wind. bk: 1 while the scenery layers are drawn (the sky then leaves its own
   plain cone out). cam.x: the parallax, so the column stays on the crater as the cone layer shifts. */
uniform vec2 sp,ev;uniform float bk;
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
const float Y0=.445,HS=.16;                                       /* the cone's summit and height on screen, as the scenery has them */
vec4 overP(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
vec4 pathK(float f){                                               /* the column as drawn: x, height, billow size, spread across, at f along it */
  vec4 k0=vec4(0.,.012,.024,.03),k1=vec4(-.01,.07,.023,.009),k2=vec4(.012,.128,.029,.015),k3=vec4(.03,.186,.04,.03),k4=vec4(.09,.236,.05,.05),k5=vec4(.19,.262,.03,.024);
  float g=f*5.;vec4 a=g<1.?k0:g<2.?k1:g<3.?k2:g<4.?k3:k4,b=g<1.?k1:g<2.?k2:g<3.?k3:g<4.?k4:k5;
  return mix(a,b,smoothstep(0.,1.,fract(min(g,4.999))));}
void blob(vec2 q,float r,float w,float K,inout float S,inout vec2 G){float uu=dot(q,q)/(r*r);if(uu>=1.)return;   /* one rounded billow added to the cloud's soft surface */
  float v=1.-uu,e=exp(K*v*(1.5-.5*v)*w)-1.;S+=e;G+=(e+1.)*K*(-2.*(1.5-v)*w/(r*r))*q;}
void lattice(vec2 D,float m,float w,float sd,inout float S,inout vec2 G){vec2 id0=floor(D/m);   /* smaller billows riding on the big ones, as the cloud banks have them */
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 id=id0+vec2(float(i),float(j));
    vec2 c=(id+.5+(vec2(hs(id+sd),hs(id+sd+7.))-.5)*.7)*m+m*.12*vec2(sin(t*.3+hs(id+sd+3.)*6.),cos(t*.27+hs(id+sd+5.)*6.));
    blob(D-c,m*(.62+.4*hs(id+sd+9.)),w*(.6+.4*hs(id+sd+11.)),20.,S,G);}}
vec4 plume(vec2 P,float asp){                                     // the eruption column: billows on billows joined into one soft cloud, drawn as in the photograph
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.008);                      /* glowing off the crater, a twisting neck, a head swelling and bending right, thinning downwind */
  vec2 D=P-C;if(D.y>.03||D.y<-.34||D.x<-.1||D.x>.32)return vec4(0.);
  float S=0.;vec2 G=vec2(0.);
  for(int i=43;i>=0;i--){float k=float(i),f=pow(k/43.,.8);vec4 pk=pathK(f);float rm=pk.z*1.15;
    if(abs(-D.y-pk.y)>rm*2.6+.01||abs(D.x-pk.x)>pk.w+rm*1.9+.02)continue;
    float h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.)),h3=hs(vec2(k,6.)),tr=smoothstep(.8,1.,f);
    float r=pk.z*(.55+.6*h1*h1)*(1.+.06*sin(t*.4+k*1.7));        // each billow its own size, a few large among many small, breathing slowly
    vec2 c=vec2(pk.x+(h2-.5)*2.*pk.w+.014*sin(f*8.-t*.3)*smoothstep(.05,.3,f),-(pk.y+(h3-mix(.5,.25,smoothstep(.45,.7,f)))*(.5+1.1*smoothstep(.45,.7,f)*(1.-smoothstep(.8,.95,f)))*r));
    c+=r*vec2(.14*sin(t*.23+k*2.1),.1*cos(t*.19+k*3.3));           // churning gently in place
    vec2 q=D-c;q.x*=1.-.4*tr;q.y*=1.+.25*tr;blob(q,r*1.35,1.,7.,S,G);}   /* joined softly into one mass */
  float Hb=log(1.+S)/7.;if(Hb<.1)return vec4(0.);
  float s=max(-D.y,0.);
  float Sm=0.;vec2 Gm=vec2(0.);lattice(D,.016,1.,3.,Sm,Gm);
  float Ss=0.;vec2 Gs=vec2(0.);lattice(D,.007,1.,17.,Ss,Gs);
  float band=smoothstep(.15,.42,Hb)*(1.-smoothstep(.75,1.,Hb))*smoothstep(.02,.07,s);   /* the small billows only along the outline: cauliflower edges, smooth planes inside */
  float nz=fbm3(D*55.+vec2(0.,t*.03))-.5;
  float H=Hb+band*(.4*log(1.+Sm)/20.+.16*log(1.+Ss)/20.+nz*mix(.06,.2,smoothstep(.12,.3,s)));   /* the edge broken softly, as the cloud banks' are, more torn high up */
  vec2 g=G/(1.+S)/7.+band*(.12*Gm/(1.+Sm))/20.;   // the light follows the big forms; the small billows shape the outline
  float thr=.52,soft=mix(.035,.16,smoothstep(.1,.3,s));            // crisp low down, softer and torn high up
  float m=smoothstep(thr-soft,thr+soft*.6,H);if(m<=.002)return vec4(0.);
  vec3 N=normalize(vec3(-g*.02,1.));                             /* painted light on the soft surface, in a few soft steps */
  float fl=.86+.09*sin(t*2.3)+.06*sin(t*5.3+1.);
  float fs=.2+.85*exp(-s/.11);                                     // the fire's light, strongest low down
  float lf=smoothstep(.05,.6,dot(N,normalize(vec3(.1,1.,.35))));  // faces turned down to the crater
  float la=smoothstep(.15,.75,dot(N,normalize(vec3(-.45,-1.,.6)))); // faces turned up to the aurora
  float dd=H-thr,edge=exp(-max(dd,0.)/.03)*smoothstep(-soft,0.,dd);   /* light on the edge, fading out through the soft fringe (no bright outline) */
  float cr=smoothstep(.0,.25,length(g)*.02)*(1.-edge);           // creases between billows, where the surface turns
  vec3 ash=mix(vec3(.04,.02,.022),vec3(.07,.075,.09),smoothstep(.08,.28,s));   // dark ash, slate grey high up in the blue light
  float tex=fbm3(D*45.+3.)-.5;vec3 col=ash*(.9+.3*tex);
  lf=clamp(lf+tex*.5*edge,0.,1.);la=clamp(la+tex*.4*edge,0.,1.);   // texture where the light falls, as on the cloud banks
  col+=vec3(.15,.25,.27)*la*(.3+.7*smoothstep(.04,.2,s))*(.7+.3*edge);   // tops caught by the aurora
  col=mix(col,vec3(.85,.08,.028)*(.6+.4*fl),clamp(lf*fs*1.05,0.,1.));   // undersides lit deep red by the fire
  col+=vec3(1.,.32,.08)*lf*edge*fs*.45*fl;                        // a hot rim where the fire grazes an edge
  col=mix(col,vec3(.75,.07,.025)*(.6+.4*fl),fs*fs*smoothstep(.0,.9,1.-la)*.35);   // the fire's glow filling the column from below
  col=mix(col,vec3(1.,.45,.13)*fl,exp(-s/.035)*(.4+.5*lf));        // the foot glowing orange off the crater
  col+=vec3(1.,.72,.35)*exp(-pow(D.x/.03,2.))*exp(-s/.02)*.4*fl;
  return vec4(col,m*(1.-.35*smoothstep(.22,.3,s))*smoothstep(.03,.0,D.y));}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float cut=1.-smoothstep(.46,.64,y);                              /* the aurora fades out toward the horizon, behind the cone and the cloud */
  vec3 acc=vec3(0.);
  if(cut>.001){vec2 q=vec2((x-.5)*asp,(1.-y)-.32);   /* the display lowered a little, so its curtains stand behind the summit */              /* the ray march is skipped entirely below, where the scenery covers the sky */
    float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3);
    acc=sheetsA(q+vec2(.04*sin(t*.11),hw),.18+.1*sin(t*.06)+.03*sin(t*.17),0.)*cut*1.45;}   /* brighter than the Aurora event's own display: the hero of this sky */
  vec3 sky=mix(vec3(.004,.008,.03),vec3(.02,.03,.09),smoothstep(0.,1.,1.-y));
  sky+=vec3(.09,.2,.4)*smoothstep(.28,.6,y)+vec3(.05,.1,.16)*smoothstep(.5,.66,y);   /* blue hour toward the horizon, so the cone's skyline reads */
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2;
  { float fx=x*asp*130.+sin(y*3.1+t*.28)*1.6+7.*vn(vec2(x*asp*2.6,y*1.7+t*.04));
    float fil=.6*vn(vec2(fx,y*2.2-t*.16))+.4*vn(vec2(fx*2.3+3.,y*3.1-t*.22));float pat=smoothstep(.3,.75,vn(vec2(x*asp*4.+t*.02,y*1.4-t*.03)+3.));
    acc*=mix(1.,mix(.86,1.17,smoothstep(.25,.8,fil)),smoothstep(.015,.11,L)*(.35+.65*pat)); }
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.;
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(x*asp*2.2+t*.015,y*1.3-t*.01)+7.));
    float xr=x*asp*38.+sin(y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(xr,y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(xr*.35,y*.7+t*.05)));
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*1.05; }
  col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5;
  { float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=(starfield(P,1.)*1.3+starfield(vec2(x*asp*1.7+3.1,y*1.7),.8)*.55)*dk*(1.-smoothstep(.3,.5,y)); }
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);
  col+=vec3(.55,.12,.05)*exp(-length((P-C)*vec2(1.,1.5))/.07)*.3;  /* the fire's glow in the air round the crater */
  col=1.-exp(-col*1.25);col*=auroraCalm(UV().y);
  if(bk<.5){float v=(x-.5)*asp/HS;float h=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float sk=Y0+(1.-h)*HS;   /* a plain cone and cloud until the painted ones are ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}}
  vec4 pc=plume(P,asp);col=mix(col,pc.rgb,pc.a);
  gl_FragColor=vec4(col+dith(),1.);}

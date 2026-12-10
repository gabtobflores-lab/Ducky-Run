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
float sat1(float x){return clamp(x,0.,1.);}
float bumpP(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v);}
float bankH(float x,float fi,float s1){float s2=s1*.38;float big=0.,sm=0.;   /* one bank's skyline, exactly as the sea of cloud's (Golden Hour, Ice Halo): round swells, smaller billows riding on them */
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bumpP((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bumpP((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float B=log(big)/14.,Sm=log(sm)/16.;return B*.72+.3*Sm*(.4+.6*B);}
vec4 plume(vec2 P,float asp){                                     /* the eruption column, made of the sea of cloud's own banks: rows of billows stacked up a column that rises from the crater and bends away
                                                                     to the right into a wide head, each lower row in front of the one above (a towering cumulus); crowns lit red by the fire low down, slate higher up */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.008);
  vec2 D=P-C;if(D.y>.03||D.y<-.36||D.x<-.16||D.x>.46)return vec4(0.);
  float fl=.86+.09*sin(t*2.3)+.06*sin(t*5.3+1.);
  vec3 acc=vec3(0.);float rem=1.;
  for(int jj=0;jj<14;jj++){float k=float(jj),h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.)),h3=hs(vec2(k,3.)),s=.012+k*.021+(h3-.5)*.012;         // nearest (lowest) row first: once a row covers a point, the rows behind are hidden
    float hw=(.032+.13*s+.5*s*s)*(.62+.5*h1),cx=.02*s+1.3*s*s+.008*sin(s*12.-t*.3)+(h2-.5)*.7*hw;   // uneven: each heap its own size, nudged to one side  // the column bends downwind and widens into the head
    float A=(.045+.07*s)*(.8+.4*h3),s1=hw*(.55+.3*h2),base=-s+A*.45;
    float u=(D.x-cx)/hw;if(abs(u)>1.)continue;
    float env=sqrt(1.-u*u);float x=D.x+k*.37-t*.004*(1.+k*.2);        // its billows rolling slowly along it
    float hh=bankH(x,k,s1),top=base-A*pow(env,.8)*(.4+.6*hh);
    float soft=A*mix(.1,.2,smoothstep(.1,.3,s));
    float m=smoothstep(top-soft*.4,top+soft,D.y+(fbm3(vec2(x/(s1*.18),D.y/(A*.5)+k*7.))-.5)*soft*1.4);   // a fluffy, broken top edge, as the banks have
    float bot=base+A*(.1+.35*sqrt(env));m*=smoothstep(bot+soft,bot-soft*.5,D.y);   // each row a rounded heap, with an underside
    if(k<.5)m*=smoothstep(.03,.0,D.y);
    if(m<=0.)continue;
    float dd=D.y-top;
    float e=s1*.22,bsl=(bankH(x+e,k,s1)-hh)/e*s1;float facing=clamp(.5-.6*bsl,0.,1.);   // the swells turned up and to the left
    float ll=exp(-dd/(A*.6+.003))*(.5+.5*facing);float tex=fbm(vec2(x,D.y)/(s1*.3)*vec2(1.,1.5)+k*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
    float t2=base-A*.2-A*.55*pow(env,.6)*bankH(x*1.07+.37,k+.5,s1),d2=D.y-t2;if(d2>0.){float f2=exp(-d2/(A*.5+.003));ll=mix(ll*.8,max(ll,.55+.4*facing),f2*.75);}   // a second line of billows folded inside
    float fire=exp(-s/.1);
    vec3 shade=mix(vec3(.07,.03,.03),vec3(.07,.07,.085),smoothstep(.05,.22,s));   // the body in shade: warm ash low down, slate higher
    vec3 lit=mix(vec3(.36,.36,.42),vec3(1.,.3,.09)*(.7+.3*fl),clamp(fire*1.3,0.,1.));   // the crowns: red-orange from the fire low down, cool grey high up
    vec3 col=mix(shade,lit,ll);
    col+=mix(vec3(.4,.55,.6),vec3(1.,.5,.2),fire)*exp(-max(dd,0.)/(A*.1+.0015))*(.12+.3*facing);   // the crowns' rim of light
    col=mix(col,vec3(.85,.2,.06)*(.7+.3*fl),exp(-max(bot-D.y,0.)/(A*.35))*(.25+.6*fire)*.7);   // the underside lit by the fire below
    col=mix(col,vec3(1.,.5,.15)*fl,exp(-s/.03)*.6);                  // the foot glowing orange off the crater
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}
vec3 aurEv(vec2 uv,float asp){   /* the Aurora event's own sky, exactly: its two displays, rays, ribbons, glow, stars, meteors and low cloud */
  vec2 q=vec2((uv.x-.5)*asp,(1.-uv.y)-.42);
  float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3); /* the hem of the main curtains undulates in slow, travelling folds (two or three across the screen), never one fixed straight line */
  float mk=smoothstep(.3,.6,uv.y+.06*sin(uv.x*asp*11.+t*.12)+.035*sin(uv.x*asp*23.-t*.09+2.)); /* the far display fades in along a drifting, uneven edge, so no band of sky is always dark */
  vec3 acc=sheetsA(q+vec2(.04*sin(t*.11),hw),.18+.1*sin(t*.06)+.03*sin(t*.17),0.);if(mk>.002)acc+=sheetsA(q+vec2(.25,.33),1.45+.05*sin(t*.035),3.)*.7*mk; /* the far display is only traced where it shows */ /* the main curtains above, and a second display further off filling the lower sky */
  vec3 sky=mix(vec3(.004,.008,.03),vec3(.02,.03,.09),smoothstep(0.,1.,1.-uv.y));sky+=vec3(.05,.03,.14)*smoothstep(.55,1.,uv.y)*.6;
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2; /* a few pure dark gaps open between the curtains */
  { float fx=uv.x*asp*130.+sin(uv.y*3.1+t*.28)*1.6+7.*vn(vec2(uv.x*asp*2.6,uv.y*1.7+t*.04)); /* fine rays streaming up every curtain, as a long exposure shows them: thin filaments that sway and drift, slightly wavy */
    float fil=.6*vn(vec2(fx,uv.y*2.2-t*.16))+.4*vn(vec2(fx*2.3+3.,uv.y*3.1-t*.22));float pat=smoothstep(.3,.75,vn(vec2(uv.x*asp*4.+t*.02,uv.y*1.4-t*.03)+3.)); /* the rays come and go in patches, never one even comb */
    acc*=mix(1.,mix(.86,1.17,smoothstep(.25,.8,fil)),smoothstep(.015,.11,L)*(.35+.65*pat)); }
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.; /* the brightest folds get a defined, almost white core; the glow round them is kept */
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(uv.x*asp*2.2+t*.015,uv.y*1.3-t*.01)+7.)); /* only in a few bright places, drifting slowly */
    float x=uv.x*asp*38.+sin(uv.y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(x,uv.y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(x*.35,uv.y*.7+t*.05))); /* fine ribbons running up the light */
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*1.05; } /* crisp ribbons of light in certain spots; the soft glow everywhere else is untouched */col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5; /* a blue glow in the air round the brightest light, as in Apple's */ /* squared: the bright folds stand out, the haze between them falls away */{ float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=starfield(vec2(uv.x*asp,uv.y),1.)*dk*1.3+starfield(vec2(uv.x*asp*1.7+3.1,uv.y*1.7),.8)*dk*.55; } /* stars in the dark sky: bright ones and a finer, fainter field */
  col+=meteorsGL(vec2(uv.x*asp,uv.y),asp,.4)*(1.-smoothstep(.02,.15,dot(acc,vec3(.33)))); /* now and then a shooting star, where the sky is dark */
  { vec4 k=skyCloud(vec2(uv.x*asp,uv.y),1.6,.4,3.3,.42,.16);float band=smoothstep(.6,.8,uv.y);vec3 cc=mix(vec3(.012,.018,.04),vec3(.05,.16,.15)+acc*2.2,k.x*k.x);col=mix(col,cc,k.y*band*.9); } /* low cloud along the bottom of the sky, its tops lit green by the aurora above */
  col=1.-exp(-col*1.25);col*=auroraCalm(uv.y);return col;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float v=(x-.5)*asp/HS;float hc=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float skc=Y0+(1.-hc)*HS;   /* the cone's skyline, coarsely */
  vec3 col=vec3(.02,.026,.055);
  if(bk<.5||(y<.66&&y<skc+.012))col=aurEv(uv,asp);              /* the aurora, masked by the volcano and the clouds: not traced where they cover it */
  col+=vec3(.06,.13,.26)*smoothstep(.3,.62,y)+vec3(.05,.1,.17)*smoothstep(.5,.66,y);   /* blue hour low in the sky, so the cone's skyline reads against light and no black gap opens behind it */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);
  col+=vec3(.55,.12,.05)*exp(-length((P-C)*vec2(1.,1.5))/.07)*.22; /* the fire's glow in the air round the crater */
  if(bk<.5&&y>skc){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}   /* a plain cone and cloud until the painted ones are ready */
  vec4 pc=plume(P,asp);col=mix(col,pc.rgb,pc.a);
  gl_FragColor=vec4(col+dith(),1.);}

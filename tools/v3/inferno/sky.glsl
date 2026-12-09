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
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
vec3 colPath(float f){                                             /* the column's path by f (0 at the crater, 1 at the far end of the head): x, height, billow radius */
  float s=.3*f;float x=.04*s+.95*s*s;float r=.03+.13*s+.25*s*s;
  if(f>.74){float g=(f-.74)/.26;x+=.17*g;s+=.012*sin(g*3.14);r*=1.-.3*g*g;}   // the head spreading away downwind in rounded heaps
  return vec3(x,s,r);}
vec3 bil(float k,out float r){float f=fract(k/26.+t*.006);vec3 c=colPath(f);float h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.));   /* billow k: its centre (xy) and how far along the column it is (z), and its radius */
  r=c.z*(.55+.5*h1)*smoothstep(0.,.06,f)*(1.-smoothstep(.9,1.,f)*.6);return vec3(c.x+(h2-.5)*1.2*c.z,-c.y-(hs(vec2(k,3.))-.5)*.6*c.z,f);}
float plumeD(vec2 D){float d=1.;                                  /* the column: billows joined in one soft surface (a smooth union), so it is one mass with no seams inside */
  for(int i=0;i<26;i++){float r;vec3 b=bil(float(i),r);   // the billows rise slowly along the column
    d=smin(d,length(D-b.xy)-r,.012+.025*.3*b.z);}   // joined, but each billow keeps its round shoulder
  float a=atan(D.y,D.x);
  vec2 cq=D*vec2(52.,52.)+vec2(0.,t*.12);float cb=1.-abs(vn(cq)*2.-1.),cb2=1.-abs(vn(cq*2.3+5.)*2.-1.);   /* cauliflower: small round billows all along its outline */
  return d-.007*(cb-.5)-.0035*(cb2-.5)-.006*(vn(D*20.-vec2(0.,t*.05))-.5);}   // small billows breaking its outline
vec4 plume(vec2 P,float asp){                                     /* the eruption column, painted as the sea of cloud is: a soft mass whose light falls in from its edges, the undersides lit deep red
                                                                     by the fire in the crater, the tops catching the cold aurora, the body deep ash; dense, and bending away downwind */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.008);
  vec2 D=P-C;if(D.y>.03||D.y<-.37||D.x<-.14||D.x>.46)return vec4(0.);
  float d=plumeD(D);if(d>.006)return vec4(0.);
  float s=max(-D.y,0.);
  float e=.004,dx=plumeD(D+vec2(e,0.))-d,dy=plumeD(D+vec2(0.,e))-d;vec2 n=normalize(vec2(dx,dy)+1e-6);   // which way the surface faces here
  float m=smoothstep(.003+.004*s,-.003,d)*smoothstep(-.012,.006,-D.y+.012);
  vec3 N=vec3(n*.9,.45);float hb=-1.;   /* inside, each billow shaded as a rounded heap: the surface of the frontmost one here */
  vec3 Ns=vec3(0.);float Ws=0.;
  for(int i=0;i<26;i++){float r;vec3 b=bil(float(i),r);vec2 q=D-b.xy;float h2=r*r-dot(q,q);if(h2<=0.)continue;float hh=sqrt(h2);float h=hh+.25*r*(1.-b.z);float w=exp(h*90.);Ns+=w*normalize(vec3(q,hh));Ws+=w;}   /* blended softly where billows meet: soft creases, never hard lines */
  if(Ws>0.)N=Ns/Ws;
  N=normalize(mix(normalize(N),vec3(n,.35),smoothstep(-.02,0.,d)));
  N.xy+=(vec2(vn(D*70.+3.),vn(D*70.+9.))-.5)*.25;N=normalize(N);   // fine lumps on every billow
  float rim=.35+.65*exp(min(d,0.)/(.02+.05*s));                    // the light reaches into it from the edges
  float down=clamp(dot(N,normalize(vec3(.1,1.,.45)))*.9+.1,0.,1.),up=clamp(dot(N,normalize(vec3(-.45,-1.,.5))),0.,1.);   // facing the fire below / the sky above
  float fl=.86+.09*sin(t*2.3)+.06*sin(t*5.3+1.),fire=exp(-s/.12),foot=exp(-s/.035);
  float tex=fbm3(D*22.+vec2(0.,t*.05))-.5;
  vec3 col=mix(vec3(.045,.02,.02),vec3(.07,.066,.08),smoothstep(.05,.25,s))*(1.+tex*.25);   // deep ash: warm low down, slate higher
  col=mix(col,vec3(.95,.2,.06)*(.7+.3*fl),clamp(rim*down*down*(.3+1.1*fire)+tex*.12*fire+.25*fire*exp(-s/.06),0.,1.));   // undersides lit red by the fire
  col+=vec3(.2,.3,.33)*rim*up*(.35+.65*smoothstep(.04,.2,s));     // tops catching the cold aurora
  col+=mix(vec3(.35,.5,.52),vec3(1.,.45,.12),fire*down)*exp(d/.0018)*smoothstep(.006,-.001,d)*(.15+.25*max(down*fire,up))*.8;   // a crisp rim of light along the outline
  col=mix(col,vec3(1.,.5,.15)*fl,foot*(.5+.4*rim));               // the foot glowing orange off the crater
  return vec4(col,m);}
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

/* Inferno, after the Ice Halo: Volcan de Fuego erupting at dusk, seen across a still lake, with Acatenango's twin summits behind it on the right.
   The low sun sets behind the far ridges on the left, so the cone stands dark and violet against the gold sky, its sunward skyline rimmed with fire,
   threads of lava running down its barrancas, the crater glowing. variant 0: the volcanoes and the far ridges; 1: the far shore and the lake mirroring it all;
   2: low smoke and mist lying in the valley at the volcano's foot, baked wide so it drifts. sunp.xy: the sun */
const float VX=.45,VY=.46,VB=.77,LK=.775; /* Fuego: summit (screen x, y) and its foot; the lake's far shore */
const float AX=1.13,AY=.505,AB=.75;       /* Acatenango, further off */
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;} /* rotated octaves: no boxy shapes */
float fuegoH(float v){ /* Fuego's skyline as seen from the south-east, traced from photographs: the long concave sweep of its southern flank on the left,
     a small summit with the crater notched into it, the north flank falling to the old Meseta shoulder, then the saddle toward Acatenango (v across, h up, in its heights) */
  float h=0.;
  if(v<-1.7)h=pl(v,vec2(-2.4,.0),vec2(-1.7,.1));
  else if(v<-1.2)h=pl(v,vec2(-1.7,.1),vec2(-1.2,.22));
  else if(v<-.9)h=pl(v,vec2(-1.2,.22),vec2(-.9,.33));
  else if(v<-.66)h=pl(v,vec2(-.9,.33),vec2(-.66,.44));
  else if(v<-.48)h=pl(v,vec2(-.66,.44),vec2(-.48,.55));
  else if(v<-.34)h=pl(v,vec2(-.48,.55),vec2(-.34,.66));
  else if(v<-.23)h=pl(v,vec2(-.34,.66),vec2(-.23,.77));
  else if(v<-.15)h=pl(v,vec2(-.23,.77),vec2(-.15,.86));
  else if(v<-.095)h=pl(v,vec2(-.15,.86),vec2(-.095,.93));
  else if(v<-.06)h=pl(v,vec2(-.095,.93),vec2(-.06,.97));
  else if(v<-.035)h=pl(v,vec2(-.06,.97),vec2(-.035,.99));
  else if(v<-.015)h=pl(v,vec2(-.035,.99),vec2(-.015,.984)); /* the crater's west rim */
  else if(v<.0)h=pl(v,vec2(-.015,.984),vec2(.0,.972));
  else if(v<.02)h=pl(v,vec2(.0,.972),vec2(.02,.976));
  else if(v<.04)h=pl(v,vec2(.02,.976),vec2(.04,.995));
  else if(v<.06)h=pl(v,vec2(.04,.995),vec2(.06,1.));     /* its east rim, a little higher */
  else if(v<.085)h=pl(v,vec2(.06,1.),vec2(.085,.98));
  else if(v<.12)h=pl(v,vec2(.085,.98),vec2(.12,.935));
  else if(v<.18)h=pl(v,vec2(.12,.935),vec2(.18,.86));
  else if(v<.27)h=pl(v,vec2(.18,.86),vec2(.27,.76));
  else if(v<.38)h=pl(v,vec2(.27,.76),vec2(.38,.66));
  else if(v<.5)h=pl(v,vec2(.38,.66),vec2(.5,.585));
  else if(v<.6)h=pl(v,vec2(.5,.585),vec2(.6,.545));
  else if(v<.68)h=pl(v,vec2(.6,.545),vec2(.68,.53));
  else if(v<.74)h=pl(v,vec2(.68,.53),vec2(.74,.538));      /* the Meseta, the stump of the older cone */
  else if(v<.8)h=pl(v,vec2(.74,.538),vec2(.8,.52));
  else if(v<.9)h=pl(v,vec2(.8,.52),vec2(.9,.48));
  else if(v<1.05)h=pl(v,vec2(.9,.48),vec2(1.05,.44));
  else h=pl(v,vec2(1.05,.44),vec2(1.6,.38));
  return h;}
float acaH(float v){ /* Acatenango: a broad massif with two summits, Yepocapa and the higher Pico Mayor beyond it */
  float h=0.;
  if(v<-1.3)h=pl(v,vec2(-2.,.0),vec2(-1.3,.3));
  else if(v<-.9)h=pl(v,vec2(-1.3,.3),vec2(-.9,.52));
  else if(v<-.6)h=pl(v,vec2(-.9,.52),vec2(-.6,.7));
  else if(v<-.4)h=pl(v,vec2(-.6,.7),vec2(-.4,.81));
  else if(v<-.25)h=pl(v,vec2(-.4,.81),vec2(-.25,.9));
  else if(v<-.12)h=pl(v,vec2(-.25,.9),vec2(-.12,.955));
  else if(v<-.05)h=pl(v,vec2(-.12,.955),vec2(-.05,.97));
  else if(v<.05)h=pl(v,vec2(-.05,.97),vec2(.05,.95));
  else if(v<.18)h=pl(v,vec2(.05,.95),vec2(.18,.92));
  else if(v<.3)h=pl(v,vec2(.18,.92),vec2(.3,.985));
  else if(v<.4)h=pl(v,vec2(.3,.985),vec2(.4,1.));
  else if(v<.55)h=pl(v,vec2(.4,1.),vec2(.55,.93));
  else h=pl(v,vec2(.55,.93),vec2(1.8,.0));
  return h;}
vec3 skyC(vec2 uv){float y=uv.y; /* the live sky's gradient and afterglow, for the haze and the reflections */
  vec3 c=mix(vec3(.05,.045,.13),vec3(.19,.09,.23),smoothstep(.0,.3,y));
  c=mix(c,vec3(.5,.19,.3),smoothstep(.22,.47,y));
  c=mix(c,vec3(.93,.43,.25),smoothstep(.4,.58,y));
  c=mix(c,vec3(1.,.7,.42),smoothstep(.52,.64,y));
  c=mix(c,c*vec3(.8,.82,1.04),smoothstep(.15,.95,uv.x)*.4*smoothstep(.2,.6,y));
  vec2 d=vec2((uv.x-sunp.x)*asp,uv.y-sunp.y);c+=vec3(1.,.5,.22)*exp(-length(d*vec2(.55,1.6))/.16)*.42+vec3(1.,.58,.3)*exp(-length(d*vec2(.35,1.))/.42)*.16;
  return c;}
vec3 hazeC(vec2 uv){vec3 s=skyC(vec2(uv.x,min(uv.y,.6)));return mix(s,vec3(.62,.38,.47),.5);} /* the dusk air between us and the mountains */
vec3 lavaC(float k){vec3 c=mix(vec3(.42,.03,.02),vec3(1.,.32,.05),smoothstep(.1,.55,k));return mix(c,vec3(1.,.84,.5),smoothstep(.7,1.,k));} /* deep red at the edges, orange, a white-gold core */
vec2 chan(float v,float h,float v0,float dir,float bend,float sd,float hEnd,float wd){ /* one lava channel running down a barranca: x its incandescent core, y its glow on the rock */
  float s=1.-h;if(h<hEnd-.05||h>.985)return vec2(0.);
  float vc=v0+dir*s+bend*s*s+.05*(fbm3(vec2(s*4.,sd))-.5)*s+.006*sin(s*34.+sd); /* it wanders with the gully */
  float w=wd*(.45+1.3*s),dx=abs(v-vc);float on=smoothstep(hEnd-.05,hEnd+.03,h);
  float pulse=.5+.5*smoothstep(.25,.7,vn(vec2(s*26.+sd,sd*3.))); /* brighter and dimmer stretches: blocks of crust tumbling down */
  return vec2(smoothstep(w,w*.25,dx)*on*pulse,exp(-dx/(w*3.+.012))*on*(.55+.45*pulse));}
vec4 fuego(vec2 uv,vec2 P){float Hh=VB-VY;float v=(P.x-VX*asp)/Hh,h=(VB-uv.y)/Hh;if(h<-.02)return vec4(0.);
  float sk=fuegoH(v)+.005*(ridge(vec2(v*46.,1.),4)-.5)*smoothstep(.02,.1,abs(v-.02));float m=smoothstep(-px/Hh,px/Hh,sk-h);if(m<=0.)return vec4(0.);
  float dsk=sk-h,sx=clamp(v/((1.04-h)*1.05),-1.5,1.5),u=v/(1.04-h); /* across the cone (-1 its sunward limb) and along its fall lines */
  vec2 w=vec2(u*3.4,h*2.3);w.x+=(rfb(w*.6+3.)-.5)*.8;float e=.035;
  float r1=1.-abs(rfb(w)*2.-1.),r1b=1.-abs(rfb(w+vec2(e,0.))*2.-1.),r2=1.-abs(rfb(w*vec2(2.2,1.4)+5.)*2.-1.);
  float r0=1.-abs(rfb(vec2(u*1.25,h*.7)+11.)*2.-1.),r0b=1.-abs(rfb(vec2(u*1.25+e*.4,h*.7)+11.)*2.-1.); /* the great spurs between the barrancas */
  float face=clamp((r1-r1b)/e*.12+(r0-r0b)/e*.5,-1.,1.); /* which way each rib's flank is turned: toward the sun on the left, or away */
  float gul=max(smoothstep(.7,.9,r1)*.8,smoothstep(.86,.97,r0))*(1.-smoothstep(.97,1.,h)); /* the barrancas cut down the cone */
  float rl=-.035-.62*pow(max(0.,1.-h),1.1)+.03*(rfb(vec2(h*6.,2.))-.5)+.02*sin(h*11.); /* the ridge between the sunlit west face and the shaded south face, wandering down from the summit */
  float west=smoothstep(.012,-.012,v-rl+.03*(r1-.5));
  float lit=clamp(west*(.55+.45*smoothstep(.0,.5,rl-v))+.18*smoothstep(.15,-.95,sx),0.,1.); /* the low sun behind the left limb lights the west face; the cool dusk sky the rest */
  vec3 shade=mix(vec3(.1,.085,.15),vec3(.23,.17,.26),smoothstep(.2,.95,h)); /* violet in the shade, the upper cone pale with ash */
  vec3 sun=mix(vec3(.5,.26,.27),vec3(.86,.48,.38),smoothstep(.3,1.,h));
  float aa=.03,crisp=smoothstep(-aa,aa,face+.25*(lit-.5)); /* painted crisply, like the Ice Halo's rock: each rib a lit plane and a shaded one */
  shade*=1.-.28*smoothstep(-.1,.8,sx); /* deepest on the far side, away from the sunset */
  vec3 c=mix(shade,sun,clamp(lit*.75+crisp*.32*(.4+.6*smoothstep(.3,.9,h)),0.,1.));
  c*=.86+.2*r2;c=mix(c,c*vec3(.5,.48,.6),gul); /* the gullies in deep shadow */
  float ash=smoothstep(.62,.78,h+.06*rfb(vec2(u*6.,h*3.)))*smoothstep(.55,.85,rfb(vec2(u*9.,h*5.)+4.)); /* pale ash lying in streaks on the upper cone */
  c=mix(c,mix(vec3(.3,.25,.32),vec3(.74,.55,.5),lit*.8+crisp*.2),ash*.45);
  c*=.94+.08*fbm3(vec2(u*30.,h*60.));
  float fl=.25+.12*rfb(vec2(v*3.,7.))+.03*sin(v*6.)+.1*smoothstep(.6,.95,r0); /* forest round the foot, its upper edge ragged */
  float fo=smoothstep(fl+.012,fl-.012,h+.015*(ridge(vec2(v*30.,h*8.),3)-.5));
  vec3 fc=mix(vec3(.05,.055,.085),vec3(.15,.1,.13),lit*.7)*(.75+.5*fbm3(vec2(v*70.,h*50.)));c=mix(c,fc,fo);
  c=mix(c,hazeC(uv),.05+.6*pow(smoothstep(.45,.0,h),1.4)); /* aerial haze toward the foot, luminous */
  c+=vec3(1.,.58,.32)*exp(-dsk/.007)*smoothstep(.05,-.45,sx)*.9+vec3(1.,.5,.3)*exp(-dsk/.04)*smoothstep(-.2,-.8,sx)*.12; /* the sunlit skyline */
  vec2 L1=chan(v,h,.05,.34,-.12,1.,.33,.0085),L2=chan(v,h,.012,-.13,.06,7.,.52,.0065),L3=chan(v,h,-.025,-.42,.12,13.,.7,.0045);
  float core=max(max(L1.x,L2.x*.85),L3.x*.65),gl=L1.y+L2.y*.75+L3.y*.45;
  float cr=exp(-length(vec2((v-.018)*1.2,(1.-h)*1.8))/.045); /* the crater's glow on its rim */
  float fade=.55+.45*smoothstep(.2,.6,h);                        /* the low flows a little dimmed by the haze */
  c+=vec3(1.,.28,.07)*(gl*.42+cr*1.1)*fade;
  c=mix(c,lavaC(core*fade+cr*.2),clamp(core*fade,0.,1.));
  return vec4(c,m);}
vec4 aca(vec2 uv,vec2 P){float Hh=AB-AY;float v=(P.x-AX*asp)/Hh,h=(AB-uv.y)/Hh;if(h<-.02)return vec4(0.);
  float sk=acaH(v)+.006*(ridge(vec2(v*28.,4.),4)-.5);float m=smoothstep(-px/Hh,px/Hh,sk-h);if(m<=0.)return vec4(0.);
  float dsk=sk-h,u=v/(1.06-h);vec2 w=vec2(u*2.6,h*2.);w.x+=(rfb(w*.5+9.)-.5)*.7;float r=1.-abs(rfb(w+2.)*2.-1.);
  float face=smoothstep(.25,-.7,u); /* its western faces, turned to the sunset, catch a soft rose light */
  vec3 c=mix(vec3(.22,.14,.23),vec3(.66,.37,.36),face*.85);c*=.84+.26*r;
  float fo=smoothstep(.36,.32,h+.04*rfb(vec2(v*4.,2.)));c=mix(c,vec3(.12,.09,.14),fo*.8);
  c+=vec3(1.,.62,.42)*exp(-dsk/.01)*.35*(.3+.7*face);
  return vec4(mix(c,hazeC(uv),.32+.4*smoothstep(.45,.0,h)),m);}
vec4 ranges(vec2 uv,vec2 P){vec4 o=vec4(0.); /* far ridges low on the horizon under the sun, pale with distance, rimmed with gold */
  for(int i=0;i<2;i++){float fi=float(i);float x=P.x*(1.+fi*.4)+fi*3.1+1.;float b=.68-fi*.012,A=.055-fi*.02;
    float hh=.55*ridge(vec2(x*3.2,fi*3.),5)+.45*(.5+.5*sin(x*2.3+fi*2.));float top=b-A*hh;float m=smoothstep(top-px,top+px,uv.y);if(m<=0.)continue;
    float dd=uv.y-top;vec3 s=skyC(vec2(uv.x,top));vec3 c=mix(s*vec3(.62,.5,.62),s*vec3(.8,.66,.72),fi);
    c+=vec3(1.,.7,.42)*exp(-dd/.003)*.35*exp(-abs(uv.x-sunp.x)*2.5);c=mix(c,vec3(.32,.18,.26),smoothstep(.0,.05,dd)*(1.-fi)*.5);o=over(o,vec4(c,m));}
  return o;}
float shoreY(float x){return LK-.004-.009*canopy(x+3.,52.,2.)-.006*(.5+.5*sin(x*6.+1.))-.012*smoothstep(.1,.0,x/asp)-.01*smoothstep(.85,1.05,x/asp);} /* the far shore: a low line of forest, rising a little at either side */
vec3 shoreCol(vec2 uv){float g=exp(-abs(uv.x-.55)/.25);return mix(vec3(.04,.035,.06),vec3(.16,.06,.05),g*.6);} /* black, warmed where the lava's light falls on it */
vec4 balls(vec2 g,float lim,float sd,float rmin,float rk,out vec3 n){ /* a packed cluster of round billows, softly merged: x the surface height, y how far inside the nearest edge; n its normal */
  vec2 id0=floor(g);float sw=0.,inside=-9.;vec3 sn=vec3(0.);float hz=0.;
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 id=id0+vec2(float(i),float(j));vec2 c=id+.5+(vec2(hs(id+sd),hs(id+sd+7.))-.5)*.7;if(abs(c.x)>lim)continue;
    float r=rmin+rk*hs(id+sd+3.);vec2 d=g-c;float dd=dot(d,d);if(dd>=r*r)continue;float zz=sqrt(r*r-dd),z=zz+r*.35*hs(id+sd+5.);
    float wt=exp(9.*z);sw+=wt;sn+=wt*vec3(d,zz)/r;hz+=wt*z;inside=max(inside,r-sqrt(dd));} /* weighted together: the creases between them soft, never cut */
  n=sw>0.?normalize(sn):vec3(0.,0.,1.);return vec4(sw>0.?hz/sw:-1.,inside,0.,0.);}
vec4 plume(vec2 uv,vec2 P){ /* the eruption column, painted like the Ice Halo's banner cloud and set streaming live: rounded billows packed on billows, swelling as they rise
     and leaning away downwind; the sunset still lighting the upper plume rose and gold from the left, its lower part in the shadow of the far ridges,
     its base lit fiery orange from the crater beneath */
  const float CY=.47,PH=.37,w0=.012,k=.085;float s=(CY-uv.y)/PH;if(s<-.02||s>1.1)return vec4(0.);float sp=max(s,0.);
  float w=w0+k*sp,xc=VX*asp+.0056+.14*pow(sp,1.8)+.006*sin(sp*9.);float a=(P.x-xc)/w;if(a<-2.4||a>3.2)return vec4(0.);
  float vv=PH/k*log(w/w0); /* height measured in the column's own width, so the billows grow with it */
  a/=1.+.45*smoothstep(.5,1.,sp)*step(0.,a); /* the top spreads away downwind */
  vec2 g=vec2(a,vv);g+=(vec2(fbm3(g*.7+3.),fbm3(g*.7+8.))-.5)*.36; /* irregular, never a grid of balls */
  vec3 nB,nS;vec4 B=balls(g*1.05,.75,1.,.55,.4,nB);vec4 S=balls(g*2.4,2.3,9.,.5,.35,nS);
  float core=1.-smoothstep(.45,.62,abs(a));
  float ins=max(B.y,S.y/2.4*smoothstep(.8,.3,abs(a)-.5)); /* small billows only along the edge of the big ones */
  ins=max(ins,core*.2);if(ins<=0.)return vec4(0.);
  vec3 n=B.x>0.?normalize(nB+nS*.2*step(0.,S.x)):(S.x>0.?nS:vec3(sign(a)*.6,0.,.8));
  n.xy+=(vec2(fbm(g*3.+1.),fbm(g*3.+6.))-.5)*.22;n=normalize(n); /* turbulence on the surfaces */
  float aa=px/w*1.2;float m=smoothstep(0.,aa*2.+.04,ins);
  float tex=fbm(g*1.6+vec2(0.,4.));
  m*=smoothstep(-.02,.03,s)*(1.-smoothstep(.62,.98,sp+.25*(tex-.5))); /* it thins away into the high ash sheet */
  vec3 L1=normalize(vec3(-.85,.3,.45)),L2=normalize(vec3(.05,-1.,.3));
  float sunlit=smoothstep(.18,.62,sp); /* the low sun reaches only the upper plume */
  vec3 alb=mix(vec3(.4,.33,.36),vec3(.62,.54,.56),smoothstep(.25,.8,sp));
  vec3 amb=mix(vec3(.13,.09,.17),vec3(.3,.22,.33),n.y*.5+.5);
  float dif=max(dot(n,L1),0.);
  vec3 col=alb*(amb+vec3(1.,.56,.4)*1.35*dif*sunlit+vec3(.9,.45,.4)*.12*sunlit);
  float fire=exp(-sp/.16);col+=vec3(1.,.34,.09)*(max(dot(n,L2),0.)*1.1+.25)*fire*.8+vec3(1.,.55,.2)*exp(-sp/.03)*1.2; /* the crater's fire beneath */
  col*=.8+.2*smoothstep(0.,.25,ins); /* deeper in the creases between billows */
  col+=vec3(1.,.62,.46)*pow(1.-n.z,2.)*sunlit*.3*smoothstep(.0,-.4,n.x); /* a bright rim where the billows turn away against the sunset */
  return vec4(col,m*(.93+.07*tex));}
vec4 foothills(vec2 uv,vec2 P){vec4 o=vec4(0.); /* forested foothills at the volcano's foot, two rows: the far one rose with haze, the near one dark, rimmed by the sunset */
  for(int i=0;i<2;i++){float fi=float(i);float x=P.x+fi*2.3+.7;float b=.735+fi*.024,A=.032-fi*.004;
    float hh=.5*(.5+.5*sin(x*(13.-fi*4.)+fi*2.))+.3*(.5+.5*sin(x*(31.-fi*9.)+fi*5.))+.3*ridge(vec2(x*9.,fi+2.),3)+.14*canopy(x,140.-fi*50.,fi+4.)-.25*smoothstep(.35,.0,abs(uv.x-.5))*(1.-fi);float top=b-A*hh;
    float m=smoothstep(top-px,top+px,uv.y);if(m<=0.)continue;float dd=uv.y-top;
    vec3 c=mix(vec3(.25,.14,.22),vec3(.09,.06,.11),fi);c=mix(c,c*.75,smoothstep(.0,.03,dd)*(.4+.6*fi));
    float sl=cos(x*(13.-fi*4.)+fi*2.); /* the slopes turned toward the sunset catch it along their crests */
    c+=vec3(1.,.6,.42)*exp(-dd/.0025)*(.18+.25*smoothstep(.2,-.6,sl))*(1.-fi*.4)*(.5+.5*exp(-abs(uv.x-sunp.x)*1.5));
    c+=vec3(1.,.3,.08)*exp(-abs(uv.x-.6)/.14)*exp(-dd/.01)*.2*(1.-fi*.5); /* the lava's light on the hills below it */
        o=over(o,vec4(c,m));}
  return o;}
vec4 scene(vec2 uv,vec2 P){
  if(variant>3.5)return foothills(uv,P);
  if(variant>2.5)return plume(uv,P);
  if(variant<.5){vec4 o=ranges(uv,P);o=over(o,aca(uv,P));o=over(o,fuego(uv,P));return o;}
  if(variant>1.5){vec4 o=vec4(0.); /* low smoke and mist lying in the valley, in soft stratified layers, rose on top, warmed orange beneath the lava */
    { float b=exp(-pow((uv.y-.728-.006*sin(P.x*3.))/.022,2.));float f=fbm(vec2(P.x*1.6,uv.y*20.)); /* a soft luminous veil the volcano's foot dissolves into */
      vec3 c=mix(vec3(.66,.4,.46),vec3(.98,.66,.52),smoothstep(.76,.7,uv.y)*.6+.3*exp(-abs(uv.x-sunp.x)*2.));c+=vec3(1.,.35,.1)*exp(-abs(uv.x-.6)/.12)*.25;
      o=over(o,vec4(c,b*(.2+.25*f))); }
    for(int i=0;i<3;i++){float fi=float(i);float base=.712+fi*.022;float wd=.009+fi*.004;
      vec2 q=vec2(P.x*(3.2-fi*.7)+fi*3.7,uv.y*(60.-fi*14.)+fi*7.);float f=fbm(q+vec2(fbm3(q*vec2(.35,.5))*2.2,0.));
      float band=exp(-pow((uv.y-base-.006*sin(P.x*5.+fi*2.))/wd,2.));float a=smoothstep(.5,.82,f)*band*(.34-fi*.06);if(a<=.002)continue;
      float top=smoothstep(.55,.9,f)*smoothstep(base+wd*.4,base-wd*.9,uv.y);
      vec3 c=mix(vec3(.4,.24,.32),vec3(.95,.6,.5),top*.6+.25*exp(-abs(uv.x-sunp.x)*2.));
      c+=vec3(1.,.32,.08)*exp(-abs(uv.x-.6)/.1)*.4*(1.-top);o=over(o,vec4(c,a));}
    return o;}
  vec4 o=vec4(0.); /* the far shore and the lake */
  float sy=shoreY(P.x);
  if(uv.y<LK){float m=smoothstep(sy-px,sy+px,uv.y);return vec4(shoreCol(uv),m);}
  /* the lake: a still dark mirror of the sky and the volcano, broken only by long slow ripples that widen toward us */
  float k=uv.y-LK;float rq=log(k+.004)*36.;float wv=sin(rq+2.*vn(vec2(P.x*1.6,rq*.15)))*.5+.5;
  float rip=(.0006+.01*k)*sin(rq+P.x*2.);float ry=LK-k*1.08;vec2 ru=vec2(uv.x+rip,ry),rP=vec2(ru.x*asp,ru.y);
  vec3 rc=skyC(ru);vec4 r=ranges(ru,rP);rc=mix(rc,r.rgb,r.a);r=aca(ru,rP);rc=mix(rc,r.rgb,r.a);r=fuego(ru,rP);rc=mix(rc,r.rgb,r.a);r=foothills(ru,rP);rc=mix(rc,r.rgb,r.a);
  rc=mix(rc,shoreCol(ru),smoothstep(shoreY(rP.x)-px,shoreY(rP.x)+px,ry));
  float fr=mix(.78,.42,smoothstep(.0,.2,k)); /* bright and mirror-like toward the far shore, darker and clearer close to us */
  vec3 c=mix(vec3(.025,.02,.05),rc,fr);c*=.95+.07*wv*smoothstep(.0,.06,k);
  c+=vec3(1.,.55,.3)*exp(-abs(uv.x-sunp.x)*asp/(.015+.08*k))*.25*smoothstep(.0,.01,k)*(.6+.4*wv); /* the sun's path across the water */
  c=mix(c,c*vec3(.9,.86,1.05),smoothstep(.05,.22,k));
  c+=vec3(1.,.9,.8)*exp(-k/.0015)*.12; /* the thin bright line where the water meets the shore */
  return vec4(c,1.);}

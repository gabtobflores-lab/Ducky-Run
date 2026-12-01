// near.glsl - FOREGROUND: autumn trees framing the edges, leaf-carpeted ground, a few falling leaves.
// Pure 2D painting: flat tones, overlapped clumps, painted rim bands. No normals, no relief.
mat2 nRot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// one small leaf per cell (>0 inside); h = per-leaf hash
float nLeaf(vec2 g,float seed,out float h){
  vec2 i=floor(g),f=fract(g)-.5;h=hs(i+seed);
  vec2 o=(vec2(hs(i+seed+3.1),hs(i+seed+7.3))-.5)*.16;
  vec2 d=nRot(h*6.28)*(f-o);d.x+=d.y*d.y*1.2;           // slight curl so it reads as a leaf, not a dot
  return 1.-length(d*vec2(1.,2.1))*2.3;
}
float nSeg(vec2 p,vec2 a,vec2 b,float w0,float w1,float bend,out float hh){
  vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);hh=h;
  vec2 nn=normalize(vec2(-ba.y,ba.x));pa-=nn*sin(h*3.1416)*bend;
  return length(pa-ba*h)-mix(w0,w1,h);
}

// ---- canopy: one tier of painted leaf clumps hugging a top corner (m = mirrored coords: x from the edge)
vec4 nCanopy(vec2 m,vec2 L,float side,float tier,float px){
  float back=1.-tier;
  float N=mix(11.,18.,tier);
  vec2 R=mix(vec2(.26,.40),vec2(.20,.52),tier);
  float pw=mix(2.4,2.1,tier);
  float e=fbm3(m*11.+vec2(side*7.,tier*3.))-.5;               // big painterly irregularity of clump outlines
  float sc=mix(48.,58.,tier);
  float lh,lf=nLeaf(nRot(.5)*m*sc,side*13.+tier*5.,lh);
  float lh2,lf2=nLeaf(nRot(-.4)*m*sc*1.2+.5,side*5.+tier*9.,lh2);
  if(lf2>lf){lf=lf2;lh=lh2;}
  float lp=max(lf,0.);
  vec4 acc=vec4(0.);float dmin=9.;float face=0.;
  for(int k=0;k<18;k++){
    float fk=float(k);if(fk>=N)break;
    float h=hs(vec2(fk*1.37,side*3.1+tier*11.));float h2=hs(vec2(fk+.3,side+tier));
    float s=.10+.90*((fk+.5)/N+(h-.5)*.7/N);
    vec2 c=vec2(R.x*pow(s,pw),R.y*pow(1.-s,1.6)-.05);
    vec2 tg=normalize(vec2(R.x*pw*pow(max(s,.02),pw-1.),-R.y*1.6*pow(1.-s,.6)));
    c+=vec2(-tg.y,tg.x)*(h2-.5)*.09*smoothstep(.1,.35,s)-vec2(.025*(1.-smoothstep(.1,.3,s)),0.);                         // scatter across the band, not a single row
    float r=mix(mix(.040,.075,smoothstep(.0,.45,s)),.050,smoothstep(.6,1.,s))*(.65+.7*hs(vec2(fk,7.+side+tier*2.)));
    vec2 d=(m-c)/r;d.y*=1.18;float dl=length(d);
    if(dl>1.5)continue;
    float dd=dl+e*.45-lp*.16;
    if(dd<dmin){dmin=dd;face=dot(d/max(dl,.01),L);}
    float a=1.-smoothstep(1.-px/r,1.+px/r,dd);
    if(a<=0.)continue;
    float hv=hs(vec2(fk,3.3+side*5.+tier));
    vec2 Lk=nRot((hv-.5)*1.6)*normalize(L+vec2(0.,-.6*hv));
    float off=mix(.45,.8,h2);
    float lit=smoothstep(off+.64,off+.69,length(d+Lk*off)+e*.2+lp*.1)*step(.3,hv);  // sun-side crescent (flat band)
    float top=smoothstep(1.02,.96,length(d+vec2(-L.x*.2,.55))+e*.2)*(1.-lit); // cool sky-lit cap
    vec3 sh,md,cp;
    if(back>.5){
      sh=mix(vec3(.66,.22,.10),vec3(.78,.40,.12),hv);
      md=mix(vec3(.95,.50,.18),vec3(1.,.70,.28),hv);
      cp=sh*.85+vec3(.10,.08,.12);
    }else{
      sh=mix(vec3(.31,.07,.07),vec3(.40,.15,.07),hv);
      md=mix(vec3(.50,.11,.07),vec3(.60,.24,.08),hv);
      cp=sh*.9+vec3(.08,.04,.08);
    }
    float v=lf>0.?(lh>.75?1.:(lh<.22?-1.:0.)):0.;              // flat leaf-stamp variation inside each tone
    vec3 col=mix(sh,cp,top*.8)*(1.+.16*v);
    col=mix(col,md*(1.+.12*v),lit);
    acc=over(acc,vec4(col,a));
  }
  if(acc.a<=0.)return acc;
  // translucent glow + hot rim only where the whole mass meets the light (outer silhouette, sun side)
  float sf=smoothstep(.0,.5,face);
  float edge=smoothstep(.70,.80,dmin);
  vec3 gl=back>.5?vec3(1.,.88,.58):vec3(1.,.66,.24);
  vec3 rimC=back>.5?vec3(1.,.95,.75):vec3(1.,.84,.46);
  float gy=1.-smoothstep(.05,.6,abs(m.y-.3));                   // stronger toward the sun's height
  acc.rgb=mix(acc.rgb,gl,edge*sf*(.45+.3*gy)*(lf>-.6?1.:.5));
  acc.rgb=mix(acc.rgb,rimC,smoothstep(.88,.93,dmin)*sf*(.7+.3*gy)*(lf>-.2?1.:.25));
  // a few bright backlit leaves sprinkled in the lit fringe
  if(lf>.15&&lh>.8)acc.rgb=mix(acc.rgb,rimC,smoothstep(.45,.75,dmin)*sf*.8);
  // small gaps in the mass where light pours through, fringed with glowing leaves
  float hn=vn(m*vec2(16.,12.)+side*5.+tier*2.)+lp*.10;
  float holeK=smoothstep(.2,.45,m.x+.5*(.5-m.y))*tier;
  float fr=smoothstep(.64,.68,hn)*holeK;
  acc.rgb=mix(acc.rgb,gl,fr*.85);
  acc.a*=1.-smoothstep(.71,.73,hn)*holeK;
  return acc;
}

float nTcx(float y,float side){return .010+.014*sin(y*4.2+side*2.5)+(.92-y)*.03;}
vec4 nTrunk(vec2 m,float side,float y,float px){
  float cx=nTcx(y,side);
  float hw=mix(.019,.031,smoothstep(.1,.9,y))+.035*pow(smoothstep(.80,.97,y),2.);
  float dx=m.x-cx;
  float a=1.-smoothstep(hw-px,hw+px,abs(dx));
  a*=smoothstep(.10,.16,y);
  if(a<=0.)return vec4(0.);
  float u=(dx+hw)/(2.*hw);                                   // 0 outer .. 1 sun-facing edge
  float bark=vn(vec2(m.x*110.+side*9.,y*7.));
  float bk=smoothstep(.45,.6,bark);
  vec3 col=mix(vec3(.10,.06,.08),vec3(.17,.09,.08),bk);
  // warm half-tone band, then thin hot rim on the sun side, broken by bark
  float sunH=1.-smoothstep(.1,.45,abs(y-.5));
  float b2=vn(vec2(m.x*60.+side*4.,y*22.));
  float band=smoothstep(.62,.66,u+(b2-.5)*.35);
  col=mix(col,mix(vec3(.24,.11,.08),vec3(.38,.16,.09),bk),band*(.5+.5*sunH));
  float rimW=1.-(.0022+.0022*sunH)/(2.*hw);
  float rim=smoothstep(rimW-.03,rimW,u+(bark-.5)*.06)*step(.35,b2);
  col=mix(col,mix(vec3(.95,.52,.22),vec3(1.,.80,.45),sunH),rim*(.55+.45*sunH));
  // ground-bounce at the base
  col=mix(col,col*1.4+vec3(.10,.04,.0),smoothstep(.84,.95,y)*.6);
  return vec4(col,a);
}

vec4 nBranches(vec2 m,float side,float px){
  vec4 acc=vec4(0.);float hh;
  float j=side*.012;vec2 m0=m;
  for(int q=0;q<2;q++){
  if(q==1)m=m0+vec2(.0035,.0015);
  float d=nSeg(m,vec2(nTcx(.42,side)+.006,.42),vec2(.085+j,.17),.009,.004,.018,hh);
  float d2=nSeg(m,vec2(nTcx(.31,side)+.004,.31),vec2(.13-j,.04),.009,.0035,-.012,hh);d=min(d,d2);
  d2=nSeg(m,vec2(.11,.12),vec2(.20,.03),.004,.002,.008,hh);d=min(d,d2);
  float a=1.-smoothstep(-px,px,d);
  if(q==0){if(a<=0.)return acc;acc=vec4(.11,.06,.07,a);}
  else acc.rgb=mix(acc.rgb,vec3(.95,.58,.27),(1.-a)*.8);           // flat rim band on the sun side
  }
  return acc;
}

vec4 nGround(vec2 uv,vec2 P,float asp,float t,float px){
  float gy=.872+.010*sin(uv.x*7.+1.)+.006*vn(vec2(uv.x*30.,1.))-.03*(pow(abs(uv.x-.5)*2.,6.));
  float lh,lf=nLeaf(vec2(P.x*90.,uv.y*45.),2.,lh);
  float edge=gy-.010*max(lf,0.)-.004;
  float a=1.-smoothstep(edge-px,edge+px,uv.y);
  a=1.-a;if(a<=0.)return vec4(0.);
  float z=clamp((uv.y-gy)/(1.-gy),0.,1.);                    // 0 far edge .. 1 bottom
  float sx=uv.x-SUN.x;
  // base: backlit glow at the far edge near the sun, deep warm rust in front
  float glow=exp(-sx*sx*7.)*(1.-z);
  vec3 far=mix(vec3(.62,.30,.15),vec3(1.,.70,.36),glow);
  vec3 near=vec3(.42,.17,.08);
  vec3 col=mix(far,near,smoothstep(0.,.8,z));
  float g=fbm(vec2(P.x*9.,uv.y*30.)+3.);
  // path: lighter dusty band receding toward the sun
  float pw=.07+.30*z;
  float path=1.-smoothstep(pw-.03,pw+.03,abs(uv.x-.54+(1.-z)*.06)+(g-.5)*.08);
  col=mix(col,mix(vec3(.98,.70,.42),vec3(.70,.42,.24),z),path*.75);
  // long soft shadow rays from unseen trees between us and the sun
  float an=atan(sx*asp,uv.y-gy+.06);
  float ray=smoothstep(.45,.62,vn(vec2(an*7.,2.))+(g-.5)*.4);
  float edgeSh=smoothstep(.22,.0,abs(uv.x-.5)*2.-.78)*0.;
  float shade=max(ray*.8,1.-smoothstep(.0,.22,min(uv.x,1.-uv.x)));
  // dappled light: soft flickering spots inside the shade
  float dp=vn(vec2(P.x*38.+sin(t*.6)*.6,uv.y*70.-t*.15)+vec2(t*.25,0.));
  float spot=smoothstep(.62,.70,dp)*(.6+.4*sin(t*1.3+P.x*20.));
  shade*=1.-spot*.85;
  col=mix(col,col*vec3(.50,.40,.52)+vec3(.04,.02,.05),shade*.85);
  // fallen leaves: perspective-scaled flat stamps
  float sc=1./(.30+.9*z);
  vec2 gp=vec2((uv.x-.5)*asp*34.,uv.y*34.)*sc;
  gp.y*=1.35;
  float l1h,l1=nLeaf(gp,11.,l1h);
  float l2h,l2=nLeaf(gp*1.3+vec2(.37,.61),23.,l2h);
  if(l2>l1){l1=l2;l1h=l2h;}
  float cover=mix(.85,.35,path);
  if(l1>0.&&hs(vec2(l1h*77.,3.))<cover){
    vec3 lc=l1h<.3?vec3(.80,.16,.07):(l1h<.6?vec3(.95,.45,.10):(l1h<.85?vec3(.98,.72,.22):vec3(.50,.22,.10)));
    float lit=(1.-shade*.8)*(.55+.45*glow+.25*(1.-z));
    lc*=mix(.45,1.15,lit);
    col=mix(col,lc,smoothstep(0.,.15,l1)*mix(.85,.6,z));
  }
  // rim of light along the far edge of the ground
  col+=vec3(1.,.62,.28)*glow*(1.-smoothstep(0.,.05,uv.y-gy))*.35;
  col*=1.-.25*smoothstep(.5,1.,z);
  return vec4(col,a);
}

vec4 nFalling(vec2 P,float asp,float t,float px){
  vec4 acc=vec4(0.);
  for(int k=0;k<6;k++){
    float fk=float(k);float h=hs(vec2(fk,41.));float h2=hs(vec2(fk,7.));
    float sp=.035+.025*h;
    float ph=fract(t*sp+h2);
    float y=-.05+ph*1.0;
    float bx=mix(.04,.42,fract(h*3.7+fk*.31));
    float x=bx+sin(t*(.6+.4*h)+fk*2.)*.035+ph*.04;
    vec2 d=P-vec2(x,y);
    float sz=.0075+.004*h2;
    if(dot(d,d)>sz*sz*9.)continue;
    float ang=t*(.8+h)+fk;float flip=cos(t*(1.7+h*1.4)+fk*3.);
    vec2 q=nRot(ang)*d;q.x/=max(abs(flip),.18);
    q.y+=q.x*q.x/sz*.5;
    float l=length(q*vec2(1.,2.))/sz;
    float a=(1.-smoothstep(.75,1.15,l))*.9;
    if(a<=0.)continue;
    vec3 c=flip>0.?mix(vec3(1.,.55,.18),vec3(1.,.75,.32),h2):mix(vec3(.70,.18,.08),vec3(.55,.20,.08),h2);
    acc=over(acc,vec4(c,a));
  }
  return acc;
}

vec4 nearL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);float px=1.2/res.y;
  vec4 o=vec4(0.);
  if(uv.y>.84)o=nGround(uv,P,asp,t,px);
  float side=uv.x<.5?0.:1.;
  vec2 m=vec2(side<.5?P.x:asp-P.x,uv.y);
  // sun direction in mirrored space (inward and slightly down)
  vec2 sm=vec2(side<.5?SUN.x*asp:asp-SUN.x*asp,SUN.y);
  vec2 L=normalize(sm-vec2(.05,.2));
  // canopy sway: one coherent wind field, stronger away from the trunk
  float w=smoothstep(.0,.3,m.x+(.65-m.y)*.25);
  vec2 ms=m-vec2(sin(t*.8+m.y*5.+side*2.)*.005+sin(t*.37+side*2.)*.004,sin(t*.65+m.x*6.+side)*.003)*w;
  bool inCan=m.y<.7&&m.x<.36;
  if(inCan)o=over(o,nCanopy(ms,L,side,0.,px));
  if(m.x<.09)o=over(o,nTrunk(m,side,uv.y,px));
  if(inCan){
    o=over(o,nBranches(ms,side,px));
    o=over(o,nCanopy(ms,L,side,1.,px));
  }
  o=over(o,nFalling(P,asp,t,px));
  return o;
}

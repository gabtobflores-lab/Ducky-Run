// near.glsl - FOREGROUND: autumn trees framing the edges, a leaf-carpeted path, falling leaves.
// Pure 2D painting: flat tones, overlapping clumps painted back-to-front, flat lit crescents, painted rims.
// No normals, no relief: depth comes only from overlap, value and warm/cool temperature.
mat2 nRot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// leaf silhouettes in leaf-local units (leaf radius ~1); >0 inside
float nMaple(vec2 q){
  float an=atan(q.x,-q.y);
  float rr=.50+.50*pow(abs(cos(an*2.5)),.65);                     // five pointed lobes
  rr*=1.-.35*smoothstep(.55,1.,abs(an)/3.1416);                     // the two bottom lobes are smaller, notch at the stem
  return rr-length(q)*1.05;
}
float nOval(vec2 q){q.x+=q.y*q.y*.25;return 1.-length(q*vec2(1.9,1.));} // pointed-ish oval (elm / birch leaf), long axis = y
float nLeafS(vec2 q,float kind){return kind<.45?nMaple(q):nOval(q);}
// one small leaf dab per cell (>0 inside), used to break flat-tone edges into leaves; h = per-dab hash
float nDab(vec2 g,float seed,out float h){
  vec2 i=floor(g),f=fract(g)-.5;h=hs(i+seed);
  vec2 o=(vec2(hs(i+seed+3.1),hs(i+seed+7.3))-.5)*.25;
  vec2 d=nRot(h*6.28)*(f-o);d.x+=d.y*d.y*1.2;
  return 1.-length(d*vec2(1.,2.0))*2.4;
}
float nSeg(vec2 p,vec2 a,vec2 b,float w0,float w1,float bend,out float hh){
  vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);hh=h;
  vec2 nn=normalize(vec2(-ba.y,ba.x));pa-=nn*sin(h*3.1416)*bend;
  return length(pa-ba*h)-mix(w0,w1,h);
}

// ---------------- canopy ----------------
// m: mirrored coords (x measured from the screen edge, aspect units). Clump CENTRES live left of this boundary;
// clump radius keeps edges out of the play lane (uv x .3-.7 below y .12 = m.x < ~.138).
float nCF(vec2 c,float side,float tier){
  float y=c.y;
  float b=mix(.090,.205+.03*(1.-tier),smoothstep(.13,-.07,y));      // wide at the very top (the arch)
  b-=.060*smoothstep(.30,.56,y);                                    // tapers down toward the trunk
  b+=.014*sin(y*21.+side*4.+tier*2.3)+.008*sin(y*47.+side*9.);      // lobed outline
  b-=.03*(1.-tier)*smoothstep(.3,.6,y);                             // back tier hangs a little shorter
  return min(b-c.x,.50-.04*tier-y+.03*sin(c.x*40.+side*3.));
}
vec3 nPal(float h,float tier){
  vec3 c=h<.25?vec3(.78,.13,.06):(h<.50?vec3(.90,.28,.06):(h<.72?vec3(.96,.46,.09):(h<.88?vec3(.98,.64,.16):vec3(.70,.20,.07))));
  return tier>.5?c:mix(c,vec3(1.,.72,.30),.28);                     // back tier: lighter, golden
}
// shadow / mid / lit / glow tones of one leaf colour
void nTones(vec3 base,float tier,out vec3 shd,out vec3 mid,out vec3 lit){
  if(tier>.5){
    shd=base*vec3(.50,.25,.24)+vec3(.05,.01,.04);                   // backlit: deep saturated red, a breath of violet
    mid=base*vec3(.80,.52,.42)+vec3(.04,.01,.01);
    lit=mix(base*1.10,vec3(1.,.72,.32),.35);
  }else{
    shd=base*vec3(.70,.46,.42)+vec3(.10,.05,.08);
    mid=base*vec3(.90,.72,.62)+vec3(.05,.03,.03);
    lit=mix(base*1.05,vec3(1.,.86,.52),.40);
  }
}
// paint one clump; d = local offset / r, dl = leafy distance (1 = edge), dn = unit direction
vec3 nClump(vec2 d,float dl,vec2 dn,float h,float hp,float ex,float tier,vec2 L,float lf,float lh){
  vec3 shd,mid,lit;nTones(nPal(hp,tier),tier,shd,mid,lit);
  float an=atan(d.y,d.x);
  // flat lit crescent on the sun side, its boundary broken into leaves
  float q=length(d+L*.55)+.05*sin(an*5.+h*40.)+.035*sin(an*11.+h*17.);
  float bnd=abs(q-1.05);
  float dab=lf>0.?smoothstep(.0,.12,lf)*(1.-smoothstep(.10,.28,bnd)):0.;
  q+=(lh>.5?.10:-.10)*dab;                                         // single leaves poke across the light/shadow edge
  float litM=smoothstep(1.03,1.06,q);
  // cool sky-light on the upper part (only where not sunlit)
  float cap=smoothstep(1.02,1.06,length(d+vec2(-L.x*.2,.60))+.04*sin(an*7.+h*21.))*(1.-litM);
  vec3 col=mix(shd,shd*.78,smoothstep(.0,.9,d.y)*(1.-litM));       // darker underside, where the next clump tucks in
  col=mix(col,mix(col,vec3(.50,.42,.62),tier>.5?.14:.12),cap);
  col=mix(col,mix(mix(shd,mid,.6),lit,ex),litM*mix(.30,1.,ex));
  // translucent leaves at the sun-facing edge of the most exposed clumps
  float sf=smoothstep(.35,.85,dot(dn,L));
  col=mix(col,tier>.5?vec3(1.,.70,.30):vec3(1.,.86,.55),smoothstep(.82,1.,dl)*sf*ex*ex*.6);
  return col;
}
vec4 nCanopy(vec2 m,vec2 L,float side,float tier,float px){
  float g=tier>.5?.050:.056;
  float seed=side*17.+tier*31.;
  float lh,lf=nDab(nRot(.6)*m*78.,seed,lh);                          // leaf-sized dabs, used to make every edge leafy
  float lh2,lf2=nDab(nRot(-.5)*m*104.+.5,seed+4.,lh2);
  if(lf2>lf){lf=lf2;lh=lh2;}
  float lp=max(lf,0.);
  // the crown's body: everything between the clumps is deep foliage shadow, not sky
  float Fm=nCF(m,side,tier)+.024;
  float ed=fbm3(m*vec2(14.,11.)+seed)-.5;
  float bodyD=Fm+ed*.03+lp*.003;
  float hole=smoothstep(.70,.74,vn(m*vec2(19.,15.)+seed))*smoothstep(.02,.06,Fm);   // a few sky holes deep in the crown
  vec2 ci=floor(m/g);
  float b1=-9.,b2=-9.;
  vec4 k1=vec4(0.),k2=vec4(0.);                                      // (d.x,d.y,dl,a)
  vec3 e1=vec3(0.),e2=vec3(0.);                                      // (h,expo,palette)
  float dU=-bodyD;
  for(int jy=-1;jy<=1;jy++)for(int jx=-1;jx<=1;jx++){
    vec2 j=ci+vec2(float(jx),float(jy));
    float h=hs(j+seed);
    vec2 c=(j+.5+(vec2(h,hs(j+seed+5.3))-.5)*.8)*g;
    float F=nCF(c,side,tier);
    if(F<0.)continue;
    float r=g*(.55+.55*hs(j+seed+9.1))*mix(1.,.8,smoothstep(.3,.6,c.y));
    vec2 d=(m-c)/r;
    float an=atan(d.y,d.x);
    float dl=length(d)*(1.+.05*sin(an*5.+h*30.)+.03*sin(an*9.+h*7.))-lp*.02*g/r; // leafy clump outline
    dU=min(dU,(dl-1.)*r);
    float a=1.-smoothstep(1.-px/r,1.+px/r,dl);
    if(a<=0.)continue;
    float ex=smoothstep(.06,-.015,nCF(c+L*.055,side,tier));           // exposed = near the sun-facing edge of the crown
    float hp=clamp(vn(c*6.+seed)*1.15-.08+(h-.5)*.25,0.,.99);           // colour drifts in patches across the crown
    float pr=c.y+c.x*.7+h*.05;                                       // lower / inner clumps in front (lit tops over dark)
    if(pr>b1){b2=b1;k2=k1;e2=e1;b1=pr;k1=vec4(d,dl,a);e1=vec3(h,ex,hp);}
    else if(pr>b2){b2=pr;k2=vec4(d,dl,a);e2=vec3(h,ex,hp);}
  }
  // small leaf clusters along the crown's edge: a finer, leafier silhouette
  float g2=g*.42;vec2 cj=floor(m/g2);
  float f1=-9.;vec4 kf=vec4(0.);vec3 ef=vec3(0.);
  for(int jy=-1;jy<=1;jy++)for(int jx=-1;jx<=1;jx++){
    vec2 j=cj+vec2(float(jx),float(jy));
    float h=hs(j+seed+50.);
    vec2 c=(j+.5+(vec2(h,hs(j+seed+55.3))-.5)*.8)*g2;
    float F=nCF(c,side,tier);
    if(F<-.012||F>.022||hs(j+seed+52.7)<.35)continue;
    float r=g2*(.55+.45*hs(j+seed+59.1));
    vec2 d=(m-c)/r;
    float an=atan(d.y,d.x);
    float dl=length(d)*(1.+.06*sin(an*5.+h*30.));
    dU=min(dU,(dl-1.)*r);
    float a=1.-smoothstep(1.-px/r,1.+px/r,dl);
    if(a<=0.)continue;
    float pr=h;
    if(pr>f1){f1=pr;kf=vec4(d,dl,a);
      ef=vec3(h,smoothstep(.06,-.015,nCF(c+L*.05,side,tier)),clamp(vn(c*6.+seed)*1.15-.08+(h-.5)*.25,0.,.99));}
  }
  float bodyA=smoothstep(-px,px,bodyD)*(1.-hole);
  if(b1<-8.&&f1<-8.&&bodyA<=0.)return vec4(0.);
  // body tone: deepest shade of this tier, slightly varied in big flat patches
  vec3 bs,bm,bl;nTones(nPal(step(.5,vn(m*6.+seed))*.3+.05,tier),tier,bs,bm,bl);
  vec4 o=vec4(bs*.85,bodyA);
  if(b2>-8.)o=over(o,vec4(nClump(k2.xy,k2.z,normalize(k2.xy+1e-4),e2.x,e2.z,e2.y,tier,L,lf,lh),k2.w));
  if(b1>-8.)o=over(o,vec4(nClump(k1.xy,k1.z,normalize(k1.xy+1e-4),e1.x,e1.z,e1.y,tier,L,lf,lh),k1.w));
  if(f1>-8.){o=over(o,vec4(nClump(kf.xy,kf.z,normalize(kf.xy+1e-4),ef.x,ef.z,ef.y,tier,L,lf,lh),kf.w));if(b1<-8.){k1=kf;e1=ef;b1=0.;}}
  if(b1<-8.)e1.y=smoothstep(.06,-.01,nCF(m+L*.04,side,tier));
  // a thin painted rim of light only on the crown's silhouette where it faces the sun, broken by leaves
  vec2 dn=b1>-8.?normalize(k1.xy+1e-4):L;
  float rim=smoothstep(-.0040,-.0010,dU)*(1.-smoothstep(-.0004,.0008,dU));
  float face=smoothstep(.2,.7,dot(dn,L));
  vec3 rimC=tier>.5?vec3(1.,.82,.45):vec3(1.,.94,.74);
  o.rgb=mix(o.rgb,rimC,rim*face*e1.y*(lf>-.4?.95:.35));
  return o;
}

// ---------------- trunk + branches ----------------
float nTcx(float y,float side){return .010+.014*sin(y*4.2+side*2.5)+(.92-y)*.03;}
vec4 nTrunk(vec2 m,float side,float y,float px,float t){
  float cx=nTcx(y,side);
  float hw=mix(.019,.031,smoothstep(.1,.9,y))+.035*pow(smoothstep(.80,.97,y),2.);
  float dx=m.x-cx;
  float a=1.-smoothstep(hw-px,hw+px,abs(dx));
  a*=smoothstep(.10,.18,y);
  if(a<=0.)return vec4(0.);
  float u=(dx+hw)/(2.*hw);                                         // 0 outer .. 1 sun-facing edge
  // bark: long vertical strokes in three flat values
  float st=vn(vec2(u*9.+side*7.,y*5.))*.6+vn(vec2(u*21.+side*3.,y*13.))*.4;
  vec3 col=st<.42?vec3(.085,.05,.065):(st<.62?vec3(.13,.075,.075):vec3(.18,.10,.085));
  float sunH=1.-smoothstep(.1,.45,abs(y-.5));
  // warm reflected half-tone on the sun side, with a broken painted edge
  float band=smoothstep(.60,.64,u+(st-.5)*.3);
  col=mix(col,mix(vec3(.30,.13,.08),vec3(.46,.20,.10),step(.55,st)),band*(.45+.55*sunH));
  // thin hot rim
  float rimW=1.-(.0026+.0024*sunH)/(2.*hw);
  float rim=smoothstep(rimW-.035,rimW,u+(st-.5)*.05)*step(.38,st);
  col=mix(col,mix(vec3(.95,.52,.22),vec3(1.,.82,.48),sunH),rim*(.6+.4*sunH));
  // a dark knot, and a soft cool sky tone on the outer edge
  vec2 kn=vec2((u-.45)*2.*hw,y-.62-side*.06);kn.x*=1.6;
  col=mix(col,vec3(.05,.03,.04),(1.-smoothstep(.006,.009,length(kn)))*.8);
  col=mix(col,vec3(.20,.16,.24),smoothstep(.18,.0,u)*.35);
  // leaf-dappled light sliding down the trunk
  float dp=smoothstep(.70,.76,vn(vec2(u*3.+side*5.,y*14.-t*.12)+vec2(sin(t*.5)*.3,0.)))*band;
  col=mix(col,vec3(1.,.66,.32),dp*.55*sunH);
  col=mix(col,col*1.35+vec3(.10,.04,.0),smoothstep(.84,.96,y)*.5); // warm ground bounce at the root
  return vec4(col,a);
}
vec4 nBranches(vec2 m,float side,float px){
  vec4 acc=vec4(0.);float hh;
  float j=side*.012;vec2 m0=m;
  for(int q=0;q<2;q++){
    if(q==1)m=m0+vec2(.0035,.0015);
    float d=nSeg(m,vec2(nTcx(.42,side)+.006,.42),vec2(.080+j,.20),.009,.004,.016,hh);
    float d2=nSeg(m,vec2(nTcx(.31,side)+.004,.31),vec2(.105-j,.07),.009,.0035,-.010,hh);d=min(d,d2);
    float a=1.-smoothstep(-px,px,d);
    if(q==0){if(a<=0.)return acc;acc=vec4(.10,.055,.065,a);}
    else acc.rgb=mix(acc.rgb,vec3(.95,.58,.27),(1.-a)*.8);           // flat rim band on the sun side
  }
  return acc;
}

// ---------------- ground ----------------
vec4 nGround(vec2 uv,vec2 P,float asp,float t,float px){
  float gy=.872+.010*sin(uv.x*7.+1.)+.006*vn(vec2(uv.x*30.,1.))-.03*(pow(abs(uv.x-.5)*2.,6.));
  float edge=gy-.0035-.005*vn(vec2(P.x*150.,.5))*vn(vec2(P.x*41.,2.));  // soft leafy far edge (small rounded bumps)
  float a=smoothstep(edge-px,edge+px,uv.y);
  if(a<=0.)return vec4(0.);
  float z=clamp((uv.y-gy)/(1.-gy),0.,1.);                          // 0 far edge .. 1 bottom
  float dz=uv.y-.852;
  vec2 W=vec2((uv.x-.54)*asp/dz,.33/dz);                            // ground-plane coords (perspective, gently squashed)
  float sx=uv.x-SUN.x;
  float glow=exp(-sx*sx*7.)*(1.-z);
  // base: backlit gold at the far edge, deep warm rust in front; broad flat-ish patches, no grain
  float bp=fbm3(W*vec2(.35,.5)+3.);
  vec3 far=mix(vec3(.66,.32,.15),vec3(1.,.72,.38),glow);
  vec3 col=mix(far,vec3(.44,.17,.08),smoothstep(0.,.85,z));
  col*=.92+.16*smoothstep(.35,.65,bp);
  // the path: a lighter dusty band receding toward the sun
  float pw=.06+.30*z;
  float path=1.-smoothstep(pw-.035,pw+.035,abs(uv.x-.54+(1.-z)*.06)+(bp-.5)*.07);
  col=mix(col,mix(vec3(1.,.76,.48),vec3(.76,.46,.26),z),path*.8);
  // long tree shadows fanning toward us from the sun, flat bands with soft painted edges
  float an=atan(sx*asp,dz+.02);
  float ray=smoothstep(.46,.56,vn(vec2(an*6.5,1.7))+(bp-.5)*.25);
  float shade=max(ray*.85,1.-smoothstep(.02,.24,min(uv.x,1.-uv.x)));
  // dappled light: soft elliptical spots on the ground plane, slowly breathing as the canopy sways
  float dpn=vn(W*vec2(1.6,2.2)+vec2(sin(t*.4)*.25,cos(t*.33)*.2));
  float spot=smoothstep(.66,.72,dpn)*(.75+.25*sin(t*1.1+W.x*3.));
  shade*=1.-spot*.9;
  vec3 shC=vec3(.48,.37,.50);
  col=mix(col,col*shC+vec3(.04,.02,.05),shade*.8);
  // fallen leaves: two overlapping layers of readable leaves, clustered into drifts, each with a soft contact shadow
  float dens=smoothstep(.28,.60,vn(W*.55+7.))*mix(1.,.40,path)+.30;
  for(int L=0;L<2;L++){
    float fl=float(L);
    vec2 gw=W*vec2(1.,1.)/(.30+.04*fl)+fl*vec2(.37,.61);
    vec2 i=floor(gw),f=fract(gw)-.5;
    float h=hs(i+fl*13.);
    if(hs(i+fl*13.+4.4)>dens)continue;
    vec2 o=(vec2(hs(i+fl*13.+1.1),hs(i+fl*13.+2.2))-.5)*.35;
    float kind=hs(i+fl*13.+3.3);
    float ang=h*6.28;
    float sc=.34+.10*hs(i+fl*13.+5.5);
    vec2 q=nRot(ang)*(f-o)/sc;
    float lv=nLeafS(q,kind);
    vec2 qs=nRot(ang)*(f-o-vec2(-.04,.07))/sc;                       // contact shadow, offset away from the sun
    float sv=nLeafS(qs,kind);
    float pxl=px*8./max(dz,.02);
    col=mix(col,col*vec3(.55,.45,.55),smoothstep(-.15,.1,sv)*(1.-smoothstep(-.05,.05,lv))*.55);
    float la=smoothstep(-pxl,pxl,lv);
    if(la<=0.)continue;
    float ph=hs(vec2(h*57.,fl));
    vec3 lc=ph<.28?vec3(.80,.15,.07):(ph<.55?vec3(.95,.42,.10):(ph<.82?vec3(.98,.68,.20):vec3(.56,.24,.10)));
    // two flat halves split by the midrib: the sun-facing half lighter
    lc*=mix(.86,1.08,step(0.,q.x));
    float lit=(1.-shade*.75)*(.55+.40*glow+.25*(1.-z));
    lc*=mix(.50,1.15,lit);
    lc=mix(lc,vec3(1.,.82,.5),spot*shade*.25+glow*(1.-z)*.15);
    col=mix(col,lc,la*mix(.95,.75,1.-z));
  }
  // a line of light along the far edge, then darker toward the bottom of the screen
  col+=vec3(1.,.62,.28)*glow*(1.-smoothstep(0.,.05,uv.y-gy))*.35;
  col*=1.-.22*smoothstep(.55,1.,z);
  return vec4(col,a);
}

// ---------------- falling leaves ----------------
vec4 nFalling(vec2 P,float asp,float t,float px){
  vec4 acc=vec4(0.);
  for(int k=0;k<9;k++){
    float fk=float(k);float h=hs(vec2(fk,41.));float h2=hs(vec2(fk,7.));
    float sp=.030+.022*h;
    float ph=fract(t*sp+h2);
    float y=-.05+ph*1.0;
    float bx=fract(h*3.7+fk*.37)*asp;
    float x=bx+sin(t*(.5+.35*h)+fk*2.)*.03+sin(t*1.3+fk)*.006+ph*.05;
    vec2 d=P-vec2(x,y);
    float sz=.0085+.0045*h2;
    if(dot(d,d)>sz*sz*4.)continue;
    float ang=t*(.6+.8*h)+fk;float flip=cos(t*(1.4+h*1.2)+fk*3.);
    vec2 q=nRot(ang)*d/sz;q.x/=max(abs(flip),.15);
    float kind=step(.5,h2);
    float lv=nLeafS(q*1.15,kind<.5?0.:1.);
    float a=smoothstep(-px/sz*1.5,px/sz*1.5,lv)*.95;
    if(a<=0.)continue;
    vec3 c=flip>0.?mix(vec3(1.,.50,.14),vec3(1.,.72,.28),h2):mix(vec3(.66,.16,.07),vec3(.52,.18,.07),h2);
    c*=mix(.9,1.06,step(0.,q.x));
    // glint: a warm flash when the leaf turns its face to the sun
    float gl=smoothstep(.88,1.,flip)*smoothstep(.55,.25,abs(y-SUN.y));
    c=mix(c,vec3(1.,.92,.62),gl*.8);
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
  vec2 ms=m-vec2(sin(t*.8+m.y*5.+side*2.)*.004+sin(t*.37+side*2.)*.004,sin(t*.65+m.x*6.+side)*.0025)*w;
  bool inCan=m.y<.72&&m.x<.28;
  vec4 bc=vec4(0.);
  if(inCan){bc=nCanopy(ms,L,side,0.,px);o=over(o,bc);}
  if(m.x<.09)o=over(o,nTrunk(m,side,uv.y,px,t));
  if(inCan){
    vec4 br=nBranches(ms,side,px);br.a*=max(smoothstep(.0,.6,bc.a),smoothstep(.07,.04,m.x));   // limbs only show inside the crown
    o=over(o,br);
    o=over(o,nCanopy(ms,L,side,1.,px));
  }
  o=over(o,nFalling(P,asp,t,px));
  return o;
}

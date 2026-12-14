/* 1.2 Skybound's scenery, rendered once on the phone: the twilight sky-city, in the blue hour after sunset, under the moon.
   v0: the far rows of the sea of cloud, receding into the peach afterglow (Golden Hour's cloud banks, relit by the moon), baked wide to drift.
   v1: the archipelago: a far giant island city, twin islands, a rock-tooth shrine and a wooded table island, strung with cables of lights.
   v2: the great island city, cropped by the right edge: a craggy inverted mountain beneath (moonlit facets, warm bounce from the cloud below)
       and a skyline in three layers of silhouette (hazy towers behind, spire, belfries, a domed basilica and halls, the lower town in front),
       its windows lit in warm clusters.
   v3: the near rows of the sea of cloud, big sculpted billows, baked wide on their own layer so they drift faster than the far rows.
   Straight colour + alpha. */
const float HZ=.655;
float aa(float d){return clamp(.5-d/px,0.,1.);}
float tri(float u,float c,float w){return max(0.,1.-abs(u-c)/w);}

// ---------------------------------------------------------------- the sea of cloud: Golden Hour's banks, under the moon
float bump(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v)*smoothstep(0.,.3,v);} /* a rounded billow whose sides meet the base smoothly (eased at its foot: no kink, so its light has no seams) */
float bankH(float x,float fi,float s1){float s2=s1*.38;float big=0.,sm=0.; /* one bank's skyline: round swells, smaller billows riding on them, fine cauliflower on those */
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bump((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bump((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float s3=s2*.42,tn=0.;for(int k=-2;k<=2;k++){float id=floor(x/s3)+float(k);float cx=(id+.5+(hs(vec2(id,fi+13.))-.5)*.6)*s3,r=s3*(.7+.5*hs(vec2(id,fi+15.)));tn+=exp(18.*bump((x-cx)/r)*(.4+.6*hs(vec2(id,fi+17.))));}
  float B=log(big)/14.,Sm=log(sm)/16.,Tn=log(tn)/18.;return B*.72+.3*Sm*(.4+.6*B)+.1*Tn*(.3+.7*B);}
vec4 sea(vec2 uv,vec2 P,float lo,float hi){
  /* the sea of cloud, painted exactly as the Ice Halo's is (the same rows of banks: round swells, smaller billows riding on them and fine
     cauliflower on those, each lit at its crown and with a second line of billows folded inside), relit for the blue hour: the crowns silvered by
     the moon up to the left, the bodies deep blue-violet, the far rows melting into the peach afterglow. Rows nearest first, so a covered point is done */
  vec3 acc=vec3(0.);float rem=1.;vec2 S=vec2(.25*asp,.285);
  for(int jj=0;jj<7;jj++){float fi=6.-float(jj);if(fi>hi)continue;if(fi<lo)break;float dep=fi/6.;float x=P.x+fi*.37;
    float s1=mix(.05,.16,dep);float base=HZ+.016+pow(dep,1.3)*.24+.006*sin(P.x*(2.6-dep)+fi*1.7);float A=mix(.02,.1,dep);
    if(uv.y<base-A*1.2-.01)continue;
    float hh=bankH(x,fi,s1);float fl=fbm(vec2(x/(s1*.18),uv.y/(A*.5)+fi*7.))-.5;float top=base-A*hh;float soft=A*mix(.18,.1,dep);
    float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)continue;float dd=uv.y-top;
    float e=s1*.22,bsl=(bankH(x+e,fi,s1)-bankH(x-e,fi,s1))/(2.*e)*s1;float facing=clamp(.5-.6*bsl,0.,1.);   // the side of each swell turned toward the moon, up to the left
    float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
    float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,s1),d2=uv.y-t2;if(d2>0.){float f2=exp(-d2/(A*.6+.003));ll=mix(ll*.8,max(ll,.55+.4*facing),f2*.75);}
    float calm=smoothstep(.69,.73,uv.y)*smoothstep(.87,.83,uv.y);ll=mix(ll,.4+.3*ll,calm*.5);   // where the balls play: calm, mid-light
    vec3 shade=mix(vec3(.5,.46,.68),vec3(.3,.28,.58),dep),lit=vec3(.94,.93,1.),haze=vec3(.98,.79,.72);
    vec3 col=mix(shade,lit,ll);
    col+=mix(vec3(1.,.84,.76),vec3(.93,.94,1.),smoothstep(.2,.7,dep))*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing)*(1.-calm*.4);   // the crowns' rim: afterglow far off, moonlight near
    col=mix(col,haze,mix(.5,.0,dep)*(.6+.4*exp(-dd*30.)));          // the far rows melting into the afterglow
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}

// ---------------------------------------------------------------- the great island city
float GX=.43,SX=.32;const float GY=.505,GW=.22,GD=.17; /* GX, SX are set from the screen's aspect: the city stays cropped by the right edge on any screen */
float X(float u){return GX+u*GW;}
float gProf(float u){ // an inverted mountain: several hanging masses with deep notches, hanging needles, broken ledges
  float e=max(1.-abs(u),0.);float m=.24*pow(e,.5);float j=.85+.3*vn(vec2(u*7.,1.));
  m=max(m,.5*pow(tri(u,-.82,.30),1.25)*j);
  m=max(m,1.00*pow(tri(u,-.45,.42),1.15)*j); // the inverted summit, under the spire: one dominant cone, the rest clearly smaller (about 1 : .6 : .4), never a comb
  m=max(m,.42*pow(tri(u,-.12,.30),1.3)*j);
  m=max(m,.36*pow(tri(u,.20,.30),1.3)*j);
  m=max(m,1.1*pow(tri(u,-.48,.2),1.4)); // a heavier hanging summit under the spire, solid rock (no stringy needles)
  m=max(m,.6*pow(tri(u,-.72,.18),1.4));
  m+=.075*pow(e,.4)*(ridge(vec2(u*15.,2.),5)-.5)+.035*pow(e,.4)*(ridge(vec2(u*41.,5.),3)-.5);
  float q=m*9.;m=mix(m,(floor(q)+smoothstep(.12,.45,fract(q)))/9.,.3);
  return max(m,0.)*pow(min(e*7.,1.),.6);}
float gProfS(float u){float e=max(1.-abs(u),0.);float m=.24*pow(e,.5); /* the outline's big shapes only, for its faces' light */
  m=max(m,.5*pow(tri(u,-.82,.30),1.25));m=max(m,1.00*pow(tri(u,-.45,.42),1.15));m=max(m,.42*pow(tri(u,-.12,.30),1.3));m=max(m,.36*pow(tri(u,.20,.30),1.3));m=max(m,1.1*pow(tri(u,-.48,.2),1.4));m=max(m,.6*pow(tri(u,-.72,.18),1.4));
  return max(m,0.)*pow(min(e*7.,1.),.6);}
float gTop(float u){return -.008*pow(max(1.-u*u,0.),1.2)-.003*fbm3(vec2(u*9.,4.))+.010*smoothstep(-.80,-1.,u)+.006*floor(smoothstep(-.82,-1.,u)*3.)/3.;}
float mass(float u){return pow(max(0.,1.-abs(u+.46)/.6),1.1)*smoothstep(-1.,-.9,u);}
float spire(float px_,float py,float x,float base,float H,float w0){ // the slender spire: three setbacks with galleries, then a long needle
  float t=(base-py)/H;if(t<0.||t>1.)return 1.;
  float wd=t<.34?w0:(t<.58?w0*.74:(t<.76?w0*.52:w0*.40*(1.-(t-.76)/.24)+.00022));
  wd*=1.+.55*exp(-pow((t-.34)/.007,2.))+.6*exp(-pow((t-.58)/.006,2.))+.7*exp(-pow((t-.76)/.005,2.));
  wd+=w0*.5*smoothstep(.06,.0,t); /* a broad footing */
  return abs(px_-x)-wd;}
float tower(vec2 P,float u,float base,float w,float h,float ty){ // a tower with an eaved roof: ty 0 a tall slate cone, 1 a dome on a drum, 2 a low hipped roof
  float x=X(u),dx=abs(P.x-x),y=base-P.y;float rh=ty<.5?w*5.:(ty<1.5?w*1.3:w*1.5);
  if(y<-.001||y>h+rh+w*2.6||dx>w*1.7)return 1.;
  float d=max(dx-w,max(-y,y-h));float k=(y-h)/rh;
  if(ty<.5)d=min(d,max(dx-w*1.2*(1.-k),max(h-.0009-y,y-h-rh)));
  else if(ty<1.5)d=min(d,max(length(vec2(dx,(y-h)/1.3))-w*1.06,h-.0006-y));
  else d=min(d,max(dx-w*1.18*(1.-k*.8),max(h-.0007-y,y-h-rh)));
  d=min(d,max(dx-.00026,max(-y,y-h-rh-w*2.4))); /* the finial */
  d=min(d,max(dx-w*1.25,abs(y-h*.72)-.0006)); /* a gallery */
  return d;}
float block(vec2 P,float u0,float u1,float base,float h,float rf){ // a hall with a pitched roof
  float x0=X(u0),x1=X(u1),c=(x0+x1)*.5,hw=(x1-x0)*.5;float dx=abs(P.x-c);if(dx>hw+.002)return 1.;
  return max(dx-hw,max(P.y-base,base-h-rf*(1.-dx/hw)-P.y));}
float bridge(vec2 P,float xa,float xb,float yd,float th,float spring){
  if(P.x<xa||P.x>xb)return 1.;float m=(xa+xb)*.5,h=(xb-xa)*.5;float k=(P.x-m)/h;
  float yb=yd+th+spring*k*k;return max(yd-P.y,P.y-yb);}
vec4 backT(int i){ /* the towers behind: where (u), half-width, height, roof. Fewer needles, more mass: broad towers and domes stepping down from the spire's heart */
  if(i==0)return vec4(-.95,.0060,.030,2.);if(i==1)return vec4(-.86,.0078,.048,1.);if(i==2)return vec4(-.665,.0050,.096,0.);if(i==3)return vec4(-.76,.0095,.062,1.);
  if(i==4)return vec4(-.34,.0054,.100,0.);if(i==5)return vec4(-.245,.0088,.066,1.);if(i==6)return vec4(-.145,.0062,.050,2.);if(i==7)return vec4(-.055,.0072,.040,2.);
  if(i==8)return vec4(.045,.0050,.034,0.);return vec4(.13,.0070,.026,1.);}
vec4 midT(int i){ /* the citadel: two belfries by the spire, a great domed basilica, a keep, and lower towers and domes falling away to the sides */
  if(i==0)return vec4(-.585,.0048,.112,0.);if(i==1)return vec4(-.415,.0048,.122,0.);if(i==2)return vec4(-.715,.0125,.052,1.);if(i==3)return vec4(-.80,.0050,.058,0.);
  if(i==4)return vec4(-.905,.0072,.030,2.);if(i==5)return vec4(-.30,.0054,.078,0.);if(i==6)return vec4(-.115,.0088,.036,1.);if(i==7)return vec4(-.02,.0052,.044,2.);
  return vec4(.09,.0062,.030,2.);}
float backD(vec2 P,float base){ // the city behind: taller towers and domes standing back in the air
  float u=(P.x-GX)/GW,d=1.;
  float cw=.0085,xq=P.x/cw+3.,id=floor(xq),f=fract(xq);float mb=pow(max(0.,1.-abs(u+.45)/.56),.9)*smoothstep(-.95,-.86,u);
  if(mb>0.){float H=.010+.048*mb*(.45+.55*hs(vec2(id,13.)));float rt=hs(vec2(id,15.));float roof=rt<.55?cw*.5*(1.-abs(2.*f-1.)):cw*.32*sqrt(max(0.,1.-pow(2.*f-1.,2.)));d=max(base-H-roof-P.y,P.y-base);}
  if(P.y>base-.16)for(int i=0;i<10;i++){vec4 T=backT(i);if(abs(P.x-X(T.x))>T.y*1.7)continue;d=min(d,tower(P,T.x,base,T.y,T.z,T.w));}
  return d;}
float midD(vec2 P,float base,inout vec4 bt){ // the citadel, with the tower nearest this point (for its windows)
  bt=vec4(1.);
  if(P.y>base-.17)for(int i=0;i<9;i++){vec4 T=midT(i);if(abs(P.x-X(T.x))>T.y*1.7)continue;float dt=tower(P,T.x,base,T.y,T.z,T.w);if(dt<bt.x)bt=vec4(dt,X(T.x),T.y,T.z);}
  float d=bt.x;
  d=min(d,spire(P.x,P.y,SX,base,.27,.0062));
  if(P.y>base-.1){d=min(d,block(P,-.27,-.16,base,.034,.008));d=min(d,block(P,-.66,-.62,base,.030,.006));
    d=min(d,bridge(P,X(-.585),SX,base-.074,.0021,.007));d=min(d,bridge(P,SX,X(-.415),base-.092,.0021,.008));
    d=min(d,bridge(P,X(-.80),X(-.715)-.008,base-.036,.0018,.004));d=min(d,bridge(P,X(-.30),X(-.27),base-.05,.0018,.003));}
  return d;}
float townH(float x,float u,out float f,out float id){ // the lower town's roofline: houses with gables, hips and flat roofs, climbing toward the core
  float mas=mass(u);float cw=.0058;id=floor(x/cw);f=fract(x/cw);
  float h1=hs(vec2(id,3.)),rt=hs(vec2(id,5.));
  float H=.0055+.022*pow(mas,.8)*(.45+.55*h1)+.006*step(.65,hs(vec2(floor(x/(cw*3.)),8.)))*mas;
  float roof=rt<.45?cw*.46*(1.-abs(2.*f-1.)):(rt<.75?min(1.,(1.-abs(2.*f-1.))*3.)*cw*.24:step(.78,f)*step(f,.92)*cw*.5);
  return (H+roof)*smoothstep(-1.,-.93,u);}
float rockD(vec2 P,float u,float base,float bot){float d=P.y<base?base-P.y:P.y-bot;return max(d,(-1.-u)*GW);}
float roots(vec2 P){float d=1.; /* roots and vines hanging from the rock */
  for(int k=0;k<9;k++){float fk=float(k);float ru=-.95+1.2*hs(vec2(fk,41.));float rx=X(ru);if(abs(P.x-rx)>.006)continue;float ry=GY+GD*gProf(ru)-.004;float L=.018+.035*hs(vec2(fk,42.));
    float t=(P.y-ry)/L;if(t>0.&&t<1.){float x=rx+.0035*sin(t*5.+fk)*t;d=min(d,abs(P.x-x)-(.0009*(1.-t)+.00018));}}
  return aa(d);}
float frontD(vec2 P,float u,float base,float bot){float f,id;float th=townH(P.x,u,f,id);float d=rockD(P,u,base,bot);
  if(th>0.)d=min(d,max(base-th-P.y,P.y-base-.002));return d;}
float glowF(vec2 P,float u){return smoothstep(.40,.72,vn(vec2(P.x*75.,P.y*55.)+1.7))*(.3+.7*mass(u));} /* where the windows cluster */
vec3 winC(float h){return mix(vec3(1.,.58,.25),vec3(1.,.86,.56),h);}
float rfbS(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<4;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.94;}
vec4 greatCol(vec2 P){
  float u=(P.x-GX)/GW;float base=GY+gTop(u);vec4 o=vec4(0.);vec3 moonC=vec3(.62,.70,.95);
  float cl=glowF(P,u);
  if(P.y<base+.002){
    // the back layer: pale with distance, a moonlit edge, a few windows high in its towers
    vec2 off=vec2(-1.6*px,-.9*px);float db=1.,dm=-1.; /* each shape and its moonlit-rim sample come from one loop, so the shape's code is compiled once */
    for(int s=0;s<2;s++){float q=backD(P+off*float(s),base);if(s==0){db=q;if(db>2.*px||db<-3.*px)break;}else dm=q;}
    if(db<2.*px){vec3 bc=mix(vec3(.23,.26,.48),vec3(.31,.35,.60),smoothstep(base-.02,base-.12,P.y));
      vec2 wq=vec2(P.x/.0023,(base-P.y)/.0052);vec2 wc=floor(wq),wf=fract(wq);
      float w=step(.9-.25*cl,hs(wc+4.))*smoothstep(.36,.2,abs(wf.x-.5))*smoothstep(.36,.2,abs(wf.y-.5))*step(db,-.0012);
      bc=mix(bc,winC(hs(wc+1.))*.8,w*.7);
      bc=mix(bc,moonC,clamp(dm/px+.5,0.,1.)*.45);
      bc=mix(bc,vec3(.5,.52,.76),.18+.22*smoothstep(base-.08,base,P.y));   /* the back towers stand in haze */
      o=vec4(bc,aa(db));}
    // the citadel: darker, nearer; lancet windows in its towers, clustered and warm
    vec4 bt=vec4(1.),b4;float dmd=1.;dm=-1.;
    for(int s=0;s<2;s++){float q=midD(P+off*float(s),base,b4);if(s==0){dmd=q;bt=b4;if(dmd>2.*px||dmd<-3.*px)break;}else dm=q;}
    if(dmd<2.*px){vec3 mc=mix(vec3(.13,.14,.28),vec3(.20,.22,.42),smoothstep(base-.03,base-.2,P.y));
      float roof=bt.x<-.0002&&(base-P.y)>bt.w+.0006?1.:0.;   /* the towers' roofs and domes in weathered copper, a fantasy citadel rather than grey bars */
      mc+=vec3(.50,.26,.10)*cl*cl*.35*smoothstep(base-.06,base,P.y);
      float y=base-P.y,win=0.;vec3 wcol=winC(.5);
      if(bt.x<-.0005&&y>.006&&y<bt.w-.004){float lx=P.x-bt.y,cx=bt.z>.0045?(lx<0.?-bt.z*.45:bt.z*.45):0.;float r=floor(y/.0062),fy=fract(y/.0062);
        float hw=bt.z>.0045?bt.z*.16:bt.z*.24;float h=hs(vec2(r+bt.y*311.,cx>0.?1.:0.));
        win=step(h,.12+.6*glowF(vec2(bt.y,P.y),(bt.y-GX)/GW))*smoothstep(hw+px*.5,hw-px*.3,abs(lx-cx))*smoothstep(.36,.18,abs(fy-.45));wcol=winC(hs(vec2(r,bt.y*97.)));}
      float hx=(P.x-X(-.27))/(X(-.16)-X(-.27));if(hx>0.&&hx<1.&&y>.008&&y<.028){float fx=fract(hx*9.),fy2=(y-.008)/.02;float arch=step(length(vec2((fx-.5)/.26,max(fy2-.62,0.)/.3)),1.)*step(fy2,.92);win=max(win,arch*step(.35,cl+.2)*.8);}
      float sw=step(abs(P.x-SX),.0012)*step(.9,hs(floor(vec2(0.,y/.006))+3.))*step(.03,y)*step(y,.2)*step(dmd,-.0005); /* a few lit slits up the spire */
      mc=mix(mc,wcol,max(win,sw));
      mc=mix(mc,moonC,clamp(dm/px+.5,0.,1.)*.55);
      { float lx=abs(P.x-SX)<.009&&bt.x>-.0004?(P.x-SX)/.0055:(P.x-bt.y)/max(bt.z,.001);float n=clamp(lx,-1.,1.);float ml=smoothstep(.22,-.02,n);float rim=smoothstep(.62,.95,n);   /* each tower and dome a round body: a crisp lit side toward the moon, a shadow side, a faint warm rim from the afterglow */
        mc=mix(mc*.78,mix(vec3(.3,.33,.58),vec3(.46,.5,.78),smoothstep(base-.04,base-.25,P.y)),ml*.8)+vec3(.22,.12,.14)*rim*smoothstep(base-.2,base-.02,P.y)*.5; }
      mc=mix(mc,mix(vec3(.1,.26,.32),vec3(.32,.62,.62),smoothstep(.25,-.05,(P.x-bt.y)/max(bt.z,.001))),roof*.85);   // copper roofs, lit on the moon's side
      mc=mix(mc,mc*.72,smoothstep(base-.05,base,P.y)*.5);   /* deepening toward the town */
      o=over(o,vec4(mc,aa(dmd)));}}
  // the lower town and the rock beneath it, roots trailing from it
  /* (no stringy roots hanging from the rock: the underside reads as solid stone) */
  float d=1.,dfm=-1.,bot=0.;for(int s=0;s<2;s++){vec2 Q=P+vec2(-1.7*px,-.9*px)*float(s);float uq=(Q.x-GX)/GW,bq=GY+GD*gProf(uq);float q=frontD(Q,uq,base,bq);if(s==0){d=q;bot=bq;if(d>2.*px||d<-3.*px)break;}else dfm=q;}
  if(d>2.*px)return o;float cov=aa(d);
  vec3 c=vec3(.085,.09,.19);
  if(P.y>base){ /* the rock, painted as the Ice Halo paints its mountain: each hanging mass an inverted peak split by one crisp ridge, the face
                   turned to the moon (up and left) in cool lavender light, the far face in deep shadow; broad ledges crossing them; the lowest
                   faces warmed by the afterglow on the cloud below. Clean planes, no smeared texture */
    float dn=max(bot-P.y,0.)/GD,yy=(P.y-GY)/GD;
    float zz=abs(fract(yy*2.6+hs(vec2(floor(u*5.),3.)))-.5)-.25;float xs=u+(bot-P.y)/GD*.22*(vn(vec2(u*3.,1.))-.5)+.05*zz;   // the outline's slope carried up each face: straight-ish, with an angular zigzag, as rock breaks   // the outline's slope carried up each face along a wandering line
    float e=.02,sl=(gProfS(xs+e)-gProfS(xs-e))/(2.*e);
    float faceL=smoothstep(-.12,.12,sl);   // a flank whose tip lies to its right turns left, to the moon: lit; the other in shadow; a crisp split
    float fr=clamp(yy/max(gProfS(u),.08),0.,1.);   // how far down its mass
    float lt=faceL*(.4+.6*smoothstep(.05,.7,abs(sl)));   // turned fully to the light, part-way (a mid-tone), or away
    vec3 litC=mix(vec3(.25,.27,.47),vec3(.18,.19,.36),fr),shC=mix(vec3(.11,.115,.24),vec3(.085,.085,.19),fr);
    c=mix(shC,litC,lt);
    c*=.86+.14*smoothstep(.3,.7,fract(yy*11.+.5*fbm3(vec2(u*5.,yy*2.))));c*=.9+.18*fbm(P*vec2(70.,110.));   // bedded strata and the grain of the stone, across the faces
    float tq=yy*5.+.6*fbm3(vec2(u*2.5,7.));float tf=fract(tq);c=mix(c,c*.82,smoothstep(.0,.04,tf)*smoothstep(.16,.04,tf)*.4*lt);   // ledges: a thin shadowed seam under each
    float warm=exp(-pow((u+.38)/.9,2.)),low=smoothstep(.3,1.,fr);   // the afterglow from the cloud below reaches up the underside, most under the city's heart (the warm bounce that keeps the rock from going flat purple)
    c=mix(c,mix(vec3(.46,.25,.24),vec3(.66,.38,.31),lt),low*warm*.7);
    c=mix(c,vec3(.36,.36,.58),smoothstep(GY+.03,GY+.17,P.y)*(1.-warm)*.25+.1);   // and the whole mass a little into the air: it sits back in the twilight
    { float gy=P.y-base,fringe=.009+.006*vn(vec2(P.x*160.,2.))+.004*vn(vec2(P.x*420.,5.));   /* gardens along the rim: a fringe of foliage spilling over the edge, lit on top, and vines trailing down the rock */
      float vine=0.;{float vx=P.x*230.;float vi=floor(vx),vf=fract(vx);float h=hs(vec2(vi,11.));if(h>.72){float L=.012+.04*hs(vec2(vi,12.));vine=smoothstep(.12,.0,abs(vf-.5-.08*sin(gy*300.+vi)))*smoothstep(L,L*.6,gy)*step(fringe*.6,gy);}}
      float fol=smoothstep(fringe,fringe-.002,gy)*step(-.001,gy)*(1.-smoothstep(-1.,-.93,u)*0.)*step(u,.9);
      vec3 gc=mix(vec3(.10,.2,.2),vec3(.26,.42,.34),smoothstep(fringe,.0,gy)*(.6+.4*vn(vec2(P.x*600.,P.y*900.))));gc=mix(gc,vec3(.36,.36,.58),.18);
      c=mix(c,gc,max(fol,vine*.85)); }   // the far crags softened by the air
  } else { // the town: dark houses, warm windows in clusters, an arcade along the cliff edge
    float f,id;float th=townH(P.x,u,f,id);float y=base-P.y;
    c=mix(c,vec3(.12,.12,.24),smoothstep(.0,.03,y)*.5);
    c+=vec3(.55,.28,.10)*cl*cl*.45; /* light spilling from the windows onto the walls */
    float col=f<.5?0.:1.;float wx=abs(f-(col<.5?.3:.7));float r=floor((y-.0028)/.0044),fy=fract((y-.0028)/.0044);
    float win=step(hs(vec2(id*2.+col,r)),.08+.8*cl)*smoothstep(.1,.06,wx)*smoothstep(.36,.2,abs(fy-.5))*step(.0028,y)*step(y,th-.0035);
    float ax=fract(P.x/.0042),ay=y/.0042;float arch=step(length(vec2((ax-.5)/.26,max(ay-.4,0.)/.38)),1.)*step(.05,ay)*step(-.93,u)*step(u,.12);
    win=max(win,arch*smoothstep(.3,.6,cl+.15*hs(vec2(floor(P.x/.0042),2.)))*.75);
    c=mix(c,winC(hs(vec2(id,r+7.))),win);}
  c=mix(c,vec3(.58,.66,.92),cov*clamp(dfm/px+.5,0.,1.)*.5); /* moonlight on the edges facing it */
  c=mix(c,vec3(1.,.62,.40),smoothstep(1.8*px,.0,bot-P.y)*step(base+.01,P.y)*exp(-pow((u+.35)/.7,2.))*.5); /* the warm glow from below on the lowest edges */
  return over(o,vec4(c,cov));}

// ---------------------------------------------------------------- the archipelago

float uProfS(float u,float sd){float e=max(1.-abs(u),0.);float m=.3*pow(e,.6); /* a small island's underside: one heavy hanging mass and two broad shoulders, as real floating rock is drawn (no cluster of needles) */
  float nc=.4*(hs(vec2(sd,9.))-.5);m=max(m,.95*pow(tri(u,nc,.55),1.3));
  for(int k=0;k<2;k++){float fk=float(k);float c0=(fk<.5?-.5:.45)+.15*(hs(vec2(fk,sd))-.5);m=max(m,(.45+.2*hs(vec2(fk,sd+1.)))*pow(tri(u,c0,.42),1.2));}
  return max(m,0.)*pow(min(e*6.,1.),.6);}
float uProf(float u,float sd){return max(uProfS(u,sd)+.035*pow(max(1.-abs(u),0.),.4)*(ridge(vec2(u*12.,sd),4)-.5),0.);}   /* a broken edge on the big shapes (below) */
float pinn(float px_,float py,float x,float base,float H,float w0){float t=(base-py)/H;if(t<0.||t>1.)return 1.;
  return abs(px_-x)-(w0*(t<.65?1.:1.-(t-.65)/.35)+.00025);}
float dome(vec2 P,float x,float base,float r){vec2 d=vec2(P.x-x,(P.y-base)*1.15);if(P.y>base)return 1.;return length(d)-r;}
float chainD(vec2 P,int ty,float cx,float cy,float w,float dep,float sd){
  float u=(P.x-cx)/w;if(abs(u)>1.6||P.y<cy-w*3.6||P.y>cy+dep*1.3+.01)return 1.;float top,d;
  float pr=uProf(ty==2?(u<0.?(u+.45)/.55:(u-.45)/.55):u,ty==2&&u>=0.?sd+3.:sd)*(ty==1?.8:ty==2?(u<0.?.55:.75):1.); /* the underside's profile */
  if(ty==0){ // a wooded table with a slim watchtower and a domed hall
    top=cy-w*.03*(1.-u*u)-w*.16*canopy(P.x/w+sd,3.2,sd)*smoothstep(.95,.6,abs(u))*smoothstep(-.6,-.2,u);   // woods across the table, the watchtower and hall standing out of them
    d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);
    d=min(d,pinn(P.x,P.y,cx-.35*w,cy,w*1.0,w*.035));d=min(d,dome(P,cx-.12*w,cy-w*.04,w*.12));d=min(d,max(max(cy-w*.10-P.y,P.y-cy),abs(P.x-cx+.18*w)-w*.22));
  } else if(ty==1){ // a tall tooth of rock with a shrine on its tip
    top=cy-w*.10*(1.-u*u);d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);
    float nh=w*2.8,t=(cy-P.y)/nh;if(t>0.&&t<1.){float nw=w*(.26*pow(1.-t,.5)+.07)*(1.+.3*(vn(vec2(P.y*260.,sd))-.5));d=min(d,abs(P.x-cx+w*.22*t*t)-nw);}
    d=min(d,pinn(P.x,P.y,cx-w*.22,cy-nh+w*.02,w*.45,w*.035));
  } else if(ty==2){ // twin lobes under one roofline, a bridge between
    float a=pow(tri(u,-.45,.55),.7),b=pow(tri(u,.45,.55),.7);top=cy-w*.06*max(a,b)-w*.12*step(abs(u+.45),.3)-w*.1*canopy(P.x/w+sd*2.,4.,sd+1.)*smoothstep(.15,.3,u)*smoothstep(.95,.7,u);   // a grove on the right lobe
    d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);d=max(d,-max(abs(u)-.1,P.y-top-w*.05)*w);
    d=min(d,pinn(P.x,P.y,cx+.45*w,cy-w*.06,w*.6,w*.04));
  } else { // a giant, far off: a whole city island, its towers tiny with distance, its underside an inverted range
    top=cy-w*.04*(1.-u*u)-w*.10*floor(pow(max(0.,1.-abs(u+.1)/.7),1.2)*3.+.6*hs(vec2(floor(P.x/(w*.06)),sd)))/3.;
    d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);
    d=min(d,pinn(P.x,P.y,cx-.1*w,cy-w*.04,w*.55,w*.014));d=min(d,pinn(P.x,P.y,cx-.32*w,cy-w*.04,w*.32,w*.012));d=min(d,pinn(P.x,P.y,cx+.18*w,cy-w*.04,w*.36,w*.012));
    d=min(d,dome(P,cx+.02*w,cy-w*.12,w*.06));
  }
  return d;
}
vec4 chainCol(vec2 P,int ty,float cx,float cy,float w,float dep,float sd,float haze,float lights){
  float d=1.,dm=-1.;for(int s=0;s<2;s++){float q=chainD(P+vec2(-1.5*px,-.8*px)*float(s),ty,cx,cy,w,dep,sd);if(s==0){d=q;if(d>.5*px||d<-3.*px)break;}else dm=q;}
  float cov=aa(d);if(cov<=0.)return vec4(0.);float u=(P.x-cx)/w;
  vec3 c=vec3(.10,.11,.23);
  if(P.y>cy+.001){float dn=(P.y-cy)/dep;   /* the underside: craggy rock as on the great island, moonlit from the left, warmed from below by the lit cloud */
    float zz=abs(fract(dn*2.4+hs(vec2(floor(u*4.),sd)))-.5)-.25;float xs=u+dn*.22*(vn(vec2(u*3.,sd))-.5)+.05*zz;   /* faces as on the great island: the outline's slope carried up, lit toward the moon, crisp */
    float e=.03,sl=(uProfS(xs+e,sd)-uProfS(xs-e,sd))/(2.*e);float lit=smoothstep(-.12,.12,sl)*(.55+.45*smoothstep(.05,.6,abs(sl)));vec2 g=vec2(0.,sl);
    c=mix(vec3(.085,.09,.19),vec3(.3,.33,.56),lit);
    c=mix(c,c*.7,smoothstep(.0,.06,fract(dn*4.+.4*fbm3(vec2(u*3.,sd))))*smoothstep(.2,.06,fract(dn*4.+.4*fbm3(vec2(u*3.,sd))))*.5);   // shadowed seams under its ledges
    c=mix(c,mix(vec3(.46,.25,.24),vec3(.68,.4,.33),lit),smoothstep(.25,1.,dn)*.65);}   // the clouds' warm light reaching up its underside, as on the great island
  else{float tl=smoothstep(cy-w*.02,cy,P.y)*step(P.y,cy+.001);c=mix(c,vec3(.34,.38,.62),tl*.6);}   /* its top lit by the moon, a pale band of stone along the edge */
  { float gy=P.y-cy,fr=.004+.003*vn(vec2(P.x*300.,sd));if(gy>-.001&&gy<fr)c=mix(c,mix(vec3(.12,.24,.22),vec3(.3,.46,.36),smoothstep(fr,.0,gy)),.9); }   // a fringe of garden along its rim, as the great island has
  c=mix(c,vec3(.64,.72,.95),cov*clamp(dm/px+.5,0.,1.)*.6);
  float band=step(cy-w*.13,P.y)*step(P.y,cy+.0015)*step(d,-.0006);vec2 wq=P/vec2(.0021,.0026);vec2 wc=floor(wq),wf=fract(wq);
  float cl=smoothstep(.45,.7,vn(vec2(P.x*110.,sd)));float win=band*step(1.-lights*.8*cl,hs(wc+sd))*smoothstep(.34,.18,length(wf-.5));
  c=mix(c,winC(hs(wc+2.)),win);
  c=mix(c,vec3(.47,.50,.76),haze*.92); /* far islands fade into the blue haze */
  c+=vec3(1.,.66,.40)*win*.6*haze;
  return vec4(c,cov);
}
// a hanging cable strung with tiny lights
vec4 cable4(vec2 P,vec2 a,vec2 b,float sag,float n,float haze){
  if(P.x<min(a.x,b.x)-.004||P.x>max(a.x,b.x)+.004)return vec4(0.);float k=clamp((P.x-a.x)/(b.x-a.x),0.,1.);float y=mix(a.y,b.y,k)+sag*4.*k*(1.-k);
  vec4 o=vec4(mix(vec3(.10,.11,.22),vec3(.42,.45,.70),haze),aa(abs(P.y-y)-.00042)*.8);
  float li=floor(k*n+.5)/n;float lx=mix(a.x,b.x,li),ly=mix(a.y,b.y,li)+sag*4.*li*(1.-li)+.0015;float r=length(P-vec2(lx,ly));
  o=over(o,vec4(1.,.70,.40,.22*exp(-r/.0032)*(1.-haze*.5)));o=over(o,vec4(1.,.86,.62,smoothstep(.0013,.0005,r)*(1.-haze*.4)));
  return o;}
// a waterfall: a moonlit ribbon breaking into strands, glinting, dissolving into a plume of mist
vec4 fall4(vec2 P,float x,float y0,float len,float wd,float haze){
  float k=(P.y-y0)/len;if(k<-.02||k>1.5)return vec4(0.);
  float w=wd*(1.+k*3.);float dx=P.x-x+.002*k*k;
  float str=smoothstep(.25,.75,vn(vec2(dx/w*2.4,P.y*22.)));float glint=pow(vn(vec2(dx/w*3.,P.y*150.)),6.)*2.; /* broken strands, glints running down them */
  float thread=smoothstep(1.,.1,abs(dx)/w)*(1.-smoothstep(.2,.85,k))*(.35+.65*str)*smoothstep(-.02,.04,k);
  float mist=exp(-pow(dx/(wd*6.+.016*k),2.)-pow((k-.95)/.28,2.))*(.5+.5*fbm3(vec2(dx*260.,P.y*90.))); /* the spray dissolving into a soft plume of mist */
  float spray=exp(-pow(dx/(wd*2.5+.006*k),2.))*smoothstep(.2,.7,k)*(1.-smoothstep(.7,1.2,k))*.22;
  vec3 wc=mix(vec3(.80,.86,1.),vec3(.56,.60,.82),haze);
  return vec4(wc+vec3(.2)*glint*thread,clamp(thread*(.42+glint*.4)+mist*.3+spray,0.,1.)*smoothstep(HZ+.012,HZ-.006,P.y));}

vec4 scene(vec2 uv,vec2 P){
  GX=asp-.075;SX=GX-.50*GW;   /* the city a little in from the right edge, so more of it shows */
  if(variant<.5||variant>2.5){bool nr=variant>2.5; // the sea of cloud: far rows (the rows in front cover everything below .87) or near rows
    if(nr?uv.y<.68:(uv.y<HZ-.02||uv.y>.87))return vec4(0.);
    return sea(uv,P,nr?4.:0.,nr?6.:3.);}
  vec4 o=vec4(0.),L,F;float fh;
  if(variant<1.5){ // the archipelago, far to near, strung with cables of lights
    if(uv.y<.52||uv.y>.72)return o;
    for(int i=0;i<4;i++){int ty=3-i;vec4 q=i==0?vec4(.568*asp,.624,.055,.035):i==1?vec4(.47*asp,.628,.016,.026):i==2?vec4(.35*asp,.612,.019,.032):vec4(.15*asp,.585,.042,.07);
      vec3 k=i==0?vec3(21.,.9,.5):i==1?vec3(7.,.76,.6):i==2?vec3(3.,.62,.8):vec3(5.,.4,1.);   // further off, further into the haze
      L=chainCol(P,ty,q.x,q.y,q.z,q.w,k.x,k.y,k.z);o=over(o,vec4(L.rgb,L.a*(i==0?.8:1.)));}
    for(int i=0;i<3;i++){vec4 q=i==0?vec4(.35*asp+.012,.605,.47*asp-.01,.623):i==1?vec4(.15*asp+.035,.578,.35*asp-.008,.603):vec4(.15*asp+.04,.57,GX-.95*GW,GY-.004);
      vec3 k=i==0?vec3(.008,7.,.55):i==1?vec3(.012,9.,.35):vec3(.016,12.,0.);o=over(o,cable4(P,q.xy,q.zw,k.x,k.y,k.z));}
    F=vec4(.15*asp+.03,.588,.05,.0008);fh=.3;
  } else { // the great island city
    if(P.x<GX-GW-.05||uv.y>.8)return o;
    L=greatCol(P);
    float glow=.12*exp(-pow((P.x-X(-.45))/.10,2.)-pow((P.y-(GY-.025))/.035,2.)); // the city's warm light in the air around its core
    o=vec4(1.,.62,.32,glow*(1.-L.a));o=over(o,L);
    { float u=(P.x-GX)/GW;   /* clumps of cumulus gathered round the island's crags: each a cluster of round puffs, every puff lit from above by the afterglow
                               (bright crowns, soft lavender shade), on a flat, softening base */
      for(int k=0;k<3;k++){float fk=float(k);vec3 C=k==0?vec3(-.8,.5,.2):k==1?vec3(-.3,.6,.26):vec3(.22,.46,.2);
        float cx=X(C.x),by=GY+GD*C.y,wd=C.z*GW;if(abs(P.x-cx)>wd*1.3)continue;
        float dm=9.;vec2 nb=vec2(0.);
        for(int j=0;j<11;j++){float fj=float(j);bool up=j>6;float g=up?(fj-7.)/3.:fj/6.;   // a mound: big puffs in the middle, small at its sides, a smaller tier riding on top
          float ox=(g-.5)*(up?1.:1.9)*wd+(hs(vec2(fj,fk))-.5)*wd*.25,env=1.-pow(abs(g-.5)*2.,1.6)*.6;
          float r=wd*(up?.2+.12*hs(vec2(fj,fk+3.)):.24+.2*hs(vec2(fj,fk+3.)))*env;vec2 c0=vec2(cx+ox,by-r*.5-(up?wd*(.28+.12*hs(vec2(fj,fk+5.))):r*.25*hs(vec2(fj,fk+7.))));
          vec2 q=P-c0;float d=length(q)-r*(1.+.07*(vn(vec2(atan(q.y,q.x)*3.+fj*7.,fk))-.5));if(d<dm){dm=d;nb=q/r;}}
        float edge=.0035*(fbm(P*vec2(220.,260.)+fk*5.)-.5);float m=smoothstep(.009,-.012,dm+edge)*(1.-smoothstep(by-.012,by+.02,P.y));if(m<=0.)continue;   // soft, wispy edges, melting away beneath
        float lit=clamp(dot(normalize(vec3(nb,sqrt(max(0.,1.-dot(nb,nb))))),normalize(vec3(-.3,-.8,.5))),0.,1.);
        float tex=fbm(P*vec2(140.,160.)+fk*3.);float lv=smoothstep(by+.004,by-wd*.75,P.y);lit=clamp(lit*.35+lv*.7+(tex-.5)*.14+exp(min(dm,0.)/(.006))*.1,0.,1.);   // shaded as one cloud: bright crowns, lavender toward the base, a hint of each puff, a bright edge
        vec3 cc=mix(vec3(.46,.44,.68),vec3(1.,.87,.82),smoothstep(.1,.9,lit));cc=mix(cc,vec3(1.,.72,.56),exp(-pow((u+.4)/.5,2.))*.28*lit);
        cc=mix(cc,vec3(.62,.6,.8),.2);o=over(o,vec4(cc,m*.8));} }   // a little into the air, as the cloud sea is
    return o;}   /* (no waterfall from the great island: it read as a line) */
  return over(o,fall4(P,F.x,F.y,F.z,F.w,fh));}

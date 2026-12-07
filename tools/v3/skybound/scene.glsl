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
  /* rows of banks, nearest first: each row is opaque below its billowing top, so once one covers a point the rows behind it are hidden and never
     worked out (an early-out that runs only along rows, never down the screen, so no seams). The moon is up to the left: the swells turned to it
     are silvered, the creases and the bodies of the banks fall into deep blue-violet; far rows melt into the peach afterglow */
  vec3 acc=vec3(0.);float rem=1.;
  float calm=smoothstep(.68,.72,uv.y)*smoothstep(.87,.83,uv.y); /* where the balls play: calm and mid-light */
  for(int jj=0;jj<8;jj++){float fi=7.-float(jj);if(fi>hi)continue;if(fi<lo)break;float dep=fi/7.;
    float base=HZ+.009+pow(dep,1.6)*.38+.006*sin(P.x*(2.6-dep)+fi*1.7);
    float A=mix(.012,.16,pow(dep,1.15)),s1=mix(.03,.21,pow(dep,1.1)),soft=A*mix(.14,.07,dep);
    if(uv.y<base-A*1.69-soft*1.25)continue; /* this row's billows cannot reach up to here */
    float x=P.x+fi*.37;A*=.7+.6*smoothstep(.25,.8,vn(vec2(x/(s1*2.6),fi*3.1))); /* here and there a bank towers up */
    float e=s1*.3,hh=0.,h1=0.,h2=0.,h3=0.,top=0.,m=0.;bool skip=false;
    for(int k=0;k<4;k++){ /* the bank's skyline, its slope, and the lines of billows folded inside it: one loop, so bankH is compiled once.
       Each is worked out only where it can show: the slope on the crowns, the folds below where they can reach (all continuous, so no seams) */
      if(k==1){top=base-A*hh;float fl=uv.y<top+soft*1.85?fbm3(vec2(x,uv.y)/(s1*.1)+fi*7.)-.5:0.;m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.){skip=true;break;} /* a fluffy, broken top edge */
        if(uv.y-top>A*.9){h1=hh;continue;}}
      if(k==2&&uv.y<base-A*.91)continue;
      if(k==3&&(dep<=.6||uv.y<base-A*.57))break;
      float b=bankH(k==0?x:k==1?x+e:k==2?x*1.07+.37:x*1.19+.71,k==2?fi+.5:k==3?fi+.25:fi,k==3?s1*.7:s1);
      if(k==0)hh=b;else if(k==1)h1=b;else if(k==2)h2=b;else h3=b;}
    if(skip)continue;float dd=uv.y-top;
    float bsl=(h1-hh)/e*s1;float facing=clamp(.5+.65*bsl,0.,1.); /* the side of each swell turned toward the moon */
    facing=mix(facing,.5,smoothstep(.0,A*.9,dd)); /* the moonlit side shows on the crowns; lower down the light is soft, so no streaks run down the banks */
    float dds=max(dd,(uv.y-(base-A*.8))*.9); /* deep in a notch between heads it is shadowed, never a lit column */
    float ll=exp(-dds/(A*.55+.003))*(.3+.7*facing);float tw=exp(-dd/(A*1.8+.01))*smoothstep(A*6.,A*4.,dd);float tex=tw>0.?fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.):.5;
    ll=clamp(ll+(tex-.5)*.55*tw+.16*(vn(vec2(x/(s1*.9),uv.y/(A*1.3))+fi*5.)-.5),0.,1.); /* soft patches of moonlight across the banks */
    float t2=base-A*.2-A*.55*h2,d2=uv.y-t2;if(d2>0.&&uv.y>=base-A*.91){float f2=exp(-max(d2,(uv.y-(base-A*.53))*.9)/(A*.6+.003));ll=mix(ll*.7,max(ll,.4+.3*facing),f2*.72);} /* a second line of billows folded inside */
    if(dep>.6&&uv.y>=base-A*.57){float t3=base-A*.02-A*.42*h3,d3=uv.y-t3;if(d3>0.){float f3=exp(-max(d3,(uv.y-(base-A*.27))*.9)/(A*.45+.003));ll=mix(ll*.75,max(ll,.36+.28*facing),f3*.66);}} /* and a third in the big near banks */
    ll=mix(ll,.42+.32*ll,calm*.6);
    vec3 lit=vec3(.95,.93,1.),shade=mix(vec3(.62,.53,.70),vec3(.26,.23,.54),smoothstep(.0,.85,dep)),haze=vec3(.98,.78,.71);
    vec3 rimC=mix(vec3(1.,.83,.74),vec3(.93,.94,1.),smoothstep(.15,.6,dep)); /* far tops catch the afterglow, near ones the moon */
    vec3 col=mix(shade,lit,ll);
    col+=rimC*exp(-max(dd,0.)/(A*.12+.002))*(.12+.34*facing)*(1.-calm*.45);
    col=mix(col,vec3(.16,.16,.41),smoothstep(A*.45,A*1.8,dds)*.7*smoothstep(.15,.8,dep)*(1.-calm*.55)); /* the deep blue-violet underside of each bank */
    col=mix(col,haze,mix(.58,.0,pow(dep,.5))*(.45+.55*exp(-dd*40.))); /* receding into the afterglow */
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}

// ---------------------------------------------------------------- the great island city
float GX=.43,SX=.32;const float GY=.505,GW=.22,GD=.17; /* GX, SX are set from the screen's aspect: the city stays cropped by the right edge on any screen */
float X(float u){return GX+u*GW;}
float gProf(float u){ // an inverted mountain: several hanging masses with deep notches, hanging needles, broken ledges
  float e=max(1.-abs(u),0.);float m=.24*pow(e,.5);float j=.85+.3*vn(vec2(u*7.,1.));
  m=max(m,.78*pow(tri(u,-.82,.30),1.25)*j);
  m=max(m,1.00*pow(tri(u,-.45,.42),1.15)*j); // the inverted summit, under the spire
  m=max(m,.70*pow(tri(u,-.12,.30),1.3)*j);
  m=max(m,.62*pow(tri(u,.20,.30),1.3)*j);
  m=max(m,1.20*pow(tri(u,-.48,.09),1.7)); // hanging spires
  m=max(m,.95*pow(tri(u,-.74,.07),1.8));
  m=max(m,.86*pow(tri(u,-.22,.07),1.8));
  m=max(m,.70*pow(tri(u,.08,.06),1.8));
  m+=.075*pow(e,.4)*(ridge(vec2(u*15.,2.),5)-.5)+.035*pow(e,.4)*(ridge(vec2(u*41.,5.),3)-.5);
  float q=m*9.;m=mix(m,(floor(q)+smoothstep(.12,.45,fract(q)))/9.,.3);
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
vec4 backT(int i){ /* the towers behind: where (u), half-width, height, roof */
  if(i==0)return vec4(-.95,.0034,.040,0.);if(i==1)return vec4(-.86,.0040,.072,0.);if(i==2)return vec4(-.665,.0036,.108,0.);if(i==3)return vec4(-.76,.0075,.060,1.);
  if(i==4)return vec4(-.34,.0040,.118,0.);if(i==5)return vec4(-.245,.0068,.078,1.);if(i==6)return vec4(-.145,.0036,.090,0.);if(i==7)return vec4(-.055,.0050,.058,2.);
  if(i==8)return vec4(.045,.0036,.076,0.);return vec4(.13,.0062,.05,1.);}
vec4 midT(int i){ /* the citadel: two belfries by the spire, a domed basilica, a keep, towers and a smaller dome */
  if(i==0)return vec4(-.585,.0040,.122,0.);if(i==1)return vec4(-.415,.0040,.132,0.);if(i==2)return vec4(-.715,.0105,.046,1.);if(i==3)return vec4(-.80,.0032,.064,0.);
  if(i==4)return vec4(-.905,.0058,.036,2.);if(i==5)return vec4(-.30,.0038,.094,0.);if(i==6)return vec4(-.115,.0074,.040,1.);if(i==7)return vec4(-.02,.0036,.070,0.);
  return vec4(.09,.0042,.048,2.);}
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
      o=vec4(bc,aa(db));}
    // the citadel: darker, nearer; lancet windows in its towers, clustered and warm
    vec4 bt=vec4(1.),b4;float dmd=1.;dm=-1.;
    for(int s=0;s<2;s++){float q=midD(P+off*float(s),base,b4);if(s==0){dmd=q;bt=b4;if(dmd>2.*px||dmd<-3.*px)break;}else dm=q;}
    if(dmd<2.*px){vec3 mc=mix(vec3(.13,.14,.28),vec3(.20,.22,.42),smoothstep(base-.03,base-.2,P.y));
      mc+=vec3(.50,.26,.10)*cl*cl*.35*smoothstep(base-.06,base,P.y);
      float y=base-P.y,win=0.;vec3 wcol=winC(.5);
      if(bt.x<-.0005&&y>.006&&y<bt.w-.004){float lx=P.x-bt.y,cx=bt.z>.0045?(lx<0.?-bt.z*.45:bt.z*.45):0.;float r=floor(y/.0062),fy=fract(y/.0062);
        float hw=bt.z>.0045?bt.z*.16:bt.z*.24;float h=hs(vec2(r+bt.y*311.,cx>0.?1.:0.));
        win=step(h,.06+.55*glowF(vec2(bt.y,P.y),(bt.y-GX)/GW))*smoothstep(hw+px*.5,hw-px*.3,abs(lx-cx))*smoothstep(.36,.18,abs(fy-.45));wcol=winC(hs(vec2(r,bt.y*97.)));}
      float hx=(P.x-X(-.27))/(X(-.16)-X(-.27));if(hx>0.&&hx<1.&&y>.008&&y<.028){float fx=fract(hx*9.),fy2=(y-.008)/.02;float arch=step(length(vec2((fx-.5)/.26,max(fy2-.62,0.)/.3)),1.)*step(fy2,.92);win=max(win,arch*step(.35,cl+.2)*.8);}
      float sw=step(abs(P.x-SX),.0012)*step(.9,hs(floor(vec2(0.,y/.006))+3.))*step(.03,y)*step(y,.2)*step(dmd,-.0005); /* a few lit slits up the spire */
      mc=mix(mc,wcol,max(win,sw));
      mc=mix(mc,moonC,clamp(dm/px+.5,0.,1.)*.55);
      o=over(o,vec4(mc,aa(dmd)));}}
  // the lower town and the rock beneath it, roots trailing from it
  if(P.y>GY+.005)o=over(o,vec4(.10,.10,.21,roots(P)));
  float d=1.,dfm=-1.,bot=0.;for(int s=0;s<2;s++){vec2 Q=P+vec2(-1.7*px,-.9*px)*float(s);float uq=(Q.x-GX)/GW,bq=GY+GD*gProf(uq);float q=frontD(Q,uq,base,bq);if(s==0){d=q;bot=bq;if(d>2.*px||d<-3.*px)break;}else dfm=q;}
  if(d>2.*px)return o;float cov=aa(d);
  vec3 c=vec3(.085,.09,.19);
  if(P.y>base){ // the rock: a craggy inverted mountain, still the darkest thing in the frame
    float dn=max(bot-P.y,0.)/GD;
    float xs=u+dn*.4*(vn(vec2(u*7.,P.y*9.))-.5);float e=.012+dn*.35,ga=0.,gb=0.;for(int s=0;s<2;s++){float q=gProf(xs+e*(2.*float(s)-1.));if(s==0)ga=q;else gb=q;}float sl=(gb-ga)/(2.*e); /* the big faces of each hanging crag */
    vec2 rq=vec2(u*5.5+.3*sl,(P.y-GY)/GD*4.2);float r0=0.,rx=0.,ry=0.;for(int s=0;s<3;s++){float q=ridge(rq+(s==1?vec2(.06,0.):s==2?vec2(0.,.06):vec2(0.)),3);if(s==0)r0=q;else if(s==1)rx=q;else ry=q;}vec2 g=vec2(rx-r0,ry-r0)/.06; /* and its crags: a ridged relief */
    float lam=clamp(.42+.16*(g.x+.6*g.y)+.4*sl*(.6+.4*smoothstep(.0,-.8,u)),0.,1.); /* lit from the moon, up to the left */
    float tq=(P.y-GY)/GD*4.6+.9*fbm3(vec2(u*3.,7.));float tf=fract(tq);float tier=floor(tq);
    c=vec3(.065,.07,.155)*(.92+.16*hs(vec2(tier,3.)));
    c=mix(c,vec3(.22,.25,.43),smoothstep(.5,1.,lam)*.55);c*=.72+.4*smoothstep(.0,.55,lam);
    c=mix(c,c*.65,smoothstep(.0,.08,tf)*smoothstep(.25,.08,tf)*.6); /* a shadowed seam under each ledge */
    float warm=exp(-pow((u+.38)/.6,2.)),low=exp(-dn*5.)*smoothstep(GY+.02,GY+.09,P.y); /* the warm light of the lit cloud below reaches the lowest crags */
    c=mix(c,vec3(.48,.26,.20),low*warm*clamp(.55-.25*g.y,0.,1.)*.85); /* most on the crags facing down */
    c=mix(c,vec3(.17,.17,.33),smoothstep(GY+.02,GY+.16,P.y)*(1.-warm)*.35);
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
float uProf(float u,float sd){float e=max(1.-abs(u),0.);float m=.25*pow(e,.5);
  for(int k=0;k<3;k++){float fk=float(k);float c0=-.5+.5*fk+.25*(hs(vec2(fk,sd))-.5);m=max(m,(.55+.45*hs(vec2(fk,sd+1.)))*pow(tri(u,c0,.30+.15*hs(vec2(fk,sd+2.))),1.2));}
  float nc=.6*(hs(vec2(sd,9.))-.5);m=max(m,1.15*pow(tri(u,nc,.10),1.7));
  m+=.08*pow(e,.4)*(ridge(vec2(u*12.,sd),4)-.5);return max(m,0.)*pow(min(e*6.,1.),.6);}
float pinn(float px_,float py,float x,float base,float H,float w0){float t=(base-py)/H;if(t<0.||t>1.)return 1.;
  return abs(px_-x)-(w0*(t<.65?1.:1.-(t-.65)/.35)+.00025);}
float dome(vec2 P,float x,float base,float r){vec2 d=vec2(P.x-x,(P.y-base)*1.15);if(P.y>base)return 1.;return length(d)-r;}
float chainD(vec2 P,int ty,float cx,float cy,float w,float dep,float sd){
  float u=(P.x-cx)/w;if(abs(u)>1.6||P.y<cy-w*3.6||P.y>cy+dep*1.3+.01)return 1.;float top,d;
  float pr=uProf(ty==2?(u<0.?(u+.45)/.55:(u-.45)/.55):u,ty==2&&u>=0.?sd+3.:sd)*(ty==1?.8:ty==2?(u<0.?.55:.75):1.); /* the underside's profile */
  if(ty==0){ // a wooded table with a slim watchtower and a domed hall
    top=cy-w*.03*(1.-u*u)-w*.15*canopy(P.x/w+sd,2.4,sd)*smoothstep(1.,.75,abs(u))*step(.1,u);
    d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);
    d=min(d,pinn(P.x,P.y,cx-.35*w,cy,w*1.0,w*.035));d=min(d,dome(P,cx-.12*w,cy-w*.04,w*.12));d=min(d,max(max(cy-w*.10-P.y,P.y-cy),abs(P.x-cx+.18*w)-w*.22));
  } else if(ty==1){ // a tall tooth of rock with a shrine on its tip
    top=cy-w*.10*(1.-u*u);d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);
    float nh=w*2.8,t=(cy-P.y)/nh;if(t>0.&&t<1.){float nw=w*(.26*pow(1.-t,.5)+.07)*(1.+.3*(vn(vec2(P.y*260.,sd))-.5));d=min(d,abs(P.x-cx+w*.22*t*t)-nw);}
    d=min(d,pinn(P.x,P.y,cx-w*.22,cy-nh+w*.02,w*.45,w*.035));
  } else if(ty==2){ // twin lobes under one roofline, a bridge between
    float a=pow(tri(u,-.45,.55),.7),b=pow(tri(u,.45,.55),.7);top=cy-w*.06*max(a,b)-w*.12*step(abs(u+.45),.3);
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
  if(P.y>cy+.001){float ua=0.,ub=0.;for(int s=0;s<2;s++){float q=uProf(u+.06*(2.*float(s)-1.),sd);if(s==0)ua=q;else ub=q;}float sl=(ub-ua)/.12;float und=smoothstep(cy,cy+dep*.9,P.y); /* moonlit facets on the left, a warm touch from below */
    c=mix(c,vec3(.24,.27,.46),smoothstep(.0,.9,sl)*.5);c*=1.-.2*smoothstep(.0,-.9,sl);c=mix(c,vec3(.36,.24,.26),und*und*.35);}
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
  GX=asp-.0313;SX=GX-.50*GW;
  if(variant<.5||variant>2.5){bool nr=variant>2.5; // the sea of cloud: far rows (the rows in front cover everything below .87) or near rows
    if(nr?uv.y<.68:(uv.y<HZ-.02||uv.y>.87))return vec4(0.);
    return sea(uv,P,nr?4.:0.,nr?7.:3.);}
  vec4 o=vec4(0.),L,F;float fh;
  if(variant<1.5){ // the archipelago, far to near, strung with cables of lights
    if(uv.y<.52||uv.y>.72)return o;
    for(int i=0;i<4;i++){int ty=3-i;vec4 q=i==0?vec4(.568*asp,.624,.055,.035):i==1?vec4(.47*asp,.628,.016,.026):i==2?vec4(.35*asp,.612,.019,.032):vec4(.15*asp,.585,.042,.07);
      vec3 k=i==0?vec3(21.,.86,.5):i==1?vec3(7.,.66,.6):i==2?vec3(3.,.48,.8):vec3(5.,.14,1.);
      L=chainCol(P,ty,q.x,q.y,q.z,q.w,k.x,k.y,k.z);o=over(o,vec4(L.rgb,L.a*(i==0?.8:1.)));}
    for(int i=0;i<3;i++){vec4 q=i==0?vec4(.35*asp+.012,.605,.47*asp-.01,.623):i==1?vec4(.15*asp+.035,.578,.35*asp-.008,.603):vec4(.15*asp+.04,.57,GX-.95*GW,GY-.004);
      vec3 k=i==0?vec3(.008,7.,.55):i==1?vec3(.012,9.,.35):vec3(.016,12.,0.);o=over(o,cable4(P,q.xy,q.zw,k.x,k.y,k.z));}
    F=vec4(.15*asp+.03,.588,.05,.0008);fh=.3;
  } else { // the great island city
    if(P.x<GX-GW-.05||uv.y>.8)return o;
    L=greatCol(P);
    float glow=.12*exp(-pow((P.x-X(-.45))/.10,2.)-pow((P.y-(GY-.025))/.035,2.)); // the city's warm light in the air around its core
    o=vec4(1.,.62,.32,glow*(1.-L.a));o=over(o,L);
    F=vec4(X(-.985),GY-.004,.15,.0014);fh=0.;}
  return over(o,fall4(P,F.x,F.y,F.z,F.w,fh));}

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
    float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,s1),d2=uv.y-t2;{float f2=exp(-max(d2,0.)/(A*.6+.003));ll=mix(ll,mix(ll*.8,max(ll,.55+.4*facing),f2*.75),smoothstep(-A*.16,A*.16,d2));}
    float calm=smoothstep(.69,.73,uv.y)*smoothstep(.87,.83,uv.y);ll=mix(ll,.4+.3*ll,calm*.5);   // where the balls play: calm, mid-light
    vec3 shade=mix(vec3(.5,.46,.68),vec3(.3,.28,.58),dep),lit=vec3(.94,.93,1.),haze=vec3(.98,.79,.72);
    vec3 col=mix(shade,lit,ll);
    col+=mix(vec3(1.,.84,.76),vec3(.93,.94,1.),smoothstep(.2,.7,dep))*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing)*(1.-calm*.4);   // the crowns' rim: afterglow far off, moonlight near
    col=mix(col,haze,mix(.5,.0,dep)*(.6+.4*exp(-dd*30.)));          // the far rows melting into the afterglow
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}

// ---------------------------------------------------------------- one light rig for all the stone, near and far
vec3 hazeC(float y){vec3 c=mix(vec3(.30,.42,.71),vec3(.50,.51,.75),smoothstep(.28,.50,y));return mix(c,vec3(.86,.68,.72),smoothstep(.52,.64,y));}   /* the air's colour at a height: what distance adds */
const vec3 LK=vec3(-.70,.34,.62);
vec3 rig(vec3 n,float low){ /* IQ's three-term outdoor rig recast for the blue hour: a cool moon key from the upper left, the sky dome's fill, and the warm
                                bounce from the glowing cloud below on everything that faces down, stronger nearer the cloud */
  return vec3(.80,.85,1.)*max(dot(n,normalize(LK)),0.)*2.0+vec3(.34,.40,.70)*(.55+.45*n.y)*.38+vec3(1.,.62,.48)*pow(max(-n.y,0.),.8)*(.45+1.6*low);}
float moonNear(vec2 P){return exp(-length(P-vec2(.25*asp,.285))/.28);} /* how close a point is to the moon on screen: its light is strongest on what is nearest it */

// ---------------------------------------------------------------- floating rock, as real rock: one dominant hanging mass of jointed limestone columns
/* Built after Zhangjiajie's sandstone pillars and Avatar's Hallelujah Mountains: an inverted mountain of vertical columns split by joints, each column
   hanging to its own length and breaking off bluntly; horizontal sedimentary beds running continuously across all of them near the top (that continuity
   is what reads as geology); moss and small pines on the ledges, dark water-stain streaks below them, deep occlusion in the joints, and the foot
   dissolving into the glow of the cloud below */
vec4 lobe(int i,float sd){ /* (centre, half-width, depth, curve) of each hanging mass; sd<0 is the great island */
  if(sd<0.){if(i==0)return vec4(-.42,.50,1.,1.1);if(i==1)return vec4(-.88,.22,.34,1.25);if(i==2)return vec4(.02,.30,.52,1.25);if(i==3)return vec4(.34,.26,.30,1.2);return vec4(-.70,.16,.50,1.3);}
  float a=hs(vec2(sd,1.)),b=hs(vec2(sd,2.)),c=hs(vec2(sd,3.));
  if(i==0)return vec4((a-.5)*.3,.7,1.,.95);if(i==1)return vec4(-.6+.12*b,.4,.48+.14*c,1.1);if(i==2)return vec4(.55-.12*c,.38,.42+.14*b,1.1);
  if(i==3)return vec4((a-.5)*.3+(b<.5?-.3:.3),.2,.64,1.4);return vec4(0.,1.,.16,.7);}
float profS(float u,float sd){float e=max(1.-abs(u),0.),m=(sd<0.?.22:.34)*pow(e,sd<0.?.45:.3);for(int i=0;i<5;i++){vec4 L=lobe(i,sd);m=max(m,L.z*pow(tri(u,L.x,L.y),L.w));}return m*pow(min(e*7.,1.),.6);}
vec3 colF(float u,float sd,float cn){ /* the joints: x across the column (-1..1), its id, a random */
  float x=u*cn+2.2*vn(vec2(u*1.9,sd+40.))+.7*vn(vec2(u*5.3,sd+41.));float id=floor(x);return vec3(fract(x)*2.-1.,id,hs(vec2(id,sd+31.)));}
float prof(float u,float sd,float cn){float e=max(1.-abs(u),0.),m=profS(u,sd);vec3 cf=colF(u,sd,cn);
  float top=sd<0.?.22:.34;   // the upper slab stays whole: the columns hang from beneath it
  float hang=max(m-top*.8,0.);m-=hang*(.55*pow(1.-cf.z,2.)+.20*abs(cf.x-.4*(cf.z-.5))*(.5+cf.z)+.10*cf.x*(cf.z-.5));   /* each column hangs to its own length, its foot broken to a blunt point */
  m+=pow(e,.4)*(.04*(ridge(vec2(u*15.,sd+2.),4)-.5)+.02*(ridge(vec2(u*44.,sd+5.),3)-.5))*(.3+m);
  return max(m,0.);}
vec3 vor(vec2 p){ /* broken blocks: the id of the nearest cell, and how far from its edge (F2-F1) */
  vec2 i=floor(p),f=fract(p);float d1=9.,d2=9.;vec2 id=vec2(0.);
  for(int y=-1;y<=1;y++)for(int x=-1;x<=1;x++){vec2 g=vec2(float(x),float(y)),o=vec2(hs(i+g),hs(i+g+19.))*.85+.075;float d=length(g+o-f);if(d<d1){d2=d1;d1=d;id=i+g;}else if(d<d2)d2=d;}
  return vec3(id,d2-d1);}
vec3 rockC(vec2 P,float u,float yd,float gy,float sd,float cn,float bt,float sc){
  /* yd: how far below the top, as a fraction of the island's depth sc; bt: how deep the rock hangs here (same units) */
  vec3 cf=colF(u,sd,cn);float s=cf.x,cid=cf.y,rel=clamp(yd/max(bt,.03),0.,1.);
  float b1=-9.,b2=-9.,ws=exp(-11.),sl=u*ws,zl=ws;   /* the big form: each hanging mass an inverted cone, its faces turning round it; a gully where two meet */
  for(int i=0;i<5;i++){vec4 L=lobe(i,sd);if(yd>=L.z)continue;float hw=L.y*(1.-pow(yd/L.z,1./L.w));float q=(u-L.x)/max(hw,1e-3),e=1.-abs(q);if(e>b1){b2=b1;b1=e;}else if(e>b2)b2=e;float wg=exp(clamp(e,-1.5,1.)*11.)*smoothstep(L.z,L.z*.86,yd);ws+=wg;sl+=wg*clamp(q,-1.2,1.2);zl+=wg*L.z;}sl/=ws;zl/=ws;
  float gully=smoothstep(.25,0.,b1-b2)*smoothstep(-.05,.10,b2);
  float j=vn(vec2(yd*sc*60.,cid*3.1+sd))*1.1;   /* broken faces across each column, their edges wandering down it */
  float pc=asin(clamp(s,-.97,.97))*.7,qf=floor(pc/.6+j);pc=mix(pc,(qf+.5-j)*.6,.8);
  vec2 vp=vec2(P.x/(sc*.10),P.y/(sc*.20))+sd*5.;vp+=.35*vec2(fbm3(vp*1.7),fbm3(vp*1.7+4.));vec3 vb=vor(vp);float fh=hs(vb.xy),fv=hs(vb.xy+7.);   /* the faces broken into blocks, each a plane of its own */
  float ph=asin(clamp(sl*.95,-.97,.97))*.95+pc*.25+.25*(cf.z-.5)+.25*asin(clamp(u*.9,-.97,.97))+.55*(fh-.5);
  float y=yd*sc,bT=clamp(sc*.06,.0018,.010),b=y/bT+1.3*vn(vec2(sd,y/(bT*3.2)))+1.4*fbm3(vec2(u*1.7,sd+7.))+u*.9,bi=floor(b),bf=fract(b),br=hs(vec2(bi,sd+3.));   /* the beds, of uneven thickness, gently warped and dipping */
  float lip=step(.35,br)*(.5+.5*vn(vec2(u*cn*1.3,bi)));   /* not every bed stands proud, nor all along */
  float sv=1.-smoothstep(.28,.70,rel);           /* beds near the top, jointed columns lower down */
  float tl=.10+.45*clamp(yd/zl,0.,1.)+.35*rel*rel;
  float ny=-tl+.45*(fv-.5)+sv*lip*(.8*smoothstep(.13,.0,bf)-.85*smoothstep(.70,.97,bf));   /* each bed's lip faces up, its undercut faces down */
  vec2 bp=P/(sc*.04);float h0=fbm3(bp+sd),hx=fbm3(bp+sd+vec2(.2,0.)),hy=fbm3(bp+sd+vec2(0.,.2));   /* the rough relief of the rock */
  vec3 n=normalize(vec3(sin(ph)+(hx-h0)*1.3,ny-(hy-h0)*1.3,cos(ph)));
  float jt=smoothstep(.86,1.,abs(s))*(.5+.5*vn(vec2(yd*sc*90.,cid)));float ao=1.-.6*jt*(.3+.7*rel);   /* occlusion in the joints, the gullies, under the ledges */
  ao*=1.-.35*gully;ao*=1.-.3*smoothstep(.05,.0,vb.z)*step(.55,hs(vb.xy+3.));   /* and the cracks between the blocks */ao*=1.-sv*lip*.35*smoothstep(.72,1.,bf);ao*=mix(.30,1.,smoothstep(0.,gy,yd));
  vec3 alb=mix(vec3(.20,.195,.215),vec3(.29,.27,.26),br);if(br<.18)alb=vec3(.15,.145,.165);   /* limestone beds, buff and grey, thin dark shale between */
  alb=mix(alb,vec3(.22,.21,.235),(1.-sv)*.7);
  alb*=.88+.24*fbm(P/(sc*.010)+sd*3.);
  float sx=P.x/(sc*.012),stn=vn(vec2(sx,P.y/(sc*.22)+sd))*vn(vec2(sx*.45+9.,P.y/(sc*.5)));   /* water stains streaking down from the ledges, pale calcite between */
  alb*=1.-.22*smoothstep(.22,.5,stn);alb*=.9+.2*fh;alb+=vec3(.04,.04,.036)*smoothstep(.62,.85,vn(vec2(sx*.7+3.,P.y/(sc*.35))));
  float lk=max(dot(n,normalize(LK)),0.);
  vec3 c=alb*rig(n,smoothstep(.25,1.,rel))*ao;c=mix(c*.8,c,smoothstep(.0,.4,lk));   /* texture shows in the light; the shadows stay quiet */
  float moss=sv*lip*smoothstep(.22,.0,bf)*smoothstep(.45,.7,vn(P/(sc*.025)+sd))*(1.-rel*.8);   /* moss and ferns on the ledges, where the beds face the sky */
  c=mix(c,vec3(.06,.11,.10)+vec3(.09,.14,.12)*lk,moss*.7);
  c=mix(c,hazeC(P.y)*.85,gully*.18);   /* the air deep in the gullies */
  return c;}   /* the foot dissolving into the cloud's glow */

// ---------------------------------------------------------------- buildings in three-quarter view, in the cliff's own stone and light
/* k: 0 square tower, tall pyramidal spire roof; 1 round tower, flared conical roof; 2 round tower, dome; 3 square tower, low hipped roof; 4 hall, pitched roof;
   5 square tower, a crenellated top with a round corner turret. inf: x across the body (-1..1), y the part: 0 wall, 1 roof, 2 turret wall, 3 turret roof, 4 a gallery ledge */
float roofH(float w,float k){return k<.5?w*4.:(k<1.5?w*3.1:(k<2.5?w*1.1:(k<3.5?w*1.3:(k<4.5?w*.85:w*.9))));}
float bldg(vec2 P,float x,float base,float w,float h,float k,out vec2 inf){
  float dx=P.x-x,ax=abs(dx),y=base-P.y;float rh=roofH(w,k);
  inf=vec2(dx/w,0.);if(y<-.002||y>h+rh+w*2.+.004||ax>w*1.4+.0035)return 1.;
  float ch=.00024*(vn(vec2(y*1300.,x*91.))-.5);   /* chipped, weathered arrises */
  float d=max(ax-w+ch,max(-y,y-h));d=min(d,max(ax-w*1.1,abs(y-h+.0008)-.0008));   // the wall, with a cornice
  if(h>.045&&k!=2.&&k<4.5||k>4.5&&h>.05){float yg=h*.68;float gd=max(ax-w*1.22,abs(y-yg)-.0006);if(gd<d){d=gd;inf.y=4.;}}   // a gallery round the tall towers
  if(k>3.5&&k<4.5||k>4.5){float bx=ax-w,bh=min(.012,h*.55);float bd=max(max(-bx,bx-.0026),max(-y,y-bh*(1.-bx/.0026)));if(bd<d){d=bd;inf=vec2(sign(dx),0.);}}   // buttresses
  float kr=(y-h)/rh,dr;
  if(k<.5)dr=max(ax-w*1.14*(1.-kr),max(h-.0004-y,y-h-rh));
  else if(k<1.5)dr=max(ax-w*1.32*pow(max(1.-kr,0.),1.5),max(h-.0004-y,y-h-rh));
  else if(k<2.5)dr=max(length(vec2(ax,(y-h)/1.1))-w*1.04,h-.0004-y);
  else if(k<3.5)dr=max(ax-w*1.2*(1.-kr*.72),max(h-.0004-y,y-h-rh));
  else if(k<4.5)dr=max(ax-w*1.05*(1.-kr),max(h-.0004-y,y-h-rh));
  else{dr=max(ax-w*1.06,max(h-.0004-y,y-h-.0024*step(.45,fract((dx+w)/.0026))));   // battlements
    float tx=dx+w*.72,tw=w*.32,tt=max(abs(tx)-tw,max(h-.002-y,y-h-w*.85));if(tt<dr){dr=tt;inf.x=tx/tw;inf.y=2.;}
    float tr=max(abs(tx)-tw*1.3*(1.-(y-h-w*.85)/(w*1.1)),max(h+w*.85-.0003-y,y-h-w*1.95));if(tr<dr){dr=tr;inf.x=tx/(tw*1.3);inf.y=3.;}}
  if(dr<d){d=dr;if(inf.y<1.5)inf.y=1.;}
  if(k<2.5){float fd=max(ax-.00026,max(h+rh*.8-y,y-h-rh-w*(k<1.5?1.5:1.)));if(fd<d){d=fd;inf.y=1.;}}   // a finial
  return d;}
vec3 winC(float h){return mix(vec3(1.,.55,.24),vec3(1.,.82,.52),h);}
vec3 stoneW(vec2 P,float y,float bid,float s){ /* a wall's stone at the cliff's grain: each building its own tone, coursed blocks, weathering streaks */
  float tone=hs(vec2(bid,4.)),ch=.0019*s,cw=.0036*s;
  vec3 a=mix(vec3(.14,.14,.17),vec3(.235,.22,.215),tone);
  float r=floor(y/ch),fy=fract(y/ch),bx=P.x/cw+.5*mod(r,2.)+.37*hs(vec2(r,bid)),fx=fract(bx);
  a*=.9+.2*hs(vec2(floor(bx),r+bid*3.));
  a*=1.-.15*smoothstep(.18,.0,fy)-.08*smoothstep(.07,.0,min(fx,1.-fx));   // the mortar of courses and joints
  a*=.86+.28*fbm3(P/(.0016*s)+bid);   // grain, as the cliff's
  a*=1.-.30*smoothstep(.45,.8,vn(vec2(P.x/(.0008*s),y/.03+bid*7.)));   // rain streaks from the cornices
  return a;}
vec3 bShade(vec2 P,vec2 bi,float bk,float y,float bh,float bw,float bid,float bd,float cl){
  /* bk 5 a terrace wall facing us, 6 the keep's great hall, 7 the spire, 8 a bridge. Walls lit by the same rig as the rock: round bodies turn from a lit edge
     through a core shadow to warm bounce, square ones show two distinct faces; occlusion at their feet; windows of every size, most dark, the lit ones
     warm and varied and spilling onto the stone; roofs of verdigris copper with ribs and patina, or slate */
  float lx=clamp(bi.x,-1.,1.),part=bi.y,s=clamp(bw/.008,.45,1.);bool rnd=(bk>.5&&bk<2.5)||part>1.5&&part<2.5;vec3 c;
  bool wall=part<.5||part>1.5&&part<2.5;
  if(wall||part>3.5){
    vec3 n;if(bk>4.5&&bk<5.5||bk>7.5)n=normalize(vec3(-.2,.05,1.));else if(rnd)n=vec3(lx,0.,sqrt(max(1.-lx*lx,0.)));
    else{float sp=bk>3.5&&bk<4.5||bk>5.5&&bk<6.5?-.62:-.22;n=lx<sp?normalize(vec3(-.80,0.,.60)):normalize(vec3(.45,0.,.89));}   // two faces in three-quarter view; halls show their long side
    vec3 alb=stoneW(P,y,bid,s);float ao=(.42+.58*smoothstep(.0,.012,y))*(1.-.25*smoothstep(.6,1.,lx)*(rnd?1.:0.));
    if(part>3.5){n=normalize(vec3(-.2,.8,.55));ao=1.;}   // the gallery ledge catches the sky
    float yg=bh*.68;if(part<3.5&&bh>.045)ao*=1.-.45*smoothstep(.0028,.0,yg-y)*step(y,yg);   // shadow under the gallery
    c=alb*rig(n,.0)*ao;
    c+=vec3(.24,.12,.07)*smoothstep(.6,-1.,n.x)*.25*alb*3.;   // the warm glow of the cloud and the town bounced into the shadow side
    c+=vec3(.50,.24,.08)*cl*cl*.5*alb*3.*(1.-smoothstep(.0,.03,y));   // the town's light on the walls' feet
    c+=vec3(.22,.12,.13)*smoothstep(.75,1.,lx)*(rnd?.35:.15);      // the afterglow's rim on the far side
    float cy=bh-.0016;c*=1.+.35*smoothstep(.0006,.0,abs(y-cy-.0003))*(n.x<0.?1.:.3)-.35*smoothstep(.0014,.0,cy-y)*step(y,cy);   // the cornice lit, its shadow beneath
    float win=0.,on=0.,wh=0.,wb=1.;
    if(part<.5&&(bk<4.5||bk>5.5&&bk<7.5)){
      float rH=.0060*s,r=floor((y-.004)/rH),fy=fract((y-.004)/rH)*rH;float ph=rnd?asin(lx)/1.5708:lx;float nc=max(1.,floor(bw*2./(.0042*s))),cx=(ph*.5+.5)*nc,ci=floor(cx);
      float dxw=(fract(cx)-.5)*bw*2./nc*(rnd?sqrt(max(1.-lx*lx,.05)):1.);float ty=hs(vec2(bid*5.+ci,r+.5)),ww=ty<.5?.00052:.0006,wh2=ty<.5?.0016:.0010;   // tall lancets and small square lights
      float has=step(.22,hs(vec2(bid*3.+ci,r+9.)));
      win=smoothstep(ww+px*.5,ww-px*.5,abs(dxw))*smoothstep(wh2+px*.5,wh2-px*.5,abs(fy-.0029))*step(.004,y)*step(y,bh-.004)*step(bd,-.0005)*step(abs(lx),rnd?.8:.86)*has;
      on=step(hs(vec2(bid*7.+ci,r)),(.13+.46*cl)*(bk>5.5?.7:1.));wh=hs(vec2(bid+ci,r+3.));wb=.45+.55*hs(vec2(bid+ci,r+4.));
      float sp=on*has*exp(-length(vec2(dxw*.8,fy-.0029))/.0013)*smoothstep(.0,.0012,abs(dxw));c+=winC(wh)*sp*.10*wb*(1.-win);   // its light spilling onto the stone round it
      if(bk>6.5){float lan=step(.1895,y)*step(y,.2035);win=max(win*step(y,.14),lan*smoothstep(.62,.5,abs(lx))*smoothstep(.0,.15,abs(lx)));on=max(on,lan);wb=max(wb,lan);}   // the lantern under the needle, lit
      if(bk<4.5&&bw>.006&&hs(vec2(bid,17.))>.35){float dr=length(vec2(lx*bw/.0008,max(y-.0021,0.)/.0008));float door=step(dr,1.)*step(.0,y);   // a tiny arched door
        if(door>0.){win=1.;on=step(.5,hs(vec2(bid,18.)));wh=.2;wb=.6;}}}
    else if(part<.5&&bk>4.5&&bk<5.5){float sp=.003,ax=fract(P.x/sp),ay=(y-.003)/.007;   // arcades along the terrace walls
      win=step(length(vec2((ax-.5)/.24,max(ay-.62,0.)/.38)),1.)*step(.0,ay)*step(y,bh-.0035)*step(bd,-.0006);on=smoothstep(.3,.6,cl+.25*hs(vec2(floor(P.x/sp),bid)));wh=hs(vec2(floor(P.x/sp),2.));wb=.6;}
    if(bk>5.5&&bk<6.5&&part<.5){float ax=fract(P.x/.0042),ay=(y-.009)/.016,gi=floor(P.x/.0042);   // the keep's great hall: a row of tall lancets, most of them lit
      float gw=step(length(vec2((ax-.5)/.2,max(ay-.78,0.)/.22)),1.)*step(.0,ay)*step(abs(lx),.8)*step(bd,-.0008);win=max(win*step(.028,y),gw);on=gw>0.?step(.3,hs(vec2(gi,5.))):on;wh=gw>0.?.3+.5*hs(vec2(gi,6.)):wh;wb=gw>0.?.55+.35*hs(vec2(gi,7.)):wb;
      c+=vec3(.20,.10,.05)*smoothstep(.04,.0,abs(y-.017))*.35;}
    vec3 lw=winC(wh)*wb*(.85+.15*smoothstep(.0,.002,fract(y/.0012)-.0));   // lit glass, dimmer and warmer in some, a few mullions
    c=mix(c,lw,win*on);c=mix(c,c*.35+vec3(.01,.012,.03),win*(1.-on));   // the dark ones deep set
  } else {
    float cu=hs(vec2(bid,9.));bool cop=(bk>1.5&&bk<2.5)||cu<.45;float ry=y-bh,rh=max(roofH(bw,bk),.001);
    vec3 n;
    if(bk>1.5&&bk<2.5&&part<1.5){vec2 q=vec2(lx/1.04,ry/(bw*1.14));n=vec3(q.x,q.y,sqrt(max(0.,1.-dot(q,q))));}   // a dome
    else if(part>2.5||rnd)n=normalize(vec3(lx*.9,.42,sqrt(max(1.-lx*lx,0.))*.9));   // a cone
    else if(bk>3.5&&bk<4.5)n=lx<-.72?normalize(vec3(-.75,.5,.4)):normalize(vec3(.0,.62,.78));   // a hall's roof: the hipped end and the long slope
    else n=lx<-.12?normalize(vec3(-.78,.36,.5)):normalize(vec3(.48,.36,.8));   // a pyramid: two faces
    float phi=asin(lx);vec3 alb;
    if(cop){alb=mix(vec3(.11,.20,.19),vec3(.17,.28,.26),vn(vec2(P.x/.0012,ry/.004+bid)));   // verdigris, streaked darker and bronze where the rain runs
      alb=mix(alb,vec3(.16,.14,.12),.55*smoothstep(.5,.85,vn(vec2(P.x/.0006,ry/.018+bid*3.))));
      float rb=bk>1.5&&bk<2.5||part>2.5||rnd?fract(phi*(bw>.01?3.2:2.)+.5):fract(lx*2.5+.5);alb*=1.+.35*smoothstep(.1,.0,abs(rb-.5)-.42);}   // standing-seam ribs
    else{alb=mix(vec3(.12,.13,.18),vec3(.17,.18,.24),hs(vec2(bid,11.)));alb*=1.-.22*smoothstep(.2,.0,fract(ry/.0011));alb*=.9+.2*vn(vec2(P.x/.0008,floor(ry/.0011)));}   // slate, in courses
    c=alb*rig(n,.0);
    c+=vec3(.20,.24,.30)*.5*smoothstep(1.2*px,.0,-bd)*step(lx,.2);   // the worn ridge and edges catching the moon
    if(bk>1.5&&bk<2.5&&part<1.5){vec3 L=normalize(LK);c+=vec3(.45,.50,.55)*pow(max(dot(n,normalize(L+vec3(0.,0.,1.))),0.),30.)*.5;}}   // the dome's highlight
  return c;}
float gableH(float f,float rt,float cw){return rt<.5?cw*.5*(1.-abs(2.*f-1.)):(rt<.8?min(1.,(1.-abs(2.*f-1.))*3.)*cw*.24:step(.75,f)*step(f,.92)*cw*.5);}

// ---------------------------------------------------------------- the great island city
float GX=.43,SX=.32;const float GY=.505,GW=.22,GD=.17; /* GX, SX are set from the screen's aspect: the city stays cropped by the right edge on any screen */
float X(float u){return GX+u*GW;}
float gTop(float u){return -.006*pow(max(1.-u*u,0.),1.2)-.0025*fbm3(vec2(u*9.,4.))+.008*smoothstep(-.80,-1.,u);}
float mass(float u){return pow(max(0.,1.-abs(u+.46)/.6),1.1)*smoothstep(-1.,-.9,u);}
float glowF(vec2 P,float u){return smoothstep(.40,.72,vn(vec2(P.x*75.,P.y*55.)+1.7))*(.3+.7*mass(u));} /* where the lit windows cluster */
vec4 bl(int L,int i){ /* one designed skyline, three layers deep: where (u), half-width, height, kind. It climbs to the spire and the keep beside it, secondary towers
                         falling away unevenly on either side; behind, a hazy crowd of taller and thinner towers; in front, halls and lesser towers on the upper terrace */
  if(L==0){if(i==0)return vec4(-.918,.0066,.040,3.);if(i==1)return vec4(-.87,.0070,.058,3.);if(i==2)return vec4(-.73,.0095,.052,0.);if(i==3)return vec4(-.40,.0060,.100,1.);if(i==4)return vec4(-.25,.0110,.050,2.);
    if(i==5)return vec4(-.12,.0062,.052,0.);if(i==6)return vec4(.00,.0105,.056,3.);if(i==7)return vec4(.11,.0065,.064,1.);if(i==8)return vec4(.24,.0100,.044,2.);if(i==9)return vec4(.34,.008,.036,3.);return vec4(0.);}
  if(L==1){if(i==0)return vec4(-.665,.0115,.094,5.);if(i==1)return vec4(-.295,.0092,.088,1.);if(i==2)return vec4(-.585,.0045,.058,1.);if(i==3)return vec4(-.415,.0045,.050,1.);if(i==4)return vec4(-.165,.0135,.036,2.);
    if(i==5)return vec4(-.84,.0062,.078,0.);if(i==6)return vec4(.065,.0100,.056,5.);return vec4(0.);}
  if(i==0)return vec4(-.905,.0090,.027,3.);if(i==1)return vec4(-.775,.0068,.043,1.);if(i==2)return vec4(-.50,.0115,.016,4.);if(i==3)return vec4(-.36,.0130,.022,4.);if(i==4)return vec4(-.035,.0078,.045,0.);
  if(i==5)return vec4(.105,.012,.026,2.);if(i==6)return vec4(.215,.0066,.040,1.);if(i==7)return vec4(.31,.0095,.022,3.);if(i==8)return vec4(-.225,.0145,.019,4.);if(i==9)return vec4(-.635,.0125,.017,4.);return vec4(0.);}
float spireD(vec2 P,out float w){ /* the great spire on the keep: a square tower in three setbacks, a gallery at each, an open lantern, then a long needle */
  float dx=P.x-SX,y=GY-P.y;w=.007;if(abs(dx)>.014||y<.07||y>.262)return 1.;
  w=y<.14?.0068:(y<.186?.0050:(y<.206?.0040:mix(.0030,.0002,clamp((y-.206)/.052,0.,1.))));
  w+=.0028*smoothstep(.088,.075,y)+.0018*(step(abs(y-.140),.0011)+step(abs(y-.186),.0010)+step(abs(y-.206),.0009));
  return max(abs(dx)-w,y-.2585);}
float wallD(vec2 P,float u0,float u1,float b,float h){float x0=X(u0),x1=X(u1),y=b-P.y;if(P.x<x0-.002||P.x>x1+.002)return 1.;   /* a terrace wall, crenellated */
  return max(max(x0-P.x,P.x-x1),max(-y,y-h-.0016*step(.5,fract(P.x/.0028))));}
float bridgeD(vec2 P,float x0,float x1,float b,float hb){if(P.x<x0||P.x>x1)return 1.;float y=b-P.y,m=(P.x-(x0+x1)*.5)/((x1-x0)*.5);   /* an arched bridge between two towers, parapet and all */
  float dep=.0016+.0095*pow(abs(m),2.2);return max(max(x0-P.x,P.x-x1),max(y-hb-.0011*(1.-.5*step(.5,fract(P.x/.0016))),hb-dep-y));}
vec4 layerB(vec2 P,float base,int L,float cl){ /* one layer of the citadel: 0 the towers standing back in the haze, 1 the keep, the spire, its belfries and bridges, 2 the towers and halls of the upper terrace */
  float tb=base-(L==0?.022:(L==1?.034:.016)),bd=1.,bk=0.,bh=1.,bw=.01,bid=0.,bb=tb;vec2 bi=vec2(0.),inf;
  for(int i=0;i<10;i++){vec4 T=bl(L,i);if(T.y<=0.)break;if(abs(P.x-X(T.x))>T.y*1.4+.004)continue;float ex=L==1&&(T.x<-.80||T.x>-.20)?.034:(L==0&&(T.x<-.90||T.x>.10)?.022:0.);float d=bldg(P,X(T.x),tb+ex,T.y,T.z+ex,T.w,inf);if(d<bd){bd=d;bi=inf;bk=T.w;bh=T.z+ex;bw=T.y;bb=tb+ex;bid=float(i)+float(L)*13.;}}   /* (every tower stands on something: where no terrace hides its foot, the wall runs on down behind the town) */
  if(L==0){float u=(P.x-GX)/GW,cw=.0075,id=floor(P.x/cw),f=fract(P.x/cw),mb=pow(max(0.,1.-abs(u+.42)/.62),.8)*smoothstep(-.93,-.83,u);   // a roofscape behind them all
    if(mb>0.){float H=.006+.030*mb*(.5+.5*hs(vec2(id,13.))),rf=hs(vec2(id,15.))<.6?cw*.45*(1.-abs(2.*f-1.)):0.;float d=max(tb-H-rf-P.y,P.y-tb-.02);
      if(d<bd){bd=d;bi=vec2(2.*f-1.,tb-H-P.y>0.?1.:0.);bk=3.;bh=H;bw=cw*.5;bid=id;}}}
  if(L==1){float c=(X(-.585)+X(-.415))*.5,hw=c-X(-.585),y=base-P.y;float d=max(abs(P.x-c)-hw,max(.03-y,y-.079-.0022*step(.5,fract((P.x-c)/.0032))));
    if(d<bd){bd=d;bi=vec2((P.x-c)/hw,0.);bk=6.;bh=.045;bw=hw;bid=40.;bb=base-.034;}
    float w;d=spireD(P,w);if(d<bd){bd=d;bi=vec2((P.x-SX)/w,0.);bk=7.;bh=.25;bw=w;bid=41.;bb=GY;}
    d=bridgeD(P,X(-.405)+.002,X(-.295)-.008,tb,.062);if(d<bd){bd=d;bi=vec2(0.);bk=8.;bh=.062;bw=.01;bid=44.;bb=tb;}   // bridges: the keep to the round tower, the donjon to the spire tower
    d=bridgeD(P,X(-.84)+.006,X(-.665)-.012,tb,.054);if(d<bd){bd=d;bi=vec2(0.);bk=8.;bh=.054;bw=.01;bid=45.;bb=tb;}
    d=wallD(P,-.80,-.20,base-.014,.020);if(d<bd){bd=d;bi=vec2(0.);bk=5.;bh=.020;bid=42.;bb=base-.014;}}
  if(L==2){float d=wallD(P,-.99,.45,base,.016);if(d<bd){bd=d;bi=vec2(0.);bk=5.;bh=.016;bid=43.;bb=base;}
    {float tx=P.x/.011,ti=floor(tx),tf=fract(tx)-.5;float hsd=hs(vec2(ti,31.)),tu=(P.x-GX)/GW;if(hsd>.62&&tu>-.95&&tu<.4){float th=.010+.012*hs(vec2(ti,32.)),y=base-.016-P.y;   // dark cypresses in the courtyards behind the terrace wall
      float yy=y/th,rw=(.0011+.0005*hsd)*pow(max(1.-yy,0.),.75)*smoothstep(-.02,.15,yy),dx=tf*.011,td=max(abs(dx)-rw,max(-y,y-th));if(td<bd){bd=td;bi=vec2(dx/max(rw,1e-4),9.);bk=9.;bh=th;bw=.0016;bid=ti;}}}}   /* flame-shaped, pointed */
  if(L>0){for(int i=0;i<2;i++){vec4 T=L==1?(i==0?bl(1,1):bl(1,5)):(i==0?bl(2,1):bl(2,6));float x=X(T.x),yt=tb-T.z-roofH(T.y,T.w)-T.y*1.25,fx=(P.x-x)/.0058;   // banners streaming from the finials
    if(fx>0.&&fx<1.){float yc=yt+.0011+.0006*sin(fx*7.+float(i)*2.)*fx,hw=.0011*(1.-.7*fx),fd=max(abs(P.y-yc)-hw,-(P.x-x-.0002));if(fd<bd){bd=fd;bi=vec2(fx,cos(fx*7.+float(i)*2.));bk=10.;bid=float(i);}}}}
  if(bd>1.6*px*(L==0?1.6:1.))return vec4(0.);
  vec3 c;
  if(bk>9.5){c=vec3(.40,.07,.09)*(.55+.6*max(bi.y,0.)*.8)*(1.-.3*bi.x);}   // cloth, its folds catching the light
  else if(bk>8.5){c=mix(vec3(.02,.035,.04),vec3(.07,.11,.10),smoothstep(.3,-.9,bi.x)*(.4+.6*vn(P/.0005)));}   // a cypress, moonlit on its left
  else if(bk>7.5){float y=bb-P.y;vec3 a=stoneW(P,y,bid,1.);float under=smoothstep(bh-.0016,bh-.004,y);c=a*rig(normalize(vec3(-.1,mix(.0,-.7,under),1.)),.3)*(1.-.35*under);
    float lt=hs(vec2(floor(P.x/.006),bid));c+=vec3(1.,.6,.3)*.5*exp(-length(vec2(fract(P.x/.006)-.5,(y-bh-.0016)/.006*1.2))/.08)*step(.6,lt);}   // its parapet lanterns
  else c=bShade(P,bi,bk,bb-P.y,bh,bw,bid,bd,L==0?cl*.5:cl);
  float rim=step(bi.x,-.2)*smoothstep(-1.8*px,-.3*px,bd);c=mix(c,vec3(.66,.72,.98),rim*(L==0?.25:.45)*(.6+.9*moonNear(P)));   // the moon catching every left-hand edge
  vec3 hzc=mix(hazeC(P.y),vec3(.66,.46,.42),.45*smoothstep(tb-.03,tb+.004,P.y));   /* blue-hour haze, warmed low down by the town's light */
  float hz=(L==0?.46:(L==1?.08:.0))+(L==2?.0:.14)*smoothstep(tb-.03,tb+.004,P.y);   // each layer further into the air, its feet in the warm haze between the terraces
  return vec4(mix(c,hzc,hz),aa(bd/(L==0?1.6:1.)));}
float houseH(float id,float u,float r){return (.0040+(.011+.005*r)*pow(mass(u),.8)*(.45+.55*hs(vec2(id,3.+r*9.)))+.004*step(.7,hs(vec2(floor(id/3.),8.+r)))*mass(u))*smoothstep(-1.,-.93,u)+r*.0060*smoothstep(-.97,-.86,u);}
float townH(float x,float u,float r,out float f,out float id,out float H,out float rt,out float cw){ /* the lower town's roofline, two rows stepping up the slope: gabled, hipped and flat roofs,
                                                                                                    climbing toward the core, a chimney here and there */
  cw=r<.5?.0058:.0071;float xx=x/cw+r*.37;id=floor(xx)+r*500.;f=fract(xx);rt=hs(vec2(id,5.));H=houseH(id,u,r);
  float roof=gableH(f,rt,cw),chim=step(.78,hs(vec2(id,41.)))*step(abs(f-.72),.07)*cw*.55;
  return H+max(roof,chim)*smoothstep(-1.,-.93,u);}
float treeH(float x,float u){float g=clamp(smoothstep(.15,.3,vn(vec2(x*60.,3.))-.3)+smoothstep(-.9,-1.,u)+smoothstep(.2,.32,u),0.,1.);return .0085*canopy(x,240.,7.)*g*smoothstep(-1.02,-.96,u);}   /* gardens along the rim */
float frontD(vec2 P,float u,float base,float bot){float f,id,H,rt,cw;float th=max(max(townH(P.x,u,0.,f,id,H,rt,cw),townH(P.x,u,1.,f,id,H,rt,cw)),treeH(P.x,u));float d=P.y<base?base-P.y:P.y-bot;d=max(d,(-1.-u)*GW);
  if(th>0.)d=min(d,max(base-th-P.y,P.y-base-.002));return d;}
vec3 houseC(vec2 P,float u,float y,float cl,float r,float f,float id,float H,float rt,float cw){ /* one house: a stone ground floor, half-timbered plaster above, a roof of slate or old tile lit on the slope toward the moon */
  vec3 c;
  if(y>H+.0002){float rc=hs(vec2(id,21.));
    if(step(.78,hs(vec2(id,41.)))*step(abs(f-.72),.07)>0.&&y>H+gableH(f,rt,cw)-.0001){c=stoneW(P,y,id,.6)*rig(normalize(vec3(-.6,0.,.8)),0.)*(f<.72?1.:.5);}   // a chimney
    else{float lit=rt<.5?(f<.5?1.:.15):.55;vec3 rl=rc<.5?vec3(.15,.16,.22):(rc<.85?vec3(.24,.15,.13):vec3(.12,.22,.21));   // roofs: slate, old tile, a little copper
      c=rl*mix(.45,1.35,lit)*(.85+.3*vn(vec2(P.x/.0007,floor((y-H)/.0010)+id)));c*=1.-.2*smoothstep(.25,.0,fract((y-H)/.0010));
      c+=vec3(.22,.24,.32)*smoothstep(.0008,.0,abs((y-H)-gableH(f,rt,cw)))*.5*step(f,.55);}}   // the ridge catching the moon
  else{float side=smoothstep(.17,.12,f)*step(houseH(id-1.,u,r),H-.0012);vec3 n=side>.5?normalize(vec3(-.8,0.,.6)):normalize(vec3(.35,0.,.94));
    float fl=.0042+r*.006,gf=y<fl?1.:0.;vec3 alb=gf>.5?stoneW(P,y,id,.6):mix(vec3(.27,.245,.22),vec3(.21,.19,.18),hs(vec2(id,23.)));   // plaster above a stone ground floor
    if(gf<.5&&hs(vec2(id,24.))>.4){float tx=fract(f*4.),ty=fract((y-fl)/.0042);float tim=smoothstep(.10,.04,min(tx,1.-tx))+smoothstep(.10,.03,min(ty,1.-ty))+smoothstep(.07,.0,abs(tx-ty))*.8;alb=mix(alb,vec3(.07,.05,.05),clamp(tim,0.,1.)*.85);}   // half-timbering
    c=alb*rig(n,0.)*(.5+.5*smoothstep(r*.006,r*.006+.006,y))*(.72+.28*smoothstep(H,H-.0015,y));   // dark at the street, and under the eaves
    c+=vec3(.50,.24,.08)*(cl*cl*.3+.10*cl*(1.-smoothstep(.0,.005,y-r*.006)));   // lamplight pooled in the streets and on the house fronts
    float cc=f<.5?0.:1.,wx=abs(f-(cc<.5?.3:.7)),rr=floor((y-.0028)/.0044),fy=fract((y-.0028)/.0044);
    float win=smoothstep(.1,.06,wx)*smoothstep(.36,.2,abs(fy-.5))*step(.0028,y)*step(y,H-.0015)*step(.25,hs(vec2(id*3.+cc,rr+2.))),on=step(hs(vec2(id*2.+cc,rr)),.05+.42*cl);
    float door=step(y,.0026)*smoothstep(.09,.05,abs(f-.5))*step(.55,hs(vec2(id,25.)))*(1.-r);   // doors onto the street
    float wb=.45+.55*hs(vec2(id,rr+8.));vec3 wc=winC(hs(vec2(id,rr+7.)));c+=wc*.10*on*exp(-length(vec2(wx*cw,(fy-.5)*.0044))/.0012)*(1.-win);   // light spilling round the lit ones
    c=mix(c,mix(c*.35,wc*wb,on),win);c=mix(c,mix(vec3(.02,.02,.04),winC(.2)*.7,step(.6,hs(vec2(id,26.)))),door);}
  return c;}
vec3 townC(vec2 P,float u,float base,float cl){ /* the lower town: a front row and a second row stepping up behind it, gardens along the rim */
  float y=base-P.y,f0,id0,H0,rt0,cw0,f1,id1,H1,rt1,cw1;float t0=townH(P.x,u,0.,f0,id0,H0,rt0,cw0),t1=townH(P.x,u,1.,f1,id1,H1,rt1,cw1),tH=treeH(P.x,u);
  if(tH>max(t0,t1)&&y>max(t0,t1)-.0004||tH>t0&&y>t0-.0004&&y>t1){float tl=smoothstep(.0035,.0,(base-tH)-P.y+.0035);return mix(vec3(.04,.08,.09),vec3(.15,.25,.23),tl*.8*(.6+.4*vn(P/.0005)));}   // a garden's trees, moonlit on their crowns
  if(y<t0)return houseC(P,u,y,cl,0.,f0,id0,H0,rt0,cw0);
  return mix(houseC(P,u,y,cl,1.,f1,id1,H1,rt1,cw1),hazeC(P.y),.08)*(.85+.15*smoothstep(t0,t0+.003,y));}   // the row behind, a breath further into the air, shadowed by the roofs in front
vec4 smoke(vec2 P,float x0,float y0,float sd){ /* a chimney's smoke rising and leaning away on the breeze, lit warm from below and silver on top */
  float k=(y0-P.y)/.05;if(k<0.||k>1.)return vec4(0.);float off=P.x-x0-.022*k*k,w=.0012+.007*k;if(abs(off)>w*2.5)return vec4(0.);
  float dn=exp(-pow(off/w,2.))*(1.-k)*smoothstep(.0,.06,k)*smoothstep(.25,.7,fbm3(vec2(off/.002,P.y/.004-sd)));
  return vec4(mix(vec3(.60,.46,.48),vec3(.66,.68,.86),k),dn*.55);}
vec4 lanterns(vec2 P,float y0,float x0,float x1,float sp,float sd){ /* lanterns along a rampart: a warm point, its glow on the stone and in the air. Soft and small, never as bright as the blocks */
  if(P.x<x0-.004||P.x>x1+.004)return vec4(0.);float q=P.x/sp,qi=floor(q+.5);float lx=(qi+.3*(hs(vec2(qi,sd))-.5))*sp;if(lx<x0||lx>x1||hs(vec2(qi,sd+1.))<.3)return vec4(0.);
  float r=length(vec2(P.x-lx,P.y-y0));float a=smoothstep(.0007,.0003,r)*.9+exp(-r/.0022)*.22;return vec4(mix(vec3(1.,.62,.30),vec3(1.,.88,.66),smoothstep(.0008,.0,r)),min(a,1.));}
vec4 greatCol(vec2 P){
  float u=(P.x-GX)/GW,base=GY+gTop(u),cl=glowF(P,u);vec4 o=vec4(0.);
  if(P.y<base+.002&&P.y>GY-.27){o=layerB(P,base,0,cl);o=over(o,layerB(P,base,1,cl));o=over(o,layerB(P,base,2,cl));}
  float d=1.,dfm=-1.,bot=0.;for(int s=0;s<2;s++){vec2 Q=P+vec2(-1.7*px,-.9*px)*float(s);float uq=(Q.x-GX)/GW,bq=GY+GD*prof(uq,-1.,9.);float q=frontD(Q,uq,base,bq);if(s==0){d=q;bot=bq;if(d>2.*px||d<-3.*px)break;}else dfm=q;}
  if(d<=2.*px){float cov=aa(d);vec3 c;
  if(P.y>base){float gy=P.y-base;c=rockC(P,u,gy/GD,.07,-1.,9.,(bot-GY)/GD,GD);   // the rock; the city's foundations built into its brow; the garden turf spilling over the rim, vines and roots trailing
    float ms=mass(u),md=(.003+.013*ms)*(.75+.5*vn(vec2(P.x*90.,7.)));
    if(gy<md&&ms>.05){float row=floor(gy/.0021),bx=P.x/.0042+.5*mod(row,2.)+.3*hs(vec2(row,3.)),bxi=floor(bx),bfx=fract(bx),bfy=fract(gy/.0021);   /* coursed masonry, the city's retaining walls, laid in the same stone */
      float sh=hs(vec2(bxi,row)),jn=smoothstep(.0,.07,bfx)*smoothstep(1.,.93,bfx)*smoothstep(.0,.12,bfy)*smoothstep(1.,.85,bfy);
      vec3 sn=normalize(vec3(-.25+.3*(sh-.5),.05,1.));vec3 mc=mix(vec3(.13,.125,.15),vec3(.20,.19,.19),sh)*rig(sn,.0)*(.72+.28*jn);
      mc+=vec3(.42,.20,.07)*cl*cl*.5*smoothstep(md,.0,gy);mc*=.55+.45*smoothstep(.0,.004,gy);   // lamplight from the town above; the shadow under the houses' eaves
      c=mix(c,mc,smoothstep(md,md-.0012,gy+.0015*(vn(vec2(P.x*400.,gy*300.))-.5)));}
    float fr=(.0018+.0034*pow(vn(vec2(P.x*120.,2.)),2.)+.0030*pow(canopy(P.x,420.,4.),3.))*mix(1.,.3,smoothstep(.15,.5,ms)*step(.45,vn(vec2(P.x*70.,9.)))),vine=0.;   /* under the town the rampart shows, only tufts of green on it */
    {float vx=P.x*260.,vi=floor(vx),vf=fract(vx),pat=smoothstep(.45,.7,vn(vec2(P.x*40.,5.)));   /* curtains of creeper in patches, and a few long roots hanging well down the cliff */
     if(hs(vec2(vi,11.))>.82-.4*pat){float L=.004+(.008+.018*pat)*hs(vec2(vi,12.));vine=smoothstep(.16,.0,abs(vf-.5-.12*sin(gy*240.+vi)))*smoothstep(L,L*.4,gy)*step(fr*.6,gy);}
     float rx=P.x*110.,ri=floor(rx),rf=fract(rx);if(hs(vec2(ri,21.))>.80){float L=.018+.04*hs(vec2(ri,22.));float rw=.05*(1.-.6*gy/L);vine=max(vine,smoothstep(rw,rw*.3,abs(rf-.5-.14*sin(gy*90.+ri*2.)-.25*gy/L*(hs(vec2(ri,23.))-.5)))*smoothstep(L,L*.6,gy)*.9);}}
    vec3 gc=mix(vec3(.035,.07,.08),vec3(.15,.25,.22),smoothstep(fr,.0,gy)*(.4+.6*vn(vec2(P.x*700.,P.y*900.))));gc+=vec3(.20,.24,.30)*smoothstep(.0010,.0,gy)*.4*(.4+moonNear(P));   // lit along its brow
    vec3 vc=mix(vec3(.04,.075,.08),vec3(.16,.24,.22),smoothstep(.8,.2,vn(vec2(P.x*900.,gy*500.))));
    c=mix(c,gc,smoothstep(fr,fr-.0012,gy));c=mix(c,vc,vine*.85);
    c=mix(c,vec3(.30,.32,.42)*(.7+.6*moonNear(P)),smoothstep(.0007,.0002,gy)*smoothstep(.15,.5,ms)*.6);}   /* the rampart's coping, lit by the moon */
  else c=townC(P,u,base,cl);
  c=mix(c,vec3(.62,.68,.96),cov*clamp(dfm/px+.5,0.,1.)*(.25+.75*moonNear(P)));   /* moonlight on the edges facing it, strongest nearest the moon */
  c=mix(c,vec3(1.,.62,.40),smoothstep(.0035,.0,bot-P.y)*step(base+.01,P.y)*exp(-pow((u+.35)/.8,2.))*(.20+.35*smoothstep(GY+GD*.2,GY+GD,P.y)));   /* the warm glow from below on the lowest edges */
  o=over(o,vec4(c,cov));}
  o=over(o,lanterns(P,base-.0175,X(-.99),X(.45),.0105,3.));o=over(o,lanterns(P,base-.0355,X(-.80),X(-.20),.009,5.));   /* lanterns along the ramparts */
  o=over(o,smoke(P,X(-.712),base-.0115,1.));o=over(o,smoke(P,X(-.262),base-.0165,2.));o=over(o,smoke(P,X(.051),base-.0095,3.));   /* chimney smoke over the lower town */
  return o;}
vec4 puff(vec2 P,float cx,float by,float wd,float A,float fi){ /* cloud gathered against the crags: a small bank of the very cloud below (the same billows on billows, lit the same way),
                                                                  silvered along its crowns by the moon, its flat foot thinning away into the afterglow */
  float x=(P.x-cx)/wd;if(abs(x)>1.||P.y<by-A*2.2||P.y>by+A*1.3)return vec4(0.);
  float env=pow(1.-x*x,.8)*(.62+.38*vn(vec2(x*2.3+fi*3.,fi))),s1=A*2.1,q=P.x+fi*1.7,hh=bankH(q,fi+20.,s1),fl=fbm(vec2(P.x/(A*.42),P.y/(A*.42)+fi*7.))-.5;
  float H=A*1.75*env*(.35+.75*hh),top=by-H,sf=A*.30,dd=P.y-top,m=smoothstep(-sf*.35,sf,dd+fl*sf*1.9);
  float ft=1.-smoothstep(by-A*.15,by+A*(.45+.55*env),P.y+fl*A*1.1);float al=m*ft*smoothstep(1.,.62,abs(x)+fl*.35);if(al<=.003)return vec4(0.);
  float e=s1*.2,sl=(bankH(q+e,fi+20.,s1)-bankH(q-e,fi+20.,s1))/(2.*e)*s1,fc=clamp(.5-.6*sl,0.,1.);
  float ll=clamp(exp(-max(dd,0.)/(A*.55))*(.45+.55*fc)+(fbm(vec2(q,P.y)/(A*.55)+fi)-.5)*.55,0.,1.);
  float t2=by-H*.52-A*.18*bankH(q*1.1+.4,fi+23.,s1*.7),d2=P.y-t2;ll=mix(ll,max(ll*.85,(.50+.45*fc)*exp(-max(d2,0.)/(A*.45))),smoothstep(-A*.14,A*.14,d2));   /* a second line of billows folded inside */
  vec3 col=mix(vec3(.54,.49,.70),vec3(.95,.93,1.),ll);col+=vec3(.95,.92,1.)*exp(-max(dd,0.)/(A*.10))*(.08+.22*fc)*(.5+.8*moonNear(P));
  col=mix(col,vec3(.98,.76,.70),smoothstep(by-A*.9,by+A*.6,P.y)*.55);   /* its foot warmed by the glow below */
  return vec4(col,al*.96);}

// ---------------------------------------------------------------- the archipelago
/* a smaller island: a real piece of mountain broken loose. Its top is ground, with a crag, slopes and hollows, and its buildings stand on that ground;
   beneath, the very rock of the great island on a smaller scale: a few hanging masses of jointed columns under a whole upper slab, beds and ledges running across them.
     ty 0 a watchtower on its crag, a domed temple and a wood; 1 a round, wooded hill with a small domed temple and two houses; 2 a low isle with a lighthouse */
float topH(float u,int ty,float sd){float e=max(1.-u*u,0.),h=.07*pow(e,.5)+.09*(vn(vec2(u*2.6+sd,1.))-.35)*e+.035*(vn(vec2(u*9.,sd))-.5)*e;
  if(ty==0)h+=.20*exp(-pow((u+.44)/.21,2.))+.05*exp(-pow((u-.12)/.30,2.));else if(ty==1)h+=.15*exp(-pow((u+.12)/.36,2.));else if(ty==2)h+=.16*exp(-pow((u-.36)/.24,2.));
  return max(h,0.);}
float cnS(int ty){return ty==0?6.:ty==1?5.:4.;}   /* how many columns across */
float botH(float u,float sd,float cn){return prof(u,sd,cn)*smoothstep(0.,.05,1.-abs(u));}
vec4 isle(vec2 P,int ty,float cx,float cy,float w,float dep,float sd,float haze,float lights){
  float u=(P.x-cx)/w;if(abs(u)>1.1||P.y<cy-w*2.6||P.y>cy+dep*1.25)return vec4(0.);
  float bd=1.,bk=0.,bh=1.,bw=1.,bid=sd,bb=cy,d;vec2 bi=vec2(0.),inf;int nb=ty==0?5:3;
  for(int i=0;i<5;i++){if(i>=nb)break;   /* (where, half-width, height, kind) */
    vec4 q=ty==0?(i==0?vec4(-.46,.070,.44,1.):i==1?vec4(.06,.125,.13,2.):i==2?vec4(-.15,.085,.10,4.):i==3?vec4(.27,.060,.17,0.):vec4(.42,.070,.07,4.))
      :ty==1?(i==0?vec4(-.14,.150,.15,2.):i==1?vec4(.20,.105,.10,4.):vec4(.42,.085,.08,4.)):(i==0?vec4(.36,.075,.42,1.):i==1?vec4(.08,.12,.10,4.):vec4(-.28,.09,.08,4.));
    float y0=cy-w*(topH(q.x,ty,sd)-.012);d=bldg(P,cx+q.x*w,y0,w*q.y,w*q.z,q.w,inf);if(d<bd){bd=d;bi=inf;bk=q.w;bh=w*q.z;bw=w*q.y;bb=y0;bid=sd+float(i);}}
  float tp=cy-w*topH(u,ty,sd),cn=cnS(ty),bt=botH(u,sd,cn),bot=cy+dep*bt,dr=max(max(tp-P.y,P.y-bot),(abs(u)-1.)*w)*.8,dt=1.;
  float wd=ty==0?max(smoothstep(.34,.52,u)*smoothstep(.93,.80,u),.65*smoothstep(-.92,-.80,u)*smoothstep(-.56,-.66,u)):ty==2?smoothstep(-.12,.0,u)*smoothstep(.28,.18,u)+smoothstep(-.85,-.7,u)*smoothstep(-.38,-.48,u):smoothstep(-.92,-.80,u)*smoothstep(-.36,-.46,u)+.8*smoothstep(.56,.64,u)*smoothstep(.93,.84,u);
  float tH=w*.20*wd*(.35+.65*canopy(P.x+sd,4.6/w,sd)),dg=tH>w*.01?max(tp-tH-P.y,P.y-tp-.0006):1.;   // woods, crown by crown
  float dm;{vec2 Q=P+vec2(-1.6*px,-1.1*px);float uq=(Q.x-cx)/w;dm=max(max(cy-w*topH(uq,ty,sd)-Q.y,Q.y-(cy+dep*botH(uq,sd,cn))),(abs(uq)-1.)*w);}   // the edge that faces the moon
  float D=min(min(dr,dt),min(dg,bd));if(D>1.5*px)return vec4(0.);
  vec3 c;float m0=min(min(dr,dt),dg);
  if(bd<=m0||bd<-.2*px)c=bShade(P,bi,bk,bb-P.y,bh,bw,bid,bd,lights);
  else if(dg<=min(dr,dt)){float k=clamp((P.y-(tp-tH))/max(tH,1e-5),0.,1.),cr=canopy(P.x+sd+.012*w,4.6/w,sd)-canopy(P.x+sd-.012*w,4.6/w,sd);c=mix(vec3(.27,.43,.40),vec3(.045,.09,.12),smoothstep(.0,.75,k))*(.75+.5*vn(P*1500.))*(1.+clamp(cr*1.6,-.4,.6));}
  else{float yd=clamp((P.y-cy)/dep,0.,1.2);c=rockC(P,u,yd,.05,sd,cn,bt,dep);
    float gy=(P.y-tp)/w,fr=.030+.07*vn(vec2(u*8.,sd+2.))+.05*vn(vec2(u*27.,sd));   /* turf over the ground, hanging ragged at the brink */
    vec3 gr=mix(vec3(.17,.29,.27),vec3(.055,.105,.12),smoothstep(.0,.10,gy))*(.8+.4*vn(vec2(P.x*1400.,P.y*700.)));float sl=topH(u+.03,ty,sd)-topH(u-.03,ty,sd);gr*=1.+clamp(sl*5.,-.45,.7);
    {float sh=smoothstep(.50,.72,vn(vec2(P.x*420.+sd,P.y*620.))),bu=vn(P*1700.);gr=mix(gr,mix(vec3(.075,.150,.135),vec3(.020,.050,.065)+vec3(.06,.10,.08)*bu,sh*.8)*(.7+.6*vn(vec2(P.x*900.,P.y*500.)))*(1.+clamp(sl*9.,-.65,1.3)),smoothstep(.04,.12,gy))*mix(1.,.62,smoothstep(.06,.26,gy));}   /* scrub in the hollows, darker toward the brink */gr+=vec3(.16,.19,.26)*smoothstep(.014,.0,gy)*(.35+moonNear(P));
    c=mix(c,gr,max(smoothstep(fr,fr*.7,gy),smoothstep(fr*.75,fr*.25,(P.y-cy)/w-.01)));
    float pw=smoothstep(.012,.004,abs(gy-.035-.012*sin(u*9.)))*step(abs(u),.5)*step(float(ty),.5);c=mix(c,vec3(.36,.33,.34),pw*.55);}   /* a path across it */
  c+=vec3(.95,.52,.22)*lights*.10*exp(-pow((P.y-(cy-w*.10))/(w*.12),2.))*exp(-pow((u-.05)/.45,2.))*step(D,0.);   /* the lamplight of its houses on the ground round them */
  if(lights>.65)for(int i=0;i<4;i++){float lu=i==0?-.30:i==1?-.04:i==2?.185:.345;if(ty==1)lu=lu*.9+.02;vec2 lq=(P-vec2(cx+lu*w,cy-w*(topH(lu,ty,sd)+.030)))/w;float l2=dot(lq,lq);c+=vec3(1.,.62,.26)*lights*(exp(-l2*5200.)*1.5+exp(-l2*420.)*.20);}   /* and a few lamps along its lane, like the city's */
  c=mix(c,vec3(.70,.77,1.),step(-.5*px,-D)*clamp(dm/px+.5,0.,1.)*step(dr,min(bd,dg))*.45*(.35+.9*moonNear(P)));
  c=mix(c,vec3(1.,.62,.40),step(dr,min(bd,dg))*smoothstep(.0045,.0,bot-P.y)*smoothstep(cy+dep*.25,cy+dep*.9,P.y)*.30);   /* the glow from below on its lowest edges */
  c=mix(c,hazeC(P.y),haze*(.85+.3*smoothstep(cy,cy+dep,P.y)));   /* the foot loses itself in the air first */
  return vec4(c,aa(D));}
// a waterfall: a moonlit ribbon breaking into strands, glinting, dissolving into a plume of mist
vec4 fall4(vec2 P,float x,float y0,float len,float wd,float haze){ /* a high fall: a moonlit ribbon of strands that spreads and frays as it drops, glinting, and is gone to spray long before the cloud */
  float k=(P.y-y0)/len;if(k<-.01||k>1.25)return vec4(0.);
  float w=wd*(1.2+2.2*k+4.*k*k),dx=P.x-x-wd*3.*k*k,ax=abs(dx)/w;if(ax>3.5)return vec4(0.);
  float str=smoothstep(.35,.8,vn(vec2(dx/(wd*.55),P.y/(len*.10)-k*3.)))*smoothstep(.2,.6,vn(vec2(dx/(wd*1.3)+5.,P.y/(len*.05))));
  float body=smoothstep(1.,.35,ax)*(1.-smoothstep(.25,.85,k))*smoothstep(-.01,.02,k);
  float spray=exp(-ax*ax*.6)*smoothstep(.2,.65,k)*(1.-smoothstep(.7,1.2,k))*smoothstep(.3,.7,fbm3(vec2(dx/(wd*2.),P.y/(len*.06)-k*2.)));
  float glint=pow(vn(vec2(dx/(wd*.4),P.y/(len*.012))),5.)*body;
  vec3 wc=mix(vec3(.66,.72,.92),vec3(.92,.94,1.),str*smoothstep(.6,-1.,dx/w))+vec3(.3)*glint;wc=mix(wc,vec3(.62,.62,.84),haze);
  return vec4(wc,clamp(body*(.34+.66*str)+spray*.42+glint*.4,0.,1.)*smoothstep(HZ+.012,HZ-.006,P.y));}

vec3 inAir(vec3 c,vec2 P,float dep,float moon,float under){ /* the islands take the colour of the air they stand in and the light around them, so everything belongs to one sky */
  float lum=dot(c,vec3(.30,.59,.11)),warm=smoothstep(.10,.35,c.r-c.b);                      /* (lamplit windows stay clear and bright) */
  vec3 air=mix(vec3(.30,.40,.66),vec3(.52,.50,.72),smoothstep(.28,.46,P.y));air=mix(air,vec3(.80,.60,.68),smoothstep(.47,.64,P.y));
  float l2=smoothstep(.02,.62,lum);                                                           /* one palette for stone, roofs and rock: deep indigo in the shade, slate violet between, moon-washed lilac in the light */
  vec3 g=mix(vec3(.085,.095,.235),vec3(.30,.305,.52),smoothstep(0.,.45,l2));g=mix(g,vec3(.72,.73,.90),smoothstep(.40,1.,l2));g=mix(g,c*vec3(.95,.97,1.12),.46);
  g=mix(g,air,dep);g+=vec3(.15,.155,.18)*moon*smoothstep(.12,.48,lum)*(1.-warm);              /* the moon, up to the left, on every face that catches it */
  float lo=smoothstep(.02,.40,lum);g=mix(g,g*vec3(1.10,.90,.84)+vec3(.27,.155,.085)*(.15+1.*lo),clamp(under*.52,0.,1.));   /* the afterglow on the cloud lights the rock from below, amber on its lower faces */
  return mix(g,c*1.06+.03,warm*.85);}
vec4 scene(vec2 uv,vec2 P){
  GX=asp-.075;SX=GX-.50*GW;   /* the city a little in from the right edge, so more of it shows */
  if(variant<.5||variant>2.5){bool nr=variant>2.5; // the sea of cloud: far rows (the rows in front cover everything below .87) or near rows
    if(nr?uv.y<.68:(uv.y<HZ-.02||uv.y>.87))return vec4(0.);
    vec4 q=sea(uv,P,nr?4.:0.,nr?6.:3.);if(!nr)q.a*=smoothstep(.87,.825,uv.y);return q;} // the far rows melt away under the near ones: no edge, even while the scene fades in
  vec4 o=vec4(0.);
  if(variant<1.5){ // the archipelago, far to near, strung with cables of lights
    if(uv.y<.50||uv.y>.72)return o;
    for(int i=0;i<5;i++){int ty=i==4?0:i==3?1:2;vec4 q=i==0?vec4(.285*asp,.6400,.0085,.013):i==1?vec4(.045*asp,.6340,.0130,.020):i==2?vec4(.515*asp,.6330,.0165,.026):i==3?vec4(.375*asp,.6120,.0265,.038):vec4(.150*asp,.5860,.0540,.074);
      vec3 k=i==0?vec3(21.,.72,.5):i==1?vec3(8.,.62,.6):i==2?vec3(14.,.50,.7):i==3?vec3(3.,.30,.8):vec3(5.,.12,1.);   // further off, further into the haze (their strings of lanterns hang live: overlay.js)
      vec4 I=isle(P,ty,q.x,q.y,q.z,q.w,k.x,k.y,k.z);I.rgb=inAir(I.rgb,P,.12,.55,.5*smoothstep(.60,.67,P.y));o=over(o,I);
      if(i==4){o=over(o,puff(P,q.x-.030,q.y+q.w*.985,.066,.0095,5.));}else if(i==3)o=over(o,puff(P,q.x+.012,q.y+q.w*1.03,.050,.0070,9.));else if(i==2)o=over(o,puff(P,q.x-.004,q.y+q.w*.93,.032,.0046,11.));}
    return o;}
  if(P.x<GX-GW-.05||uv.y>.8)return o;   // the great island city
  vec4 L=greatCol(P);
  L=over(L,fall4(P,X(.06),GY+.003,.116,.0017,.0));   /* two falls pouring off the rim, breaking into spray long before they reach the cloud */
  L.rgb=inAir(L.rgb,P,.10+.14*smoothstep(GX-GW*.2,GX+GW*.9,P.x)+.17*smoothstep(GY+.01,GY+GD*1.02,P.y),smoothstep(GX+GW*.35,GX-GW*.95,P.x),smoothstep(GY+GD*.10,GY+GD*.95,P.y)*(.45+.55*exp(-pow((P.x-X(-.30))/.20,2.))));
  L=over(puff(P,X(-.34),GY+GD*.965,.17,.017,4.),L);   /* cloud behind the rock as well as before it: the island stands IN the cloud */
  float glow=.24*exp(-pow((P.x-X(-.45))/.10,2.)-pow((P.y-(GY-.025))/.035,2.))+.20*exp(-pow((P.x-X(-.35))/.17,2.)-pow((P.y-(GY-.008))/.014,2.)); // the city's warm light in the air: round its core, and along the town
  glow*=smoothstep(GX-GW-.05,GX-GW+.03,P.x);o=vec4(1.,.62,.32,glow*(1.-L.a));o=over(o,L);
  o=over(o,puff(P,X(-.80),GY+GD*.43,.052,.0075,1.));o=over(o,puff(P,X(.20),GY+GD*.60,.085,.0110,3.));o=over(o,puff(P,X(-.20),GY+GD*1.005,.150,.0150,6.));o=over(o,puff(P,X(-.62),GY+GD*1.02,.090,.0105,2.));
  return o;}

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
  float b1=-9.,b2=-9.,sl=0.,zl=1.;   /* the big form: each hanging mass an inverted cone, its faces turning round it; a gully where two meet */
  for(int i=0;i<5;i++){vec4 L=lobe(i,sd);if(yd>=L.z)continue;float hw=L.y*(1.-pow(yd/L.z,1./L.w));float q=(u-L.x)/max(hw,1e-3),e=1.-abs(q);if(e>b1){b2=b1;b1=e;sl=q;zl=L.z;}else if(e>b2)b2=e;}
  float gully=smoothstep(.25,0.,b1-b2)*step(0.,b2);if(b1<-1.){sl=u;zl=1.;}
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
  return mix(c,vec3(.80,.60,.62),smoothstep(.6,1.05,rel)*.30+smoothstep(HZ-.06,HZ+.01,P.y)*.25);}   /* the foot dissolving into the cloud's glow */

// ---------------------------------------------------------------- buildings in three-quarter view, all lit by the same moon
/* k: 0 square tower and spire roof, 1 round tower and flared cone, 2 round tower and dome, 3 square tower and low hipped roof, 4 hall and pitched roof */
float bldg(vec2 P,float x,float base,float w,float h,float k,out vec2 inf){
  float dx=P.x-x,ax=abs(dx),y=base-P.y;float rh=k<.5?w*4.:(k<1.5?w*3.1:(k<2.5?w*1.1:(k<3.5?w*1.3:w*.85)));
  inf=vec2(dx/w,0.);if(y<-.002||y>h+rh+w*2.+.003||ax>w*1.4+.001)return 1.;
  float d=max(ax-w,max(-y,y-h));d=min(d,max(ax-w*1.1,abs(y-h+.0008)-.0008));   // the wall, with a cornice
  float kr=(y-h)/rh,dr;
  if(k<.5)dr=max(ax-w*1.14*(1.-kr),max(h-.0004-y,y-h-rh));
  else if(k<1.5)dr=max(ax-w*1.32*pow(max(1.-kr,0.),1.5),max(h-.0004-y,y-h-rh));
  else if(k<2.5)dr=max(length(vec2(ax,(y-h)/1.1))-w*1.04,h-.0004-y);
  else if(k<3.5)dr=max(ax-w*1.2*(1.-kr*.72),max(h-.0004-y,y-h-rh));
  else dr=max(ax-w*1.05*(1.-kr),max(h-.0004-y,y-h-rh));
  if(dr<d)inf.y=1.;d=min(d,dr);
  if(k<2.5){float fd=max(ax-.00026,max(h+rh*.8-y,y-h-rh-w*(k<1.5?1.5:1.)));if(fd<d){d=fd;inf.y=1.;}}   // a finial
  return d;}
vec3 winC(float h){return mix(vec3(1.,.58,.25),vec3(1.,.86,.56),h);}
vec3 bShade(vec2 P,vec2 bi,float bk,float y,float bh,float bw,float bid,float bd,float cl){
  /* bk 5 a terrace wall facing us, 6 the keep, 7 the spire. A square body: a crisp lit face toward the moon, the other in shadow; a round body turns
     smoothly; roofs in verdigris copper or slate; tiny lancet windows, most of them dark, the lit ones warm and clustered */
  float lx=bi.x;bool rnd=bk>.5&&bk<2.5;vec3 c;
  if(bi.y<.5){
    float lit=bk>4.5&&bk<5.5?.3:(bk>5.5&&bk<6.5?smoothstep(-.7,-.8,lx):(rnd?smoothstep(.3,-.85,lx):(bk>3.5&&bk<4.5?.18+.7*smoothstep(-.82,-.9,lx):smoothstep(-.12,-.28,lx))));
    c=mix(vec3(.062,.066,.165),vec3(.31,.33,.58),lit);
    c*=.7+.3*smoothstep(.0,.45,y/bh);
    c+=vec3(.36,.16,.06)*cl*cl*.35*(1.-smoothstep(.0,.02,y));   // the town's warm light on the feet of the walls
    c+=vec3(.22,.12,.13)*smoothstep(.7,1.,lx)*(rnd?.9:.4);      // the afterglow's rim on the far side
    c+=vec3(.30,.15,.06)*cl*cl*.12*(1.-smoothstep(.0,.035,y));   // a warm wash low on the walls where the lit windows cluster
    float win=0.,on=0.,wh=0.;
    if(bk<3.5||bk>5.5){float rH=.0058,r=floor((y-.004)/rH),fy=fract((y-.004)/rH)*rH;float nc=max(1.,floor(bw*2./.004)),cx=(lx*.5+.5)*nc,ci=floor(cx),dxw=(fract(cx)-.5)*bw*2./nc;
      win=smoothstep(.00055+px*.5,.00055-px*.5,abs(dxw))*smoothstep(.0016+px*.5,.0016-px*.5,abs(fy-.0029))*step(.004,y)*step(y,bh-.004)*step(bd,-.0006)*step(abs(lx),.86);
      on=step(hs(vec2(bid*7.+ci,r)),(.05+.36*cl)*(bk>5.5?.5:1.));wh=hs(vec2(bid+ci,r+3.));
      if(bk>6.5){float lan=step(.1895,y)*step(y,.2035);win=max(win*step(y,.14),lan*smoothstep(.62,.5,abs(lx))*smoothstep(.0,.15,abs(lx)));on=max(on,lan);}}   // the lantern under the needle, lit
    else{float sp=bk<4.5?.003:.0036,ax=fract(P.x/sp),ay=(y-.003)/(bk<4.5?.007:.0075);   // arcades along the terrace walls, tall arched windows in the halls
      win=step(length(vec2((ax-.5)/.24,max(ay-.62,0.)/.38)),1.)*step(.0,ay)*step(y,bh-.0035)*step(bd,-.0006);on=smoothstep(.25,.55,cl+.25*hs(vec2(floor(P.x/sp),bid)));wh=hs(vec2(floor(P.x/sp),2.));}
    if(bk>5.5&&bk<6.5){float ax=fract(P.x/.0042),ay=(y-.009)/.016,gi=floor(P.x/.0042);   // the keep's great hall: a row of tall lancets, most of them lit
      float gw=step(length(vec2((ax-.5)/.2,max(ay-.78,0.)/.22)),1.)*step(.0,ay)*step(abs(lx),.8)*step(bd,-.0008);win=max(win*step(.028,y),gw);on=gw>0.?step(.28,hs(vec2(gi,5.))):on;wh=gw>0.?.35+.5*hs(vec2(gi,6.)):wh;
      c+=vec3(.20,.10,.05)*smoothstep(.04,.0,abs(y-.017))*.5;}
    c=mix(c,winC(wh),win*on);c=mix(c,c*.55,win*(1.-on)*lit);
  } else {
    float cu=hs(vec2(bid,9.));bool cop=(bk>1.5&&bk<2.5)||cu<.45;
    vec3 rl=cop?vec3(.30,.50,.53):vec3(.36,.38,.62),rs=cop?vec3(.045,.12,.16):vec3(.075,.08,.18);
    if(bk>1.5&&bk<2.5){vec2 q=vec2(lx/1.04,(y-bh)/(bw*1.14));vec3 n=vec3(q.x,q.y,sqrt(max(0.,1.-dot(q,q))));vec3 L=normalize(vec3(-.74,.3,.6));
      c=mix(rs,rl,clamp(dot(n,L)*.95+.1,0.,1.))+vec3(.5,.55,.6)*pow(max(dot(n,normalize(L+vec3(0.,0.,1.))),0.),30.)*.6;}   // a dome, with the moon's highlight
    else c=mix(rs,rl,bk>3.5?.45:((bk<.5||bk>2.5)?smoothstep(-.06,-.2,lx):smoothstep(.5,-.7,lx)));}
  return c;}

// ---------------------------------------------------------------- the great island city
float GX=.43,SX=.32;const float GY=.505,GW=.22,GD=.17; /* GX, SX are set from the screen's aspect: the city stays cropped by the right edge on any screen */
float X(float u){return GX+u*GW;}
float gTop(float u){return -.006*pow(max(1.-u*u,0.),1.2)-.0025*fbm3(vec2(u*9.,4.))+.008*smoothstep(-.80,-1.,u);}
float mass(float u){return pow(max(0.,1.-abs(u+.46)/.6),1.1)*smoothstep(-1.,-.9,u);}
float glowF(vec2 P,float u){return smoothstep(.40,.72,vn(vec2(P.x*75.,P.y*55.)+1.7))*(.3+.7*mass(u));} /* where the lit windows cluster */
vec4 bl(int L,int i){ /* the citadel's towers, three layers deep: where (u), half-width, height, kind. It steps up to the spire; no two neighbours alike */
  if(L==0){if(i==0)return vec4(-.95,.009,.030,3.);if(i==1)return vec4(-.83,.0065,.072,1.);if(i==2)return vec4(-.69,.011,.046,2.);if(i==3)return vec4(-.36,.0085,.100,2.);if(i==4)return vec4(-.25,.012,.062,2.);
    if(i==5)return vec4(-.12,.0075,.082,1.);if(i==6)return vec4(.02,.010,.050,3.);if(i==7)return vec4(.14,.0075,.064,3.);if(i==8)return vec4(.25,.010,.038,2.);if(i==9)return vec4(.35,.008,.030,3.);return vec4(0.);}
  if(L==1){if(i==0)return vec4(-.725,.0085,.072,0.);if(i==1)return vec4(-.285,.0078,.060,1.);if(i==2)return vec4(-.60,.0042,.052,1.);if(i==3)return vec4(-.40,.0042,.052,1.);if(i==4)return vec4(-.15,.017,.034,2.);if(i==5)return vec4(-.85,.006,.046,1.);return vec4(0.);}
  if(i==0)return vec4(-.92,.0095,.030,3.);if(i==1)return vec4(-.78,.0068,.040,1.);if(i==2)return vec4(-.50,.0115,.016,4.);if(i==3)return vec4(-.37,.009,.026,3.);if(i==4)return vec4(-.03,.008,.052,0.);
  if(i==5)return vec4(.09,.012,.028,2.);if(i==6)return vec4(.21,.0068,.040,1.);if(i==7)return vec4(.31,.0095,.024,3.);if(i==8)return vec4(-.22,.014,.020,4.);if(i==9)return vec4(-.64,.012,.018,4.);return vec4(0.);}
float spireD(vec2 P,out float w){ /* the great spire on the keep: a square tower in three setbacks, a gallery at each, an open lantern, then a long needle */
  float dx=P.x-SX,y=GY-P.y;w=.007;if(abs(dx)>.014||y<.07||y>.262)return 1.;
  w=y<.14?.0068:(y<.186?.0050:(y<.206?.0040:mix(.0030,.0002,clamp((y-.206)/.052,0.,1.))));
  w+=.0028*smoothstep(.088,.075,y)+.0018*(step(abs(y-.140),.0011)+step(abs(y-.186),.0010)+step(abs(y-.206),.0009));
  return max(abs(dx)-w,y-.2585);}
float wallD(vec2 P,float u0,float u1,float b,float h){float x0=X(u0),x1=X(u1),y=b-P.y;if(P.x<x0-.002||P.x>x1+.002)return 1.;   /* a terrace wall, crenellated */
  return max(max(x0-P.x,P.x-x1),max(-y,y-h-.0016*step(.5,fract(P.x/.0028))));}
vec4 layerB(vec2 P,float base,int L,float cl){ /* one layer of the citadel: 0 the towers standing back in the haze, 1 the keep, the spire and its belfries, 2 the towers and halls of the upper terrace */
  float tb=base-(L==0?.022:(L==1?.034:.016)),bd=1.,bk=0.,bh=1.,bw=.01,bid=0.,bb=tb;vec2 bi=vec2(0.),inf;
  for(int i=0;i<10;i++){vec4 T=bl(L,i);if(T.y<=0.)break;if(abs(P.x-X(T.x))>T.y*1.4+.001)continue;float d=bldg(P,X(T.x),tb,T.y,T.z,T.w,inf);if(d<bd){bd=d;bi=inf;bk=T.w;bh=T.z;bw=T.y;bid=float(i)+float(L)*13.;}}
  if(L==0){float u=(P.x-GX)/GW,cw=.0075,id=floor(P.x/cw),f=fract(P.x/cw),mb=pow(max(0.,1.-abs(u+.42)/.62),.8)*smoothstep(-1.,-.9,u);   // a roofscape behind them all
    if(mb>0.){float H=.006+.030*mb*(.5+.5*hs(vec2(id,13.))),rf=hs(vec2(id,15.))<.6?cw*.45*(1.-abs(2.*f-1.)):0.;float d=max(tb-H-rf-P.y,P.y-tb-.02);
      if(d<bd){bd=d;bi=vec2(2.*f-1.,tb-H-P.y>0.?1.:0.);bk=3.;bh=H;bw=cw*.5;bid=id;}}}
  if(L==1){float c=(X(-.585)+X(-.415))*.5,hw=c-X(-.585),y=base-P.y;float d=max(abs(P.x-c)-hw,max(.03-y,y-.079-.0022*step(.5,fract((P.x-c)/.0032))));
    if(d<bd){bd=d;bi=vec2((P.x-c)/hw,0.);bk=6.;bh=.045;bw=hw;bid=40.;bb=base-.034;}
    float w;d=spireD(P,w);if(d<bd){bd=d;bi=vec2((P.x-SX)/w,0.);bk=7.;bh=.25;bw=w;bid=41.;bb=GY;}
    d=wallD(P,-.80,-.20,base-.014,.020);if(d<bd){bd=d;bi=vec2(0.);bk=5.;bh=.020;bid=42.;bb=base-.014;}}
  if(L==2){float d=wallD(P,-.99,.45,base,.016);if(d<bd){bd=d;bi=vec2(0.);bk=5.;bh=.016;bid=43.;bb=base;}}
  if(bd>1.5*px)return vec4(0.);
  vec3 c=bShade(P,bi,bk,bb-P.y,bh,bw,bid,bd,L==0?cl*.5:cl);
  float rim=step(bi.x,-.2)*smoothstep(-1.8*px,-.3*px,bd);c=mix(c,vec3(.66,.72,.98),rim*(L==0?.3:.55)*(.6+.9*moonNear(P)));   // the moon catching every left-hand edge
  float hz=(L==0?.38:(L==1?.05:.0))+(L==2?.0:.12)*smoothstep(tb-.03,tb+.004,P.y);   // each layer further into the air, its feet in the haze between the terraces
  return vec4(mix(c,hazeC(P.y),hz),aa(bd));}
float houseH(float id,float u){return (.0045+.013*pow(mass(u),.8)*(.45+.55*hs(vec2(id,3.)))+.004*step(.7,hs(vec2(floor(id/3.),8.)))*mass(u))*smoothstep(-1.,-.93,u);}
float townH(float x,float u,out float f,out float id,out float H,out float rt){ /* the lower town's roofline: gabled, hipped and flat roofs, climbing toward the core */
  float cw=.0058;id=floor(x/cw);f=fract(x/cw);rt=hs(vec2(id,5.));H=houseH(id,u);
  float roof=rt<.5?cw*.5*(1.-abs(2.*f-1.)):(rt<.8?min(1.,(1.-abs(2.*f-1.))*3.)*cw*.24:step(.75,f)*step(f,.92)*cw*.5);
  return H+roof*smoothstep(-1.,-.93,u);}
float treeH(float x,float u){float g=clamp(smoothstep(.15,.3,vn(vec2(x*60.,3.))-.3)+smoothstep(-.9,-1.,u)+smoothstep(.2,.32,u),0.,1.);return .0085*canopy(x,240.,7.)*g*smoothstep(-1.02,-.96,u);}   /* gardens along the rim */
float frontD(vec2 P,float u,float base,float bot){float f,id,H,rt;float th=max(townH(P.x,u,f,id,H,rt),treeH(P.x,u));float d=P.y<base?base-P.y:P.y-bot;d=max(d,(-1.-u)*GW);
  if(th>0.)d=min(d,max(base-th-P.y,P.y-base-.002));return d;}
vec4 greatCol(vec2 P){
  float u=(P.x-GX)/GW,base=GY+gTop(u),cl=glowF(P,u);vec4 o=vec4(0.);
  if(P.y<base+.002&&P.y>GY-.27){o=layerB(P,base,0,cl);o=over(o,layerB(P,base,1,cl));o=over(o,layerB(P,base,2,cl));}
  float d=1.,dfm=-1.,bot=0.;for(int s=0;s<2;s++){vec2 Q=P+vec2(-1.7*px,-.9*px)*float(s);float uq=(Q.x-GX)/GW,bq=GY+GD*prof(uq,-1.,9.);float q=frontD(Q,uq,base,bq);if(s==0){d=q;bot=bq;if(d>2.*px||d<-3.*px)break;}else dfm=q;}
  if(d>2.*px)return o;float cov=aa(d);vec3 c;
  if(P.y>base){float gy=P.y-base;c=rockC(P,u,gy/GD,.07,-1.,9.,(bot-GY)/GD,GD);   // the rock; the city's foundations built into its brow; the garden turf spilling over the rim, vines and roots trailing
    float ms=mass(u),md=(.003+.013*ms)*(.75+.5*vn(vec2(P.x*90.,7.)));
    if(gy<md&&ms>.05){float row=floor(gy/.0021),bx=P.x/.0042+.5*mod(row,2.)+.3*hs(vec2(row,3.)),bxi=floor(bx),bfx=fract(bx),bfy=fract(gy/.0021);   /* coursed masonry, the city's retaining walls, laid in the same stone */
      float sh=hs(vec2(bxi,row)),jn=smoothstep(.0,.07,bfx)*smoothstep(1.,.93,bfx)*smoothstep(.0,.12,bfy)*smoothstep(1.,.85,bfy);
      vec3 sn=normalize(vec3(-.25+.3*(sh-.5),.05,1.));vec3 mc=mix(vec3(.13,.125,.15),vec3(.20,.19,.19),sh)*rig(sn,.0)*(.72+.28*jn);
      mc+=vec3(.42,.20,.07)*cl*cl*.5*smoothstep(md,.0,gy);mc*=.55+.45*smoothstep(.0,.004,gy);   // lamplight from the town above; the shadow under the houses' eaves
      c=mix(c,mc,smoothstep(md,md-.0012,gy+.0015*(vn(vec2(P.x*400.,gy*300.))-.5)));}
    float fr=.0018+.0034*pow(vn(vec2(P.x*120.,2.)),2.)+.0030*pow(canopy(P.x,420.,4.),3.),vine=0.;
    {float vx=P.x*260.,vi=floor(vx),vf=fract(vx),pat=smoothstep(.45,.7,vn(vec2(P.x*40.,5.)));   /* curtains of creeper in patches, and a few long roots hanging well down the cliff */
     if(hs(vec2(vi,11.))>.82-.4*pat){float L=.004+(.008+.018*pat)*hs(vec2(vi,12.));vine=smoothstep(.16,.0,abs(vf-.5-.12*sin(gy*240.+vi)))*smoothstep(L,L*.4,gy)*step(fr*.6,gy);}
     float rx=P.x*110.,ri=floor(rx),rf=fract(rx);if(hs(vec2(ri,21.))>.80){float L=.018+.04*hs(vec2(ri,22.));float rw=.05*(1.-.6*gy/L);vine=max(vine,smoothstep(rw,rw*.3,abs(rf-.5-.14*sin(gy*90.+ri*2.)-.25*gy/L*(hs(vec2(ri,23.))-.5)))*smoothstep(L,L*.6,gy)*.9);}}
    vec3 gc=mix(vec3(.035,.07,.08),vec3(.15,.25,.22),smoothstep(fr,.0,gy)*(.4+.6*vn(vec2(P.x*700.,P.y*900.))));gc+=vec3(.20,.24,.30)*smoothstep(.0010,.0,gy)*.4*(.4+moonNear(P));   // lit along its brow
    vec3 vc=mix(vec3(.04,.075,.08),vec3(.16,.24,.22),smoothstep(.8,.2,vn(vec2(P.x*900.,gy*500.))));
    c=mix(c,gc,smoothstep(fr,fr-.0012,gy));c=mix(c,vc,vine*.85);}
  else{float f,id,H,rt;float th=townH(P.x,u,f,id,H,rt),tH=treeH(P.x,u),y=base-P.y;
    if(tH>th&&y>th-.0004){float tl=smoothstep(.0035,.0,(base-tH)-P.y+.0035);c=mix(vec3(.05,.11,.13),vec3(.22,.36,.34),tl*.8);}   // a garden's trees, moonlit on their crowns
    else if(y>H+.0002&&rt<.8){float rc=hs(vec2(id,21.)),lit=rt<.5?step(f,.5):.55;   // roofs: slate, dusky terracotta, a little copper; the slope toward the moon lit
      vec3 rl=rc<.45?vec3(.36,.38,.60):(rc<.75?vec3(.48,.32,.34):vec3(.28,.50,.50)),rs=rc<.45?vec3(.10,.11,.22):(rc<.75?vec3(.16,.10,.15):vec3(.06,.15,.18));c=mix(rs,rl,lit*.85);}
    else{float side=smoothstep(.17,.12,f)*step(houseH(id-1.,u),H-.0012);c=mix(vec3(.10,.10,.21),vec3(.30,.31,.52),side*.85);   // the walls, the side of each taller house turned to the moon
      c+=vec3(.55,.26,.09)*cl*cl*.35;
      float cc=f<.5?0.:1.,wx=abs(f-(cc<.5?.3:.7)),r=floor((y-.0028)/.0044),fy=fract((y-.0028)/.0044);
      float win=step(hs(vec2(id*2.+cc,r)),.06+.7*cl)*smoothstep(.1,.06,wx)*smoothstep(.36,.2,abs(fy-.5))*step(.0028,y)*step(y,H-.0015);
      c=mix(c,winC(hs(vec2(id,r+7.))),win);}}
  c=mix(c,vec3(.62,.68,.96),cov*clamp(dfm/px+.5,0.,1.)*(.25+.75*moonNear(P)));   /* moonlight on the edges facing it, strongest nearest the moon */
  c=mix(c,vec3(1.,.62,.40),smoothstep(1.8*px,.0,bot-P.y)*step(base+.01,P.y)*exp(-pow((u+.35)/.7,2.))*.45);   /* the warm glow from below on the lowest edges */
  return over(o,vec4(c,cov));}
vec4 puff(vec2 P,float cx,float by,float wd,float A,float fi){ /* soft cloud caught against the crags: the sky's own billowing cloud (density, and light taken a step toward
                                                                  the moon), its tops silvered, its flat base warmed by the glow below, its edges thin enough to see the rock through */
  float x=(P.x-cx)/wd,y=(P.y-by)/A;if(abs(x)>1.25||y<-2.4||y>1.6)return vec4(0.);
  vec2 q=vec2(P.x/(wd*.30)-y*.4,P.y/(A*.9))+fi*7.3;vec2 w=vec2(fbm3(q*.7),fbm3(q*.7+5.2));
  float f=fbm(q+w*1.2),f2=fbm(q+w*1.2+vec2(-.12,-.30));
  float env=pow(max(1.-x*x,0.),.7)*smoothstep(-2.2,-.5,y+.4*sin(x*3.+fi))*smoothstep(1.4,.2,y);
  float d=smoothstep(.52,.82,f+env*.5-.2);if(d<=0.)return vec4(0.);
  float lit=clamp((f-f2)*2.8+.5,0.,1.)*(.55+.45*smoothstep(.6,-1.2,y));
  float mn=moonNear(P);
  vec3 col=mix(vec3(.50,.50,.74),vec3(.95,.95,1.),lit)+vec3(.12,.12,.14)*mn*lit;
  col=mix(col,mix(col,hazeC(P.y)*1.12,.45),smoothstep(.62,.40,P.y)*.0+.35);col=mix(col,vec3(.90,.70,.70),smoothstep(-.3,1.,y)*.5);   /* taking the colour of the air it floats in, its base warmed by the glow below */
  return vec4(col,d*.9*(.6+.4*smoothstep(.5,.85,f+env*.3)));}

// ---------------------------------------------------------------- the archipelago
vec4 isle(vec2 P,int ty,float cx,float cy,float w,float dep,float sd,float haze,float lights){
  /* a smaller island made with the same craft as the great one: faceted hanging rock in the same light, a garden rim, a few buildings lit the same way.
     ty 0 a wooded table with a watchtower and a domed temple, 1 a tooth of rock with a shrine on its tip, 2 twin lobes and a lighthouse, 3 a far city island */
  float u=(P.x-cx)/w;if(abs(u)>1.35||P.y<cy-w*3.4||P.y>cy+dep*1.3+.01)return vec4(0.);
  float bd=1.,bk=0.,bh=1.,bw=1.,bid=sd,bb=cy,d;vec2 bi=vec2(0.),inf;
  if(ty==0){d=bldg(P,cx-.36*w,cy,w*.075,w*.62,0.,inf);if(d<bd){bd=d;bi=inf;bk=0.;bh=w*.62;bw=w*.075;}
    d=bldg(P,cx-.06*w,cy,w*.15,w*.16,2.,inf);if(d<bd){bd=d;bi=inf;bk=2.;bh=w*.16;bw=w*.15;}
    d=bldg(P,cx+.24*w,cy,w*.14,w*.10,4.,inf);if(d<bd){bd=d;bi=inf;bk=4.;bh=w*.10;bw=w*.14;}}
  else if(ty==1){bb=cy-w*2.55;d=bldg(P,cx-w*.16,bb,w*.13,w*.20,1.,inf);if(d<bd){bd=d;bi=inf;bk=1.;bh=w*.20;bw=w*.13;}}
  else if(ty==2){d=bldg(P,cx+.42*w,cy-w*.06,w*.09,w*.5,1.,inf);if(d<bd){bd=d;bi=inf;bk=1.;bh=w*.5;bw=w*.09;bb=cy-w*.06;}
    d=bldg(P,cx-.45*w,cy-w*.06,w*.16,w*.10,4.,inf);if(d<bd){bd=d;bi=inf;bk=4.;bh=w*.10;bw=w*.16;bb=cy-w*.06;}}
  else{for(int i=0;i<4;i++){float fi=float(i),bx=cx+w*(-.3+.2*fi+.05*hs(vec2(fi,sd))),hh=w*(.16+.3*hs(vec2(fi,sd+1.))*(1.-abs(fi-1.5)*.3)),kk=mod(fi*2.,4.);
    d=bldg(P,bx,cy-w*.04,w*.045,hh,kk,inf);if(d<bd){bd=d;bi=inf;bk=kk;bh=hh;bw=w*.045;bid=sd+fi;bb=cy-w*.04;}}}
  // the rock: the island's body, and the tooth rising from it
  float cn=clamp(w*60.,2.5,13.),bot=cy+dep*prof(u,sd,cn),tp=cy-w*(ty==2?.06:.03)*(1.-u*u)+w*.035*(vn(vec2(u*9.,sd))-.5)*smoothstep(.6,1.,abs(u));   /* its brow worn round at the ends */
  float dr=max(max(tp-P.y,P.y-bot),(abs(u)-1.)*w),dt=1.,tl=0.;
  if(ty==1){float nh=w*2.55,t=(cy-P.y)/nh;if(t>-.05&&t<1.){float nw=w*(.28*pow(max(1.-t,0.),.6)+.1)*(1.+.25*(vn(vec2(P.y*240.,sd))-.5)),xc=cx-w*.16*t*t;dt=abs(P.x-xc)-nw;tl=(P.x-xc)/nw;}}
  float tH=(ty==0?w*(.30*step(-.2,u)+.12*step(u,-.2)*step(.45,vn(vec2(u*6.,sd))))*canopy(P.x,150.,sd)*smoothstep(.98,.7,abs(u)):(ty==2?w*.22*canopy(P.x,170.,sd)*smoothstep(.1,.25,u)*smoothstep(.95,.7,u):0.));
  float dg=tH>0.?max(tp-tH-P.y,P.y-tp-.001):1.;   // trees
  float dm=-1.;{vec2 Q=P+vec2(-1.5*px,-.8*px);float uq=(Q.x-cx)/w;dm=max(max(tp-Q.y,Q.y-(cy+dep*prof(uq,sd,cn))),(abs(uq)-1.)*w);}   // the moonlit rim of the rock
  float D=min(min(dr,dt),min(dg,bd));if(D>1.5*px)return vec4(0.);
  vec3 c;
  if(bd<=min(min(dr,dt),dg)+px*.0)c=bShade(P,bi,bk,bb-P.y,bh,bw,bid,bd,lights*.8);
  else if(dg<min(dr,dt))c=mix(vec3(.05,.11,.13),vec3(.24,.38,.35),smoothstep(.003,.0,P.y-(tp-tH))*.8);
  else if(dt<dr){float nh=w*2.55;c=rockC(P,tl*.9,(P.y-(cy-nh))/nh,.001,sd+5.,2.,4.,nh*.8);}   /* the tooth: the same jointed, bedded rock, a Zhangjiajie pillar */
  else{c=rockC(P,u,(P.y-cy)/dep,.08,sd,cn,(bot-cy)/dep,dep);float gy=P.y-tp,fr=.0022+.0015*vn(vec2(P.x*300.,sd));c=mix(c,mix(vec3(.04,.08,.09),vec3(.17,.28,.24),smoothstep(fr,.0,gy)),smoothstep(fr,fr-.0008,gy)*step(-.001,gy));
    {float vx=P.x/(w*.035),vi=floor(vx),vf=fract(vx);if(hs(vec2(vi,sd+11.))>.72){float L=w*(.04+.14*hs(vec2(vi,sd+12.)));c=mix(c,vec3(.05,.09,.09),.8*smoothstep(.2,.0,abs(vf-.5-.12*sin(gy/w*40.+vi)))*smoothstep(L,L*.4,gy)*step(fr*.5,gy));}}   /* creepers hanging from its rim */
    c=mix(c,vec3(.62,.70,.95),step(-.5*px,-dr)*clamp(dm/px+.5,0.,1.)*.55*(.35+.9*moonNear(P)));}
  c=mix(c,hazeC(P.y),haze);
  return vec4(c,aa(D));}
// a hanging cable strung with little warm lights, each with its own glow
vec4 cable4(vec2 P,vec2 a,vec2 b,float sag,float n,float haze){
  if(P.x<min(a.x,b.x)-.01||P.x>max(a.x,b.x)+.01)return vec4(0.);float k=clamp((P.x-a.x)/(b.x-a.x),0.,1.),y=mix(a.y,b.y,k)+sag*4.*k*(1.-k);
  vec4 o=vec4(mix(vec3(.12,.12,.25),hazeC(P.y),haze*.8),aa(abs(P.y-y)-.00028)*.6);float g=0.,cr=0.;
  for(int j=0;j<2;j++){float li=(floor(k*n-.5)+float(j)+.5)/n;if(li<0.||li>1.)continue;float ly=mix(a.y,b.y,li)+sag*4.*li*(1.-li)+.0011;float r=length(P-vec2(mix(a.x,b.x,li),ly));
    float tw=.7+.3*hs(vec2(li*n,3.));g+=tw*exp(-r/.0026);cr=max(cr,tw*smoothstep(.0011,.0004,r));}
  o=over(o,vec4(1.,.66,.36,min(.4*g,1.)*(1.-haze*.4)));o=over(o,vec4(1.,.92,.74,cr*(1.-haze*.3)));
  return o;}
// a waterfall: a moonlit ribbon breaking into strands, glinting, dissolving into a plume of mist
vec4 fall4(vec2 P,float x,float y0,float len,float wd,float haze){ /* a high fall: a moonlit ribbon of strands that spreads and frays as it drops, glinting, and is gone to spray long before the cloud */
  float k=(P.y-y0)/len;if(k<-.01||k>1.25)return vec4(0.);
  float w=wd*(1.2+2.2*k+4.*k*k),dx=P.x-x-wd*3.*k*k,ax=abs(dx)/w;if(ax>3.5)return vec4(0.);
  float str=smoothstep(.35,.8,vn(vec2(dx/(wd*.55),P.y/(len*.10)-k*3.)))*smoothstep(.2,.6,vn(vec2(dx/(wd*1.3)+5.,P.y/(len*.05))));
  float body=smoothstep(1.,.35,ax)*(1.-smoothstep(.25,.85,k))*smoothstep(-.01,.02,k);
  float spray=exp(-ax*ax*.6)*smoothstep(.2,.65,k)*(1.-smoothstep(.7,1.2,k))*smoothstep(.3,.7,fbm3(vec2(dx/(wd*2.),P.y/(len*.06)-k*2.)));
  float glint=pow(vn(vec2(dx/(wd*.4),P.y/(len*.012))),5.)*body;
  vec3 wc=mix(vec3(.66,.72,.92),vec3(.92,.94,1.),str*smoothstep(.6,-1.,dx/w))+vec3(.3)*glint;wc=mix(wc,vec3(.62,.62,.84),haze);
  return vec4(wc,clamp(body*(.2+.7*str)+spray*.16+glint*.4,0.,1.)*smoothstep(HZ+.012,HZ-.006,P.y));}

vec4 scene(vec2 uv,vec2 P){
  GX=asp-.075;SX=GX-.50*GW;   /* the city a little in from the right edge, so more of it shows */
  if(variant<.5||variant>2.5){bool nr=variant>2.5; // the sea of cloud: far rows (the rows in front cover everything below .87) or near rows
    if(nr?uv.y<.68:(uv.y<HZ-.02||uv.y>.87))return vec4(0.);
    return sea(uv,P,nr?4.:0.,nr?6.:3.);}
  vec4 o=vec4(0.);
  if(variant<1.5){ // the archipelago, far to near, strung with cables of lights
    if(uv.y<.50||uv.y>.72)return o;
    for(int i=0;i<4;i++){int ty=3-i;vec4 q=i==0?vec4(.568*asp,.624,.055,.035):i==1?vec4(.47*asp,.628,.017,.026):i==2?vec4(.35*asp,.612,.020,.034):vec4(.15*asp,.585,.044,.072);
      vec3 k=i==0?vec3(21.,.64,.5):i==1?vec3(7.,.48,.6):i==2?vec3(3.,.36,.8):vec3(5.,.22,1.);   // further off, further into the haze
      o=over(o,isle(P,ty,q.x,q.y,q.z,q.w,k.x,k.y,k.z));}
    for(int i=0;i<3;i++){vec4 q=i==0?vec4(.35*asp+.012,.607,.47*asp-.01,.624):i==1?vec4(.15*asp+.036,.580,.35*asp-.008,.606):vec4(.15*asp+.04,.572,GX-.95*GW,GY-.004);
      vec3 k=i==0?vec3(.008,7.,.38):i==1?vec3(.012,9.,.22):vec3(.016,12.,0.);o=over(o,cable4(P,q.xy,q.zw,k.x,k.y,k.z));}
    return over(o,fall4(P,.15*asp+.03,.588,.045,.0006,.3));}
  if(P.x<GX-GW-.05||uv.y>.8)return o;   // the great island city
  vec4 L=greatCol(P);
  L=over(L,fall4(P,X(-.60),GY+.003,.19,.0011,.0));L=over(L,fall4(P,X(.06),GY+.003,.15,.0008,.0));   /* two falls pouring off the rim, breaking into spray long before they reach the cloud */
  L=over(puff(P,X(-.30),GY+GD*.92,.20,.016,4.),L);   /* cloud behind the rock as well as before it: the island stands IN the cloud */
  float glow=.12*exp(-pow((P.x-X(-.45))/.10,2.)-pow((P.y-(GY-.025))/.035,2.))+.10*exp(-pow((P.x-X(-.35))/.17,2.)-pow((P.y-(GY-.008))/.014,2.)); // the city's warm light in the air: round its core, and along the town
  o=vec4(1.,.62,.32,glow*(1.-L.a));o=over(o,L);
  o=over(o,puff(P,X(-.90),GY+GD*.40,.075,.011,1.));o=over(o,puff(P,X(-.10),GY+GD*.70,.11,.013,2.));o=over(o,puff(P,X(.42),GY+GD*.36,.08,.011,3.));
  return o;}

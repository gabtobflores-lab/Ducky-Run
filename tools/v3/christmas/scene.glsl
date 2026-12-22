/* 1.6 Winter Night: the scenery, rendered once. Moonlit alpine peaks far off (variant 0); a snowy village in the valley below them, chalets
   under deep snow with warm windows, a little church, a dark spruce wood behind (variant 1); and close by, soft drifts of snow with a few
   laden spruces at the edges (variant 2). The moon is high on the right, so every snow face that turns right is silvered and the others fall
   into deep blue; the warm light is the village's own. The snow and Santa's team are live (overlay.js) */
vec3 SKYH(float y,float x){return mix(vec3(.25,.28,.50),mix(vec3(.58,.46,.52),vec3(.78,.56,.48),exp(-pow((x-.46)*1.8,2.))),smoothstep(.50,.66,y));}   /* the haze: the sky's own colour there */
float dth(){return (hs(gl_FragCoord.xy*1.37+.5)+hs(gl_FragCoord.xy*.91+17.3)-1.)/255.;}
vec3 snowL(float lit){return mix(mix(vec3(.20,.25,.50),vec3(.40,.46,.72),smoothstep(.0,.45,lit)),vec3(.86,.90,1.),smoothstep(.4,1.,lit));}   /* snow: deep blue in shade, lilac in half light, moon-silver lit */
/* ---------- variant 0: the far peaks ---------- */
float peaks(float x,float f,float sd,out float cx,out float hh){float h=0.;cx=0.;hh=0.;
  for(int k=-2;k<=2;k++){float id=floor(x*f)+float(k);float c=(id+.5+(hs(vec2(id,sd))-.5)*.7)/f,ht=.3+.7*pow(hs(vec2(id,sd+1.)),1.4),sl=f*(1.5+1.1*hs(vec2(id,sd+2.)));
    float a=x-c;float v=ht-abs(a)*sl*(1.+.35*sign(a)*(hs(vec2(id,sd+3.))-.5));v-=.12*ht*smoothstep(.0,.6,abs(a)*sl)*(vn(vec2(a*f*9.,id))-.3);if(v>h){h=v;cx=c;hh=ht;}}
  return h;}
float hf(float x,float y,float cx,float rx,float f,float sumY,float amp,float sd,float detail){   /* the face's height: a tent along the main ridge, ribs and gullies running down it */
  vec2 q=vec2((x-cx)*f*9.*detail,(y-sumY)/amp*2.6);q.x+=.5*(fbm3(vec2(y*30.,sd))-.5);
  return -abs(x-rx)*f*1.6+.16*ridge(q+sd,5);}
vec4 range(vec2 uv,float base,float amp,float f,float sd,float haze,float detail){
  float cx,hh;float x=uv.x;float h=peaks(x,f,sd,cx,hh);
  float jag=(ridge(vec2(x*26.*detail,sd),5)-.55)*.07+(vn(vec2(x*110.*detail,sd))-.5)*.012;
  float top=base-amp*(h+jag*h);float cov=smoothstep(top-px,top+px,uv.y);if(cov<=0.)return vec4(0.);
  float sumY=base-amp*hh;float dep=uv.y-top,dn=clamp((uv.y-sumY)/max(amp*hh,.01),0.,1.);
  float rx=cx+(uv.y-sumY)*(.3*(vn(vec2(uv.y*20.,sd+5.))-.5))+.003*(fbm3(vec2(uv.y*90.,sd))-.5);   /* the main ridge, wandering down from the summit */
  float e=.0012;float gx=(hf(x+e,uv.y,cx,rx,f,sumY,amp,sd,detail)-hf(x-e,uv.y,cx,rx,f,sumY,amp,sd,detail))/(2.*e);
  float gy=(hf(x,uv.y+e,cx,rx,f,sumY,amp,sd,detail)-hf(x,uv.y-e,cx,rx,f,sumY,amp,sd,detail))/(2.*e);
  float lit=clamp(.48-gx*.085+gy*.02,0.,1.);
  float steep=clamp((abs(gx+f*1.6*sign(x-rx)))*.05,0.,1.);
  vec2 q=vec2((x-cx)*f*9.*detail,(uv.y-sumY)/amp*2.6);
  float rock=smoothstep(.56,.78,fbm(q*vec2(1.3,2.4)+sd*1.7)*.75+steep*.5)*smoothstep(.02,.22,dn)*smoothstep(.0,.05,dep);   /* dark rock where the faces steepen, snow on the ribs and the crest */
  float tex=fbm3(q*vec2(3.,7.));
  vec3 sn=snowL(lit*(.88+.12*tex));vec3 rk=mix(vec3(.07,.08,.17),vec3(.30,.30,.42),lit*lit)*(.8+.4*tex);
  vec3 c=mix(sn,rk,rock*.85);
  c+=vec3(.85,.92,1.)*exp(-dep/.0022)*.26*smoothstep(.4,.8,lit);                                         /* the crest catches the moon */
  float mist=smoothstep(.07,.0,base-uv.y);c=mix(c,SKYH(uv.y,x),haze+(1.-haze)*mist*.8);                  /* air, and valley mist at their feet */
  return vec4(c+dth(),cov);}
vec4 peaksL(vec2 uv,vec2 P){vec4 o=range(uv,.62,.10,4.1,7.,.58,1.3);   /* the far range, pale with distance */
  o=over(o,range(uv,.645,.135,2.3,19.,.2,1.));return o;}                 /* the nearer peaks */
/* ---------- the spruce, shared by the wood, the foreground and the Christmas tree ---------- */
/* a spruce built bough by bough: each bough springs from the trunk, reaches out and droops at its tip, its needles ragged and hanging in tufts
   underneath; snow lies in a soft cushion along its upper face, silvered on the side toward the moon; lower boughs overlap the tips of those
   above. Returns straight colour and coverage; sn = how much of it is snow, s = how far out from the trunk (0..1) */
vec4 spruce(vec2 uv,float cx,float ty,float by,float hw,float sd,float n,float snowK,float full,out float sn,out float s){
  sn=0.;s=0.;float x=uv.x-cx,y=uv.y;float H=by-ty;if(y<ty-.01||y>by+H*.08||abs(x)>hw*1.3)return vec4(0.);
  float side=x<0.?-1.:1.;float ax=abs(x);float sp=H/n;float u0=(y-ty)/H;float ph=full>.5?.3:hs(vec2(sd,side+2.));   /* (the great tree's boughs meet across its front) */
  vec4 o=vec4(0.);
  float core=hw*.26*pow(clamp(u0,0.,1.),.9)+.0010;                                                       /* the dark heart of the tree, round its trunk */
  if(ax<core*1.2&&u0>0.&&u0<1.02){float cc=smoothstep(core*1.2,core*.8,ax);o=vec4(vec3(.012,.028,.035)*(.8+.4*fbm3(vec2(x*700.,y*500.))),cc);}
  if(u0<.08&&u0>-.03&&ax<.0016){o=over(o,vec4(vec3(.03,.06,.07),smoothstep(.0016,.0008,ax)));}             /* its leader, at the very top */
  for(int k=-2;k<=1;k++){float fk=floor(u0*n+ph)+float(k);float j=hs(vec2(fk,sd+(full>.5?7.:side*7.)));
    float yb=ty+(fk-ph+.3*(j-.5))*sp;float ub=clamp((yb-ty)/H,0.,1.);if(yb<ty-sp*.5)continue;
    float L=hw*pow(ub+.02,.85)*(.82+.32*hs(vec2(fk,sd+side*3.)))+.0018;if(ax>L*1.08)continue;
    float q=ax/L;float dr=sp*(.45+.45*(1.-full))*(.6+.8*j);
    float yc=yb+dr*pow(q,1.8)-sp*.18*q*(1.-q);                                                            /* the bough's line: out from the trunk, drooping toward its tip */
    float th=(sp*(1.0+.5*full)*(1.-.6*q)+sp*.18)*(1.+.3*(vn(vec2(ax*900.,fk+sd))-.5));
    float top=yc-th*.5,bot=yc+th*.5+sp*.35*q*(vn(vec2(ax*700.,fk*3.+sd))-.35);                            /* needles hanging in tufts underneath */
    float pt=fbm3(vec2(ax*300.+sd,fk*2.3));float shh=sp*.30*snowK*(1.-.55*q)*smoothstep(.3,.6,pt);       /* the snow on it, in clumps */
    float tip=L*(1.+.12*(vn(vec2(y*800.,fk+sd))-.5));
    float cv=smoothstep(top-shh-px,top-shh+px,y)*smoothstep(bot+px,bot-px,y)*smoothstep(tip+px,tip-px,ax);if(cv<=0.)continue;
    float d=(y-top)/th;float lit=smoothstep(-.5,.9,x/max(L,1e-4))*.75+.25*(1.-d);
    vec2 nq=vec2(ax*1100.+y*side*300.,y*1100.-ax*500.);float nd=fbm3(nq*.5+sd+fk);
    vec3 c=mix(vec3(.016,.038,.048),vec3(.05,.105,.115),lit)*(.65+.7*nd)*(1.-.45*smoothstep(.3,1.,d));
    c+=vec3(.12,.18,.28)*smoothstep(.8,1.,q)*lit*.3;                                                     /* a cool rim where the moon catches the tips */
    float sc=smoothstep(.10+.08*nd,.02,d+shh/th*0.)*step(y,top+th*(.08+.10*nd)+shh*.2)*smoothstep(.15,.0,max(0.,-(y-(top-shh)))*0.);
    sc=clamp(smoothstep(top+th*(.12+.1*nd),top+th*.02,y)*smoothstep(.2,.5,pt)*smoothstep(.0,.25,q+.1),0.,1.)*step(.001,snowK);
    vec3 scl=snowL(.38+.6*smoothstep(-.6,.9,x/max(L,1e-4)))*(.92+.12*fbm3(vec2(ax*900.,y*900.)));
    scl*=1.-.25*smoothstep(top-shh,top+th*.15,y);                                                         /* the cushion rounds over into its own shade */
    c=mix(c,scl,sc);sn=max(sn,sc*cv);s=q;
    o=over(o,vec4(c,cv));}
  return o;}
/* ---------- variant 1: the village ---------- */
float hillY(float x){return .628-.010*sin(x*5.+1.)+.007*(vn(vec2(x*14.,3.))-.5);}
vec4 house(vec2 uv,float cx,float by,float w,float hw,float hr,float sd,bool church,inout vec3 glow){
  vec4 o=vec4(0.);float x=uv.x-cx,y=uv.y;float wall=by-hw,sw=w*.5;bool side=hs(vec2(sd,21.))<.4&&!church;
  float ov=sw*(side?1.12:1.32);float ridgeY=wall-hr;
  if(church){float tw=w*.15,tx=-w*.2;float tt=ridgeY-hr*2.1;   /* the church: a tower with a lit clock and a slender spire */
    if(abs(x-tx)<tw&&y>tt&&y<by){float lit=smoothstep(-.3,.6,(x-tx)/tw);vec3 c=mix(vec3(.17,.16,.26),vec3(.36,.36,.50),lit);
      vec2 cq=vec2((x-tx)*asp,y-(tt+hr*.55))/(tw*asp*.55);if(length(cq)<1.){c=mix(vec3(1.,.80,.46),vec3(1.,.92,.68),.5);}
      glow+=vec3(1.,.72,.38)*exp(-dot(cq,cq)*.4)*.25;
      if(abs(x-tx)<tw*.3&&abs(y-(tt+hr*1.35))<hr*.3){c=vec3(1.,.66,.3);glow+=vec3(1.,.6,.25)*.05;}
      o=vec4(c,1.);}
    float sh=hr*2.3;if(y<tt+.001&&y>tt-sh){float hwid=tw*1.12*pow((y-(tt-sh))/sh,1.15);if(abs(x-tx)<hwid){float lit=smoothstep(-.2,.2,(x-tx)/max(hwid,1e-4));o=vec4(mix(vec3(.16,.20,.40),vec3(.70,.76,.95),lit),1.);}}
    if(abs(x-tx)<.0007&&y<tt-sh&&y>tt-sh-hr*.4)o=vec4(.8,.7,.4,1.);}
  if(abs(x)<sw&&y>wall-.001&&y<by){   /* the walls: dark larch in the moon's shadow, a cooler sheen on the side toward it */
    vec3 c=mix(vec3(.13,.09,.09),vec3(.24,.19,.24),smoothstep(-.3,1.,x/sw));c*=.82+.36*fbm3(vec2(x*300.,y*900.+sd));
    if(!side)c=mix(c,c*.8,step(.5,fract(y*1400.+sd))*.3);
    float fl=church?1.:(hs(vec2(sd,3.))<.55?1.:2.);
    for(int r=0;r<2;r++){float fr=float(r);if(fr>=fl)break;float wy=by-hw*(fl>1.5?.30+.40*fr:.42);
      float nw=church?3.:floor(1.+3.*hs(vec2(sd,fr+5.)));float ws=w/(nw+1.);
      for(int i=0;i<3;i++){float fi=float(i);if(fi>=nw)break;float wx=-sw+ws*(fi+1.);float on=step(.2,hs(vec2(sd+fi,fr+9.)));float tint=hs(vec2(sd+fi,fr+15.));
        vec2 q=vec2(x-wx,y-wy);vec2 hw2=vec2(ws*.2,hw*(church?.20:.13));
        vec3 lc=mix(vec3(1.,.58,.24),vec3(1.,.80,.50),tint);
        if(abs(q.x)<hw2.x&&abs(q.y)<hw2.y){vec3 wc=mix(vec3(.05,.05,.1),mix(lc,lc*vec3(1.,1.1,1.2)+.1,smoothstep(hw2.y,-hw2.y,q.y)),on);
          float bar=on*(1.-step(hw2.x*.14,abs(q.x)))+on*(1.-step(hw2.y*.12,abs(q.y)));wc=mix(wc,vec3(.25,.13,.06),clamp(bar,0.,1.)*.75);
          c=wc;}
        vec2 gq=q/vec2(ws*.75,hw*.55);glow+=on*lc*exp(-dot(gq,gq))*.20;
        if(on>0.&&q.y>hw2.y&&q.y<hw2.y*2.2&&abs(q.x)<hw2.x*1.4)c=mix(c,snowL(.5)+lc*.25,.85);}}   /* a little drift of snow on the sill */
    float ev=smoothstep(wall+hw*.22,wall,y);c*=1.-.55*ev;
    o=over(o,vec4(c,1.));}
  if(!side){float ry=ridgeY+(abs(x)/ov)*hr;   /* a gable facing us: a broad, low chalet roof under a thick quilt of snow */
    float th=hr*.34+.0003*sin(x*700.+sd);float eave=wall+hw*.04;
    if(abs(x)<ov&&y>ry-th&&y<eave){float lit=smoothstep(-.15,.35,x/ov);float u=clamp((y-(ry-th))/(eave-(ry-th)),0.,1.);
      vec3 c=snowL(.25+.65*lit)*(1.-.12*u);c+=vec3(.9,.95,1.)*exp(-(y-(ry-th))/.0012)*.22*lit;c=mix(c,vec3(.10,.07,.08),smoothstep(.72,.96,u)*smoothstep(.6,1.,abs(x)/ov)*.0);
      float bd=step(ry,y)*smoothstep(.0,.0014,eave-y)*step(abs(x)/ov,.98);c=mix(c,vec3(.18,.11,.09),step(eave-.0016,y)*.9);
      o=over(o,vec4(c,smoothstep(ry-th-px,ry-th+px,y)));}}
  else{float rt=ridgeY+hr*.25;float eave=wall+hw*.04;   /* a long roof seen side on: its snowy plane tipped toward us */
    if(abs(x)<ov&&y>rt&&y<eave){float u=(y-rt)/(eave-rt);float lit=.55+.25*smoothstep(-.6,1.,x/ov);vec3 c=snowL(lit*(1.-.15*u));c+=vec3(.9,.95,1.)*exp(-(y-rt)/.0012)*.2;
      float edge=smoothstep(ov,ov*.94,abs(x));o=over(o,vec4(c,edge*smoothstep(rt-px,rt+px,y)));}}
  float hc=hs(vec2(sd,11.));if(hc>.4&&!church){float chx=sw*(.5-hc);float rr=side?ridgeY+hr*.25:ridgeY+(abs(chx)/ov)*hr;   /* a chimney */
    if(abs(x-chx)<w*.045&&y<rr+.002&&y>rr-hr*.55){vec3 c=vec3(.17,.12,.13);if(y<rr-hr*.42)c=snowL(.7);o=over(o,vec4(c,1.));}}
  return o;}
vec4 village(vec2 uv,vec2 P){
  vec4 o=vec4(0.);float x=uv.x;float hy=hillY(x);
  { float sn,s;vec4 acc=vec4(0.);   /* the spruce wood on the slope behind the village: rows of small snowy spruces, dark and close */
    float wt=hy-.018-.016*conifer(x,70.,3.)-.006*vn(vec2(x*40.,2.));float cov=smoothstep(wt-px,wt+px,uv.y);
    if(cov>0.){float d=uv.y-wt;float n=fbm3(vec2(x*160.,uv.y*120.));float tip=conifer(x,70.,3.);
      vec3 c=mix(vec3(.04,.065,.13),vec3(.09,.12,.22),smoothstep(.35,.7,n));
      float snw=smoothstep(.5,.75,fbm3(vec2(x*420.,uv.y*300.)))*.8+smoothstep(.006,.0,d)*.25;c=mix(c,snowL(.5+.3*smoothstep(.4,.6,vn(vec2(x*200.,1.)))),clamp(snw,0.,1.)*.55);
      c=mix(c,SKYH(uv.y,x),.30-.2*smoothstep(.0,.03,d));acc=vec4(c,cov);}
    o=acc;}
  { float cov=smoothstep(hy-px,hy+px,uv.y);if(cov>0.){float d=uv.y-hy;   /* the snowfield the village stands on, with the valley's warm glow on it */
      vec3 c=snowL(.40+.14*fbm3(vec2(x*12.,uv.y*70.)))*(1.-.12*smoothstep(.0,.1,d));
      c+=vec3(.55,.33,.18)*.22*exp(-pow((x-.46)*2.2,2.))*smoothstep(.0,.03,d);
      o=over(o,vec4(c,cov));}}
  vec3 gl=vec3(0.);
  for(int r=0;r<3;r++){float fr=float(r);float cw=.074+fr*.030;   /* rows of chalets, the nearer the larger, a spruce or two between them */
    float sx=x+fr*.37;float id=floor(sx/cw);
    for(int k=-1;k<=1;k++){float ii=id+float(k);float sd=ii*7.13+fr*31.7;float pick=hs(vec2(sd,1.));
      float cx=(ii+.5+(hs(vec2(sd,2.))-.5)*.4)*cw-fr*.37;float by=hillY(cx)+.010+fr*.026+.007*(hs(vec2(sd,6.))-.5);
      if(cx<.06||cx>.98||(r==2&&abs(cx-.44)<.13)){continue;}                                /* the village thins at its edges, and leaves the lane in front clear */
      if(pick<.24){float sn2,s2;vec4 tr=spruce(uv,cx,by-cw*(.72+.35*hs(vec2(sd,8.))),by+.002,cw*.24,sd,7.,1.,0.,sn2,s2);if(tr.a>0.){tr.rgb=mix(tr.rgb,SKYH(uv.y,x),.16-fr*.03);o=over(o,tr);}continue;}
      float w=cw*(.56+.22*hs(vec2(sd,3.)));float hw=w*(.24+.09*hs(vec2(sd,4.)));float hr=w*(.17+.06*hs(vec2(sd,5.)));
      bool church=(r==1&&abs(cx-.33)<cw*.5);if(church){w*=1.2;hw*=1.2;}
      vec4 h=house(uv,cx,by,w,hw,hr,sd,church,gl);
      if(h.a>0.){h.rgb=mix(h.rgb,SKYH(uv.y,x),.16-fr*.035);o=over(o,h);}
      float d=uv.y-by;if(d>-.002&&d<.03&&abs(x-cx)<w*1.5){gl+=vec3(1.,.58,.26)*.16*exp(-max(d,0.)/.007)*exp(-pow((x-cx)/(w*.65),2.));}}   /* lamplight spilling on the snow in front */
  }
  float ga=clamp(dot(gl,vec3(.33))*1.4,0.,1.);
  o.rgb+=gl*o.a;o=over(vec4(vec3(1.,.62,.32),ga*.35*(1.-o.a)),o);                            /* the windows' glow hangs in the air round the houses too */
  return vec4(o.rgb+dth(),o.a);}
/* ---------- variant 2: the foreground ---------- */
float groundY(float x){return .772+.016*smoothstep(.5,.0,abs(x-.47))-.034*smoothstep(.28,-.05,x)-.018*smoothstep(.74,1.05,x)+.005*(vn(vec2(x*9.,5.))-.5);}
vec4 fore(vec2 uv,vec2 P){
  vec4 o=vec4(0.);float x=uv.x;float gy=groundY(x);vec3 tg=vec3(0.);float sn,s;
  o=over(o,spruce(uv,-.02,.60,gy+.02,.075,17.,11.,1.,.55,sn,s));o=over(o,spruce(uv,.085,.665,gy+.014,.050,3.,10.,1.,.55,sn,s));   /* a few snow-laden spruces at the edges, framing the valley */
  o=over(o,spruce(uv,1.01,.615,gy+.02,.070,23.,11.,1.,.55,sn,s));o=over(o,spruce(uv,.925,.69,gy+.012,.042,29.,9.,1.,.55,sn,s));
  { float cov=smoothstep(gy-px,gy+px,uv.y);if(cov>0.){float d=uv.y-gy;   /* the snow: soft wind-shaped drifts, silvered on their crests, blue in the hollows, warm round the tree */
      float k=x*2.6+.4*fbm3(vec2(x*3.,d*8.));float dr=fbm3(vec2(k*1.2,d*7.)),dr2=fbm3(vec2(k*1.2,d*7.-.25));float sl=clamp((dr-dr2)*3.+.5,0.,1.);
      float lit=.50+.30*sl-.16*smoothstep(.0,.22,d)+.08*smoothstep(.06,.0,d);
      vec3 c=snowL(lit);
      for(int i=0;i<3;i++){float fi=float(i);float sx=-.02+fi*.10-d*.8;c=mix(c,c*vec3(.62,.68,.9),.45*exp(-pow((x-sx)/(.04+d*.3),2.))*smoothstep(.0,.02,d));}
      c+=vec3(.55,.34,.2)*.10*exp(-pow((x-.46)*2.,2.))*exp(-d/.05);
      c+=vec3(.9,.95,1.)*exp(-d/.0018)*.16;
      {float px2=.44+.10*sin(d*16.+.6)*smoothstep(.0,.1,d)-d*.35,pw=.020+d*.42;float pa=exp(-pow((x-px2)/pw,2.));c=mix(c,c*vec3(.86,.84,.97),pa*.55);c+=vec3(1.,.60,.30)*pa*.10*exp(-d/.09);}   /* a trodden path winding down from the lit village */
      float gl=step(.9965,hs(floor(uv*vec2(900.,1900.))))*smoothstep(.0,.01,d);c+=vec3(.85,.9,1.)*gl*.55;   /* a few crystals glinting in the snow */
      o=over(o,vec4(c,cov));}}
  return vec4(o.rgb+dth(),o.a);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5) return peaksL(uv,P);
  if(variant<1.5) return village(uv,P);
  return fore(uv,P);}

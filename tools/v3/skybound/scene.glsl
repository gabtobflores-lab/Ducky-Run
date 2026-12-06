/* 1.2 Skybound's scenery, rendered once on the phone: the twilight sky-city.
   v0: the sea of cloud, irregular billow masses at many scales, baked wide so it can drift (its moon path and the city's warm glow are live).
   v1: the archipelago: a far giant island city, twin islands, a rock-tooth shrine and a wooded table island, strung with cables of tiny lights.
   v2: the great island city, cropped by the right edge: an inverted mountain beneath (tiers, moonlit facets, hanging spires, roots, the amber
       glow of the cloud below on its lowest crags) and a two-layer skyline (terraces, domes, pinnacles, arched bridges, a slender spire) alive
       with windows clustered along its terraces and streets. Straight colour + alpha. */
const float HZ=.655;
float aa(float d){return clamp(.5-d/px,0.,1.);}
float tri(float u,float c,float w){return max(0.,1.-abs(u-c)/w);}
// ---------------------------------------------------------------- shared shapes
float spire(float px_,float py,float x,float base,float H,float w0){ // a slender spire with two setbacks and galleries, ending in a needle
  float t=(base-py)/H;if(t<0.||t>1.)return 1.;
  float wd=t<.38?w0:(t<.66?w0*.72:(t<.88?w0*.48:w0*.48*(1.-(t-.88)/.12)+.00025));
  wd*=1.+.6*exp(-pow((t-.38)/.008,2.))+.6*exp(-pow((t-.66)/.007,2.));
  return abs(px_-x)-wd;}
float pinn(float px_,float py,float x,float base,float H,float w0){float t=(base-py)/H;if(t<0.||t>1.)return 1.;
  return abs(px_-x)-(w0*(t<.65?1.:1.-(t-.65)/.35)+.00025);}
float bridge(vec2 P,float xa,float xb,float yd,float th,float spring){
  if(P.x<xa||P.x>xb)return 1.;float m=(xa+xb)*.5,h=(xb-xa)*.5;float k=(P.x-m)/h;
  float yb=yd+th+spring*k*k;return max(yd-P.y,P.y-yb);}
float dome(vec2 P,float x,float base,float r){vec2 d=vec2(P.x-x,(P.y-base)*1.15);if(P.y>base)return 1.;return length(d)-r;}

// ---------------------------------------------------------------- the great island city
float GX=.43,SX=.32;const float GY=.505,GW=.22,GD=.17; /* GX, SX are set from the screen's aspect: the city stays cropped by the right edge on any screen */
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
  m+=.07*pow(e,.4)*(ridge(vec2(u*15.,2.),5)-.5)+.035*pow(e,.4)*(ridge(vec2(u*41.,5.),3)-.5);
  float q=m*9.;m=mix(m,(floor(q)+smoothstep(.12,.45,fract(q)))/9.,.38);
  return max(m,0.)*pow(min(e*7.,1.),.6);}
float gTop(float u){return -.008*pow(max(1.-u*u,0.),1.2)-.004*fbm3(vec2(u*9.,4.))+.010*smoothstep(-.80,-1.,u)+.006*floor(smoothstep(-.82,-1.,u)*3.)/3.;}
float cityMass(float u){return pow(max(0.,1.-abs(u+.42)/.62),1.05)*step(-.95,u);}
float cityH(float px_,float u){ // the height of the town's roofline at x (terraces, flat roofs with turrets, gables, domes)
  float cw=GW*.034;float id=floor(px_/cw),f=fract(px_/cw);float mas=cityMass(u);if(mas<.01)return 0.;
  float H=GW*(.02+.24*floor(mas*5.+.7*hs(vec2(id,3.)))/5.);float rt=hs(vec2(id,5.));
  float roof=rt<.42?(step(.84,f)+step(f,.16))*GW*.008:(rt<.78?cw*.55*(1.-abs(2.*f-1.)):cw*.5*sqrt(max(0.,1.-pow(2.*f-1.,2.))));
  return H+roof;}
float backD(vec2 P){ // a second, taller layer of the city behind the first, a little lighter in the air
  float u=(P.x-GX)/GW;if(u<-.95||u>.15)return 1.;float base=GY-.004;
  float cw=GW*.05;float id=floor(P.x/cw+7.),f=fract(P.x/cw+7.);float mas=pow(max(0.,1.-abs(u+.40)/.55),.9);
  float H=GW*(.08+.30*floor(mas*4.+.8*hs(vec2(id,13.)))/4.)*step(.02,mas);float rt=hs(vec2(id,15.));
  float roof=rt<.5?cw*.6*(1.-abs(2.*f-1.)):(rt<.75?cw*.5*sqrt(max(0.,1.-pow(2.*f-1.,2.))):0.);
  float d=max(base-H-roof-P.y,P.y-base);
  d=min(d,pinn(P.x,P.y,GX-.56*GW,base,.16,.0030));d=min(d,pinn(P.x,P.y,GX-.30*GW,base,.15,.0028));d=min(d,pinn(P.x,P.y,GX-.80*GW,base,.10,.0026));
  d=min(d,dome(P,GX-.47*GW,base-GW*.30,.013));
  return d;}
float great(vec2 P){
  float u=(P.x-GX)/GW;if(u<-1.05||P.y<GY-.30||P.y>.78)return 1.;
  float base=GY+gTop(u);
  float d=P.y<base?base-P.y:P.y-(GY+GD*gProf(u)); /* the underside's profile is only needed below the plateau */d=max(d,(-1.-u)*GW);
  float ch=cityH(P.x,u);if(ch>0.)d=min(d,max(base-ch-P.y,P.y-base-.002));
  d=min(d,spire(P.x,P.y,SX,base,.27,.0062));
  float x1=GX-.86*GW,x2=GX-.72*GW,x3=GX-.62*GW,x4=GX-.36*GW,x5=GX-.24*GW,x6=GX-.10*GW;
  d=min(d,pinn(P.x,P.y,x1,base,.05,.0024));d=min(d,pinn(P.x,P.y,x2,base,.085,.0030));d=min(d,pinn(P.x,P.y,x3,base,.115,.0034));
  d=min(d,pinn(P.x,P.y,x4,base,.125,.0034));d=min(d,pinn(P.x,P.y,x5,base,.090,.0030));d=min(d,pinn(P.x,P.y,x6,base,.06,.0026));
  d=min(d,dome(P,GX-.42*GW,base-GW*.20,.011));d=min(d,dome(P,GX-.66*GW,base-GW*.14,.008));d=min(d,dome(P,GX-.17*GW,base-GW*.11,.007));
  d=min(d,bridge(P,x3,SX,base-.075,.0021,.008));d=min(d,bridge(P,SX,x4,base-.095,.0021,.009));d=min(d,bridge(P,x1,x2,base-.032,.0018,.004));
  d=min(d,bridge(P,x5,x6,base-.04,.0018,.005));
  // root tendrils hanging from the rock
  if(P.y>GY)for(int k=0;k<9;k++){float fk=float(k);float ru=-.95+1.2*hs(vec2(fk,41.));float rx=GX+ru*GW;if(abs(P.x-rx)>.006)continue;float ry=GY+GD*gProf(ru)-.004;float L=.018+.035*hs(vec2(fk,42.));
    float t=(P.y-ry)/L;if(t>0.&&t<1.){float x=rx+.0035*sin(t*5.+fk)*t;d=min(d,abs(P.x-x)-(.0009*(1.-t)+.00018));}}
  return d;
}
vec4 greatCol(vec2 P,out float lightAmt){
  lightAmt=0.;float d=great(P);float db=backD(P);float cov=max(aa(d),aa(db));if(cov<=0.)return vec4(0.);
  if(d>0.){ // only the back layer here: a lighter silhouette with sparse windows and a moonlit edge
    vec3 bc=vec3(.21,.24,.42);vec2 wq=P/vec2(.0021,.0026);vec2 wc=floor(wq),wf=fract(wq);
    float w=step(.93,hs(wc+4.))*step(.25,wf.x)*step(wf.x,.75)*step(.2,wf.y)*step(wf.y,.7)*step(db,-.0008);
    bc=mix(bc,vec3(1.,.72,.40)*.85,w);float dm=db<-3.*px?-1.:backD(P+vec2(-1.6*px,-.8*px));bc=mix(bc,vec3(.55,.62,.88),clamp(dm/px+.5,0.,1.)*.6);
    return vec4(bc,aa(db));}
  float u=(P.x-GX)/GW;float base=GY+gTop(u);
  vec3 c=vec3(.075,.085,.19);
  if(P.y>base){ // the rock, still the darkest thing in the frame, but modelled:
    float und=smoothstep(GY+.005,GY+.16,P.y);
    // layered tiers of rock, each a slightly different value, their edges broken by noise
    float tq=(P.y-GY)/GD*4.2+.8*fbm3(vec2(u*3.,7.));float tier=floor(tq),tf=fract(tq);
    c*=.92+.16*hs(vec2(tier,3.));c=mix(c,c*.72,smoothstep(.0,.12,tf)*smoothstep(.35,.12,tf)*.6); // a shadowed seam under each tier's lip
    // vertical facets: those turned toward the moon (up-left) catch a cool light, the others fall away
    vec2 fq=vec2(u*3.2+.9*fbm3(vec2(P.y*9.,2.)),P.y*5.+tier*.37);vec2 fa=fq*vec2(1.,.6),fb=(fq+vec2(.03,0.))*vec2(1.,.6);float f0=vn(fa)*.67+vn(fa*2.03)*.33,f1=vn(fb)*.67+vn(fb*2.03)*.33;
    float face=clamp((f0-f1)*14.,-1.,1.);c=mix(c,vec3(.22,.26,.44),max(face,0.)*.30*(1.-.4*und));c*=1.-.12*max(-face,0.);
    // the amber glow of the lit cloud beneath the city reaches the lowest crags
    float warm=exp(-pow((u+.35)/.62,2.));c=mix(c,vec3(.50,.28,.24),pow(und,2.2)*warm*.70);
    c=mix(c,vec3(.20,.22,.38),und*(1.-warm)*.30);
  }
  // windows: varied in size and warmth, strung along the terraces' floors and streets, densest in the core, with dark gaps between
  float ch=cityH(P.x,u);float mas=cityMass(u);
  float inTown=step(base-ch+.002,P.y)*step(P.y,base+.001);
  float onRock=step(base,P.y)*step(P.y,base+.014)*exp(-pow((u+.4)/.5,2.));
  float fl=floor((base-P.y)/.0042);float fy=fract((base-P.y)/.0042); // floors
  float street=inTown+onRock>0.?smoothstep(.35,.62,vn(vec2(P.x*160.,fl*.7)))*smoothstep(.25,.6,vn(vec2(P.x*45.,fl*.21+3.))):0.; // runs of lit windows, dark gaps between
  float cx=floor(P.x/.0026+fl*.37);float wx=fract(P.x/.0026+fl*.37);
  float wr=hs(vec2(cx,fl));float ww=.25+.35*hs(vec2(cx,fl+5.)),wh=.30+.25*hs(vec2(cx,fl+9.));
  float dens=(pow(mas,1.2)*inTown*street+.35*onRock*street);
  float on=step(1.-dens*.95,wr);
  float wshape=smoothstep(ww+.12,ww,abs(wx-.5)*2.)*smoothstep(wh+.15,wh,abs(fy-.45)*2.);
  float win=on*wshape*step(d,-.0007)*(.55+.45*hs(vec2(cx,fl+2.)));
  vec3 wcol=mix(vec3(1.,.58,.24),vec3(1.,.88,.58),hs(vec2(cx,fl+7.)));
  float sw=step(abs(P.x-SX),.0016)*step(.93,hs(floor(vec2(0.,P.y/.0045))+3.))*step(base-.24,P.y)*step(P.y,base)*step(d,-.0005);
  // a soft glow where the windows are densest
  float glow=smoothstep(.0,.5,mas)*smoothstep(.3,.7,vn(vec2(P.x*45.,P.y*30.)))*step(P.y,base+.008);
  c=mix(c,vec3(.42,.24,.12),glow*.22*inTown);
  // a lighter veil of air over the city's top band, so obstacles crossing it still read
  c=mix(c,vec3(.30,.36,.60),.20*smoothstep(base-.004,base-.03,P.y));
  c=mix(c,wcol,max(win,sw));lightAmt=max(win,sw);
  // moonlight: a cool rim on the edges facing the moon, up and to the left
  float dm=d<-3.*px?-1.:great(P+vec2(-1.7*px,-.9*px)); /* only near an edge can the rims show */float rim=cov*clamp(dm/px+.5,0.,1.);
  c=mix(c,vec3(.62,.70,.94),rim*.5);
  // the warm cloud glow catching the undersides' lowest edges from below
  float db2=d<-3.*px?-1.:great(P+vec2(0.,1.6*px));float rimB=cov*clamp(db2/px+.5,0.,1.)*step(base+.01,P.y)*exp(-pow((u+.35)/.7,2.));
  c=mix(c,vec3(1.,.62,.40),rimB*.55);
  return vec4(c,cov);
}

// ---------------------------------------------------------------- the archipelago
float uProf(float u,float sd){float e=max(1.-abs(u),0.);float m=.25*pow(e,.5);
  for(int k=0;k<3;k++){float fk=float(k);float c0=-.5+.5*fk+.25*(hs(vec2(fk,sd))-.5);m=max(m,(.55+.45*hs(vec2(fk,sd+1.)))*pow(tri(u,c0,.30+.15*hs(vec2(fk,sd+2.))),1.2));}
  float nc=.6*(hs(vec2(sd,9.))-.5);m=max(m,1.15*pow(tri(u,nc,.10),1.7));
  m+=.07*pow(e,.4)*(ridge(vec2(u*12.,sd),4)-.5);return max(m,0.)*pow(min(e*6.,1.),.6);}
float chainD(vec2 P,int ty,float cx,float cy,float w,float dep,float sd){
  float u=(P.x-cx)/w;if(abs(u)>1.6||P.y<cy-w*3.6||P.y>cy+dep*1.3+.01)return 1.;float top,d;
  if(ty==0){ // a wooded table with a slim watchtower and a domed hall
    top=cy-w*.03*(1.-u*u)-w*.15*canopy(P.x/w+sd,2.4,sd)*smoothstep(1.,.75,abs(u))*step(.1,u);
    d=max(max(top-P.y,P.y-(cy+dep*uProf(u,sd))),(abs(u)-1.)*w);
    d=min(d,pinn(P.x,P.y,cx-.35*w,cy,w*1.0,w*.035));d=min(d,dome(P,cx-.12*w,cy-w*.04,w*.12));d=min(d,max(max(cy-w*.10-P.y,P.y-cy),abs(P.x-cx+.18*w)-w*.22));
  } else if(ty==1){ // a tall tooth of rock with a shrine on its tip
    top=cy-w*.10*(1.-u*u);d=max(max(top-P.y,P.y-(cy+dep*uProf(u,sd)*.8)),(abs(u)-1.)*w);
    float nh=w*2.8,t=(cy-P.y)/nh;if(t>0.&&t<1.){float nw=w*(.26*pow(1.-t,.5)+.07)*(1.+.3*(vn(vec2(P.y*260.,sd))-.5));d=min(d,abs(P.x-cx+w*.22*t*t)-nw);}
    d=min(d,pinn(P.x,P.y,cx-w*.22,cy-nh+w*.02,w*.45,w*.035));
  } else if(ty==2){ // twin lobes under one roofline, a bridge between
    float a=pow(tri(u,-.45,.55),.7),b=pow(tri(u,.45,.55),.7);top=cy-w*.06*max(a,b)-w*.12*step(abs(u+.45),.3);
    float pr=max(uProf((u+.45)/.55,sd)*.55*step(u,0.),uProf((u-.45)/.55,sd+3.)*.75*step(0.,u));
    d=max(max(top-P.y,P.y-(cy+dep*pr)),(abs(u)-1.)*w);d=max(d,-max(abs(u)-.1,P.y-top-w*.05)*w);
    d=min(d,pinn(P.x,P.y,cx+.45*w,cy-w*.06,w*.6,w*.04));
  } else { // a giant, far off: a whole city island, its towers tiny with distance, its underside an inverted range
    top=cy-w*.04*(1.-u*u)-w*.10*floor(pow(max(0.,1.-abs(u+.1)/.7),1.2)*3.+.6*hs(vec2(floor(P.x/(w*.06)),sd)))/3.;
    d=max(max(top-P.y,P.y-(cy+dep*uProf(u,sd))),(abs(u)-1.)*w);
    d=min(d,pinn(P.x,P.y,cx-.1*w,cy-w*.04,w*.55,w*.014));d=min(d,pinn(P.x,P.y,cx-.32*w,cy-w*.04,w*.32,w*.012));d=min(d,pinn(P.x,P.y,cx+.18*w,cy-w*.04,w*.36,w*.012));
    d=min(d,dome(P,cx+.02*w,cy-w*.12,w*.06));
  }
  return d;
}
vec4 chainCol(vec2 P,int ty,float cx,float cy,float w,float dep,float sd,float haze,float lights){
  float d=chainD(P,ty,cx,cy,w,dep,sd);float cov=aa(d);if(cov<=0.)return vec4(0.);
  vec3 c=mix(vec3(.11,.12,.25),vec3(.42,.46,.70),haze);
  float und=smoothstep(cy,cy+dep*.8,P.y);c=mix(c,c+vec3(.06,.05,.09),und);
  float dm=d<-3.*px?-1.:chainD(P+vec2(-1.5*px,-.8*px),ty,cx,cy,w,dep,sd);float rim=cov*clamp(dm/px+.5,0.,1.);
  c=mix(c,vec3(.62,.70,.93),rim*(.65-.45*haze));
  vec2 wq=P/vec2(.0017,.0022);vec2 wc=floor(wq),wf=fract(wq);
  float band=step(cy-w*.13,P.y)*step(P.y,cy+.002);
  float win=step(1.-.42*lights*band*smoothstep(.3,.6,vn(vec2(P.x*150.,floor(P.y/.0022)))),hs(wc+sd))*step(.25,wf.x)*step(wf.x,.75)*step(.2,wf.y)*step(wf.y,.7)*step(d,-.0006);
  c=mix(c,mix(vec3(1.,.70,.36),vec3(1.,.86,.56),hs(wc+2.)),win*(1.-haze*.5));
  return vec4(c,cov);
}
float bil(float x,float s,float sd){float h=0.;for(int k=-1;k<=1;k++){float id=floor(x/s)+float(k);float cx=(id+.5+(hs(vec2(id,sd))-.5)*.5)*s,r=s*(.5+.45*hs(vec2(id,sd+1.)));float u=(x-cx)/r;h=max(h,sqrt(max(0.,1.-u*u))*(.25+.75*hs(vec2(id,sd+2.))));}
  float s2=s*.37,h2=0.;for(int k=-1;k<=1;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,sd+5.))-.5)*.6)*s2,r=s2*(.6+.4*hs(vec2(id,sd+6.)));float u=(x-cx)/r;h2=max(h2,sqrt(max(0.,1.-u*u))*hs(vec2(id,sd+7.)));}
  return h*.8+h2*.28;}
// the sea of cloud as irregular billow masses at many scales, overlapping in depth; a few big rolling heads in front
vec3 seaBase(vec2 uv){float k=(uv.y-HZ)/(1.-HZ);
  vec3 b=mix(vec3(.88,.70,.72),vec3(.52,.53,.77),smoothstep(.0,.28,k));return mix(b,vec3(.43,.47,.72),smoothstep(.45,1.,k));}
vec4 cloudMasses(vec2 uv,vec2 P,vec3 base,float mpath,float warm){
  /* front to back: the nearest row whose billows reach this point decides it. Each billow is a rounded, cauliflowered lump whose body and sides
     thin softly, letting the clouds behind show through (and finally the shadowed deep of the sea), so lumps never form columns or walls */
  vec3 deep=base*vec3(.80,.82,.94);vec3 acc=vec3(0.);float rem=1.,any=0.;
  for(int jj=0;jj<10;jj++){int j=9-jj;float fj=float(j),t=fj/9.;
    float y0=HZ+.003+(1.-HZ)*pow(t,1.45)*1.08;float s=mix(.007,.15,pow(t,1.3));
    if(uv.y<y0-s*1.5)continue; // this row's crests cannot reach up to here
    float cwid=s*3.4;float xo=P.x+fj*.713;float id0=floor(xo/cwid);
    float top=1e9,A=s*.55,mx=0.,tsm=1e9;
    for(int k=-1;k<=1;k++){float id=id0+float(k);float h1=hs(vec2(id,fj)),h2=hs(vec2(id,fj+3.)),h3=hs(vec2(id,fj+7.));
      if(h1<.18)continue; // a gap in the sea: the deeper cloud shows through
      float m=(id+.5+(h2-.5)*.6)*cwid,mw=cwid*(.45+.55*h3);float e=1.-pow((xo-m)/mw,2.);if(e<=0.)continue;
      float a=s*(.30+.45*h1)*(j>7?1.3:1.);float dy=s*.7*(h2-.5);
      float dv=a*.9*pow(1.-e,2.); // a rounded dome of smaller billows whose sides dive away under its neighbours: no flat tops, no walls
      if(y0+dy-a*e*1.06+dv<=uv.y)top=min(top,y0+dy-a*e*(.40+.60*bil(xo+id*.13,s*(.55+.4*h3),fj+id))+dv); /* the billows only where they could reach this point */
      mx=max(mx,e);tsm=min(tsm,y0+dy-a*e*.75+a*.9*pow(1.-e,2.));} // all continuous across neighbouring lumps: no seams where one lump meets the next
    if(top>1e8||uv.y<top)continue;any=1.;
    float dd=uv.y-top,ds=max(uv.y-min(tsm,uv.y),0.); // ds: depth below the lump's smooth dome, so its body shades smoothly
    float lump=smoothstep(.05,.65,mx)*(1.-smoothstep(A*1.3,A*2.6,ds)); // the lump's sides and body thin away
    if(lump<.02)continue;
    float calm=1.-.55*smoothstep(.69,.73,y0)*smoothstep(.87,.83,y0);
    vec3 face=mix(base*1.04,deep,smoothstep(0.,A*1.4,ds)*.9*calm+(1.-calm)*.25);
    face*=.975+.04*fbm3(vec2(P.x,uv.y*1.6)/(s*.35)+fj);
    vec3 rimc=mix(vec3(.64,.72,.96),vec3(1.,.72,.50),warm);
    vec3 c=face+rimc*exp(-dd/(A*.30+.0015))*(.07+.30*mpath+.22*warm)*calm;
    float t2=top+A*.28-A*.42*bil(xo*1.09+fj*.53,s*.5,fj+.5);float d2=uv.y-t2;
    if(d2>0.)c=mix(c*.975,c+rimc*.06*(.5+mpath+warm),exp(-d2/(A*.24+.0012))*.75*calm);
    c=mix(c,base,(1.-t)*.40);
    acc+=rem*lump*c;rem*=1.-lump;if(rem<.05)break; // where a lump thins, the clouds behind it show through
  }
  return vec4(acc+rem*mix(base,deep,smoothstep(.0,.35,(uv.y-HZ)/(1.-HZ))*.7),max(any,smoothstep(HZ-.002,HZ+.002,uv.y)));
}
// a hanging cable strung with tiny lights
vec4 cable4(vec2 P,vec2 a,vec2 b,float sag,float n,float haze){
  if(P.x<min(a.x,b.x)-.004||P.x>max(a.x,b.x)+.004)return vec4(0.);float k=clamp((P.x-a.x)/(b.x-a.x),0.,1.);float y=mix(a.y,b.y,k)+sag*4.*k*(1.-k);
  vec4 o=vec4(mix(vec3(.10,.11,.22),vec3(.40,.44,.66),haze),aa(abs(P.y-y)-.00045)*.85);
  float li=floor(k*n+.5)/n;float lx=mix(a.x,b.x,li),ly=mix(a.y,b.y,li)+sag*4.*li*(1.-li)+.0016;float r=length(P-vec2(lx,ly));
  o=over(o,vec4(1.,.72,.40,.18*exp(-r/.003)*(1.-haze*.5)));o=over(o,vec4(1.,.85,.6,smoothstep(.0014,.0006,r)*(1.-haze*.4)));
  return o;}
// a waterfall: a moonlit thread dissolving into mist
vec4 fall4(vec2 P,float x,float y0,float len,float wd,float haze){
  float k=(P.y-y0)/len;if(k<-.02||k>1.5)return vec4(0.);
  float w=wd*(1.+k*2.2);float dx=P.x-x+.002*k*k;
  float thread=smoothstep(1.,.1,abs(dx)/w)*(1.-smoothstep(.45,1.,k))*(.6+.4*vn(vec2(P.x*600.,P.y*35.)))*step(0.,k);
  float mist=exp(-pow(dx/(wd*9.+.006*k),2.)-pow((k-.95)/.35,2.))*.5;
  vec3 wc=mix(vec3(.80,.86,1.),vec3(.55,.60,.80),haze);
  return vec4(wc,clamp(thread*.8+mist*.36,0.,1.));}
vec4 scene(vec2 uv,vec2 P){
  GX=asp-.0313;SX=GX-.50*GW;
  if(variant<.5){ // the sea of cloud
    if(uv.y<HZ-.025)return vec4(0.);
    return cloudMasses(uv,P,seaBase(uv),.18,0.);}
  vec4 o=vec4(0.),L;
  if(variant<1.5){ // the archipelago, far to near
    if(uv.y<.52||uv.y>.72)return o;
    L=chainCol(P,3,.568*asp,.624,.055,.035,21.,.89,.5);o=over(o,vec4(L.rgb,L.a*.75));
    L=chainCol(P,2,.47*asp,.628,.016,.026,7.,.74,.6);o=over(o,L);
    L=chainCol(P,1,.35*asp,.612,.019,.032,3.,.58,.8);o=over(o,L);
    o=over(o,cable4(P,vec2(.35*asp+.012,.605),vec2(.47*asp-.01,.623),.008,7.,.6));
    L=chainCol(P,0,.15*asp,.585,.042,.07,5.,.16,1.);o=over(o,L);
    o=over(o,fall4(P,.15*asp+.03,.588,.05,.0008,.35));
    o=over(o,cable4(P,vec2(.15*asp+.035,.578),vec2(.35*asp-.008,.603),.012,9.,.4));
    o=over(o,cable4(P,vec2(.15*asp+.04,.57),vec2(GX-.95*GW,GY-.004),.016,12.,.0));
    return o;}
  // the great island city
  if(P.x<GX-GW-.02||uv.y>.78)return o;
  float la;L=greatCol(P,la);
  float glow=.10*exp(-pow((P.x-(GX-.42*GW))/.10,2.)-pow((P.y-(GY-.03))/.04,2.)); // the city's warm light in the air around its core
  o=vec4(1.,.62,.32,glow*(1.-L.a));o=over(o,L);
  o=over(o,fall4(P,GX-.985*GW,GY-.004,.14,.0014,.0));
  return o;}

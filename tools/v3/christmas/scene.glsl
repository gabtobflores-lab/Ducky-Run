/* 1.6 Winter Night: the scenery, rendered once: the ice halo's own Matterhorn and its neighbours, turned round and seen by moonlight (variant 0), standing
   in Skybound's sea of cloud under the same moon (variants 1 and 2: its far and near rows, baked wide so they drift). The moon is high on the right: snow
   that faces it is silver, the rest falls into deep blue. Snow, stars, clouds and Santa's team are live (sky.glsl, overlay.js) */
const float HZC=.655;
const float HZ=.79;
vec3 hazeC(vec2 uv){return mix(vec3(.78,.86,.98),vec3(.9,.94,1.),smoothstep(.5,.9,uv.y));}
float bump(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v);} /* a rounded billow whose sides meet the base smoothly */
float bankH(float x,float fi,float dep){float s1=mix(.05,.16,dep),s2=s1*.38;float big=0.,sm=0.; /* the silhouette of one bank: round swells joined in soft creases, smaller round billows riding on them */
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bump((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bump((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float s3=s2*.42,tn=0.;for(int k=-2;k<=2;k++){float id=floor(x/s3)+float(k);float cx=(id+.5+(hs(vec2(id,fi+13.))-.5)*.6)*s3,r=s3*(.7+.5*hs(vec2(id,fi+15.)));tn+=exp(18.*bump((x-cx)/r)*(.4+.6*hs(vec2(id,fi+17.))));} /* fine cauliflower billows */
  float B=log(big)/14.,Sm=log(sm)/16.,Tn=log(tn)/18.;return B*.72+.3*Sm*(.4+.6*B)+.1*Tn*(.3+.7*B);}
float pkH(float x,float fi){float pk=0.;for(int j=0;j<2;j++){float fj=float(j),f=2.6+fj*1.1+fi*.9,o2=fj*.43+fi*.71;float cc=fract(x*f+o2)*2.-1.;float pres=step(fi<.5?.3:.15,hs(vec2(floor(x*f+o2),fj+fi*5.)));pk=max(pk,pow(max(0.,1.-abs(cc)),1.5)*(.6+.4*hs(vec2(floor(x*f+o2),fj+fi*9.)))*pres);}
  return pk*.42+(.62*ridge(vec2(x*5.,fi*3.),7)*pow(pk,.4)+.1*ridge(vec2(x*19.,fi),5)*pow(pk,.7))*smoothstep(0.,.35,pk);} /* the crags fade out toward each foot, so no peak ends in a sheer wall */ /* rugged summits: shoulders, notches and secondary peaks */
const float MX=.60,MY=.500,MB=.8,MW=1.; /* the Matterhorn: summit (screen x, y), its foot, and its width against its height */
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float hornH(float v){ /* its skyline, traced point by point from a photograph of the real mountain seen from Zermatt (v across, h up, in units of its height) */
  float h=0.;
  if(v<-.774)h=pl(v,vec2(-.86,.0),vec2(-.774,.032));
  else if(v<-.72)h=pl(v,vec2(-.774,.032),vec2(-.72,.113));
  else if(v<-.667)h=pl(v,vec2(-.72,.113),vec2(-.667,.2));
  else if(v<-.613)h=pl(v,vec2(-.667,.2),vec2(-.613,.2));
  else if(v<-.559)h=pl(v,vec2(-.613,.2),vec2(-.559,.236));
  else if(v<-.505)h=pl(v,vec2(-.559,.236),vec2(-.505,.366));
  else if(v<-.409)h=pl(v,vec2(-.505,.366),vec2(-.409,.382));
  else if(v<-.355)h=pl(v,vec2(-.409,.382),vec2(-.355,.435));
  else if(v<-.28)h=pl(v,vec2(-.355,.435),vec2(-.28,.473));
  else if(v<-.226)h=pl(v,vec2(-.28,.473),vec2(-.226,.527));
  else if(v<-.172)h=pl(v,vec2(-.226,.527),vec2(-.172,.753));
  else if(v<-.14)h=pl(v,vec2(-.172,.753),vec2(-.14,.79));
  else if(v<-.115)h=pl(v,vec2(-.14,.79),vec2(-.115,.84));
  else if(v<-.1)h=pl(v,vec2(-.115,.84),vec2(-.1,.85)); /* the little shoulder under the nose */
  else if(v<-.092)h=pl(v,vec2(-.1,.85),vec2(-.092,.965));
  else if(v<-.05)h=pl(v,vec2(-.092,.965),vec2(-.05,1.)); /* the summit hooks over toward the east, its nose jutting out above the sheer face */
  else if(v<.0)h=pl(v,vec2(-.05,1.),vec2(.0,.99));
  else if(v<.05)h=pl(v,vec2(.0,.99),vec2(.05,.982));
  else if(v<.097)h=pl(v,vec2(.05,.982),vec2(.097,.968));
  else if(v<.151)h=pl(v,vec2(.097,.984),vec2(.151,.941));
  else if(v<.204)h=pl(v,vec2(.151,.941),vec2(.204,.898));
  else if(v<.258)h=pl(v,vec2(.204,.898),vec2(.258,.86));
  else if(v<.312)h=pl(v,vec2(.258,.86),vec2(.312,.785));
  else if(v<.366)h=pl(v,vec2(.312,.785),vec2(.366,.667));
  else if(v<.452)h=pl(v,vec2(.366,.667),vec2(.452,.548));
  else if(v<.505)h=pl(v,vec2(.452,.548),vec2(.505,.489));
  else if(v<.559)h=pl(v,vec2(.505,.489),vec2(.559,.478));
  else if(v<.613)h=pl(v,vec2(.559,.478),vec2(.613,.478));
  else if(v<.667)h=pl(v,vec2(.613,.478),vec2(.667,.441));
  else if(v<.72)h=pl(v,vec2(.667,.441),vec2(.72,.403));
  else if(v<.774)h=pl(v,vec2(.72,.403),vec2(.774,.376));
  else if(v<.828)h=pl(v,vec2(.774,.376),vec2(.828,.355));
  else if(v<.882)h=pl(v,vec2(.828,.355),vec2(.882,.333));
  else if(v<.935)h=pl(v,vec2(.882,.333),vec2(.935,.317));
  else if(v<1.2)h=pl(v,vec2(.935,.317),vec2(1.2,.2));
  else if(v<1.6)h=pl(v,vec2(1.2,.2),vec2(1.6,.0));
  if(v<-.86||v>1.6)h=0.;
  return h+.006*(ridge(vec2(v*40.,3.),4)-.5);}
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;} /* rotated octaves: no boxy shapes */
vec4 horn(vec2 uv,vec2 P){float Hh=MB-MY;float v=(P.x-MX*asp)/(Hh*MW),h=(MB-uv.y)/Hh;float sk=hornH(v);float m=smoothstep(-px/Hh,px/Hh,sk-h);if(m<=0.||h<-.02)return vec4(0.);
  /* the Matterhorn from Zermatt, with its colours and textures sampled from a photograph of it: the east face on the left, deep in snow, granular with rock;
     the ridge between the faces running almost straight down, then sweeping right as a snowy ramp; the north face on the right, cold blue rock mottled with snow;
     the summit cap of weathered brown rock */
  float rl=.06+.02*sin(h*9.)+1.15*pow(max(0.,.42-h),1.15)-.06*smoothstep(.85,1.,h),dv=v-rl,dsk=sk-h;
  float north=smoothstep(-.008,.008,dv+.012*(rfb(vec2(h*30.,2.))-.5));
  /* painted cleanly, like the illustrations of it: smooth light and shade, crisp-edged snow and rock, no grain */
  float aa=.02;float fx=v-(1.-h)*mix(-.15,.55,north); /* across each face's fall line */
  vec2 w=vec2(fx*7.,h*2.2);w+=vec2(rfb(w*.5+1.),0.)*.9; /* gently wandering fall lines */
  float r1=1.-abs(rfb(w)*2.-1.),r2=1.-abs(rfb(w*vec2(1.9,1.3)+5.)*2.-1.);
  /* the east face: clean sunlit snow, softly shaded, a few crisp ribs of rock near the top */
  float tE=.9-.22*smoothstep(.72,.97,h);float ribE=smoothstep(tE-.006,tE+.006,max(r2,r1*.96))*step(.58+.1*rfb(vec2(fx*9.,1.)),h);ribE*=1.-smoothstep(.64,.67,rfb(vec2(fx*7.-h*3.,h*40.)+6.))*.9; /* crisp rock ribs, broken by ledges of snow */ /* rock ribs, more of them toward the summit */
  vec3 east=mix(vec3(.82,.87,.95),vec3(1.,.995,.99),smoothstep(.2,.9,h)*.6+.4*smoothstep(-.1,.0,dv+.25));
  east=mix(east,east*.9,smoothstep(.45,.75,rfb(vec2(fx*4.,h*3.)+3.))*.5); /* soft blue folds in the snow */
  east=mix(east,mix(vec3(.46,.48,.56),vec3(.34,.36,.43),smoothstep(.8,.97,h)),ribE);
  /* the north face: blue-grey rock in shade, crisp white snow filling the gullies and lying on the lower slopes */
  float gul=max(smoothstep(.8-aa,.8+aa,r1),smoothstep(.84-aa,.84+aa,r2)); /* plenty of snow streaked down the gullies */
  float low=smoothstep(.64-aa,.64+aa,rfb(vec2(fx*5.,h*3.)+7.)*.6+.5*smoothstep(.45,.08,h));
  float led=smoothstep(.72-aa,.72+aa,rfb(vec2(fx*14.,h*16.)+3.))*smoothstep(.2,.4,h); /* snow caught on ledges */
  float snN=max(max(gul*(1.-smoothstep(.85,.97,h)*.5),low),led*.95);
  float pl=smoothstep(.45,.55,rfb(vec2(fx*3.,h*2.)+11.)); /* broad planes of rock, some turned more to the light */
  vec3 nRk=mix(vec3(.2,.26,.38),vec3(.33,.4,.53),pl*.7+.3*smoothstep(.2,.9,dv));
  vec3 nSn=mix(vec3(.66,.74,.88),vec3(.84,.89,.97),pl*.5+.5*smoothstep(.2,.9,dv));
  vec3 nrth=mix(nRk,nSn,snN);nrth*=1.-.12*exp(-dv/.06);
  vec3 c=mix(east,nrth,north);
  /* the summit pyramid: dark rock, crisp, a little snow on its ledges */
  float cap=smoothstep(.84-aa,.84+aa,h+.04*(rfb(vec2(v*8.,3.))-.5));float capSn=smoothstep(.9-aa,.9+aa,r1)*(1.-north*.3);
  { float ge=.26+.1*rfb(vec2(v*4.,1.))+.05*sin(v*7.+1.)-.1*smoothstep(.2,-.3,v);float gl=smoothstep(ge+.01,ge-.01,h);c=mix(c,mix(vec3(.96,.97,1.),vec3(.76,.83,.95),north),gl); } /* the snowfields round its foot */
  c+=vec3(1.)*exp(-dsk/.004)*.18*(1.-north); /* the sunlit skyline */
  c=mix(c,hazeC(uv),.06+.35*smoothstep(.3,.0,h));return vec4(c,m);}
vec4 dayS(vec2 uv,vec2 P){vec2 S=vec2(sunp.x*asp,sunp.y);vec4 o=vec4(0.);
  vec3 lit=vec3(1.,.99,.97),shade=vec3(.6,.68,.9),haze=vec3(.84,.9,1.),rimC=vec3(1.);
  if(variant<.5){
  for(int i=0;i<2;i++){float fi=float(i);if(i==1){o=over(o,horn(uv,P)); /* (the snow plume off the summit is drawn live, so it moves) */}
    float x=P.x*(1.-fi*.18)+fi*2.3+3.15;float A=fi<.5?.2:.13,b=HZ+.03+fi*.02;float h=pkH(x,fi);float top=b-A*h;float m=smoothstep(top-px*1.5,top+px*1.5,uv.y)*smoothstep(.0,.04,h);if(m<=0.)continue;
    float dd=uv.y-top;float xs=x+dd*(1.4*(ridge(vec2(x*7.,uv.y*9.+fi),4)-.5));float e=.003+dd*.35,sl=(pkH(xs+e,fi)-pkH(xs-e,fi))/(2.*e);float l=smoothstep(-.3,.3,sl);l=mix(l,.5,smoothstep(.0,.1,dd)*.3); /* light from the upper left */
    float gul=smoothstep(.55,.85,ridge(vec2(x*40.+sl*dd*24.,dd*14.+fi),4))*smoothstep(.0,.01,dd);
    float snowl=top+.055+.035*ridge(vec2(x*18.,fi+4.),4)+.03*gul;float snow=1.-smoothstep(snowl-.002,snowl+.002,uv.y); /* deep winter: snow far down the faces, streaking down the gullies */
    vec3 rock=mix(shade*.5,vec3(.64,.64,.7),l);vec3 sn=mix(shade,lit,l);vec3 c=mix(rock,sn,snow);c=mix(c,c*.84,gul*.45);c*=.95+.08*fbm3(vec2(x*30.,uv.y*60.));
    c+=rimC*exp(-max(dd,0.)/.004)*.35*l;
    c=mix(c,haze,smoothstep(.0,.12,dd)*.55+(1.-fi)*.28);o=over(o,vec4(c,m));}
  return o;}
  if(variant>1.5){ /* the sea of cloud, baked wide on its own layers (far rows, near rows) so it can drift across the screen */
  for(int i=0;i<7;i++){float fi=float(i);if(variant<2.5&&i>3||variant>2.5&&i<4)continue;float dep=fi/6.;float x=P.x+fi*.37; /* a sea of cloud filling the valley right down to our feet, rows of billows growing larger as they come close */
    float base=HZ+.016+pow(dep,1.3)*.24+.006*sin(P.x*(2.6-dep)+fi*1.7);float A=mix(.02,.1,dep);
    float hh=bankH(x,fi,dep);float fl=fbm(vec2(x/(mix(.05,.16,dep)*.18),uv.y/(A*.5)+fi*7.))-.5;float top=base-A*hh;float soft=A*mix(.18,.1,dep);float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)continue;float dd=uv.y-top;
    float e=mix(.05,.16,dep)*.22,bsl=(bankH(x+e,fi,dep)-bankH(x-e,fi,dep))/(2.*e)*mix(.05,.16,dep);float facing=clamp(.5+.6*bsl,0.,1.);
    float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(mix(.05,.16,dep)*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
    float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,dep),d2=uv.y-t2;{float f2=exp(-max(d2,0.)/(A*.6+.003));ll=mix(ll,mix(ll*.8,max(ll,.55+.4*facing),f2*.75),smoothstep(-A*.05,A*.05,d2));}
    vec3 col=mix(mix(vec3(.6,.69,.92),vec3(.5,.6,.88),dep),lit,ll);col+=rimC*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing);col=mix(col,haze,mix(.5,.0,dep)*(.6+.4*exp(-dd*30.)));
    col+=vec3(1.,.97,.92)*exp(-max(dd,0.)/(A*.25+.002))*.12*smoothstep(.3,1.,facing)*dep; /* the sunlit crowns of the near billows, warm white */
    o=over(o,vec4(col,m));}
  return o;}
  return o;}
float bumpC(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v)*smoothstep(0.,.3,v);} /* a rounded billow whose sides meet the base smoothly (eased at its foot: no kink, so its light has no seams) */
float bankC(float x,float fi,float s1){float s2=s1*.38;float big=0.,sm=0.; /* one bank's skyline: round swells, smaller billows riding on them, fine cauliflower on those */
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bumpC((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bumpC((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float s3=s2*.42,tn=0.;for(int k=-2;k<=2;k++){float id=floor(x/s3)+float(k);float cx=(id+.5+(hs(vec2(id,fi+13.))-.5)*.6)*s3,r=s3*(.7+.5*hs(vec2(id,fi+15.)));tn+=exp(18.*bumpC((x-cx)/r)*(.4+.6*hs(vec2(id,fi+17.))));}
  float B=log(big)/14.,Sm=log(sm)/16.,Tn=log(tn)/18.;return B*.72+.3*Sm*(.4+.6*B)+.1*Tn*(.3+.7*B);}
vec4 sea(vec2 uv,vec2 P,float lo,float hi){
  /* the sea of cloud, painted exactly as the Ice Halo's is (the same rows of banks: round swells, smaller billows riding on them and fine
     cauliflower on those, each lit at its crown and with a second line of billows folded inside), relit for the blue hour: the crowns silvered by
     the moon up to the left, the bodies deep blue-violet, the far rows melting into the peach afterglow. Rows nearest first, so a covered point is done */
  vec3 acc=vec3(0.);float rem=1.;vec2 S=vec2(.25*asp,.285);
  for(int jj=0;jj<7;jj++){float fi=6.-float(jj);if(fi>hi)continue;if(fi<lo)break;float dep=fi/6.;float x=P.x+fi*.37;
    float s1=mix(.05,.16,dep);float base=HZC+.016+pow(dep,1.3)*.24+.006*sin(P.x*(2.6-dep)+fi*1.7);float A=mix(.02,.1,dep);
    if(uv.y<base-A*1.2-.01)continue;
    float hh=bankC(x,fi,s1);float fl=fbm(vec2(x/(s1*.18),uv.y/(A*.5)+fi*7.))-.5;float top=base-A*hh;float soft=A*mix(.18,.1,dep);
    float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)continue;float dd=uv.y-top;
    float e=s1*.22,bsl=(bankC(x+e,fi,s1)-bankC(x-e,fi,s1))/(2.*e)*s1;float facing=clamp(.5-.6*bsl,0.,1.);   // the side of each swell turned toward the moon, up to the left
    float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
    float t2=base-A*.2-A*.55*bankC(x*1.07+.37,fi+.5,s1),d2=uv.y-t2;{float f2=exp(-max(d2,0.)/(A*.6+.003));ll=mix(ll,mix(ll*.8,max(ll,.55+.4*facing),f2*.75),smoothstep(-A*.16,A*.16,d2));}
    float calm=smoothstep(.69,.73,uv.y)*smoothstep(.87,.83,uv.y);ll=mix(ll,.4+.3*ll,calm*.5);   // where the balls play: calm, mid-light
    vec3 shade=mix(vec3(.5,.46,.68),vec3(.3,.28,.58),dep),lit=vec3(.94,.93,1.),haze=vec3(.98,.79,.72);
    vec3 col=mix(shade,lit,ll);
    col+=mix(vec3(1.,.84,.76),vec3(.93,.94,1.),smoothstep(.2,.7,dep))*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing)*(1.-calm*.4);   // the crowns' rim: afterglow far off, moonlight near
    col=mix(col,haze,mix(.5,.0,dep)*(.6+.4*exp(-dd*30.)));          // the far rows melting into the afterglow
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}

/* the mountain's foot: cloud banked up against it, higher here and lower there, and thin mist climbing its lower slopes, so rock and cloud meet softly */
vec4 foot(vec2 uv,vec2 P,vec4 o){
  if(uv.y>.80)return o;float mn=exp(-abs(uv.x-.70)/.42);
  float sw=fbm(vec2(P.x*3.1+2.,uv.y*9.)),ht=.045+.05*fbm(vec2(P.x*4.3+7.,1.5));
  float mist=smoothstep(.755-ht,.757,uv.y)*(.35+.75*smoothstep(.3,.7,sw));mist*=smoothstep(.80,.765,uv.y);
  vec3 mc=mix(vec3(.27,.34,.60),vec3(.44,.51,.76),mn*.6+.4*sw);
  for(int i=0;i<2;i++){float fi=float(i),s1=.085+.03*fi,x=P.x+fi*.53+3.7,A=.036-.006*fi,b=.756+.012*fi;
    float hh=bankC(x,fi+9.,s1)*(.35+.9*smoothstep(.32,.68,fbm(vec2(P.x*3.7+fi*5.,4.)))),fl=fbm(vec2(x/(s1*.16),uv.y/(A*.45)+fi*7.))-.5;
    float top=b-A*hh,dd=uv.y-top,m=smoothstep(-.004,.012,dd+fl*.016)*smoothstep(.80,.768,uv.y);
    float e=s1*.22,sl=(bankC(x+e,fi+9.,s1)-bankC(x-e,fi+9.,s1))/(2.*e)*s1,ll=clamp(exp(-max(dd,0.)/(A*.6))*(.55-.5*sl)+(fl)*.5,0.,1.);
    vec3 c=mix(vec3(.25,.32,.57),mix(vec3(.55,.63,.88),vec3(.78,.84,.99),mn),ll);
    mc=mix(mc,c,m*.85);mist=mist+(1.-mist)*m*.85;}
  mist=clamp(mist,0.,1.);float a=mist+o.a*(1.-mist);return a>1e-4?vec4((mc*mist+o.rgb*o.a*(1.-mist))/a,a):vec4(0.);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5){vec2 Q=vec2(.40*asp+(P.x-.40*asp)/1.16,.735-(.79-P.y)/1.16);vec4 o=dayS(vec2(1.-Q.x/asp,Q.y),vec2(asp-Q.x,Q.y));if(o.a<=0.)return o;   /* its daylight, turned to moonlight: every plane and stroke kept, the values lowered and cooled */
    float l=clamp(dot(o.rgb,vec3(.3,.59,.11)),0.,1.),mn=exp(-length(P-vec2(.70*asp,.235))/.60);
    vec3 g=mix(vec3(.050,.072,.180),vec3(.235,.305,.560),smoothstep(.12,.62,l));g=mix(g,mix(vec3(.60,.69,.93),vec3(.80,.87,1.),mn),smoothstep(.58,1.04,l)*(.62+.34*mn));
    g=mix(g,vec3(.30,.36,.61),smoothstep(.62,.79,uv.y)*.62);g*=1.+.22*(fbm(vec2((P.x+.55*abs(P.x-.40*asp))*34.,P.y*11.))-.5)+.10*(ridge(vec2(P.x*60.+P.y*30.,P.y*22.),4)-.5);return vec4(g+(hs(gl_FragCoord.xy*1.37+.5)-.5)/255.,o.a);}
  bool nr=variant>1.5;float y=HZC+(uv.y-.745)*1.353;if(nr?y<.68:(y<HZC-.02||y>.87)){if(nr||uv.y>.8)return vec4(0.);return foot(uv,P,vec4(0.));}
  vec4 o=sea(vec2(1.-uv.x,y),vec2(asp-P.x,y),nr?4.:0.,nr?6.:3.);if(o.a<=0.)return nr?o:foot(uv,P,vec4(0.));   /* turned round, to face this moon */
  float l=dot(o.rgb,vec3(.3,.59,.11)),mn=exp(-abs(uv.x-.70)/.42);
  vec3 g=mix(vec3(.095,.135,.330),vec3(.300,.375,.640),smoothstep(.42,.74,l));g=mix(g,mix(vec3(.62,.70,.93),vec3(.84,.89,1.),mn),smoothstep(.70,.98,l)*(.62+.25*mn));
  g=mix(g,vec3(.46,.50,.73),smoothstep(.80,.745,uv.y)*.55);g*=1.-.28*smoothstep(.84,1.,uv.y);
  vec4 q=vec4(g+((hs(gl_FragCoord.xy*1.37+.5)-.5)/255.),o.a);
  return nr?q:foot(uv,P,vec4(q.rgb,q.a*smoothstep(.87,.835,y)));} /* the far rows melt away under the near ones: no edge, even while the scene fades in */

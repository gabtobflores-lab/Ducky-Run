/* Autumn: the Maroon Bells above their lake at golden hour. Twin pyramids of banded maroon mudstone, the first snow of autumn caught on their ledges
   and down the couloir between them, lit warm on the faces turned to the low sun and cool in shade; at their feet the far end of the valley, forest climbing
   into pale talus, soft in the haze; the valley walls either side, the shaded one muted, the sunlit one glowing with groves of aspen in gold, orange and red
   between dark strips of spruce; along the far shore a grove of aspens with pale trunks; then the still lake mirroring it all.
   variant 0: the valley; variant 1: the lake (drawn in rippling strips live). sunp.xy: the sun (screen fractions) */
const float WL=.79; /* the waterline */
const float MX=.52,MY=.385,MB=.705,MW=.6; /* the Bells: reference point across, the higher summit's height, their foot, width against height */
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;} /* rotated octaves: no boxy shapes */
float bellH(float v){ /* their skyline as seen from the lake, point by point (v across, h up, in units of their height): Maroon Peak on the left, the saddle at the
     head of the Bell Cord couloir, North Maroon on the right, and the long ridges falling away either side */
  float h=0.;
  if(v<-1.3)h=pl(v,vec2(-1.7,.0),vec2(-1.3,.12));
  else if(v<-1.05)h=pl(v,vec2(-1.3,.12),vec2(-1.05,.24));
  else if(v<-.9)h=pl(v,vec2(-1.05,.24),vec2(-.9,.33));
  else if(v<-.78)h=pl(v,vec2(-.9,.33),vec2(-.78,.42));
  else if(v<-.7)h=pl(v,vec2(-.78,.42),vec2(-.7,.46));
  else if(v<-.62)h=pl(v,vec2(-.7,.46),vec2(-.62,.5));
  else if(v<-.52)h=pl(v,vec2(-.62,.5),vec2(-.52,.6));
  else if(v<-.44)h=pl(v,vec2(-.52,.6),vec2(-.44,.7));
  else if(v<-.38)h=pl(v,vec2(-.44,.7),vec2(-.38,.79));
  else if(v<-.32)h=pl(v,vec2(-.38,.79),vec2(-.32,.875));
  else if(v<-.27)h=pl(v,vec2(-.32,.875),vec2(-.27,.945));
  else if(v<-.22)h=pl(v,vec2(-.27,.945),vec2(-.22,1.));
  else if(v<-.17)h=pl(v,vec2(-.22,1.),vec2(-.17,.988));
  else if(v<-.12)h=pl(v,vec2(-.17,.988),vec2(-.12,.962));
  else if(v<-.06)h=pl(v,vec2(-.12,.962),vec2(-.06,.918));
  else if(v<.0)h=pl(v,vec2(-.06,.918),vec2(.0,.872));
  else if(v<.06)h=pl(v,vec2(.0,.872),vec2(.06,.842));
  else if(v<.12)h=pl(v,vec2(.06,.842),vec2(.12,.874));
  else if(v<.18)h=pl(v,vec2(.12,.874),vec2(.18,.914));
  else if(v<.24)h=pl(v,vec2(.18,.914),vec2(.24,.95));
  else if(v<.3)h=pl(v,vec2(.24,.95),vec2(.3,.966));
  else if(v<.34)h=pl(v,vec2(.3,.966),vec2(.34,.952));
  else if(v<.38)h=pl(v,vec2(.34,.952),vec2(.38,.91));
  else if(v<.44)h=pl(v,vec2(.38,.91),vec2(.44,.83));
  else if(v<.5)h=pl(v,vec2(.44,.83),vec2(.5,.74));
  else if(v<.56)h=pl(v,vec2(.5,.74),vec2(.56,.66));
  else if(v<.62)h=pl(v,vec2(.56,.66),vec2(.62,.6));
  else if(v<.7)h=pl(v,vec2(.62,.6),vec2(.7,.56));
  else if(v<.78)h=pl(v,vec2(.7,.56),vec2(.78,.52));
  else if(v<.88)h=pl(v,vec2(.78,.52),vec2(.88,.44));
  else if(v<1.)h=pl(v,vec2(.88,.44),vec2(1.,.33));
  else if(v<1.2)h=pl(v,vec2(1.,.33),vec2(1.2,.2));
  else if(v<1.5)h=pl(v,vec2(1.2,.2),vec2(1.5,.05));
  else h=pl(v,vec2(1.5,.05),vec2(1.8,.0));
  return h+.012*(ridge(vec2(v*34.,3.),4)-.5)+.005*(ridge(vec2(v*90.,7.),3)-.5);} /* broken by small crags */
vec3 hazeC(vec2 P,vec2 S){return mix(vec3(1.,.86,.68),vec3(.78,.8,.9),smoothstep(.04,.42,length(P-S)));} /* warm toward the sun, cool away from it */
vec3 skyR(float y,vec2 P,vec2 S){float r=length(P-S);vec3 s=mix(vec3(.12,.29,.57),vec3(.4,.57,.8),smoothstep(.0,.4,y));s=mix(s,vec3(.98,.84,.62),smoothstep(.26,.7,y)*.9);
  return s+vec3(1.,.64,.3)*exp(-r*2.8)*.26;} /* the sky as the lake mirrors it (the live sky's colours) */
vec2 crowns(vec2 q,float sd){ /* the texture of a canopy seen from afar: packed crowns, each lit on its sunward side. x: light, y: cover */
  vec2 gi=floor(q);float bd=9.;vec2 bv=vec2(0.);
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 id=gi+vec2(float(i),float(j));vec2 c=id+.5+(vec2(hs(id+sd),hs(id+sd+7.))-.5)*.75;float r=.58+.32*hs(id+sd+3.);vec2 d=(q-c)/r;float dl=length(d);if(dl<bd){bd=dl;bv=d;}}
  float z=sqrt(max(0.,1.-bd*bd));return vec2(clamp(.5+.55*dot(vec3(bv,z),normalize(vec3(-.6,-.55,.58))),0.,1.),smoothstep(1.08,.82,bd));}
vec3 foliage(vec2 P,float sd){ /* aspen groves turn colour together, so the colour comes in broad patches: gold, deep orange, a few still lime, oak brush in crimson */
  vec2 q=P*vec2(26.,40.)+sd*13.;q+=vec2(fbm3(q*.4),fbm3(q*.4+4.))*1.2;float ty=fbm3(q);
  vec3 c=mix(vec3(.95,.7,.22),vec3(.97,.52,.15),smoothstep(.5,.64,ty));c=mix(c,vec3(.74,.22,.1),smoothstep(.68,.78,ty));c=mix(c,vec3(.8,.76,.32),smoothstep(.34,.24,ty));return c;}
vec3 forest(vec2 P,float sd,float lit,float con,float cs){ /* one wooded slope: the colour of its groves, dark spruce where con is high, the crowns' texture, the light on the slope */
  vec2 cr=crowns(P/cs,sd);vec3 f=foliage(P,sd);
  float cm=smoothstep(.45,.6,con+.22*(fbm3(P*vec2(70.,30.)+sd*5.)-.5));f=mix(f,mix(vec3(.2,.29,.18),vec3(.25,.3,.16),hs(floor(P/cs)+sd)),cm);
  float tl=mix(.74,mix(.84,1.08,cr.x),cr.y); /* gaps between crowns in shadow */
  vec3 lt=mix(vec3(.46,.47,.62),vec3(1.12,.98,.84),lit);return f*tl*lt;}
vec4 bells(vec2 uv,vec2 P,vec2 S){float Hh=MB-MY;float v=(P.x-MX*asp)/(Hh*MW),h=(MB-uv.y)/Hh;if(h<-.05||h>1.05)return vec4(0.);float sk=bellH(v);float m=smoothstep(-px/Hh,px/Hh,sk-h);if(m<=0.)return vec4(0.);
  float dsk=sk-h,aa=.02;
  float wob=.045*(rfb(vec2(h*5.,1.3))-.5);float onR=smoothstep(.04,.08,v+.02*(1.-h)); /* which bell */
  float spn=mix(-.22-.12*(1.-h),.3+.06*(1.-h),onR)+wob; /* the arete between the faces, from each summit down */
  float west=smoothstep(.012,-.012,v-spn); /* the west faces take the low sun */
  float fx=v-spn*.5+.1*(1.-h)*(v-spn); /* across the fall lines, which fan out downward */
  float e=.006;float R0=rfb(vec2(fx*9.,h*1.6)),R1=rfb(vec2((fx+e)*9.,h*1.6));float sl=(R1-R0)/e; /* buttresses and gullies down the faces */
  float gul=smoothstep(.42,.3,R0);
  float pln=smoothstep(.42,.58,rfb(vec2(fx*3.,h*2.)+11.)); /* broad planes of rock, some turned more to the light */
  float lit=clamp(mix(.24,.95,west)+sl*.022*mix(.45,1.,west)+(pln-.5)*.22,.08,1.2);
  float s=h*10.-v*1.4+.7*rfb(vec2(v*3.,h*2.5)+4.);float band=fract(s),bi=floor(s); /* the bedding of the Maroon Formation, dipping gently */
  float buff=smoothstep(.3,.7,hs(vec2(bi,4.)))*.6+.4*smoothstep(.55,.8,rfb(vec2(v*7.,h*6.)));
  vec3 lo=mix(vec3(.72,.33,.24),vec3(.8,.52,.38),buff),sh=mix(vec3(.26,.2,.28),vec3(.34,.29,.36),buff);
  vec3 rk=mix(sh,lo,clamp(lit,0.,1.))*(1.+.12*max(lit-1.,0.)*4.);
  rk*=1.-.2*smoothstep(.0,.06,band)*smoothstep(.2,.08,band); /* the shadow under each ledge */
  float hi=smoothstep(.3,.85,h);
  float dash=smoothstep(.5,.62,rfb(vec2(v*22.,bi*3.7)+9.)+.12*hi); /* snow caught on the ledges in short, broken lines */
  float ledge=smoothstep(.0,.025,band)*smoothstep(.13+.06*hi,.06+.04*hi,band)*dash;
  float gS=gul*smoothstep(.62,.75,rfb(vec2(fx*30.,h*6.)+2.)); /* snow lodged in the gullies */
  float cx=.052-.035*(1.-h)+.006*sin(h*21.);float cord=smoothstep(.012,.004,abs(v-cx))*smoothstep(.86,.72,h)*smoothstep(.25,.5,h)*smoothstep(.35,.55,rfb(vec2(h*30.,1.))); /* the Bell Cord couloir: a thread of snow */
  float snow=clamp((ledge*1.4+gS*.9)*hi*mix(1.2,.85,west)+cord*.85,0.,1.);
  vec3 sn=mix(vec3(.68,.73,.9),vec3(1.,.93,.84),clamp(lit,0.,1.));
  vec3 c=mix(rk,sn,snow);
  { float tal=smoothstep(.26,.05,h+.06*rfb(vec2(v*5.,2.))); /* pale talus fans spilling from the gullies at their feet */
    vec3 tc=mix(vec3(.4,.35,.4),vec3(.76,.6,.5),clamp(lit,0.,1.));c=mix(c,tc,tal*.8); }
  c+=vec3(1.,.8,.6)*exp(-dsk/.005)*.3*west; /* the sunlit skyline */
  c=mix(c,hazeC(P,S),.14+.42*smoothstep(.45,.0,h));return vec4(c,m);}
vec4 farWood(vec2 uv,vec2 P,vec2 S){ /* the far end of the valley at the Bells' feet: spruce climbing into the talus, a little gold lower down, blue in the haze */
  float y=.678-.008*sin(P.x*21.+1.)-.006*sin(P.x*47.)-.012*conifer(P.x,170.,3.)*(.6+.4*vn(vec2(P.x*30.,1.)));float m=smoothstep(y-px,y+px,uv.y);if(m<=0.)return vec4(0.);
  vec3 c=forest(P,3.,.7,.75-.5*smoothstep(.69,.72,uv.y),.0035);c=mix(c,hazeC(P,S),.5);return vec4(c,m);}
float wallH(float g,float sd){return ridge(vec2(g*16.,sd*3.),3)*.8+.5*vn(vec2(g*6.,sd));} /* the spurs and gullies running down a wall */
float crest(float x,float sd){float tq=clamp(1.-x/(sd<0.?.62:.58),0.,1.); /* the wall's skyline: steep near the edge, easing toward the valley floor, with shoulders and rocky tops */
  return .776-(sd<0.?.37:.27)*pow(tq,sd<0.?1.4:1.25)-(sd<0.?.035:.025)*sin(tq*(sd<0.?6.5:8.)+1.)*tq-.024*(ridge(vec2(x*7.,sd+3.),5)-.35)*tq;}
vec4 farRidge(vec2 uv,vec2 P,vec2 S){ /* a farther ridge behind the sunlit wall, blue with distance, its snowy tops catching the sun */
  float x=uv.x;float tq=clamp((x-.5)/.55,0.,1.);float top=.705-.2*pow(tq,1.1)-.045*ridge(vec2(P.x*9.,7.),5)*tq;float m=smoothstep(top-px,top+px,uv.y);if(m<=0.)return vec4(0.);float dd=uv.y-top;
  float g=P.x+dd*.6;float sl=(ridge(vec2((g+.002)*14.,2.),4)-ridge(vec2(g*14.,2.),4))/.002*.012;float lit=clamp(.55+sl,.15,1.1);
  vec3 c=mix(vec3(.38,.34,.44),vec3(.88,.66,.54),lit);float sn=smoothstep(.55,.7,rfb(vec2(g*40.,dd*30.)))*smoothstep(.05,.0,dd);c=mix(c,mix(vec3(.7,.74,.9),vec3(1.,.92,.84),lit),sn);
  c=mix(c,forest(P,31.,lit*.8,.6,.004),smoothstep(.04,.07,dd+.02*vn(vec2(P.x*40.,1.))));
  c=mix(c,hazeC(P,S),.5);return vec4(c,m);}
vec4 wall(vec2 uv,vec2 P,vec2 S,float sd){ /* a valley wall, U-shaped as the glacier left it: sd -1 the shaded west wall (left), +1 the sunlit east wall (right) */
  float x=sd<0.?uv.x:1.-uv.x;float top=crest(x,sd);
  float fr=smoothstep(.6,.7,top);top-=.006*conifer(P.x,140.,sd+9.)*fr; /* lower down the crest is wooded, its edge feathered with spires */
  float m=smoothstep(top-px,top+px,uv.y);if(m<=0.)return vec4(0.);float dd=uv.y-top;
  float g=P.x+sd*dd*.55+.02*fbm3(vec2(P.x*14.,uv.y*6.)+sd); /* along the fall line */
  float e=.002,H0=wallH(g,sd),sl=(wallH(g+e,sd)-H0)/e*.018; /* a flank rising toward the right faces the sun */
  float lit=sd<0.?.34+.45*smoothstep(.1,.6,sl)*smoothstep(.25,.0,dd):.84+.3*clamp(sl,-1.,1.);
  float shd=sd>0.?smoothstep(.0,.035,uv.y-(.718+.07*(uv.x-.6)+.01*sin(uv.x*17.))):0.;lit=mix(lit,lit*.6,shd); /* the shadow of the far wall creeping up the sunlit slope */
  float rockD=(.04+.05*fbm3(vec2(P.x*20.,sd)))*smoothstep(.66,.45,top); /* cliffs and scree above the trees */
  float isR=smoothstep(rockD+.006,rockD-.006,dd+.02*(fbm3(vec2(g*60.,uv.y*14.))-.5));
  vec3 rk=mix(vec3(.4,.34,.42),vec3(.82,.58,.46),clamp(lit,0.,1.))*(.9+.14*rfb(vec2(g*50.,uv.y*30.)+sd));
  float sn=smoothstep(.56,.68,rfb(vec2(g*45.,uv.y*40.)+sd*3.))*smoothstep(.06,.0,dd)*smoothstep(.6,.46,top);rk=mix(rk,mix(vec3(.7,.75,.9),vec3(1.,.93,.84),clamp(lit,0.,1.)),sn); /* a dusting of the first snow on the tops */
  vec3 wd=forest(P,sd+5.,clamp(lit,0.,1.15),.22+.6*smoothstep(.45,.2,H0)+.35*smoothstep(.12,.0,dd-rockD)*smoothstep(.35,.6,vn(vec2(P.x*60.,uv.y*20.)+sd)),.0052);
  vec3 c=mix(wd,rk,isR);
  c+=vec3(1.,.8,.55)*exp(-dd/.0025)*(sd<0.?.3:.15); /* the crest catches the light */
  c=mix(c,hazeC(P,S),(sd<0.?.2:.3)-.14*smoothstep(.6,.78,uv.y));return vec4(c,m);}
vec4 grove(vec2 uv,vec2 P,vec2 S){ /* the far shore: a grove of aspen, pale trunks under golden crowns, spruce spires standing above them, a bank of dry grass */
  float sp=conifer(P.x,48.,13.)*smoothstep(.5,.68,vn(vec2(P.x*11.,4.)));
  float top=WL-.03-.016*canopy(P.x,60.,11.)-.01*vn(vec2(P.x*25.,2.))-.026*sp;float m=smoothstep(top-px,top+px,uv.y);if(m<=0.||uv.y>WL+.002)return vec4(0.);
  float cb=WL-.016+.006*vn(vec2(P.x*70.,2.)); /* the underside of the crowns, ragged */
  float isS=step(.04,sp)*smoothstep(.0,.004,WL-.03-uv.y+.02*sp);
  vec3 c=forest(P,21.,.95-.25*smoothstep(top,cb,uv.y),.2+isS,.0062);
  if(uv.y>cb){float u=(uv.y-cb)/(WL-cb);vec3 und=mix(vec3(.12,.085,.06),vec3(.19,.12,.07),u); /* the shade beneath, pale trunks standing in it */
    float tx=P.x/.0042+.6*vn(vec2(P.x*40.,3.)),ti=floor(tx),tf=fract(tx)-.5-(hs(vec2(ti,3.))-.5)*.6;float tw=.07+.06*hs(vec2(ti,5.));float tr=smoothstep(tw+.05,tw-.05,abs(tf+(uv.y-WL)*8.*(hs(vec2(ti,9.))-.5)))*step(.55,hs(vec2(ti,7.)));
    vec3 bk=mix(vec3(.5,.48,.45),vec3(.86,.82,.72),smoothstep(.1,-.1,tf))*(1.-.5*step(.84,vn(vec2(ti*7.,uv.y*700.))));und=mix(und,bk,tr*.85);
    c=mix(c,und,smoothstep(.0,.3,u+.2*(vn(vec2(P.x*260.,1.))-.5)));}
  { float bk=WL-.006-.002*vn(vec2(P.x*140.,6.)); /* a bank of dry grass and willow at the water's edge */
    float gm=smoothstep(bk-px,bk+px,uv.y);vec3 gc=mix(vec3(.66,.5,.25),vec3(.36,.25,.12),smoothstep(bk,WL,uv.y));gc+=vec3(1.,.85,.6)*exp(-(uv.y-bk)/.0012)*.2;c=mix(c,gc,gm); }
  c=mix(c,hazeC(P,S),.12);return vec4(c,m);}
vec4 land(vec2 uv,vec2 P,vec2 S){vec4 o=vec4(0.);
  o=over(o,bells(uv,P,S));
  o=over(o,farRidge(uv,P,S));
  o=over(o,farWood(uv,P,S));
  { float f=fbm(vec2(P.x*9.+3.,uv.y*70.)+vec2(fbm3(P*14.)*1.5,0.)); /* a breath of mist lying along the valley floor */
    float band=exp(-pow((uv.y-.71)/.012,2.));o=over(o,vec4(mix(vec3(.84,.83,.87),vec3(1.,.9,.76),exp(-length(P-S)*2.)),smoothstep(.35,.75,f)*band*.55)); }
  o=over(o,wall(uv,P,S,1.));
  o=over(o,wall(uv,P,S,-1.));
  o=over(o,grove(uv,P,S));
  return o;}
vec4 scene(vec2 uv,vec2 P){vec2 S=vec2(sunp.x*asp,sunp.y);
  if(variant<.5){if(uv.y>WL+.004)return vec4(0.);return land(uv,P,S);}
  if(uv.y<WL)return vec4(0.); /* the lake: a still mirror, faintly rippled, darkening toward us */
  float k=uv.y-WL;float rp=(vn(vec2(P.x*40.,k*900./(.2+k*6.)))-.5)*.0006*(1.+k*10.); /* small ripples, growing toward us */
  vec2 ru=vec2(uv.x+rp/asp,WL-k*1.02);vec2 rP=vec2(ru.x*asp,ru.y);
  vec4 l=land(ru,rP,S);vec3 c=mix(skyR(ru.y,rP,S),l.rgb,l.a);
  c=c*.74+vec3(.0,.015,.025); /* water darkens what it mirrors */
  c=mix(c,mix(vec3(.08,.16,.2),skyR(.2,P,S)*.5,.4),smoothstep(.0,.21,k)*.42); /* clearer and darker close by */
  { float ln=smoothstep(.62,.9,vn(vec2(P.x*(28.-k*60.),k*(900.-k*1800.)+3.)));c=mix(c,skyR(.55,P,S)*.95,ln*.16*smoothstep(.0,.01,k)); } /* streaks of sky light on the swell */
  c+=vec3(1.,.9,.75)*exp(-k/.0018)*.25; /* the bright seam where the water meets the shore */
  return vec4(c,1.);}

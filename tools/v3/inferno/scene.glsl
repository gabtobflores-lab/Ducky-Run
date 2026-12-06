/* 1.2 Inferno, built like the Ice Halo: Tungurahua erupting at blue hour, its skyline traced column by column from a photograph (only the
   point list is kept). Rendered once on the phone, in three layers:
   variant 0: the cone, deep navy-black, laced with a filigree of incandescent lava in two fans as in the photograph, the rock glowing round it;
              the crater lip blazing, a column of fire over it and the plume's glowing, billowing base (the live overlay carries the plume on)
   variant 1: luminous blue-grey stratus wrapping the cone's foot, wisps crossing it, the tops nearest the lava warmed
   variant 2: the calm sea of cloud through the ball band, mid-dark blue, baked wide so it drifts */
vec3 lavaC(float h){h=clamp(h,0.,1.);vec3 c=mix(vec3(.05,.018,.016),vec3(.42,.04,.012),smoothstep(0.,.3,h));
 c=mix(c,vec3(.95,.3,.04),smoothstep(.25,.6,h));c=mix(c,vec3(1.,.72,.28),smoothstep(.55,.85,h));return mix(c,vec3(1.,.95,.82),smoothstep(.85,1.,h));}
float sat(float x){return clamp(x,0.,1.);}
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float tungH(float v){ /* Tungurahua's skyline, traced column by column from a photograph (v across, h up, in units of its height; v=0 mid-crater) */
  if(v<-2.379||v>1.621)return -1.;
  if(v<-2.259)return pl(v,vec2(-2.379,0.000),vec2(-2.259,0.047));
  if(v<-2.139)return pl(v,vec2(-2.259,0.047),vec2(-2.139,0.101));
  if(v<-2.019)return pl(v,vec2(-2.139,0.101),vec2(-2.019,0.158));
  if(v<-1.899)return pl(v,vec2(-2.019,0.158),vec2(-1.899,0.217));
  if(v<-1.779)return pl(v,vec2(-1.899,0.217),vec2(-1.779,0.278));
  if(v<-1.659)return pl(v,vec2(-1.779,0.278),vec2(-1.659,0.341));
  if(v<-1.539)return pl(v,vec2(-1.659,0.341),vec2(-1.539,0.407));
  if(v<-1.419)return pl(v,vec2(-1.539,0.407),vec2(-1.419,0.481));
  if(v<-1.299)return pl(v,vec2(-1.419,0.481),vec2(-1.299,0.536));
  if(v<-1.179)return pl(v,vec2(-1.299,0.536),vec2(-1.179,0.603));
  if(v<-1.059)return pl(v,vec2(-1.179,0.603),vec2(-1.059,0.693));
  if(v<-0.939)return pl(v,vec2(-1.059,0.693),vec2(-0.939,0.778));
  if(v<-0.819)return pl(v,vec2(-0.939,0.778),vec2(-0.819,0.859));
  if(v<-0.800)return pl(v,vec2(-0.819,0.859),vec2(-0.800,0.870));
  if(v<-0.770)return pl(v,vec2(-0.800,0.870),vec2(-0.770,0.887));
  if(v<-0.740)return pl(v,vec2(-0.770,0.887),vec2(-0.740,0.900));
  if(v<-0.710)return pl(v,vec2(-0.740,0.900),vec2(-0.710,0.911));
  if(v<-0.680)return pl(v,vec2(-0.710,0.911),vec2(-0.680,0.928));
  if(v<-0.650)return pl(v,vec2(-0.680,0.928),vec2(-0.650,0.944));
  if(v<-0.620)return pl(v,vec2(-0.650,0.944),vec2(-0.620,0.959));
  if(v<-0.590)return pl(v,vec2(-0.620,0.959),vec2(-0.590,0.971));
  if(v<-0.560)return pl(v,vec2(-0.590,0.971),vec2(-0.560,0.983));
  if(v<-0.530)return pl(v,vec2(-0.560,0.983),vec2(-0.530,0.991));
  if(v<-0.500)return pl(v,vec2(-0.530,0.991),vec2(-0.500,0.997));
  if(v<-0.470)return pl(v,vec2(-0.500,0.997),vec2(-0.470,0.992));
  if(v<-0.440)return pl(v,vec2(-0.470,0.992),vec2(-0.440,0.967));
  if(v<-0.410)return pl(v,vec2(-0.440,0.967),vec2(-0.410,0.944));
  if(v<-0.380)return pl(v,vec2(-0.410,0.944),vec2(-0.380,0.936));
  if(v<-0.350)return pl(v,vec2(-0.380,0.936),vec2(-0.350,0.934));
  if(v<-0.320)return pl(v,vec2(-0.350,0.934),vec2(-0.320,0.943));
  if(v<-0.290)return pl(v,vec2(-0.320,0.943),vec2(-0.290,0.978));
  if(v<-0.260)return pl(v,vec2(-0.290,0.978),vec2(-0.260,0.993));
  if(v<-0.230)return pl(v,vec2(-0.260,0.993),vec2(-0.230,0.990));
  if(v<-0.200)return pl(v,vec2(-0.230,0.990),vec2(-0.200,0.984));
  if(v<-0.170)return pl(v,vec2(-0.200,0.984),vec2(-0.170,0.981));
  if(v<-0.140)return pl(v,vec2(-0.170,0.981),vec2(-0.140,0.979));
  if(v<-0.110)return pl(v,vec2(-0.140,0.979),vec2(-0.110,0.976));
  if(v<-0.080)return pl(v,vec2(-0.110,0.976),vec2(-0.080,0.975));
  if(v<-0.050)return pl(v,vec2(-0.080,0.975),vec2(-0.050,0.975));
  if(v<-0.020)return pl(v,vec2(-0.050,0.975),vec2(-0.020,0.975));
  if(v<0.010)return pl(v,vec2(-0.020,0.975),vec2(0.010,0.975));
  if(v<0.040)return pl(v,vec2(0.010,0.975),vec2(0.040,0.976));
  if(v<0.070)return pl(v,vec2(0.040,0.976),vec2(0.070,0.978));
  if(v<0.100)return pl(v,vec2(0.070,0.978),vec2(0.100,0.982));
  if(v<0.130)return pl(v,vec2(0.100,0.982),vec2(0.130,0.985));
  if(v<0.160)return pl(v,vec2(0.130,0.985),vec2(0.160,0.988));
  if(v<0.190)return pl(v,vec2(0.160,0.988),vec2(0.190,0.992));
  if(v<0.220)return pl(v,vec2(0.190,0.992),vec2(0.220,0.996));
  if(v<0.250)return pl(v,vec2(0.220,0.996),vec2(0.250,1.000));
  if(v<0.280)return pl(v,vec2(0.250,1.000),vec2(0.280,0.990));
  if(v<0.310)return pl(v,vec2(0.280,0.990),vec2(0.310,0.964));
  if(v<0.340)return pl(v,vec2(0.310,0.964),vec2(0.340,0.943));
  if(v<0.370)return pl(v,vec2(0.340,0.943),vec2(0.370,0.924));
  if(v<0.400)return pl(v,vec2(0.370,0.924),vec2(0.400,0.896));
  if(v<0.430)return pl(v,vec2(0.400,0.896),vec2(0.430,0.866));
  if(v<0.450)return pl(v,vec2(0.430,0.866),vec2(0.450,0.846));
  if(v<0.550)return pl(v,vec2(0.450,0.846),vec2(0.550,0.768));
  if(v<0.650)return pl(v,vec2(0.550,0.768),vec2(0.650,0.689));
  if(v<0.750)return pl(v,vec2(0.650,0.689),vec2(0.750,0.613));
  if(v<0.850)return pl(v,vec2(0.750,0.613),vec2(0.850,0.556));
  if(v<0.950)return pl(v,vec2(0.850,0.556),vec2(0.950,0.502));
  if(v<1.050)return pl(v,vec2(0.950,0.502),vec2(1.050,0.442));
  if(v<1.150)return pl(v,vec2(1.050,0.442),vec2(1.150,0.382));
  if(v<1.250)return pl(v,vec2(1.150,0.382),vec2(1.250,0.318));
  if(v<1.350)return pl(v,vec2(1.250,0.318),vec2(1.350,0.258));
  if(v<1.450)return pl(v,vec2(1.350,0.258),vec2(1.450,0.199));
  if(v<1.550)return pl(v,vec2(1.450,0.199),vec2(1.550,0.140));
  if(v<1.621)return pl(v,vec2(1.550,0.140),vec2(1.621,0.106));
  return 0.;}
float bump(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v);}
float bankH(float x,float fi,float dep){float s1=mix(.05,.16,dep),s2=s1*.38;float big=0.,sm=0.;      // the Ice Halo's cloud-bank skyline
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bump((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bump((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float B=log(big)/14.,Sm=log(sm)/16.;return B*.75+.32*Sm*(.4+.6*B);}
vec4 bank(vec2 uv,vec2 P,float fi,float dep,float base,float A,vec2 S,vec3 lit,vec3 shade,vec3 haze,float hz,vec3 rimc){float x=P.x+fi*.37;float s1=mix(.05,.16,dep);
  float hh=bankH(x,fi,dep),fl=fbm(vec2(x/(s1*.18),uv.y/(A*.5)+fi*7.))-.5,top=base-A*hh,soft=A*mix(.18,.1,dep);float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)return vec4(0.);float dd=uv.y-top;
  float e=s1*.22,bsl=(bankH(x+e,fi,dep)-bankH(x-e,fi,dep))/(2.*e)*s1;float facing=clamp(.5-.6*bsl*clamp((P.x-S.x)/.06,-1.,1.),0.,1.);
  float ll=exp(-dd/(A*.9+.004))*(.55+.45*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.55*exp(-dd/(A*1.8+.01)),0.,1.);
  float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,dep),d2=uv.y-t2;if(d2>0.){float f2=exp(-d2/(A*.7+.003));ll=mix(ll*.82,max(ll,.55+.4*facing),f2*.75);}
  vec3 col=mix(shade,lit,ll);col=mix(col,rimc,facing*ll*.35);col+=lit*.5*exp(-max(dd,0.)/(A*.12+.002))*(.12+.25*facing);col=mix(col,haze,hz*(.6+.4*exp(-dd*30.)));return vec4(col,m);}
const float Y0=.435,HS=.175;
const float K=HS/.40;                                            /* the plume and fire column were drawn for a cone .40 high */
float XSf(){return .5+.11*HS/asp;}                               /* the crater's middle (v=-.11) at the centre of the screen */
float coneSky(float x){float v=(x-XSf())*asp/HS;float h=tungH(v);return h<0.?2.:Y0+(1.-h)*HS;}
float lavaHeat(float v,float h,out float glow){                 // the filigree of incandescent lava on the upper cone
  float s=max(tungH(v)-h,0.);
  float th0=(v+.11)/(.42+s*1.9);
  float th=th0*(1.+.5*s*s)+(vn(vec2(th0*2.4,s*4.))-.5)*.07*s+(vn(vec2(th0*6.,s*9.))-.5)*.025;   // gullies curving out with the slope, wandering
  float lf=exp(-pow((th+.42)/.32,2.))+.85*exp(-pow((th-.45)/.27,2.))+.4*exp(-pow((th-.02)/.15,2.));
  float fan=smoothstep(-1.1,-.82,th)*smoothstep(1.05,.8,th);
  float df=fbm(vec2(th*8.,s*4.-1.3));
  glow=sat(lf)*fan*exp(-s*3.4)*(.45+.55*df);                     // the rock itself glowing round the strands
  float heat=smoothstep(.45,.8,df)*exp(-s*3.4)*sat(lf)*.6;       // glowing debris
  if(fan*sat(lf+.15)<=.001||s>.7){glow=0.;return 0.;}
  for(int k=0;k<3;k++){float fk=float(k);
    float fq=k==0?15.:k==1?34.:8.;float f=(th+(vn(vec2(th*3.+fk*5.,s*6.))-.5)*(.012+.008*fk))*fq;float id=floor(f),fr=fract(f)-.5;id+=fk*100.;
    float len=k==0?(.07+.22*hs(vec2(id,1.))):k==1?(.04+.16*pow(hs(vec2(id,1.)),1.5)):(.25+.3*hs(vec2(id,1.)));
    float pick=k==0?.85*sat(lf):k==1?.9*sat(lf):.45*sat(lf);
    len*=fan*(.4+.6*sat(lf));
    float wob=(vn(vec2(id*1.7,s*7.))-.5)*.45;
    float wd=(k==0?.08+.07*hs(vec2(id,2.)):k==1?.06+.05*hs(vec2(id,2.)):.05)*(1.-s*.8)*1.7;
    float str=smoothstep(wd,wd*.25,abs(fr-wob))*step(hs(vec2(id,3.)),pick);
    float brk=smoothstep(.32,.62,vn(vec2(id*3.1,s*(26.+fk*14.))));          // breaking into rolling blocks
    str*=mix(1.,brk,smoothstep(k==0?.06:.03,k==0?.2:.14,s));
    float fall=sat(1.-s/max(len,.001));
    float sp=k==2?smoothstep(.9,.98,vn(vec2(id*7.,s*70.)))*step(len*.6,s)*step(s,len*1.25)*smoothstep(.1,.02,abs(fr-wob)):0.;   // sparks beyond the runners' ends
    heat=max(heat,max(str*pow(fall,.75)*(.55+.45*hs(vec2(id,4.)))*(k==0?1.:.85),sp*.8));}
  float rim=smoothstep(.035,.0,s)*smoothstep(-.5,-.36,v)*smoothstep(.28,.14,v);
  heat=max(heat,rim*(.55+.45*sat(lf))*(.7+.3*vn(vec2(v*50.,3.))));               // the crater lip blazing
  return heat;}
vec4 coneL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);
  float cx=XSf()-.11*HS/asp;
  if(y<Y0-.1)return o;                                             /* nothing up here: the plume above is live */
  // the fire column over the crater and the plume's glowing, billowing base
  if(abs(x-cx)*asp<.14*K&&y<Y0+.02*K){ vec2 r=vec2((x-cx)*asp,Y0+.004*K-y)/K;
    float colm=exp(-pow(r.x/(.006+r.y*.12),2.))*smoothstep(-.004,.006,r.y)*exp(-max(r.y,0.)*28.);
    for(int i=0;i<12;i++){float fi=float(i);float hh=.008+.05*pow(fi/11.,1.2);
      vec2 c=vec2((hs(vec2(fi,2.))-.5)*(.02+hh*.5)+hh*hh*2.2,hh);float rr=(.009+hh*.24)*(.75+.5*hs(vec2(fi,3.)));
      vec2 d=(r-c)/vec2(1.,.85);float L=length(d);if(L>rr*1.4)continue;
      float ang=atan(d.y,d.x);float e=L-rr*(.9+.14*vn(vec2(ang*2.5+fi*7.,fi))+.06*vn(vec2(ang*6.+fi,fi)))+(fbm3(vec2(P.x,y)*70.+fi)-.5)*.004;
      float a=smoothstep(.003,-.002,e);if(a<=0.)continue;
      float under=sat(-d.y/max(L,1e-4)*.8+.4);float hot=exp(-hh*34.);
      vec3 pc=mix(vec3(.13,.13,.18),vec3(.3,.32,.4),sat(d.y/max(L,1e-4)*.6+.4)*(1.-hot));
      pc=mix(pc,vec3(.62,.16,.08),sat(hot*1.3)*(.5+.5*under));pc=mix(pc,vec3(1.,.5,.16),pow(hot,2.)*under);
      o=over(o,vec4(pc,a*(.85-.45*fi/11.)));}
    o=over(o,vec4(lavaC(.9),sat(colm*1.1)));
    o.rgb+=vec3(1.,.42,.12)*exp(-length(r*vec2(1.,1.6))*45.)*.35*o.a; }
  float sk=coneSky(x);
  if(y>sk-.002){float v=(x-XSf())*asp/HS,h=1.-(y-Y0)/HS;float dep=(y-sk)/HS;
    float gul=ridge(vec2(v*9./(1.25-h),h*3.),3);
    vec3 cn=mix(vec3(.018,.024,.05),vec3(.042,.052,.09),gul*.6+.2*fbm3(vec2(v*30.,h*20.)));
    cn+=vec3(.12,.3,.36)*exp(-dep*140.)*.45+vec3(.07,.15,.26)*exp(-dep*10.)*.2;
    float glow;float heat=lavaHeat(v,h,glow);
    cn+=vec3(.45,.1,.03)*glow*.85+vec3(.6,.15,.04)*sat(heat*3.)*.25;
    cn=mix(cn,lavaC(.3+.7*heat),smoothstep(.05,.3,heat));
    float cd=length(vec2((x-cx)*asp/(.11*K),(y-Y0-.008*K)/(.02*K)));cn+=vec3(1.,.42,.12)*exp(-cd*cd*.8)*.35;
    float veil=smoothstep(.6,.7,y)*(.5+.5*fbm(vec2(P.x*6.,y*24.)+vec2(fbm3(vec2(P.x*3.,y*7.))*.8,0.)));
    cn=mix(cn,vec3(.28,.4,.6),veil*.8);                           // the cone dissolving into the cloud
    o=over(o,vec4(cn,smoothstep(sk,sk+.0013,y)));}
  return o;}
vec4 wrapL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);  // layered stratus wrapping the cone: luminous blue-grey, wisps crossing it, the top billowing higher on the left
  float cx=XSf()-.11*HS/asp;
  for(int i=0;i<4;i++){float fi=float(i);float wy=.635+fi*.022-.02*(1.-x)*(1.-fi*.2);
    vec2 q=vec2(P.x*(2.4-fi*.3)+fi*3.7,y*(46.-fi*8.)+fi*7.);float f=fbm(q+vec2(fbm3(q*vec2(.4,.6))*2.,0.));
    float band=exp(-pow((y-wy-.012*sin(P.x*4.+fi*2.)-.01*(fbm3(vec2(P.x*3.,fi))-.5))/(.006+fi*.003),2.));float a=smoothstep(.56,.85,f)*band*(.5+fi*.08);if(a<=.003)continue;
    vec3 c=mix(vec3(.3,.42,.6),vec3(.52,.64,.8),smoothstep(.55,.9,f));
    c+=vec3(.5,.16,.05)*exp(-pow((x-cx)/.22,2.))*(.5-fi*.1);
    o=over(o,vec4(c,a));}
  vec2 S=vec2(cx*asp,Y0);
  for(int i=0;i<3;i++){float fi=float(i),dep=.35+fi*.1;float tilt=.05*(1.-x)*(1.-x);
    float glow=exp(-pow((x-cx)/.24,2.))*(1.-fi*.3);
    vec3 lit=vec3(.5,.62,.8)-fi*vec3(.06,.06,.06);vec3 shade=vec3(.16,.24,.4)-fi*vec3(.02,.03,.04);
    vec3 rimc=mix(vec3(.3,.6,.62),vec3(1.,.52,.26),glow);
    vec4 b=bank(uv,P,fi+20.,dep,.715+fi*.024-tilt+.006*sin(P.x*2.+fi*1.7),.07+fi*.01,S,lit,shade,vec3(.3,.42,.6),.25-fi*.08,rimc);
    float bt=.715+fi*.024-tilt-.03;b.rgb+=vec3(.45,.14,.05)*glow*exp(-max(y-bt,0.)*35.)*.55;
    o=over(o,b);}
  return o;}
vec4 floorL(vec2 uv,vec2 P){vec4 o=vec4(0.);vec2 S=vec2(.5*asp,.4);   // the calm sea of cloud through the ball band: mid-dark blue, so the balls read
  for(int i=0;i<4;i++){float fi=float(i),dep=(fi*1.25+2.)/6.;
    vec3 lit=mix(vec3(.4,.5,.68),vec3(.22,.31,.48),pow(dep,.6));vec3 shade=mix(vec3(.1,.16,.29),vec3(.05,.08,.17),dep);
    vec4 b=bank(uv,P,fi+2.,dep,.72+pow(dep,1.5)*.27+.006*sin(P.x*2.+fi*1.7),mix(.03,.09,dep),S,lit,shade,vec3(.18,.27,.42),mix(.2,.0,dep),vec3(.25,.5,.55));
    o=over(o,b);}
  return o;}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5)return coneL(uv,P);
  if(variant<1.5)return wrapL(uv,P);
  return floorL(uv,P);}

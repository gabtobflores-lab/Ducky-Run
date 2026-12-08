/* 1.2 Inferno, built like the Ice Halo: Tungurahua erupting at blue hour, its skyline traced column by column from a photograph (only the
   point list is kept). Rendered once on the phone, in three layers:
   variant 0: the cone, deep navy-black, laced with fine strands of incandescent lava in two fans as in the photograph, the crater glowing
              from within (the ash column and its fire are live, in the sky)
   variant 1: luminous blue-grey stratus wrapping the cone's flanks, wisps crossing it, the billow tops nearest the lava warmed
   variant 2: the calm sea of cloud through the ball band, mid-dark blue, baked wide so it drifts */
vec3 lavaC(float h){h=clamp(h,0.,1.);vec3 c=mix(vec3(.05,.018,.016),vec3(.42,.04,.012),smoothstep(0.,.3,h));
 c=mix(c,vec3(.95,.3,.04),smoothstep(.25,.6,h));c=mix(c,vec3(1.,.72,.28),smoothstep(.55,.85,h));return mix(c,vec3(1.,.95,.82),smoothstep(.85,1.,h));}
float sat(float x){return clamp(x,0.,1.);}
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float tungH(float v){ /* Tungurahua's skyline, traced column by column from a photograph (v across, h up, in units of its height; v=0 mid-crater) */
  if(v<-2.314||v>1.843)return -1.;
  if(v<-2.170)return pl(v,vec2(-2.314,0.000),vec2(-2.170,0.068));
  if(v<-2.080)return pl(v,vec2(-2.170,0.068),vec2(-2.080,0.110));
  if(v<-1.990)return pl(v,vec2(-2.080,0.110),vec2(-1.990,0.153));
  if(v<-1.900)return pl(v,vec2(-1.990,0.153),vec2(-1.900,0.195));
  if(v<-1.810)return pl(v,vec2(-1.900,0.195),vec2(-1.810,0.238));
  if(v<-1.720)return pl(v,vec2(-1.810,0.238),vec2(-1.720,0.280));
  if(v<-1.630)return pl(v,vec2(-1.720,0.280),vec2(-1.630,0.323));
  if(v<-1.540)return pl(v,vec2(-1.630,0.323),vec2(-1.540,0.365));
  if(v<-1.450)return pl(v,vec2(-1.540,0.365),vec2(-1.450,0.397));
  if(v<-1.360)return pl(v,vec2(-1.450,0.397),vec2(-1.360,0.435));
  if(v<-1.270)return pl(v,vec2(-1.360,0.435),vec2(-1.270,0.473));
  if(v<-1.180)return pl(v,vec2(-1.270,0.473),vec2(-1.180,0.516));
  if(v<-1.090)return pl(v,vec2(-1.180,0.516),vec2(-1.090,0.569));
  if(v<-1.000)return pl(v,vec2(-1.090,0.569),vec2(-1.000,0.618));
  if(v<-0.910)return pl(v,vec2(-1.000,0.618),vec2(-0.910,0.701));
  if(v<-0.820)return pl(v,vec2(-0.910,0.701),vec2(-0.820,0.757));
  if(v<-0.730)return pl(v,vec2(-0.820,0.757),vec2(-0.730,0.819));
  if(v<-0.640)return pl(v,vec2(-0.730,0.819),vec2(-0.640,0.872));
  if(v<-0.550)return pl(v,vec2(-0.640,0.872),vec2(-0.550,0.914));
  if(v<-0.500)return pl(v,vec2(-0.550,0.914),vec2(-0.500,0.939));
  if(v<-0.470)return pl(v,vec2(-0.500,0.939),vec2(-0.470,0.951));
  if(v<-0.440)return pl(v,vec2(-0.470,0.951),vec2(-0.440,0.962));
  if(v<-0.410)return pl(v,vec2(-0.440,0.962),vec2(-0.410,0.974));
  if(v<-0.380)return pl(v,vec2(-0.410,0.974),vec2(-0.380,0.987));
  if(v<-0.350)return pl(v,vec2(-0.380,0.987),vec2(-0.350,0.999));
  if(v<-0.320)return pl(v,vec2(-0.350,0.999),vec2(-0.320,0.995));
  if(v<-0.290)return pl(v,vec2(-0.320,0.995),vec2(-0.290,0.987));
  if(v<-0.260)return pl(v,vec2(-0.290,0.987),vec2(-0.260,0.978));
  if(v<-0.230)return pl(v,vec2(-0.260,0.978),vec2(-0.230,0.974));
  if(v<-0.200)return pl(v,vec2(-0.230,0.974),vec2(-0.200,0.970));
  if(v<-0.170)return pl(v,vec2(-0.200,0.970),vec2(-0.170,0.967));
  if(v<-0.140)return pl(v,vec2(-0.170,0.967),vec2(-0.140,0.964));
  if(v<-0.110)return pl(v,vec2(-0.140,0.964),vec2(-0.110,0.962));
  if(v<-0.080)return pl(v,vec2(-0.110,0.962),vec2(-0.080,0.960));
  if(v<-0.050)return pl(v,vec2(-0.080,0.960),vec2(-0.050,0.958));
  if(v<-0.020)return pl(v,vec2(-0.050,0.958),vec2(-0.020,0.956));
  if(v<0.010)return pl(v,vec2(-0.020,0.956),vec2(0.010,0.956));
  if(v<0.040)return pl(v,vec2(0.010,0.956),vec2(0.040,0.956));
  if(v<0.070)return pl(v,vec2(0.040,0.956),vec2(0.070,0.956));
  if(v<0.100)return pl(v,vec2(0.070,0.956),vec2(0.100,0.956));
  if(v<0.130)return pl(v,vec2(0.100,0.956),vec2(0.130,0.957));
  if(v<0.160)return pl(v,vec2(0.130,0.957),vec2(0.160,0.959));
  if(v<0.190)return pl(v,vec2(0.160,0.959),vec2(0.190,0.961));
  if(v<0.220)return pl(v,vec2(0.190,0.961),vec2(0.220,0.964));
  if(v<0.250)return pl(v,vec2(0.220,0.964),vec2(0.250,0.966));
  if(v<0.280)return pl(v,vec2(0.250,0.966),vec2(0.280,0.972));
  if(v<0.310)return pl(v,vec2(0.280,0.972),vec2(0.310,0.978));
  if(v<0.340)return pl(v,vec2(0.310,0.978),vec2(0.340,0.984));
  if(v<0.370)return pl(v,vec2(0.340,0.984),vec2(0.370,0.981));
  if(v<0.400)return pl(v,vec2(0.370,0.981),vec2(0.400,0.961));
  if(v<0.430)return pl(v,vec2(0.400,0.961),vec2(0.430,0.928));
  if(v<0.460)return pl(v,vec2(0.430,0.928),vec2(0.460,0.915));
  if(v<0.490)return pl(v,vec2(0.460,0.915),vec2(0.490,0.895));
  if(v<0.500)return pl(v,vec2(0.490,0.895),vec2(0.500,0.883));
  if(v<0.590)return pl(v,vec2(0.500,0.883),vec2(0.590,0.797));
  if(v<0.680)return pl(v,vec2(0.590,0.797),vec2(0.680,0.726));
  if(v<0.770)return pl(v,vec2(0.680,0.726),vec2(0.770,0.658));
  if(v<0.860)return pl(v,vec2(0.770,0.658),vec2(0.860,0.595));
  if(v<0.950)return pl(v,vec2(0.860,0.595),vec2(0.950,0.538));
  if(v<1.040)return pl(v,vec2(0.950,0.538),vec2(1.040,0.490));
  if(v<1.130)return pl(v,vec2(1.040,0.490),vec2(1.130,0.437));
  if(v<1.220)return pl(v,vec2(1.130,0.437),vec2(1.220,0.380));
  if(v<1.310)return pl(v,vec2(1.220,0.380),vec2(1.310,0.326));
  if(v<1.400)return pl(v,vec2(1.310,0.326),vec2(1.400,0.269));
  if(v<1.490)return pl(v,vec2(1.400,0.269),vec2(1.490,0.217));
  if(v<1.580)return pl(v,vec2(1.490,0.217),vec2(1.580,0.163));
  if(v<1.670)return pl(v,vec2(1.580,0.163),vec2(1.670,0.107));
  if(v<1.760)return pl(v,vec2(1.670,0.107),vec2(1.760,0.052));
  if(v<1.843)return pl(v,vec2(1.760,0.052),vec2(1.843,0.000));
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
const float Y0=.445,HS=.16;                                      /* the summit and the cone's height on screen; the crater's middle at the centre */
float coneSky(float x){float v=(x-.5)*asp/HS;float h=tungH(v);return h<0.?2.:Y0+(1.-h)*HS;}
float lavaHeat(float v,float h,out float glow){                 // lava as the photograph shows it: bold, broken flows down the gullies, patchy near the crater
  float s=max(tungH(v)-h,0.);
  float th0=v/(.36+s*1.9);
  float th=th0*(1.+.5*s*s)+(vn(vec2(th0*2.4,s*4.))-.5)*.09*s+(vn(vec2(th0*6.,s*9.))-.5)*.03;   // gullies curving out with the slope, wandering
  float lf=exp(-pow((th+.42)/.32,2.))+.85*exp(-pow((th-.45)/.27,2.))+.4*exp(-pow((th-.02)/.15,2.));
  float fan=smoothstep(-1.1,-.82,th)*smoothstep(1.05,.8,th);
  float df=fbm(vec2(th*8.,s*4.-1.3));
  glow=sat(lf)*fan*exp(-s*3.5)*(.3+.7*df)*.8;                   // the rock warmed faintly round the flows
  if(fan*sat(lf+.15)<=.001||s>.6){glow=0.;return 0.;}
  float heat=smoothstep(.58,.86,df)*exp(-s*4.)*sat(lf)*.35;    // scattered glowing debris
  for(int k=0;k<2;k++){float fk=float(k);                        // the flows: one in a gully here and there, each starting a little below the rim and breaking up as it runs
    float fq=k==0?13.:24.;float f=(th+(vn(vec2(th*3.+fk*5.,s*5.))-.5)*.02)*fq;float id=floor(f)+fk*100.,fr=fract(f)-.5;
    float pick=k==0?.62*pow(sat(lf),1.2):.32*pow(sat(lf),1.5);if(hs(vec2(id,3.))>pick)continue;
    float s0=(.012+.09*hs(vec2(id,6.)))*(1.+fk*.6);
    float len=(k==0?.1+.26*hs(vec2(id,1.)):.05+.14*hs(vec2(id,1.)))*(.55+.45*sat(lf));
    float u=(s-s0)/len;if(u<0.||u>1.15)continue;
    float wob=(vn(vec2(id*1.7,s*6.))-.5)*.4+.12*sin(s*20.+id);
    float wd=(k==0?.22+.16*hs(vec2(id,2.)):.12+.08*hs(vec2(id,2.)))*mix(1.1,.4,sat(u))*(1.-s*.5);
    float core=smoothstep(wd,wd*.2,abs(fr-wob));
    float seg=smoothstep(.3,.55,vn(vec2(id*3.1,s*18.)));          // broken into blocks and gaps
    float along=smoothstep(0.,.07,u)*(1.-smoothstep(.85,1.15,u))*(1.+.45*exp(-pow((u-.78)/.14,2.)));   // brightest at the hot front
    heat=max(heat,core*(.5+.5*hs(vec2(id,4.)))*mix(.45,1.,seg)*along*(k==0?1.:.75));}
  float dense=sat(lf)*fan*exp(-s*5.)*smoothstep(.45,.75,fbm(vec2(th*5.,s*3.)+.7));   // irregular patches of glowing rock just under the crater
  heat=max(heat,dense*(.35+.5*smoothstep(.4,.8,vn(vec2(th*40.,s*14.)))));
  float rim=smoothstep(.022,.0,s)*smoothstep(-.4,-.26,v)*smoothstep(.4,.26,v);
  heat=max(heat,rim*(.12+.2*sat(lf))*(.6+.4*vn(vec2(v*50.,3.))));                // the crater lip lit from within, gently
  return heat;}
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;}   /* rotated octaves: no boxy shapes */
vec4 coneL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);
  /* painted the way the Ice Halo's Matterhorn is: two big faces, the left turned to the aurora and lit cold teal-grey, the right in deep navy shade,
     crisp-edged ribs of ash and rock running down the fall lines with dark gullies between them, a lit skyline, haze swallowing the foot;
     the lava lies in the gullies, its glow the one warm accent */
  float sk=coneSky(x);
  if(y>sk-.002){float v=(x-.5)*asp/HS,h=1.-(y-Y0)/HS;float dep=(y-sk)/HS;float s=max(tungH(v)-h,0.);
    float th=v/(.36+s*1.9);                                        // across the fall lines, which fan out from the crater as on a cone
    float aa=.025;
    vec2 w=vec2(th*9.,s*2.6);w+=vec2(rfb(w*.5+1.),0.)*.8;            /* gently wandering fall lines */
    float r1=1.-abs(rfb(w)*2.-1.),r2=1.-abs(rfb(w*vec2(1.9,1.3)+5.)*2.-1.);
    float rib=max(smoothstep(.8-aa,.8+aa,r1),smoothstep(.86-aa,.86+aa,r2)*.8);   // the ribs standing proud
    float gul=smoothstep(.3+aa,.3-aa,r1)*.8;                         // the gullies between them
    float side=smoothstep(.5,-.9,th+.15*(rfb(vec2(s*6.,3.))-.5));    /* the left face turned to the light, the right face away */
    float pl=smoothstep(.42,.6,rfb(vec2(th*3.,s*2.)+11.));          // broad planes, some turned a little more to the light
    vec3 shd=mix(vec3(.026,.033,.068),vec3(.04,.05,.095),pl*.6);
    vec3 lit=mix(vec3(.045,.058,.11),vec3(.07,.088,.15),pl*.6);
    vec3 cn=mix(shd,lit,side*.8+.2*pl);   // dark navy rock, as at blue hour: the faces told apart by value, not colour
    cn=mix(cn,cn*1.4+vec3(.004,.008,.016),rib*(.5+.5*side));   // ribs catching the light, crisply
    cn=mix(cn,cn*.55,gul);                                          // gullies in shadow
    cn+=vec3(.12,.3,.36)*exp(-dep*140.)*.45+vec3(.07,.15,.26)*exp(-dep*10.)*.2;   // the skyline caught by the blue hour           // the skyline lit by the aurora
    float glow;float heat=lavaHeat(v,h,glow);
    cn+=vec3(.36,.07,.025)*glow*.55;
    cn=mix(cn,lavaC(.28+.64*heat),smoothstep(.05,.3,heat));
    float cd=length(vec2(v/.34,(dep-.02)/.05));cn+=vec3(1.,.4,.12)*exp(-cd*cd*.9)*.2;   // the crater glowing from within
    cn=mix(cn,vec3(.16,.24,.38),smoothstep(.35,.0,h)*.3);             // haze swallowing the foot, bluer with distance
    float veil=smoothstep(.57,.66,y)*(.5+.5*fbm(vec2(P.x*6.,y*24.)+vec2(fbm3(vec2(P.x*3.,y*7.))*.8,0.)));
    cn=mix(cn,vec3(.28,.4,.6),veil*.8);                           // the cone dissolving into the cloud
    o=vec4(cn,smoothstep(sk,sk+.0013,y));}
  return o;}
vec4 wrapL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);  // layered stratus wrapping the cone: luminous blue-grey, wisps crossing it, the top billowing higher on the left
  float cx=.5;
  for(int i=0;i<4;i++){float fi=float(i);float wy=.6+fi*.022-.025*(1.-x)*(1.-fi*.2);
    vec2 q=vec2(P.x*(2.4-fi*.3)+fi*3.7,y*(46.-fi*8.)+fi*7.);float f=fbm(q+vec2(fbm3(q*vec2(.4,.6))*2.,0.));
    float band=exp(-pow((y-wy-.012*sin(P.x*4.+fi*2.)-.01*(fbm3(vec2(P.x*3.,fi))-.5))/(.006+fi*.003),2.));float a=smoothstep(.56,.85,f)*band*(.5+fi*.08);if(a<=.003)continue;
    vec3 c=mix(vec3(.3,.42,.6),vec3(.52,.64,.8),smoothstep(.55,.9,f));
    c+=vec3(.5,.16,.05)*exp(-pow((x-cx)/.22,2.))*(.5-fi*.1);
    o=over(o,vec4(c,a));}
  vec2 S=vec2(cx*asp,.415);
  for(int i=0;i<3;i++){float fi=float(i),dep=.35+fi*.1;float tilt=.05*(1.-x)*(1.-x);
    float glow=exp(-pow((x-cx)/.24,2.))*(1.-fi*.3);
    vec3 lit=vec3(.5,.62,.8)-fi*vec3(.06,.06,.06);vec3 shade=vec3(.16,.24,.4)-fi*vec3(.02,.03,.04);
    vec3 rimc=mix(vec3(.3,.6,.62),vec3(1.,.52,.26),glow);
    vec4 b=bank(uv,P,fi+20.,dep,.68+fi*.026-tilt+.006*sin(P.x*2.+fi*1.7),.07+fi*.01,S,lit,shade,vec3(.3,.42,.6),.25-fi*.08,rimc);
    float bt=.68+fi*.026-tilt-.03;b.rgb+=vec3(.45,.14,.05)*glow*exp(-max(y-bt,0.)*35.)*.55;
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

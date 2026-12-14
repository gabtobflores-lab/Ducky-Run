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
float tungW(float v){return tungH(v*(1.+.85*exp(-v*v*2.2)));}   /* the traced skyline with its summit drawn in to a proper crater: the upper slopes rise steeply into it, as Tungurahua's do */
float coneSky(float x){float v=(x-.5)*asp/HS;float h=tungW(v);if(h<0.)return 2.;
  h+=(.008*(vn(vec2(v*11.,4.))-.5)+.003*(vn(vec2(v*29.,7.))-.5))*smoothstep(1.,.2,abs(v));   /* a rough, broken skyline: jagged near the crater, smoother down the long flanks */
  return Y0+(1.-h)*HS;}
float lavaHeat(float v,float h,out float glow){                 /* lava as the photographs show it: braided rivers pouring down the left flank (thinner ones on the right), white-gold
                                                                   at the core, orange, red at the edges; glowing debris streaked over the upper slopes; the crater lip blazing */
  float s=max(tungW(v)-h,0.);if(s>.75){glow=0.;return 0.;}
  float th=v/(.36+s*1.9);                                          // across the fall lines, fanning out from the crater
  float heat=0.;glow=0.;
  /* the crust: plates of cooled rock stretched along the flow, split by glowing cracks (one cellular pass shared by every river) */
  vec2 cq=vec2(th*26.,s*9.);vec2 ci=floor(cq),cf=fract(cq);float F1=8.,F2=8.;
  for(int j=-1;j<=1;j++)for(int k=-1;k<=1;k++){vec2 o=vec2(float(k),float(j));vec2 r=o+.15+.7*vec2(hs(ci+o+.5),hs(ci+o+9.1))-cf;float dd=dot(r,r);if(dd<F1){F2=F1;F1=dd;}else if(dd<F2)F2=dd;}
  float plate=smoothstep(.02,.14,sqrt(F2)-sqrt(F1));               // 0 in a crack, 1 on a plate
  for(int i=0;i<9;i++){float fi=float(i);bool L=i<6;              // braided threads: six down the left flank, three down the right
    float c0=L?-.5+(hs(vec2(fi,1.))-.5)*.34:.48+(hs(vec2(fi,1.))-.5)*.26;
    float c=c0+.07*sin(s*(9.+5.*hs(vec2(fi,2.)))+fi*2.1)+.05*(vn(vec2(fi*3.,s*7.))-.5)+(L?-.12:.1)*s;   // wandering, braiding together and apart, spreading as they run
    float len=(L?.62:.36)*(.55+.45*hs(vec2(fi,3.))),s0=.006+.03*hs(vec2(fi,4.));
    float u=(s-s0)/len;if(u<0.||u>1.2)continue;
    float w=(L?.06:.04)*(.6+.6*hs(vec2(fi,5.)))*(1.-.5*sat(u))+.006;   // narrowing as it runs
    float d=abs(th-c)/w;
    float along=smoothstep(0.,.05,u)*(1.-smoothstep(.75,1.15,u))*(.75+.25*vn(vec2(fi*5.,s*30.)));   // fading where it cools; a little broken
    float cool=sat(u*1.3+smoothstep(.1,.8,d)*.6-.15+.25*(vn(vec2(th*40.,s*20.+fi))-.5));   // cooler toward its edges and down the run
    float crust=1.-plate*smoothstep(.15,.55,cool);                    // the crust closing over it as it cools, the cracks still glowing
    float edgeR=1.+.35*(vn(vec2(th*90.,s*60.+fi*3.))-.5);              // a ragged edge
    heat=max(heat,smoothstep(edgeR,.5,d)*along*mix(.2,1.,crust)*(1.-.4*sat(u))*(.65+.35*smoothstep(.7,0.,d)));
    glow=max(glow,exp(-d*d*.3)*along*(1.-.5*sat(u)));}            // the rock round it warmed
  { vec2 q=vec2(th*18.,s*16.);vec2 gi=floor(q),gf=fract(q);        /* glowing debris: short streaks rolling down the upper slopes */
    float hh=hs(gi+7.);if(hh>.72){vec2 pc=vec2(.25+.5*hs(gi+1.),.2+.4*hs(gi+2.));vec2 dq=(gf-pc)*vec2(1.,.55);float dd=length(dq);
      heat=max(heat,smoothstep(.13,.03,dd)*exp(-s*4.5)*smoothstep(1.3,.5,abs(th))*(.45+.55*(hh-.72)/.28)*smoothstep(.0,.03,s));glow=max(glow,smoothstep(.4,.0,dd)*exp(-s*4.)*.3);} }   // glowing blocks bounding down the slopes, trailing streaks
  float rim=smoothstep(.03,.0,s)*smoothstep(-.42,-.3,v)*smoothstep(.42,.3,v);
  heat=max(heat,rim*(.55+.45*vn(vec2(v*60.,3.))));                // the crater lip lit from within
  glow=max(glow,exp(-s*14.)*smoothstep(-.6,-.25,v)*smoothstep(.6,.25,v));
  return heat;}
float rf3(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<3;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.875;}   /* three octaves: big clean shapes */
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;}   /* rotated octaves: no boxy shapes */
float sminS(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float footCore(vec2 D){                                          /* the ash column's foot heaped over the crater's near rim, exactly as the sky shader draws it: the cone opens here so the live smoke is seen in front of it */
  float d=length((D-vec2(-.012,-.014))*vec2(.7,1.))-.011;d=sminS(d,length(D-vec2(.016,-.015))-.011,.007);
  d=sminS(d,length(D-vec2(-.036,-.019))-.007,.006);d=sminS(d,length(D-vec2(.038,-.021))-.007,.006);return d;}
vec4 coneL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);
  /* painted the way the Ice Halo's Matterhorn is, at night: big planes clearly told apart (the faces turned up and left catch the aurora's cool light,
     the rest in deep shadow), crisp ribs of rock down the fall lines with dark gullies between, pale ash streaked down the slopes, a lit skyline,
     the lava's warm light on the rock round it, haze swallowing the foot */
  float sk=coneSky(x);
  if(y>sk-.002){float v=(x-.5)*asp/HS,h=1.-(y-Y0)/HS;float dep=(y-sk)/HS;float s=max(tungW(v)-h,0.);
    float th=v/(.36+s*1.9);                                          // across the fall lines, fanning out from the crater
    /* painted as Cherry Blossom's Fuji is: a smooth cone graded softly from its lit face (up and left, toward the aurora) to its shaded face, no lines;
       and a cap of pale ash over the upper cone, painted in a few crisp tones, its lower edge breaking into long streaks down the gullies */
    float tl=v-.42*(1.-h)-.02;float side=1.-smoothstep(-.09,.09,tl);   // the soft turn from light to shade, running down and a little right from the crater
    float sideC=1.-smoothstep(-.025,.025,tl+.02*(rfb(vec2(h*9.,3.))-.5));   /* as the Matterhorn: the ridge between its two faces a crisp line, not a blur */
    float LS=mix(side,sideC,.7);                                       // the cone's two big faces: up-left toward the aurora, the rest in shade
    /* depth as the foothills have it: the cone built of a few great faces fanning down from the summit, each a flat plane split from the next by
       a crisp, wandering ridge, lit by how far it turns toward the aurora (up and left), so the volcano reads as solid rock with form */
    float wob=.13*(rfb(vec2(h*2.6,th*.8)+3.)-.5)+.015*(rfb(vec2(h*9.,th*2.)+8.)-.5);
    float q=(th+wob)/.27+.5,qn=floor(q),qf=fract(q);
    float aa=1.6/(res.y*HS*(.36+1.9*s)*.27);
    #define FTONE(N) clamp(.5-.55*sin(clamp((N)*.27*1.1,-1.45,1.45))+.16*(hs(vec2((N),17.))-.5),0.,1.)
    float lt=mix(FTONE(qn-1.),FTONE(qn),smoothstep(0.,aa,qf));
    float R0=lt,face=lt;
    float ribA=smoothstep(.1,.35,h)*smoothstep(.97,.78,h)*smoothstep(1.9,1.1,abs(th));
    lt=mix(lt,lt*LS,.3);
    vec3 bodyL=mix(vec3(.3,.31,.48),vec3(.17,.17,.29),smoothstep(.85,.1,h)),bodyS=mix(vec3(.1,.085,.16),vec3(.07,.06,.125),smoothstep(.85,.2,h));
    vec3 cn=mix(bodyS,bodyL,lt);
    /* ribs and gullies radiating down from the crater, as on every stratovolcano: each rib's left side turned to the aurora and lit, a crisp crest, its right side in shadow */
    float gq=th*6.5+wob*4.+.7*(rfb(vec2(h*2.5,th*1.2)+2.)-.5);
    float g0=vn(vec2(gq,1.7)),g1=vn(vec2(gq+.06,1.7));
    float ribM=smoothstep(.12,.45,h)*smoothstep(2.2,1.2,abs(th));
    float rib=smoothstep(-.006,.01,g1-g0);
    cn=mix(cn,mix(cn*.62,cn*1.25+vec3(.03,.06,.1),rib),ribM*.85);
    { float ash=smoothstep(.5,.56,R0*.75+.3*smoothstep(.3,.85,h)+.25*(rfb(vec2(th*4.,h*5.)+9.)-.5))*smoothstep(.2,.8,face)*ribA;   // pale ash lying on the lit faces, more of it higher up
      cn=mix(cn,mix(vec3(.11,.09,.17),mix(vec3(.24,.24,.36),vec3(.36,.37,.5),smoothstep(.3,.8,h)),LS),ash*.85); }
    cn*=.97+.05*rfb(vec2(v*1.5,h*1.5)+4.);                           // broad, quiet variation in the slopes
    float bw=rfb(vec2(th*22.,h*4.))-.5;                               // a brushed wobble along the fall lines
    float stk=0.;for(int k=-2;k<=2;k++){float fk=float(k);stk+=rfb(vec2(th*30.+bw*.6,(h+fk*.03)*2.2)+7.)*(1.-abs(fk)*.25);}stk/=3.5;   // long streaks smeared down the slope
    float mp=smoothstep(.38,.9,h)*.9+.38*(.5-g0)*smoothstep(.25,.75,h)*smoothstep(2.,1.,abs(th))+(stk-.5)*.85*smoothstep(.15,.6,h)*smoothstep(1.6,.7,abs(th))+bw*.05;   // the streaks only down the upper cone, not the far flanks   // where the ash lies: all over the top, streaking down the gullies
    float ashM=smoothstep(.47,.51,mp)*step(s,.6);   // the snow's edge: crisp, as the Matterhorn's is
    float t1=smoothstep(.62,.66,mp+side*.18);                         // its lit tone where it faces the aurora
    /* the snow-capped cone (as Tungurahua and Villarrica stand): snow down the upper slopes and streaking the gullies, painted in two crisp tones,
       lavender-white on the faces turned to the aurora, deep blue-violet in shade; pink-orange where the fire lights it; melted back round the hot crater */
    float melt=smoothstep(.03,.12,s);                                  // bare, hot rock right round the crater
    vec3 snS=vec3(.3,.3,.47),snL=vec3(.72,.75,.9);
    vec3 acol=mix(snS,snL,clamp(t1*(.35+.65*side)+.15*side,0.,1.)*mix(1.,.35+.75*rib,smoothstep(.95,.6,h)));   // the snow striated by the ribs under it
    acol=mix(acol,acol*vec3(1.25,.82,.72)+vec3(.3,.08,.02),exp(-s*5.)*.8); // the snow near the top lit pink-orange by the crater and the plume above it
    vec3 scor=mix(vec3(.09,.06,.08),vec3(.19,.14,.17),t1*(.4+.6*side));float rub=smoothstep(.7,.88,rfb(vec2(th*38.,h*11.)+2.))*exp(-s*7.);   // the summit itself: dark scoria strewn with glowing rubble
    scor=mix(scor,lavaC(.35+.5*rub),smoothstep(.0,.4,rub)*.85)+vec3(.42,.15,.04)*exp(-s*4.);
    acol=mix(scor,acol,melt);
    cn=mix(cn,acol,ashM);
    cn=mix(cn,cn*.62,(1.-ashM)*smoothstep(.45,.5,mp)*.8);               // a soft shadow just below the snow's edge
    /* rough rock: lumpy relief at several scales, lit from the upper left, strongest round the summit and dying away down the slopes */
    float rk=.35+.65*exp(-s*3.5);
    vec2 rq=vec2(P.x*58.,y*70.)+vec2(rfb(vec2(P.x*14.,y*17.))*1.2,0.);float e=.12;   // even lumps, the same size in every direction
    float r0=rfb(rq)*.6+rfb(rq*2.7+5.)*.3+vn(rq*7.+9.)*.1,rx=rfb(rq+vec2(e,0.))*.6+rfb((rq+vec2(e,0.))*2.7+5.)*.3+vn((rq+vec2(e,0.))*7.+9.)*.1,ry=rfb(rq+vec2(0.,e))*.6+rfb((rq+vec2(0.,e))*2.7+5.)*.3+vn((rq+vec2(0.,e))*7.+9.)*.1;
    float bump=clamp(.5+((r0-rx)*.9+(r0-ry)*.6)*5.,0.,1.);           // which way each lump faces: toward the light, up and left, or away
    cn*=mix(1.,.9+.2*bump,rk*.5);                                       // lumps catching the light, hollows in shadow
         // and patches of rougher, darker scoria
    float lit=lt;
    float rs=smoothstep(-.2,.6,v);                                    // which side of the summit: the right turns toward the red glow behind
    cn+=mix(vec3(.2,.42,.46),vec3(.62,.22,.12),rs)*exp(-dep*150.)*.6+mix(vec3(.05,.17,.22),vec3(.26,.06,.12),rs)*exp(-dep*14.)*.22;   // the skyline: cool where the aurora catches it, warm red toward the glow
    float glow;float heat=lavaHeat(v,h,glow);
    cn+=vec3(.6,.14,.04)*glow*(.35+.65*lit)*.7+vec3(.32,.07,.02)*glow*.6;   // the lava's light on the rock round it, strongest on the ribs facing it
    cn=mix(cn,lavaC(.42+.78*heat),smoothstep(.04,.22,heat));   // white-gold at the hottest cores
    float cd=length(vec2(v/.36,(dep-.015)/.04));cn+=vec3(1.,.42,.12)*exp(-cd*cd)*.35;   // the crater blazing
    cn=mix(cn,vec3(.16,.22,.36),smoothstep(.35,.0,h)*.3);
    float veil=smoothstep(.57,.66,y)*(.5+.5*fbm(vec2(P.x*6.,y*24.)+vec2(fbm3(vec2(P.x*3.,y*7.))*.8,0.)));
    cn*=.97+.06*fbm(vec2(P.x*16.,y*44.)+3.);                              // a quiet painterly grain, as the clouds and smoke have
    cn=mix(cn,vec3(.09,.08,.15),.12);                                    /* the body kept cool and clean: a dark violet silhouette, no warm haze muddying it */
    cn=mix(cn,vec3(.36,.27,.4),smoothstep(.56,.635,y)*.55);              /* its foot melting into the violet mist over the sea of cloud, as Fuji's base does */
    cn+=vec3(.11,.035,.02)*exp(-s*6.)*(.5+.5*smoothstep(-.4,.4,v));       // the plume's glow, only on the summit it hangs over
    cn+=vec3(.95,.34,.1)*exp(-s*9.)*(.12+.3*lit);   /* the eruption lighting the summit round the crater only: the flanks stay the night's blue-violet */
    cn=mix(cn,mix(vec3(.24,.24,.4),vec3(.5,.2,.12),exp(-abs(P.x-.5*asp)*3.)),veil*.8);   // the cone dissolving into the sea of cloud, its haze reddened round the fire
    vec2 FD=vec2((x-.5)*asp,y-Y0-.024);float fc=footCore(FD)+.004*(vn(FD*70.)-.5)+.002*(vn(FD*160.+3.)-.5);   // the smoke's foot, a billowing edge
    o=vec4(cn,smoothstep(sk,sk+.0013,y)*smoothstep(-.006,.0,fc));}
  /* depth, as the Ice Halo has it: a far range behind, pale in the violet haze, and dark foothills standing in front of the volcano's foot,
     rimmed by the fire on the sides that face it and by the aurora on the others, settling into the sea of cloud */
  { float fx=P.x;float rH=.6-.045*(.6+.4*sin(fx*2.3+1.))*(.55+.45*vn(vec2(fx*5.,2.)))-.012*ridge(vec2(fx*9.,4.),4);   // the far range
    float rm=smoothstep(rH-px,rH+px,y)*step(y,.66);
    vec3 rc=mix(vec3(.3,.23,.38),vec3(.36,.27,.42),smoothstep(rH,.64,y));rc+=vec3(.3,.12,.08)*exp(-abs(P.x-.5*asp)*2.)*.25;
    rc+=vec3(.5,.42,.6)*exp(-(y-rH)/.003)*.25;                        // its skyline catching the light
    o=over(vec4(rc,rm),o); }
  /* the foothills: a broken range of older volcanic rock spread across the foot, two rows deep, irregular summits, saddles and spurs; each peak's
     faces split crisply, the face toward the volcano lit by its fire, the far face in violet shadow, rimmed by the aurora. Back row first */
  for(int r=0;r<2;r++){float fr=float(r);float base=.652+.006*fr,cx=.5*asp;
    float best=0.,bc=0.,ba=0.,bs=0.;
    for(int i=0;i<6;i++){float fi=float(i)+fr*11.;
      float c=(-.08+(float(i)+.1+.8*hs(vec2(fi,3.)))/6.*1.16)*asp;   // spread across the whole foot
      float off=abs(c-cx)/asp;float env=fr<.5?smoothstep(.1,.3,off):smoothstep(.17,.36,off);   // low before the volcano's middle, rising to the sides
      float a=(fr<.5?.1:.115)*(.55+.45*hs(vec2(fi,5.)))*env;if(a<.03)continue;
      float w=(.13+.1*hs(vec2(fi,7.)))*asp,sk=(hs(vec2(fi,9.))-.5)*.9;   // broad, overlapping, lopsided: a massif, not a row of teeth
      float d=P.x-c;d*=d<0.?1.+sk:1.-sk;float hp=a*pow(max(0.,1.-abs(d)/w),1.2);
      if(hp>best){best=hp;bc=c;ba=a;bs=sk;}}
    if(best<=.0005)continue;
    float jag=(.16*ridge(vec2(P.x*44.,fr*5.+1.),3)+.06*ridge(vec2(P.x*130.,fr*3.),2)-.12)*ba*smoothstep(0.,.4*ba,best);   // a broken, jagged crest
    float top=base-best-jag;float fm=smoothstep(top-px,top+px,y)*step(y,.672);if(fm<=0.)continue;
    float dd=y-top,pt=base-ba;float sd=sign(bc-cx+1e-4);
    float xs=bc+bs*.08*(y-pt)/max(ba,.01)+.5*(y-pt)*(ridge(vec2(y*30.,bc*9.),3)-.45);   // the ridge line running down from the summit, wandering
    float faceT=smoothstep(-.002,.002,(xs-P.x)*sd);                   // the face toward the volcano
    float g2=1.-abs(rfb(vec2(P.x*30.+y*18.*sd,y*12.)+bc*17.+fr*5.)*2.-1.);float spur=smoothstep(.8,.84,g2)*smoothstep(.006,.025,dd);   // crisp spurs and gullies across each face
    float lt=clamp(faceT+spur*(faceT>.5?-.55:.55),0.,1.);
    vec3 fc=mix(vec3(.045,.038,.075),vec3(.14,.085,.1),lt);
    fc=mix(fc,fc*.7,smoothstep(.55,.62,rfb(vec2(P.x*60.,y*80.)+fr))*.6);   // rough, broken rock
    { float hr=1.-dd/max(ba,.01),snw=smoothstep(.5,.56,hr*.8+.35*g2+.12*(rfb(vec2(P.x*40.,y*30.)+fr*3.)-.5))*smoothstep(-.1,.2,hr);   // snow on their upper slopes and down the gullies, as the volcano wears it
      fc=mix(fc,mix(vec3(.24,.24,.4),mix(vec3(.58,.58,.76),vec3(.9,.58,.5),.35*exp(-abs(P.x-cx)/asp*2.5)),lt),snw*(1.-.25*(1.-fr))); }
    fc+=mix(vec3(.25,.38,.46),vec3(1.,.4,.14),faceT)*exp(-dd/.0022)*.55;   // the rim: fire-lit toward the volcano, aurora-lit away from it
    fc+=vec3(.55,.15,.04)*exp(-dd/.03)*faceT*.28*exp(-abs(P.x-cx)/asp*2.);   // the volcano's glow on its near faces
    fc=mix(fc,vec3(.3,.23,.38),(1.-fr)*.38);                          // the back row paler in the violet haze
    fc=mix(fc,vec3(.36,.27,.4),smoothstep(.6,.65,y)*.55);              // its foot in the cloud's mist
    o=over(o,vec4(fc,fm));}
  return o;}
vec4 wrapL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);  // layered stratus wrapping the cone: luminous blue-grey, wisps crossing it, the top billowing higher on the left
  float cx=.5;
  for(int i=0;i<4;i++){float fi=float(i);float wy=.6+fi*.022-.025*(1.-x)*(1.-fi*.2);
    vec2 q=vec2(P.x*(2.4-fi*.3)+fi*3.7,y*(46.-fi*8.)+fi*7.);float f=fbm(q+vec2(fbm3(q*vec2(.4,.6))*2.,0.));
    float band=exp(-pow((y-wy-.012*sin(P.x*4.+fi*2.)-.01*(fbm3(vec2(P.x*3.,fi))-.5))/(.006+fi*.003),2.));float a=smoothstep(.56,.85,f)*band*(.5+fi*.08);if(a<=.003)continue;
    vec3 c=mix(vec3(.3,.42,.6),vec3(.52,.64,.8),smoothstep(.55,.9,f));
    c+=vec3(.5,.16,.05)*exp(-pow((x-cx)/.22,2.))*(.5-fi*.1);
    o=over(o,vec4(c,a));}
  /* (no opaque banks here: the sea of cloud below carries the cone's foot) */
  return o;}
vec4 floorL(vec2 uv,vec2 P){   /* the sea of cloud, painted as the Ice Halo's is (rows of banks: round swells, smaller billows riding on them, each lit at its crown, a second
                                 line of billows folded inside), relit for this night: the crowns silvered by the aurora's cool light, the bodies deep blue-violet, and the
                                 eruption's orange glow on the clouds nearest the volcano, fading with distance. Rows nearest first, so a covered point is done */
  const float HZS=.628;vec3 acc=vec3(0.);float rem=1.;float cx=.5*asp;
  for(int jj=0;jj<7;jj++){float fi=6.-float(jj);float dep=fi/6.;float x=P.x+fi*.37;
    float s1=mix(.05,.16,dep);float base=HZS+.016+pow(dep,1.3)*.27+.006*sin(P.x*(2.6-dep)+fi*1.7);float A=mix(.022,.11,dep);
    if(uv.y<base-A*1.2-.01)continue;
    float hh=bankH(x,fi,dep);float fl=fbm(vec2(x/(s1*.18),uv.y/(A*.5)+fi*7.))-.5;float top=base-A*hh;float soft=A*mix(.18,.1,dep);
    float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)continue;float dd=uv.y-top;
    float e=s1*.22,bsl=(bankH(x+e,fi,dep)-bankH(x-e,fi,dep))/(2.*e)*s1;float facing=clamp(.5-.6*bsl,0.,1.);   // swells turned up and to the left, toward the aurora
    float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
    float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,dep),d2=uv.y-t2;if(d2>0.){float f2=exp(-d2/(A*.6+.003));ll=mix(ll*.8,max(ll,.55+.4*facing),f2*.75);}
    float calm=smoothstep(.69,.73,uv.y)*smoothstep(.87,.83,uv.y);ll=mix(ll,.38+.3*ll,calm*.5);   // where the balls play: calm, mid-light
    vec3 shade=mix(vec3(.22,.2,.38),vec3(.11,.11,.27),dep),lit=mix(vec3(.82,.82,.96),vec3(.88,.9,1.),dep),haze=vec3(.3,.28,.46);   /* a luminous floor, as every benchmark has: silvered crowns, violet shade */
    vec3 col=mix(shade,lit,ll);
    float ew=exp(-abs(P.x-cx)*mix(2.6,1.5,dep))*exp(-dep*1.3);       // the eruption's light: strongest on the clouds nearest the volcano
    col=mix(col,col*vec3(1.4,.72,.5)+vec3(.45,.1,.025),ew*(.4+.6*ll));
    col+=mix(vec3(1.,.5,.25),vec3(.7,.86,.95),smoothstep(.0,.6,dep)*(1.-ew))*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing)*(1.-calm*.4);   // the crowns' rim: fire-lit near the volcano, aurora-lit elsewhere
    col=mix(col,mix(haze,vec3(.5,.2,.12),ew),mix(.42,.0,dep)*(.6+.4*exp(-dd*30.)));   // far rows melting into the haze, reddened round the volcano
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5)return coneL(uv,P);
  if(variant<1.5)return wrapL(uv,P);
  return floorL(uv,P);}

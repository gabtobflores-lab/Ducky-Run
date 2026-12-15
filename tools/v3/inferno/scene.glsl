/* 1.2 Inferno, a night eruption as it is photographed: a stratovolcano (its skyline traced from Tungurahua; only the point list is kept)
   standing out of a sea of cloud. Rendered once on the phone, in three layers:
   variant 0: the cone: dark basalt and scoria under the aurora's cool light, old snow in the upper gullies, the eruption's light on the upper
              flanks, lava rivers white-gold at the vent cooling to dull red under a breaking crust (the fountain and the ash column are live, in the sky)
   variant 1: thin stratus wisps across the cone's foot
   variant 2: the sea of cloud through the ball band, night-dark, its crowns faintly teal under the aurora and warmed near the volcano, baked wide so it drifts */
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
float LAVM;
float lavaHeat(float v,float h,out float glow){                 /* lava as the photographs show it: braided rivers pouring down the left flank (thinner ones on the right), white-gold
                                                                   at the core, orange, red at the edges; glowing debris streaked over the upper slopes; the crater lip blazing */
  float s=max(tungW(v)-h,0.);LAVM=0.;if(s>.75){glow=0.;return 0.;}
  float th=v/(.36+s*1.9);                                          // across the fall lines, fanning out from the crater
  float heat=0.;glow=0.;
  /* the crust: plates of cooled rock stretched along the flow, split by glowing cracks (one cellular pass shared by every river) */
  vec2 cq=vec2(th*30.,s*12.);vec2 ci=floor(cq),cf=fract(cq);float F1=8.,F2=8.;
  for(int j=-1;j<=1;j++)for(int k=-1;k<=1;k++){vec2 o=vec2(float(k),float(j));vec2 r=o+.15+.7*vec2(hs(ci+o+.5),hs(ci+o+9.1))-cf;float dd=dot(r,r);if(dd<F1){F2=F1;F1=dd;}else if(dd<F2)F2=dd;}
  float plate=smoothstep(.3,.5,sqrt(F2)-sqrt(F1));               // 0 in a crack, 1 on a plate (cracks wide enough to read on a phone)
  for(int i=0;i<9;i++){float fi=float(i);bool L=i<6;              // braided threads: six down the left flank, three down the right
    float c0=L?-.5+(hs(vec2(fi,1.))-.5)*.34:.48+(hs(vec2(fi,1.))-.5)*.26;
    float c=c0+.07*sin(s*(9.+5.*hs(vec2(fi,2.)))+fi*2.1)+.05*(vn(vec2(fi*3.,s*7.))-.5)+(L?-.12:.1)*s;   // wandering, braiding together and apart, spreading as they run
    float len=(L?.62:.36)*(.55+.45*hs(vec2(fi,3.))),s0=.006+.03*hs(vec2(fi,4.));
    float u=(s-s0)/len;if(u<0.||u>1.2)continue;
    float w=(L?.085:.055)*(.6+.6*hs(vec2(fi,5.)))*(1.-.5*sat(u))+.006;   // narrowing as it runs
    float d=abs(th-c)/w;
    float along=smoothstep(0.,.05,u)*(1.-smoothstep(.75,1.15,u))*(.75+.25*vn(vec2(fi*5.,s*30.)));   // fading where it cools; a little broken
    float cool=sat(u*1.6+smoothstep(.1,.8,d)*.6-.15+.25*(vn(vec2(th*40.,s*20.+fi))-.5));   // cooler toward its edges and down the run
    float crust=1.-plate*smoothstep(.5,.95,cool+.35*sat(u-.4));                    // the crust closing over it as it cools, the cracks still glowing
    float edgeR=1.+.35*(vn(vec2(th*90.,s*60.+fi*3.))-.5);              // a ragged edge
    float cv=smoothstep(edgeR,.5,d)*along;LAVM=max(LAVM,cv);
    heat=max(heat,cv*mix(.03,1.,crust)*mix(1.,.3,smoothstep(.0,.85,u))*(.65+.35*smoothstep(.7,0.,d)));   // white-gold at the vent, cooling to dull red as it runs
    glow=max(glow,exp(-d*d*1.4)*along*(1.-.6*sat(u)));}            // the rock round it warmed
  { vec2 q=vec2(th*18.,s*16.);vec2 gi=floor(q),gf=fract(q);        /* glowing debris: short streaks rolling down the upper slopes */
    float hh=hs(gi+7.);if(hh>.72){vec2 pc=vec2(.25+.5*hs(gi+1.),.2+.4*hs(gi+2.));vec2 dq=(gf-pc)*vec2(1.,.55);float dd=length(dq);
      heat=max(heat,smoothstep(.13,.03,dd)*exp(-s*4.5)*smoothstep(1.3,.5,abs(th))*(.45+.55*(hh-.72)/.28)*smoothstep(.0,.03,s));glow=max(glow,smoothstep(.4,.0,dd)*exp(-s*4.)*.3);} }   // glowing blocks bounding down the slopes, trailing streaks
  float rim=smoothstep(.016,.005,s)*smoothstep(-.44,-.3,v)*smoothstep(.44,.3,v);   /* the crater's lip: a crisp line of fire along the summit, the column rising behind it */
  heat=max(heat,rim*(.62+.38*smoothstep(.4,0.,abs(v)))*(.75+.25*vn(vec2(v*70.,3.))));LAVM=max(LAVM,rim);
  glow=max(glow,exp(-s*14.)*smoothstep(-.6,-.25,v)*smoothstep(.6,.25,v));
  return heat;}
float rf3(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<3;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.875;}   /* three octaves: big clean shapes */
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;}   /* rotated octaves: no boxy shapes */
vec4 coneL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);
  /* the cone as a night photograph shows it: dark basalt and scoria, barely lit by the aurora's cool light from up and left, ribs and gullies
     running down from the crater; old snow lying in the gullies of the upper slopes, dim blue-grey in the night, lit warm where it faces the
     fire; the eruption's light falling on the upper flanks round the crater and fading fast down them; the lava rivers white-gold at the vent,
     cooling to orange and then dull red as they run, a dark crust breaking up over them */
  float sk=coneSky(x);
  if(y>sk-.002){float v=(x-.5)*asp/HS,h=1.-(y-Y0)/HS;float dep=(y-sk)/HS;float s=max(tungW(v)-h,0.);
    float th=v/(.36+s*1.9);                                          // across the fall lines, fanning out from the crater
    float wob=.13*(rfb(vec2(h*2.6,th*.8)+3.)-.5)+.015*(rfb(vec2(h*9.,th*2.)+8.)-.5);
    /* the slope's facing: the left flank turned a little toward the aurora, the right away from it; ribs and gullies across the fall lines */
    float gq=th*6.5+wob*4.+.7*(rfb(vec2(h*2.5,th*1.2)+2.)-.5);
    float g0=rfb(vec2(gq,h*1.3+1.7)),g1=rfb(vec2(gq+.05,h*1.3+1.7));
    float ribM=smoothstep(.08,.4,h)*smoothstep(2.4,1.,abs(th));
    float slope=clamp((g1-g0)*18.,-1.,1.)*ribM;                       // which way the rib face turns: + toward the left (the aurora)
    float side=.5-.32*clamp(v*.9,-1.,1.);                            // the big turn of the cone from the aurora
    float rk=rfb(vec2(P.x*60.,y*75.)),rx=rfb(vec2(P.x*60.+.15,y*75.)),ry=rfb(vec2(P.x*60.,y*75.+.15));
    float bump=clamp(.5+((rk-rx)*.9+(rk-ry)*.6)*4.,0.,1.);           // rough scoria lumps, lit from the upper left
    float fl=rfb(vec2(th*26.,h*3.)+11.);   // fine gullies and ribs down the fall lines
    float lit=clamp(side+.4*slope+.12*(bump-.5)+.3*(fl-.5)*ribM,0.,1.);
    vec3 alb=mix(vec3(.1,.09,.095),vec3(.16,.14,.135),rfb(vec2(th*3.,h*4.)+5.));   // basalt and scoria: near black, a little brown
    alb*=.8+.4*rk*fl;
    vec3 skyL=mix(vec3(.22,.28,.4),vec3(1.1,1.35,1.4),lit)*(.75+.25*smoothstep(.2,.9,h));   // the night's light, cool, a touch of the aurora's green
    /* the eruption's light: the fountain and the column's glow on the upper flanks round the crater, fading fast down the slope;
       the faces turned up toward it catch most */
    float fireI=(1.5*exp(-s*8.)+.12*exp(-s*2.5))*(.65+.35*smoothstep(-.3,.3,-abs(th)+.2))*(.7+.3*bump);
    vec3 fireL=vec3(1.,.38,.12)*fireI;
    vec3 cn=alb*(skyL+fireL*1.6);
    /* old snow in the gullies of the upper cone, streaking down; melted back round the hot crater */
    float bw=rfb(vec2(th*22.,h*4.))-.5;
    float stk=0.;for(int k=-2;k<=2;k++){float fk=float(k);stk+=rfb(vec2(th*30.+bw*.6,(h+fk*.03)*2.2)+7.)*(1.-abs(fk)*.25);}stk/=3.5;
    float mp=smoothstep(.45,.92,h)*.85+.4*(.5-g0)*smoothstep(.3,.8,h)*smoothstep(2.,1.,abs(th))+(stk-.5)*.9*smoothstep(.25,.65,h)*smoothstep(1.6,.7,abs(th))+bw*.05;
    float snow=smoothstep(.5,.6,mp)*step(s,.5)*smoothstep(.1,.22,s)*(.55+.45*smoothstep(.3,.7,rfb(vec2(th*9.,h*7.)+4.)));   // ash-dusted, patchy, melted well back from the crater
    vec3 snowC=vec3(.5,.53,.58)*(skyL*.9+fireL*2.4);               // snow is bright: it takes the fire's light strongly
    cn=mix(cn,snowC,snow*(.75+.25*lit));
    /* the lava */
    float glow;float heat=lavaHeat(v,h,glow);
    cn+=alb*vec3(1.,.3,.08)*glow*2.5+vec3(.2,.04,.01)*glow*.25;       // the rock round each river warmed by it
    cn=mix(cn,snowC*.4+vec3(.9,.3,.06)*glow,snow*glow*.5);
    vec3 crustC=vec3(.06,.03,.025)+vec3(.35,.05,.01)*heat*2.;
    cn=mix(cn,mix(crustC,lavaC(.3+.85*heat),smoothstep(.04,.3,heat)),smoothstep(.1,.45,LAVM));
    /* the crater: its lip blazing in the fountain's light */
    float cd=length(vec2(v/.4,(dep-.012)/.035));cn+=vec3(1.,.4,.1)*exp(-cd*cd)*.45;
    cn+=vec3(1.,.42,.12)*exp(-dep*260.)*smoothstep(.5,.15,abs(v))*.8;   // the rim itself catching the fire
    cn+=vec3(.5,.62,.7)*exp(-dep*220.)*(1.-smoothstep(.2,.5,abs(v)))*0.+vec3(.12,.2,.25)*exp(-dep*180.)*smoothstep(.4,.8,abs(v))*.5;   // the long skyline: a faint cool edge against the aurora
    /* the foot fading into the cool mist over the sea of cloud */
    float veil=smoothstep(.57,.66,y)*(.5+.5*fbm(vec2(P.x*6.,y*24.)+vec2(fbm3(vec2(P.x*3.,y*7.))*.8,0.)));
    cn=mix(cn,vec3(.07,.09,.14),smoothstep(.55,.64,y)*.55);
    cn=mix(cn,mix(vec3(.11,.13,.2),vec3(.3,.13,.08),exp(-abs(P.x-.5*asp)*4.)),veil*.75);
    o=vec4(cn,smoothstep(sk,sk+.0013,y));}
  /* depth, as the Ice Halo has it: a far range behind, pale in the violet haze, and dark foothills standing in front of the volcano's foot,
     rimmed by the fire on the sides that face it and by the aurora on the others, settling into the sea of cloud */
  { float fx=P.x;float rH=.6-.045*(.6+.4*sin(fx*2.3+1.))*(.55+.45*vn(vec2(fx*5.,2.)))-.012*ridge(vec2(fx*9.,4.),4);   // the far range
    float rm=smoothstep(rH-px,rH+px,y)*step(y,.66);
    vec3 rc=mix(vec3(.075,.09,.13),vec3(.1,.12,.17),smoothstep(rH,.64,y));rc+=vec3(.25,.08,.04)*exp(-abs(P.x-.5*asp)*3.)*.2;
    rc+=vec3(.2,.28,.32)*exp(-(y-rH)/.003)*.18;                        // its skyline catching the light
    o=over(vec4(rc,rm),o); }
  /* the foothills: a broken range of older volcanic rock spread across the foot, two rows deep, irregular summits, saddles and spurs; each peak's
     faces split crisply, the face toward the volcano lit by its fire, the far face in violet shadow, rimmed by the aurora. Back row first */
  for(int r=0;r<2;r++){float fr=float(r);float base=.652+.006*fr,cx=.5*asp;
    float best=0.,bc=0.,ba=0.,bs=0.;
    for(int i=0;i<6;i++){float fi=float(i)+fr*11.;
      float c=(-.08+(float(i)+.1+.8*hs(vec2(fi,3.)))/6.*1.16)*asp;   // spread across the whole foot
      float off=abs(c-cx)/asp;float env=fr<.5?smoothstep(.1,.3,off):smoothstep(.17,.36,off);   // low before the volcano's middle, rising to the sides
      float a=(fr<.5?.05:.06)*(.55+.45*hs(vec2(fi,5.)))*env;if(a<.015)continue;   /* low, worn ridges: older rock half drowned in the cloud */
      float w=(.16+.12*hs(vec2(fi,7.)))*asp,sk=(hs(vec2(fi,9.))-.5)*.9;   // broad, overlapping, lopsided: a massif, not a row of teeth
      float d=P.x-c;d*=d<0.?1.+sk:1.-sk;float hp=a*pow(max(0.,1.-abs(d)/w),1.6)*(1.-.25*smoothstep(.7,1.,1.-abs(d)/w));
      if(hp>best){best=hp;bc=c;ba=a;bs=sk;}}
    if(best<=.0005)continue;
    float jag=(.16*ridge(vec2(P.x*44.,fr*5.+1.),3)+.06*ridge(vec2(P.x*130.,fr*3.),2)-.12)*ba*smoothstep(0.,.4*ba,best);   // a broken, jagged crest
    float top=base-best-jag;float fm=smoothstep(top-px,top+px,y)*step(y,.672);if(fm<=0.)continue;
    float dd=y-top,pt=base-ba;float sd=sign(bc-cx+1e-4);
    float xs=bc+bs*.08*(y-pt)/max(ba,.01)+.5*(y-pt)*(ridge(vec2(y*30.,bc*9.),3)-.45);   // the ridge line running down from the summit, wandering
    float faceT=smoothstep(-.002,.002,(xs-P.x)*sd);                   // the face toward the volcano
    float g2=1.-abs(rfb(vec2(P.x*30.+y*18.*sd,y*12.)+bc*17.+fr*5.)*2.-1.);float spur=smoothstep(.8,.84,g2)*smoothstep(.006,.025,dd);   // crisp spurs and gullies across each face
    float lt=clamp(faceT+spur*(faceT>.5?-.55:.55),0.,1.);
    vec3 fc=mix(vec3(.028,.028,.036),vec3(.075,.06,.062),lt);
    fc=mix(fc,fc*.7,smoothstep(.55,.62,rfb(vec2(P.x*60.,y*80.)+fr))*.6);   // rough, broken rock
    { float hr=1.-dd/max(ba,.01),snw=.6*smoothstep(.62,.7,hr*.8+.35*g2+.12*(rfb(vec2(P.x*40.,y*30.)+fr*3.)-.5))*smoothstep(-.1,.2,hr);   // snow on their upper slopes and down the gullies, as the volcano wears it
      fc=mix(fc,mix(vec3(.08,.1,.15),mix(vec3(.2,.25,.32),vec3(.55,.3,.2),.45*exp(-abs(P.x-cx)/asp*2.5)),lt),snw*(1.-.25*(1.-fr))); }
    fc+=mix(vec3(.1,.18,.2),vec3(.8,.3,.1),faceT)*exp(-dd/.0022)*.25;   // the rim: fire-lit toward the volcano, aurora-lit away from it
    fc+=vec3(.55,.15,.04)*exp(-dd/.03)*faceT*.2*exp(-abs(P.x-cx)/asp*2.);   // the volcano's glow on its near faces
    fc=mix(fc,vec3(.09,.1,.15),(1.-fr)*.35);                          // the back row paler in the violet haze
    fc=mix(fc,vec3(.1,.12,.18),smoothstep(.6,.65,y)*.55);              // its foot in the cloud's mist
    o=over(o,vec4(fc,fm));}
  return o;}
vec4 wrapL(vec2 uv,vec2 P){float y=uv.y,x=uv.x;vec4 o=vec4(0.);  // layered stratus wrapping the cone: luminous blue-grey, wisps crossing it, the top billowing higher on the left
  float cx=.5;
  for(int i=0;i<4;i++){float fi=float(i);float wy=.6+fi*.022-.025*(1.-x)*(1.-fi*.2);
    vec2 q=vec2(P.x*(2.4-fi*.3)+fi*3.7,y*(46.-fi*8.)+fi*7.);float f=fbm(q+vec2(fbm3(q*vec2(.4,.6))*2.,0.));
    float band=exp(-pow((y-wy-.012*sin(P.x*4.+fi*2.)-.01*(fbm3(vec2(P.x*3.,fi))-.5))/(.006+fi*.003),2.));float a=smoothstep(.56,.85,f)*band*(.5+fi*.08);if(a<=.003)continue;
    vec3 c=mix(vec3(.12,.15,.22),vec3(.22,.27,.34),smoothstep(.55,.9,f));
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
    float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.55*exp(-dd/(A*1.8+.01)),0.,1.);   // billows riding on each swell
    float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,dep),d2=uv.y-t2;if(d2>0.){float f2=exp(-d2/(A*.6+.003));ll=mix(ll*.8,max(ll,.55+.4*facing),f2*.75);}
    float calm=smoothstep(.69,.73,uv.y)*smoothstep(.87,.83,uv.y);ll=mix(ll,.38+.3*ll,calm*.5);   // where the balls play: calm, mid-light
    /* night cloud lit from above by the aurora: teal-green on the crowns, blue in the half-light, deep blue-violet in the folds */
    vec3 deep=vec3(.04,.035,.11),mid=mix(vec3(.08,.11,.27),vec3(.07,.1,.25),dep),crown=mix(vec3(.3,.64,.6),vec3(.34,.7,.62),dep),haze=vec3(.08,.08,.2);
    float L=ll*ll*(3.-2.*ll);
    vec3 col=mix(mix(deep,mid,smoothstep(0.,.5,L)),crown,smoothstep(.42,1.,L));
    float ew=exp(-abs(P.x-cx)*mix(2.6,1.6,dep))*exp(-dep*2.1);       // the eruption's light: strongest on the clouds nearest the volcano
    col=mix(col,col*vec3(1.4,.5,.2)+vec3(.62,.17,.035)*(.3+.7*ll),ew*(.45+.55*ll));   /* the eruption's light on the tops nearest it */
    col+=mix(vec3(1.,.45,.18),vec3(.35,.8,.66),smoothstep(.0,.6,dep)*(1.-ew))*exp(-max(dd,0.)/(A*.12+.002))*(.14+.3*facing)*(1.-calm*.4);   // the crowns' rim: fire-lit near the volcano, aurora-lit elsewhere
    col=mix(col,mix(haze,vec3(.45,.15,.07),ew),mix(.38,.0,dep)*(.6+.4*exp(-dd*30.)));   // far rows melting into the haze, reddened round the volcano
    acc+=rem*m*col;rem*=1.-m;if(rem<.004)break;}
  float a=1.-rem;return a>1e-4?vec4(acc/a,a):vec4(0.);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5)return coneL(uv,P);
  if(variant<1.5)return wrapL(uv,P);
  return floorL(uv,P);}

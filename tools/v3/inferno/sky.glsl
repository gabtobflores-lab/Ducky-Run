/* 1.2 Inferno's live sky, built like the Ice Halo's: blue hour, luminous low down behind the volcano, deepening to navy and stars overhead;
   and an aurora as a long exposure shows it: folded curtains at different depths with fine rays streaming up them, a sharp bright hem
   (cyan to white-green), a green body fading through blue into violet and magenta tops, an S-fold sweeping behind the summit with a fainter
   curtain beyond it. Its cold light is the complement of the lava's. bk: 1 while the scenery layers are drawn (the sky then leaves its own
   plain cone out). */
uniform vec2 sp,ev;uniform float bk;
float asp;
// a long-exposure aurora: folded curtains with fine vertical rays, a sharp bright hem, green body, blue-violet-magenta tops
float a1(float n){return fract(sin(n)*43758.5453);}
float an(float x){float i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return mix(a1(i),a1(i+1.),f);}
vec3 aramp(float d){                                              // colour by height above the hem
  vec3 c=mix(vec3(.78,1.,.9),vec3(.2,1.,.5),smoothstep(.0,.012,d));
  c=mix(c,vec3(.12,.85,.55),smoothstep(.02,.07,d));
  c=mix(c,vec3(.18,.5,1.),smoothstep(.07,.15,d));
  c=mix(c,vec3(.52,.3,1.),smoothstep(.14,.22,d));
  return mix(c,vec3(.9,.25,.75),smoothstep(.2,.3,d));}
float hemC(float x,float k){                                     // the curtain's hem: an S-curve fold sweeping across behind the summit
  if(k>1.5)return .41-.22*(x-.5)+.02*sin(x*9.+t*.3);                  // a fold swinging toward us, crossing the main curtain
  return k<.5?.36-.11*x+.055*sin(x*4.6-1.1)+.012*sin(x*11.+t*.25)+.004*sin(x*29.-t*.4)
             :.3-.06*x+.035*sin(x*3.4+1.8)+.008*sin(x*13.-t*.2);}
vec3 curtain2(float x,float y,float k,float amp){
  float e=.002;float hm=hemC(x,k);float sl=(hemC(x+e,k)-hm)/e;   // the hem's slope: where the curtain folds toward us it gathers light
  float d=hm-y;                                                   // height above the hem
  float u=x*asp+d*(.12+.05*k);                                    // rays lean a little
  float sc=k<.5?1.:k<1.5?.6:1.3;                                            // the far curtain: finer rays
  float R=.42*an(u*22./sc+k*7.+t*.3)+.3*an(u*57./sc-t*.5+k*3.)+.18*an(u*140./sc+t*.8)+.1*an(u*330./sc-t*1.3);
  R=pow(R,2.1);
  float L=(.04+.24*pow(an(u*6./sc+k*11.+t*.1),1.3))*(1.+.7*R);      // each ray reaches its own height
  float fold=1.+2.6*smoothstep(.1,.9,abs(sl));
  float patch=smoothstep(.25,.85,an(u*2.6+k*5.+t*.05))*.75+.25*an(u*7.+k*2.);   // the display brightens and fades along its length
  float above=smoothstep(-.0025,.0015,d)*exp(-max(d,0.)/L);
  float hemGlow=exp(-pow(d/.0035,2.))*pow(R,1.4)*1.6*patch;
  vec3 c=aramp(max(d,0.))*(above*(.08+2.4*R)*(.3+.7*patch)+hemGlow)*fold;
  c+=vec3(.1,.6,.45)*exp(min(d,0.)/.02)*step(d,0.)*(.2+.6*R)*fold*(.4+.6*patch);c+=vec3(.05,.25,.3)*exp(min(d,0.)/.07)*step(d,0.)*.25*fold;     // light spilling below the hem
  c+=aramp(max(d,0.)*.7)*exp(-max(d,0.)/.16)*smoothstep(-.02,.02,d)*.22*fold;  // the soft overall glow
  return c*amp;}
vec3 aurora2(float x,float y){
  vec3 c=curtain2(x,y,1.,.45);                                    // the fainter curtain behind
  vec3 f=curtain2(x,y,0.,1.);
  c=c*(1.-clamp(dot(f,vec3(.33)),0.,1.)*.5)+f;
  c+=curtain2(x,y,2.,.75)*smoothstep(.42,.56,x)*smoothstep(.98,.8,x);
  c*=1.+.8*exp(-pow((x-.48)/.25,2.)-pow((y-.33)/.12,2.));          // strongest behind the summit
  c*=1.-.45*exp(-pow((x-.5)*asp/.06,2.)-pow((y-.34)/.07,2.));
  return 1.-exp(-c*1.25);}
vec3 skyCol(float y){vec3 c=mix(vec3(.01,.016,.055),vec3(.035,.075,.19),smoothstep(.0,.32,y));
  c=mix(c,vec3(.12,.28,.52),smoothstep(.24,.44,y));return mix(c,vec3(.22,.42,.66),smoothstep(.38,.6,y));}   // navy and stars overhead, luminous blue hour lower down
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
const float Y0=.435,HS=.175;
void main(){vec2 uv=camUV(UV());asp=res.x/res.y;float x=uv.x,y=uv.y;
  vec3 col=skyCol(y);
  vec3 au=aurora2(x,y);float L=dot(au,vec3(.33));
  col=col*(1.-au*.35)+au*.78;col+=vec3(.03,.09,.2)*smoothstep(.05,.5,L)*.4;
  col+=starfield(vec2(x*asp,y),1.)*(1.-smoothstep(.04,.3,L))*(1.-smoothstep(.22,.42,y))*.9;
  if(bk<.5){float v=(x-.5-.11*HS/asp)*asp/HS;float h=tungH(v);float sk=h<0.?2.:Y0+(1.-h)*HS;   /* a plain cone until the painted one is ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.6,.72,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.005)/.006,2.))*.5;}}
  gl_FragColor=vec4(col+dith(),1.);}

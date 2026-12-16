// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// Painted strictly in 2D like the reference oil: dark plum water broken by horizontal brush strokes. Strokes sit in rows
// that get taller toward the viewer (perspective) and roll slowly toward it; every stroke has its own start, length,
// thickness and tapered dry tail (hashed per row and cell, so nothing tiles). Where the sun and the lava glow reflect,
// most strokes are bright orange/gold; elsewhere fewer, rose-grey, plus dark plum strokes. Rocks are angular flat-toned
// silhouettes built from stacked boulder rows (overlap = depth) with a painted fire-lit band on edges facing the light.
float wLin(float x){float i=floor(x);return mix(hs(vec2(i,1.3)),hs(vec2(i+1.,1.3)),fract(x));}           // angular 1D noise
float wLin2(vec2 p){vec2 i=floor(p),f=fract(p);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float wCrag(float x,float s){return wLin(x*s)*.55+wLin(x*s*2.3+5.)*.3+wLin(x*s*5.1+9.)*.15;}
const float OUTB=.842;
float wOutTop(float x){return .849-.10*smoothstep(.63,.98,x)-.014*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))
                            -(wCrag(x,12.)-.5)*.055*smoothstep(.6,.74,x);}
float wFrontBase(float x){return 1.008-.04*smoothstep(.2,.5,x)-.062*smoothstep(.6,.88,x)-(wLin(x*8.+3.)*.6+wLin(x*18.4+8.)*.4-.5)*.075*smoothstep(.18,.4,x);}
float wFrontTop(float x){return wFrontBase(x)-((wLin(x*40.8+12.)-.5)*.022+(wLin(x*46.+1.)-.5)*.012)*smoothstep(.18,.4,x);}
float wFR2(float x){return wFrontBase(x)+.026+(wLin(x*13.+7.)*.7+wLin(x*30.+2.)*.3-.5)*.045+.2*smoothstep(.3,.7,wLin(x*7.+2.));}
float wFR3(float x){return wFrontBase(x)+.062+(wLin(x*9.+2.)*.7+wLin(x*21.+5.)*.3-.5)*.06+.2*smoothstep(.4,.75,wLin(x*5.+6.));}
// flat-toned rock: e = depth below this boulder's top edge (uv), sl = screen slope of that edge (<0 faces the sun, left)
vec3 wRock(vec2 uv,float asp,float e,float sl,float rim,float haze){
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 q=vec2(p.x*17.+p.y*12.,p.y*34.-p.x*14.);                        // slanted facet planes
  float f=max(wLin(q.x)*.85,wLin(q.y*.8+7.3))*.8+wLin(q.x*2.6-q.y*1.3+2.1)*.2; // angular 1D profiles: short straight-edged planes
  float t1=smoothstep(.55,.57,f),t2=smoothstep(.68,.70,f);
  vec3 c=mix(vec3(.07,.05,.055),vec3(.098,.068,.07),t1);
  float near=1.-smoothstep(.015,.06,e);                                // upper part of the boulder catches light
  float face=clamp(.25+(-sl)*1.4,0.,1.);                               // edges turned to the sun get the most
  c=mix(c,vec3(.22,.12,.095),t2*near*.65);                      // warm facet planes below the lit edges
  float bw=.003+.011*wLin(p.x*35.+3.)*wLin(p.x*9.+1.);                  // lit band width varies like a loaded brush
  float band=smoothstep(bw*(.35+.65*face),bw*.12,e)*smoothstep(.35,.5,wLin(p.x*28.+5.)+.25);
  float edge=smoothstep(.0028,.0008,e);
  c=mix(c,vec3(.36,.21,.16),band*face*min(rim*1.2,1.));
  c=mix(c,vec3(.86,.44,.20),edge*face*smoothstep(.85,.95,rim)*smoothstep(.3,.6,face)*smoothstep(.4,.55,wLin(p.x*60.+2.)+.2));
  c*=.93+.14*vn(p*vec2(170.,95.));                                     // small dabs of the knife
  c=mix(c,vec3(.30,.18,.18),haze);
  return c;
}
float wSlope(float a,float b,float asp){return (b-a)/.006/asp;}
vec3 wFront(vec2 uv,float asp){
  float x=uv.x,top,sl,hz;
  float r3=wFR3(x),r2=wFR2(x);
  float rim=.6,cr;                                                     // cr: distance to the next boulder's edge below
  if(uv.y>r3){top=r3;sl=wSlope(wFR3(x-.003),wFR3(x+.003),asp);hz=0.;cr=1.;}
  else if(uv.y>r2){top=r2;sl=wSlope(wFR2(x-.003),wFR2(x+.003),asp);hz=.04;cr=r3-uv.y;}
  else{top=wFrontTop(x);sl=wSlope(wFrontTop(x-.003),wFrontTop(x+.003),asp);hz=.1;rim=.92;cr=r2-uv.y;}
  vec3 c=wRock(uv,asp,uv.y-top,sl,rim,hz);
  c*=1.-.55*smoothstep(.008,.0,cr);                                    // dark crevice where a nearer boulder overlaps
  return c*(1.-smoothstep(.92,1.,uv.y)*.25);
}
vec3 wOut(vec2 uv,float asp,float oT){
  float x=uv.x;
  float r2=oT+.014+(wCrag(x+4.,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin(x*9.+4.));
  if(uv.y>r2){float s2=wSlope(wOutTop(x-.003)+(wCrag(x+3.997,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin((x-.003)*9.+4.)),wOutTop(x+.003)+(wCrag(x+4.003,17.)-.5)*.02+.1*smoothstep(.35,.65,wLin((x+.003)*9.+4.)),asp);
    return wRock(uv,asp,uv.y-r2,s2,.6,.06);}
  return wRock(uv,asp,uv.y-oT,wSlope(wOutTop(x-.003),wOutTop(x+.003),asp),.95,.16)*(1.-.5*smoothstep(.006,.0,r2-uv.y));
}
vec4 waterL(vec2 uv,float asp,float t){
  if(uv.y<.70)return vec4(0.);
  float px=1./852.,x=uv.x;
  // --- foreground rocks
  float fT=wFrontTop(x);
  float inF=smoothstep(fT-px,fT+px,uv.y);
  if(inF>.99)return vec4(wFront(uv,asp),1.);
  // --- outcrop on the right
  float oT=x>.6?wOutTop(x):2.;
  float oB=OUTB+(wLin(x*40.)-.5)*.006;
  float inO=smoothstep(oT-px,oT+px,uv.y)*smoothstep(oB+px,oB-px,uv.y);
  if(inO>.99)return vec4(wOut(uv,asp,oT),1.);
  float d=uv.y-WATER;
  if(d<0.)return inO>0.?vec4(wOut(uv,asp,oT),inO):vec4(0.);
  float dn=clamp(d/(1.-WATER),0.,1.);
  // --- perspective rows of strokes: ~2.5px tall at the horizon, ~9px at the bottom; rolling slowly toward the viewer
  const float RB=.309,RA=50.8;
  float Rm=RA/(d+RB)+t*.5;
  float Xs=(x-.5)*asp*4.4/(d+RB);
  float rh=(d+RB)*(d+RB)/RA,sR=px/rh;                                   // one pixel in row units
  float m=fbm3(vec2(Xs*.5+t*.03,Rm*.06-t*.02));                          // slow calm / rough patches
  // --- reflection: one mirrored sample of the scene above, shifted per row so it breaks into strokes
  float ri0=floor(Rm),wob=hs(vec2(ri0,4.))-.5;
  float ry=min(WATER-d*.62+wob*.004*(.3+dn*3.)+(m-.5)*.01*dn,WATER-.002);
  vec3 refl=above(vec2(x+wob*.007*(.25+dn)+(m-.5)*.01,ry));
  float rl=dot(refl,vec3(.3,.5,.2));
  refl=mix(refl,rl*vec3(1.6,.72,.46),.5);                              // the lake warms everything it mirrors
  // the outcrop's dark mirror image under it
  float oR=0.;
  if(x>.6){float ym=oB-(d-(oB-WATER))*1.25+wob*.006;oR=smoothstep(oT-.004,oT+.006,ym)*smoothstep(oB-.001,oB+.002,uv.y)*(1.-smoothstep(.0,.09,uv.y-oB));}
  // --- light map: sun column, lava glow under the volcano, glowing band at the horizon
  float cwS=.026+d*.09,sunX=SUN.x+(m-.5)*.03;
  float cwL=.034+d*.11,lavX=.655+d*.28+(m-.5)*.04;
  float gH=exp(-d*14.)*.42;
  float gS0=exp(-pow((x-sunX)/(cwS*1.5),2.))*(1.-.55*smoothstep(.1,.23,d));
  float gL0=exp(-pow((x-lavX)/(cwL*1.4),2.))*(1.-.5*smoothstep(.1,.23,d));
  // --- base (the gaps between strokes): dark plum, warmed by the reflection and the glows underneath
  vec3 plum=mix(vec3(.30,.15,.15),vec3(.16,.10,.12),dn);
  vec3 c=mix(refl*vec3(.86,.62,.58),plum,.18+.5*dn);
  c+=vec3(.62,.22,.05)*gS0*.65+vec3(.58,.16,.04)*gL0*.55+vec3(.34,.11,.04)*gH;
  c=mix(c,vec3(.10,.07,.08),oR*.8);
  // --- two interleaved passes of strokes (offset half a row, so strokes overlap like paint, never a grid)
  for(int k=0;k<2;k++){
    float fk=float(k);
    float R=Rm+fk*.5,ri=floor(R),fr=fract(R);
    float xs=Xs*(.75+.5*hs(vec2(ri,7.+fk)))+hs(vec2(ri,1.+fk))*40.+t*(hs(vec2(ri,5.+fk))-.5)*.3;
    float ci=floor(xs),fx=fract(xs);
    vec2 id=vec2(ci,ri+fk*131.);
    float a0=hs(id)*.35,len=.3+.65*hs(id+.7);
    float e=(fx-a0)/len;
    float th=.18+.3*hs(id+1.3);                                        // half thickness, row units
    float wv=abs(fr-.5+.1*sin(fx*6.28+hs(id+2.)*6.));
    float cov=(1.-smoothstep(th-sR,th+sR,wv))*smoothstep(0.,.1,e)*(1.-smoothstep(.6,1.,e));
    float v=hs(id+2.9);
    float jit=hs(vec2(ri,2.+fk))-.5;                                    // ragged column edges, row by row
    float gS=exp(-pow((x-sunX-jit*cwS*1.2)/cwS,2.))*(1.-.5*smoothstep(.12,.23,d));
    float gL=exp(-pow((x-lavX-jit*cwL)/cwL,2.))*(1.-.45*smoothstep(.12,.23,d));
    float G=clamp(gS+gL*.85+gH+rl*.35-.12,0.,1.)*(1.-oR*.85);
    float isL=step(v,.3+.65*G);
    float flick=.85+.15*sin(t*(1.2+2.5*hs(id+4.))+v*30.);
    vec3 lc=mix(refl*vec3(1.35,1.1,.9)+vec3(.12,.03,.0),vec3(1.,.42,.12),clamp(max(gS,gL*.85)*1.3,0.,1.));
    lc=mix(lc,vec3(1.,.80,.44),smoothstep(.7,1.,gS)*(.4+.6*v)*(1.-.6*smoothstep(.05,.2,d)));
    lc=mix(lc,vec3(.66,.42,.42),(1.-G)*.4*dn);                         // cool rose-grey strokes away from the light
    vec3 dc=mix(c*vec3(.55,.48,.6),vec3(.20,.13,.17),.3);
    vec3 sc=mix(dc,lc*flick,isL);
    float sa=mix(.55*(1.-G*.7),.92,isL)*mix(.55,1.,smoothstep(.0,.04,d)); // softer right at the horizon
    c=mix(c,sc,cov*sa);
  }
  // waterline: a thin glowing mist line, and a lit sliver where the water meets the outcrop
  c+=vec3(.32,.15,.10)*exp(-d*420.)*.35;
  if(x>.6)c+=vec3(.55,.24,.10)*exp(-abs(uv.y-oB-.002)*700.)*step(oT,oB)*.5;
  c*=.94;
  // rock edge pixels blend over the water
  if(inO>0.)c=mix(c,wOut(uv,asp,oT),inO);
  if(inF>0.)c=mix(c,wFront(uv,asp),inF);
  return vec4(c,1.);
}

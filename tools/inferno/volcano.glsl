// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// painted look: rugged relief lit from the sunset side, posterised into broken flat paint patches; braided lava field
// on the right flank + streams on the left with pulses running down them; hazy ranges with lit mist between.
// noise budget: 6 fbm-class calls (fbm/fbm3/ridged) per pixel max, the rest are single vn()/hash lookups.
float vTop(float x){                       // volcano silhouette (uv.y of the ridge line), y down
  float d=x-CRATER.x,l=-d,r=d;
  float L=.28*clamp(l-.03,0.,.105)+.2*clamp(l-.135,0.,.1)+.06*clamp(l-.235,0.,.05)  // steep top, shoulder,
         +.38*clamp(l-.285,0.,.1)+.1*max(l-.385,0.);                                   // drop, long foot
  float rr=max(r-.025,0.);float R=.52*rr-.35*rr*rr;
  float rim=.006*smoothstep(.05,.0,abs(d+.01))*smoothstep(.0,.03,abs(d+.004))
           +.004*smoothstep(.012,.0,abs(d-.012))-.003*smoothstep(.02,.0,abs(d+.03));
  return CRATER.y+(d<0.?L:R)+rim;
}
float crest(float x,float sd){float n=vn(vec2(x,sd));return 1.-abs(n*2.-1.);}
// one lava river: centre x as a function of depth below the vent
float river(float x,float dy,float a,float b,float sd,float wid,float len,float sn){
  float cx=CRATER.x+a*dy+b*dy*dy+(vn(vec2(dy*26.,sd))-.5)*.04*smoothstep(.0,.05,dy)+(vn(vec2(dy*80.,sd+2.))-.5)*.012*smoothstep(.0,.02,dy);
  float w=wid*(.5+dy*16.)*(.6+.8*vn(vec2(dy*45.,sd+5.)));
  float m=smoothstep(w,w*.5,abs(x-cx)+(sn-.5)*.01*(.3+dy*10.));
  return m*smoothstep(len,len*.7,dy)*(.6+.4*smoothstep(.35,.6,vn(vec2(dy*25.,sd+9.))+(1.-dy/len)*.5));
}
// soft, broken mountain line (0..~1.4): rounded masses + irregular crests, few clean triangles
float rline(float x,float f,float sd){
  float X=x*f;
  return .9*vn(vec2(X*.8,sd))+.35*crest(X*1.9+.3,sd+1.)+.1*crest(X*4.7,sd+2.)+.04*crest(X*11.,sd+3.);
}
vec3 rangeCol(float x,float y,float top,float f,float sd,float sn,float fa,float lit){
  float h=y-top;
  float xw=x+(vn(vec2(x*25.,h*30.+sd))-.5)*min(h,.05)*1.2+h*.3;   // ragged facet boundaries, leaning
  float sl=(rline(xw+.004,f,sd)-rline(xw,f,sd))*12.;               // >0: face turned toward the sunset
  float p1=smoothstep(.3,.7,vn(vec2(x*18.+h*12.,h*20.)+sn*1.5));    // soft paint patches
  float face=smoothstep(-.3,.6,sl+(p1-.5)*.35)*exp(-h*mix(16.,30.,p1));
  vec3 sh=mix(vec3(.19,.13,.16),vec3(.32,.23,.27),fa);
  vec3 li=mix(vec3(.46,.28,.26),vec3(.58,.38,.34),fa)*(.85+.15*lit);
  vec3 c=mix(sh,li,face*.7);
  c=mix(c,mix(vec3(.28,.19,.22),vec3(.42,.28,.27),lit),smoothstep(.01,.06,h)*(.2+.35*fa)); // haze toward the base
  return c*(.9+.18*sn)*mix(.95,1.05,p1);
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm3(P*vec2(26.,38.));                         // gentle tonal variation (no micro-texture) [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*20.));             // drifting mist                        [2]
  float m2=vn(vec2(P.x*9.+t*.018,P.y*28.));
  vec3 mistC=mix(vec3(.52,.33,.31),vec3(.72,.43,.32),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*22.,2.7));                        //                                      [3]
  float vtop=vt+(ed-.5)*.016*smoothstep(.0,.07,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float dxA=(x-CRATER.x)*asp;
    float u=dxA/pow(dy+.04,.7);                           // fall-line coordinate (radiates from vent)
    float wp=fbm3(vec2(u*1.3+3.,dy*5.));                  // wander                               [4]
    // relief: soft height field, elongated down the slope, lit by its slope across the fall lines
    vec2 hq=vec2(u*6.+wp*2.,dy*9.);
    float H=fbm3(hq);                                     //                                      [5]
    float HB=fbm3(hq+vec2(.1,0.));                       //                                      [6]
    vec2 mq=vec2(u*5.5+wp*2.2,dy*9.+5.);
    float dmj=vn(mq+vec2(.1,0.))-vn(mq);                 // a few clear, uneven ridges
    float sunSide=smoothstep(.2,-.3,dxA);
    float big=smoothstep(-.05,.05,dmj+(H-.5)*.06)*2.-1.;            // clear ridge planes: lit / shadow side
    float sl=big*.42+(HB-H)*6.+(sunSide-.5)*.3+(sn-.5)*.25;
    float Lc=clamp(.5+sl,0.,1.);
    // broad soft-edged paint patches: push tones toward flat areas with soft borders
    float Ls=smoothstep(.25,.75,Lc);
    float L=mix(Lc,Ls,.7);
    vec3 shC=vec3(.14,.10,.12),miC=vec3(.33,.23,.24);
    vec3 liC=mix(vec3(.50,.34,.32),vec3(.62,.40,.34),sunSide);
    vec3 c=mix(mix(shC,miC,smoothstep(.0,.5,L)),liC,smoothstep(.5,1.,L));
    c*=.92+.14*sn;
    float lo=smoothstep(.05,.13,dy);
    c=mix(c,mix(miC*.8,shC*1.15,smoothstep(.35,.65,H)),lo*sunSide*.45);   // darker lower-left slopes
    c=mix(c,vec3(.38,.25,.26),smoothstep(.07,.16,dy)*.3);                // haze at the foot
    float up=exp(-dy*30.);                                                 // orange glow over the upper slopes
    c+=vec3(.6,.18,.04)*up*(.3+.7*smoothstep(-.1,.06,dxA))*(.4+.6*L);
    // ---- lava ----
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    // braided field: a wide glowing band from the vent down-right, a few broad soft strands
    float ac=dxA-(.62*dy+1.6*dy*dy)+(wp-.5)*.03;
    float W=.008+dy*.30;
    float band=smoothstep(W,W*.35,abs(ac))*smoothstep(.135,.10,dy+(sn-.5)*.02);
    float bs=1.-abs(vn(vec2(ac*170./(1.+dy*4.)+wp*4.,dy*12.))*2.-1.);
    float braid=band*(.06+.94*smoothstep(.6,.85,bs+(sn-.5)*.2));
    braid=max(braid,band*smoothstep(.035,.0,dy));           // merged near the vent
    // a few streams on the left / centre: soft crests of noise along the fall lines
    float sc=1.-abs(vn(vec2(u*4.5+wp*2.,dy*3.))*2.-1.);
    float slen=mix(.035,.10,vn(vec2(u*2.,7.)));
    float strm=smoothstep(.78,.95,sc)*smoothstep(slen,slen*.5,dy)*(1.-band)*smoothstep(.15,-.05,dxA-.06);
    float r2=river(x,dy,-1.05,-2.5,7.,.0045,.085,.5);
    float lv=max(max(braid,strm*.85),r2);
    lv*=1.-.35*smoothstep(.55,.75,H)*smoothstep(.04,.09,dy);             // cooler crust lower down
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.86,.22,.04),vec3(1.,.50,.10),clamp(heat*1.2+fl*.6+.15,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.82+.36*fl;
    float glowR=smoothstep(W*2.2,W*.5,abs(ac))*smoothstep(.15,.10,dy);
    c+=vec3(.50,.14,.03)*(glowR*.25+strm*.2)*(.7+.3*fl);           // lava light on the rock
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2(dxA,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*40.)*fk*1.3;
    // mist puffs around the lower-left foot
    float pf=smoothstep(.565,.6,y)*smoothstep(.6,.45,x)*smoothstep(.55,.7,m1+m2*.3+(y-.59)*3.);
    c=mix(c,mistC*(.85+.25*m2),pf*.6);
    float a=smoothstep(vtop-.0015,vtop+.003,y);
    o=vec4(c,a);
  }
  if(y<.585)return o;
  // ---------------- mist + ranges (back to front) ----------------
  float mb=smoothstep(.6,.65,y)*smoothstep(.6,.7,m1+m2*.25+(y-.63)*1.5)*.45;
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mb));
  // range A: left ridges + right foothill ridge
  float tA=.705-.04*rline(x,4.5,31.);
  float fh=.668-.045*smoothstep(.62,.84,x)+.015*smoothstep(.86,1.,x)-.025*rline(x,9.,4.);  // right foothill
  bool useF=fh<tA&&x>.55;
  tA=useF?fh:tA;
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tA,useF?9.:4.5,useF?4.:31.,sn,.7,lit),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.56,.66,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mA*.6*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35+(.69-abs(y-.69))*.0);
  o=over(o,vec4(vec3(.62,.40,.36)*(.85+.3*m2)*(.9+.25*smoothstep(.55,.8,m1)),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,4.,57.,sn,.42,lit),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistC*(.85+.25*m2),mB*.5*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,5.,5.,sn,.15,lit)*.8,a));
  }
  return o;
}

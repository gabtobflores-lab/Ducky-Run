// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// PURE 2D painting (no lighting/relief): the cone is flat colour patches split along painted ridge lines (warm mauve-
// orange light side, cool mauve-grey shadow side, warm edge bands), lava as bright painted strokes (braided field on the
// right flank) with pulses; ranges are flat silhouettes stacked in depth with haze between (atmospheric perspective).
// noise budget: 3 fbm-class calls per pixel, the rest are single vn()/hash lookups.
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
// soft, broken mountain silhouette line (0..~1.4)
float rline(float x,float f,float sd){
  float X=x*f;
  return .85*vn(vec2(X*.8,sd))+.35*crest(X*1.9+.3,sd+1.)+.2*crest(X*4.7,sd+2.)+.08*crest(X*11.,sd+3.);
}
// a flat range silhouette: one body colour, a warm lit band along its crest, haze painted in toward its base
vec3 rangeCol(float x,float y,float top,float sn,float far,float lit,float sd){
  float h=y-top;
  float pt=smoothstep(.35,.65,vn(vec2(x*9.,sd))+(sn-.5)*.6);                 // soft colour patches along the range
  vec3 body=mix(vec3(.17,.11,.14),vec3(.36,.26,.30),far);
  body=mix(body,body*1.18+vec3(.03,.01,0.),pt*.6);
  float bw=mix(.002,.007,vn(vec2(x*14.,sd+4.)))*(.5+lit);                    // warm edge band, uneven width
  float band=smoothstep(bw,bw*.4,h)*smoothstep(.3,.6,vn(vec2(x*6.,sd+8.))+lit*.4);
  vec3 c=mix(body,mix(vec3(.55,.32,.27),vec3(.70,.42,.32),far)*(.85+.3*lit),band*.8);
  vec3 haze=mix(vec3(.34,.24,.27),vec3(.55,.37,.34),far)*(.85+.3*lit);
  return mix(c,haze,smoothstep(.0,.06,h)*(.25+.45*far));
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm3(P*vec2(18.,26.));                         // soft colour-patch variation           [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*20.));             // drifting mist                         [2]
  float m2=vn(vec2(P.x*9.+t*.018,P.y*28.));
  vec3 mistC=mix(vec3(.52,.33,.31),vec3(.72,.43,.32),lit);
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*22.,2.7));                        //                                       [3]
  float vtop=vt+(ed-.5)*.016*smoothstep(.0,.07,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float th=atan((x-CRATER.x)*asp,dy+.012);             // direction from the vent: painted ridge lines radiate from it
    // ridge lines every ~.2 rad, hand-jittered, wobbling as they run down the slope
    float T=(th+1.5)/.3+(vn(vec2(dy*9.,th*2.5))-.5)*.9+(vn(vec2(dy*25.,th*6.))-.5)*.25+(sn-.5)*.2;
    float k=floor(T);
    float pk=k+(hs(vec2(k,1.))-.5)*.7;
    if(T<pk){k-=1.;pk=k+(hs(vec2(k,1.))-.5)*.7;}
    float pk1=k+1.+(hs(vec2(k+1.,1.))-.5)*.7;
    float g=mix(pk,pk1,.2+.6*hs(vec2(k,2.)))+(vn(vec2(dy*14.,k))-.5)*.3;            // gully between two ridges
    // right of ridge k (down to the gully): shadow side.  gully up to ridge k+1: light side.
    float litF=smoothstep(g-.05,g+.05,T);
    // some facets carry a second, smaller painted fold
    float g3=mix(g,pk1,.5+.2*hs(vec2(k,6.)));
    litF*=1.-step(hs(vec2(k,7.)),.45)*smoothstep(g3-.04,g3+.04,T)*smoothstep(g3+.25,g3+.15,T)*.6;
    float edge=smoothstep(.2,.06,pk1-T);                // warm band painted along the sunward edge of each ridge
    float sunSide=smoothstep(.25,-.35,th);
    vec3 shC=mix(vec3(.19,.14,.17),vec3(.25,.17,.19),sunSide);
    vec3 liC=mix(vec3(.36,.26,.27),vec3(.56,.35,.30),sunSide);
    float pv=hs(vec2(k,3.))-.5;                          // each facet its own slightly different paint mix
    vec3 c=mix(shC,liC,litF)*(1.+pv*.18);
    c=mix(c,mix(vec3(.46,.31,.30),vec3(.72,.44,.34),sunSide),edge*litF*.5);
    c*=.94+.12*sn;
    // atmospheric: lower slopes lighter and hazier, lower-left darker under the mist
    c=mix(c,vec3(.36,.25,.27),smoothstep(.06,.16,dy)*.25);
    c=mix(c,c*.75,smoothstep(.06,.12,dy)*sunSide*.4);
    c+=vec3(.5,.15,.04)*exp(-dy*45.)*(.3+.7*smoothstep(-.3,.15,th))*(.5+.5*litF); // orange glow near the vent
    // ---- lava: bright painted strokes ----
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    float right=smoothstep(-.05,.25,th);
    float field=smoothstep(.1,.3,th)*smoothstep(1.2,.9,th);      // the braided field on the right flank
    float len=mix(.035,.10,hs(vec2(k,4.)))*(1.+.35*right)+field*.03;
    float has=step(hs(vec2(k,5.)),mix(.35,.9,right));
    float wid=(.002+.035*dy)/(.3*(dy+.015))*(1.+field*.6);   // stroke width in uv -> facet units
    float seg=smoothstep(.3,.5,vn(vec2(dy*28.,k*7.))+(1.-dy/len)*.4); // strokes break up lower down
    float lv=has*smoothstep(wid,wid*.45,abs(T-g))*smoothstep(len,len*.75,dy)*seg;
    // extra strands in the field: a second stroke on the light face, offset and broken
    float g2=mix(g,pk1,.55);
    lv=max(lv,field*smoothstep(wid*.8,wid*.3,abs(T-g2))*smoothstep(.13,.10,dy)*smoothstep(.35,.55,vn(vec2(dy*22.,k*5.+2.))));
    // hand-placed strands of the braided field (right) and the streams on the left, as painted strokes
    float bf=max(max(river(x,dy,1.05,4.,31.,.0045,.125,sn),river(x,dy,1.4,3.,37.,.004,.12,sn)),
                 max(river(x,dy,1.75,1.5,41.,.0042,.115,sn),river(x,dy,.75,5.5,43.,.0035,.11,sn)));
    bf=max(bf,river(x,dy,2.1,.5,47.,.0025,.10,sn)*.9);
    float lf=max(max(river(x,dy,-1.05,-2.5,7.,.0026,.09,sn),river(x,dy,-.45,-1.5,11.,.0022,.075,sn)),
                 max(river(x,dy,-1.7,-3.,13.,.002,.08,sn)*.85,river(x,dy,.15,1.,17.,.0024,.07,sn)));
    lv=max(lv,max(bf,lf));
    lv=max(lv,smoothstep(.03,.0,dy)*smoothstep(.6,.2,abs(th-.2)));    // molten lip at the vent
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.95,.30,.05),vec3(1.,.58,.14),clamp(heat*1.2+fl*.6+.2,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.82+.36*fl;
    float fz=smoothstep(.75,1.35,(x-CRATER.x)/(dy+.01))*smoothstep(2.6,2.0,(x-CRATER.x)/(dy+.01))*smoothstep(.125,.10,dy+(sn-.5)*.02)*smoothstep(.0,.02,dy);
    c=mix(c,vec3(.50,.17,.08)*(.85+.3*fl),fz*.6);                    // flat red-orange glow patch under the braids   // lava light washing the field's rock
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2((x-CRATER.x)*asp,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*40.)*fk*1.3;
    // mist puffs around the lower-left foot
    float pf=smoothstep(.565,.6,y)*smoothstep(.6,.45,x)*smoothstep(.55,.7,m1+m2*.3+(y-.59)*3.);
    c=mix(c,mistC*(.85+.25*m2),pf*.45);
    float a=smoothstep(vtop-.0015,vtop+.003,y);
    o=vec4(c,a);
  }
  if(y<.585)return o;
  // ---------------- mist + ranges (back to front: farther = lighter, hazier, less contrast) ----------------
  float mb=smoothstep(.6,.65,y)*smoothstep(.6,.7,m1+m2*.25+(y-.63)*1.5)*.45;
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mb));
  // range A: left ridges + right foothill ridge
  float tA=.705-.04*rline(x,4.5,31.);
  float fh=.668-.045*smoothstep(.62,.84,x)+.015*smoothstep(.86,1.,x)-.025*rline(x,9.,4.);  // right foothill
  bool useF=fh<tA&&x>.55;
  tA=useF?fh:tA;
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tA,sn,mix(.75,.5,smoothstep(.5,.7,x)),lit,31.),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.56,.66,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mA*.6*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35);
  o=over(o,vec4(vec3(.62,.40,.36)*(.85+.3*m2)*(.9+.25*smoothstep(.55,.8,m1)),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,sn,.4,lit,57.),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistC*(.85+.25*m2),mB*.5*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills (nearest: darkest, most contrast)
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,sn,.08,lit,5.),a));
  }
  return o;
}

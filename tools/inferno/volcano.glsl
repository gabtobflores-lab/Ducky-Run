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
// cheap cellular field for palette-knife rock facets: x = distance to the nearest cell point, y = distance to the cell
// border (F2-F1), z = the cell's own random value
vec3 vor(vec2 q){
  vec2 i=floor(q),f=fract(q);float d1=8.,d2=8.,id=0.;
  for(int yy=-1;yy<=1;yy++)for(int xx=-1;xx<=1;xx++){
    vec2 g=vec2(float(xx),float(yy)),cid=i+g;
    vec2 r=g+vec2(hs(cid),hs(cid+17.3))*.85+.075-f;float d=dot(r,r);
    if(d<d1){d2=d1;d1=d;id=hs(cid+5.1);}else if(d<d2)d2=d;
  }
  d1=sqrt(d1);return vec3(d1,sqrt(d2)-d1,id);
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
  // craggy faces: steep flat strokes running down from the crest - a lit rock face, then a dark gully beside it
  float gs=vn(vec2(x*58.+h*30.*(hs(vec2(floor(x*29.),sd))-.5),h*9.+sd));
  float near=1.-far*.75,dn=smoothstep(.0,.004,h)*smoothstep(.05,.012,h);
  body=mix(body,body*1.35+vec3(.06,.025,.01)*(.4+lit),smoothstep(.66,.74,gs)*dn*near*.7);
  body=mix(body,body*.6,smoothstep(.34,.26,gs)*dn*near*.75);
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
    float w2=vn(vec2(dy*25.,th*6.));
    float wob=(vn(vec2(dy*9.,th*2.5))-.5)*.9+(w2-.5)*.25+(sn-.5)*.2;
    float sunSide=smoothstep(.25,-.35,th);
    float right=smoothstep(-.05,.25,th);
    // ---- the rock, painted as ribs radiating from the vent. Two sizes: broad facets (~.3 rad) carry the big light/shadow
    // masses, narrow ribs (~.12 rad) the detail. Each rib: a lit face on its sun side, a spine with a warm rim, a darker
    // face, then a dark crease (the gully) before the next rib. Flat tones only, no shading model.
    float T=(th+1.5)/.3+wob;
    float k=floor(T),fT=fract(T);
    float gB=.38+.3*hs(vec2(k,2.))+(vn(vec2(dy*14.,k))-.5)*.25;
    float bigLit=smoothstep(gB+.07,gB-.07,fT);
    float Tf=(th+1.5)/.12+wob*2.4+(vn(vec2(dy*30.,th*11.))-.5)*.7;
    float kf=floor(Tf),ff=fract(Tf);
    float gs=.5+.3*(hs(vec2(kf,2.))-.5)+(vn(vec2(dy*20.,kf*3.))-.5)*.22;
    float fade=smoothstep(.012,.05,dy);                                  // ribs converge at the vent: let them merge there
    float ribLit=smoothstep(gs+.05,gs-.05,ff);
    vec3 shC=mix(vec3(.17,.13,.16),vec3(.23,.17,.20),sunSide);
    vec3 liC=mix(vec3(.36,.26,.29),vec3(.47,.33,.33),sunSide);
    float pv=hs(vec2(kf,3.))-.5;
    vec3 c=mix(shC,liC,clamp(bigLit*.6+ribLit*.4*fade+(1.-fade)*bigLit*.4,0.,1.))*(1.+pv*.14*fade);
    float rim=smoothstep(gs-.2,gs-.05,ff)*smoothstep(gs+.01,gs-.03,ff)*fade;  // warm light catching each spine
    c=mix(c,mix(vec3(.50,.33,.32),vec3(.70,.45,.38),sunSide),rim*(.35+.4*bigLit));
    float crease=max(smoothstep(.08,.0,ff),smoothstep(.92,1.,ff))*fade;
    c=mix(c,c*.55,crease*.7);
    // broken rock: angular palette-knife facets laid along the ribs (elongated downhill). Each facet one flat tone,
    // tilted lighter or darker on its own; thin dark cracks between facets with a lighter lip of paint on the upper side
    vec3 vr=vor(vec2(Tf*.9,dy*58.));
    float fz=fade*smoothstep(.0,.03,dy);
    c*=1.+(vr.z-.5)*.32*fz;
    c=mix(c,c*1.25+vec3(.06,.025,.012)*(.3+sunSide),smoothstep(.08,.14,vr.y)*smoothstep(.22,.14,vr.y)*step(.55,vr.z)*fz*.5);
    float crack=smoothstep(.07,.02,vr.y)*fz;
    c=mix(c,c*.58,crack*.65);
    c+=vec3(.14,.07,.04)*smoothstep(.82,.88,vr.z)*smoothstep(.25,.1,vr.x)*ribLit*fz*(.4+.6*sunSide);
    c*=.95+.1*sn;
    // atmospheric: lower slopes sink into the haze, the lower-left falls into shade under the mist
    c=mix(c,vec3(.34,.24,.27),smoothstep(.07,.17,dy)*.3);
    c=mix(c,c*.78,smoothstep(.06,.12,dy)*sunSide*.35);
    c+=vec3(.5,.15,.04)*exp(-dy*45.)*(.3+.7*smoothstep(-.3,.15,th))*(.5+.5*ribLit); // orange glow near the vent
    // ---- lava. It runs where lava would: down the gullies. Broad rivers in the big gullies, thinner tongues in the
    // narrow ones, and on the right flank a whole field where most gullies carry lava and the ledges glow across them.
    float fl=.55*vn(vec2(x*40.,dy*40.-t*2.4))+.45*(.5+.5*sin(dy*70.-t*3.2+x*15.)); // pulses running down
    float fM=smoothstep(.05,.3,th)*smoothstep(1.3,.95,th)*smoothstep(.15,.10,dy+(sn-.5)*.035);  // the lava field
    float dB=min(fT,1.-fT);                                              // distance to the big gully (facet units)
    float lenB=mix(.05,.13,hs(vec2(k,4.)))*(1.+.3*right)+fM*.03;
    float hasB=step(hs(vec2(k,5.)),mix(.3,.95,right));
    float wB=(.0015+.03*dy)/(.3*(dy+.015))*(1.+fM*.5);
    float segB=smoothstep(.28,.48,vn(vec2(dy*26.,k*7.))+(1.-dy/lenB)*.45);
    float lv=hasB*smoothstep(wB,wB*.4,dB+(vn(vec2(dy*60.,k))-.5)*.03)*smoothstep(lenB,lenB*.72,dy)*segB;
    float dF=min(ff,1.-ff);
    float lenF=mix(.025,.12,hs(vec2(kf,6.)))*(1.+.4*right)+fM*.04;
    float hasF=step(hs(vec2(kf,4.)),mix(.1,.45,right)+fM*.45);
    float wF=.05+.16*smoothstep(.0,.12,dy);
    float segF=smoothstep(.3,.5,vn(vec2(dy*30.,kf*5.+1.))+(1.-dy/lenF)*.5);
    lv=max(lv,hasF*smoothstep(wF,wF*.35,dF+(vn(vec2(dy*70.,kf))-.5)*.06)*smoothstep(lenF,lenF*.7,dy)*segF*smoothstep(.006,.02,dy));
    float fc=fM*smoothstep(.09,.025,vr.y)*smoothstep(.3,.55,vn(vec2(Tf*.4,dy*20.)+vec2(0.,-t*.03))+fM*.3)*fz;
    lv=max(lv,fc);
    lv=max(lv,smoothstep(.03,.0,dy)*smoothstep(.6,.2,abs(th-.2)));    // molten lip at the vent
    // lava light: the rock around the lava and across the field glows red-orange
    float near=max(fc*.0+hasF*smoothstep(wF*3.,wF,dF)*smoothstep(lenF*1.1,lenF*.6,dy),hasB*smoothstep(wB*3.,wB,dB)*smoothstep(lenB,lenB*.6,dy));
    c=mix(c,vec3(.50,.16,.07)*(.85+.3*fl),clamp(near*.5+fM*.35,0.,.75));
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.90,.26,.05),vec3(1.,.55,.13),clamp(heat*1.2+fl*.6+.12,0.,1.));
    lc=mix(lc,vec3(1.,.82,.42),smoothstep(.6,1.05,heat+fl*.3));
    lc=mix(lc,vec3(1.,.80,.42),smoothstep(.85,1.,lv)*(.3+.45*fl));       // bright molten core down each stream
    lc*=.82+.36*fl;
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
  // mist is painted as soft cloud banks: a lit warm top where the bank is denser here than just above, cool shade below
  float m1u=fbm3(vec2(P.x*4.5-t*.010,(P.y-.012)*20.));
  float topL=clamp((m1-m1u)*5.+.15,0.,1.);
  vec3 mistL=mix(mix(vec3(.40,.29,.31),vec3(.50,.34,.33),lit),mix(vec3(.70,.47,.42),vec3(.86,.56,.44),lit),topL);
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
  o=over(o,vec4(mistL*(.9+.2*m2),mA*.7*(.6+.7*smoothstep(.45,.9,x))));
  // lit cloud bank on the right, between the foothill ridge and range B
  float cb=smoothstep(.5,.75,x)*smoothstep(.645,.67,y)*smoothstep(.735,.705,y)*smoothstep(.45,.6,m1+m2*.35);
  o=over(o,vec4(mix(vec3(.46,.32,.32),vec3(.80,.52,.42),topL)*(.9+.2*m2),cb*.85));
  // range B
  float tB=.75-.042*rline(x,4.,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.004,y+(sn-.5)*.006);
    o=over(o,vec4(rangeCol(x,y,tB,sn,.4,lit,57.),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.56,.66,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistL*(.9+.2*m2),mB*.6*(.6+.8*smoothstep(.45,.9,x))));
  // range C: low dark shore hills (nearest: darkest, most contrast)
  float tC=.766-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*rline(x,5.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,sn,.08,lit,5.),a));
  }
  return o;
}

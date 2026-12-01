// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// painted look: broken fall-line facets (lit left faces / cool violet shadow), calm areas beside detailed ones,
// 3 uneven lava rivers with pulses running down them. noise budget: 7 fbm-class calls per pixel max, rest single vn().
float vTop(float x){                       // volcano silhouette (uv.y of the ridge line), y down
  float d=x-CRATER.x,l=-d,r=d;
  float L=.205*max(l-.035,0.)+.30*max(l-.36,0.)*max(l-.36,0.)
         -.013*smoothstep(.13,.22,l)*smoothstep(.36,.24,l);           // shoulder on the left flank
  float R=.36*max(r-.03,0.)+.75*max(r-.03,0.)*max(r-.03,0.);
  float rim=.006*smoothstep(.05,.0,abs(d+.01))*smoothstep(.0,.03,abs(d+.004)) // crater dip
           +.004*smoothstep(.012,.0,abs(d-.012))                         // notch in the rim
           -.003*smoothstep(.02,.0,abs(d+.03));                          // higher left lip
  return CRATER.y+(d<0.?L:R)+rim;
}
// sharp-crested 1D ridge (cusps point up)
float crest(float x,float sd){float n=vn(vec2(x,sd));return 1.-abs(n*2.-1.);}
// one lava river: centre x as a function of depth below the vent
float river(float x,float dy,float a,float b,float sd,float wid,float len,float sn){
  float cx=CRATER.x+a*dy+b*dy*dy+(vn(vec2(dy*30.,sd))-.5)*.022*smoothstep(.0,.04,dy)+(vn(vec2(dy*90.,sd+2.))-.5)*.006;
  float w=wid*(.5+dy*16.)*(.6+.8*vn(vec2(dy*45.,sd+5.)));
  float m=smoothstep(w,w*.25,abs(x-cx)+(sn-.5)*.012*(.3+dy*10.));
  return m*smoothstep(len,len*.7,dy)*(.55+.45*smoothstep(.35,.6,vn(vec2(dy*25.,sd+9.))+(1.-dy/len)*.5));
}
// jagged mountain line: 3 octaves of sharp crests
float mtn(float x,float sd){return crest(x,sd)+.38*crest(x*2.7+.4,sd+1.)+.14*crest(x*7.3,sd+2.);}
vec3 rangeCol(float x,float y,float top,float slope,float sn,float fa,float lit){
  float h=y-top;
  // facets hang diagonally down from the crests, broken by stroke noise
  float fc=vn(vec2(x*30.-h*40.,h*10.+fa*13.))-vn(vec2(x*30.+h*40.,h*10.+fa*7.));
  float face=.5+clamp(slope,-1.,1.)*.6*exp(-h*60.)+fc*.9+(sn-.5)*.45;
  face=smoothstep(.42,.58,face);
  vec3 sh=mix(vec3(.12,.10,.13),vec3(.24,.20,.25),fa);
  vec3 li=mix(vec3(.34,.22,.22),vec3(.44,.31,.30),fa)*(.75+.4*lit);
  vec3 c=mix(sh,li,face*(1.-smoothstep(.0,.04,h)*.7));
  c=mix(c,vec3(.55,.33,.27)*(.7+.5*lit),smoothstep(.006,.0,h)*face*.5); // warm rim light on crests
  return c*(.88+.24*sn);
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm(P*vec2(48.,70.));                         // shared paint-stroke texture         [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float calm=smoothstep(.35,.7,vn(P*vec2(9.,14.)+3.));   // 1 = detailed area, 0 = calm area
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*40.,2.7));                        //                                      [2]
  float vtop=vt+(ed-.5)*.014*smoothstep(.0,.07,abs(x-CRATER.x))-.004*crest(x*22.,8.)*smoothstep(.04,.12,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float dxA=(x-CRATER.x)*asp;
    float u=dxA/pow(dy+.03,.8);                           // fall-line coordinate (radiates from vent)
    float wp=fbm3(vec2(u*1.1+3.,dy*7.));                  // wander                               [3]
    float rg=ridged(vec2(u*2.2,dy*16.));                  // rugged break-up                      [4]
    float s=u*8.+(wp-.5)*5.+(rg-.5)*2.;
    float w=fract(s);
    float st=vn(vec2(u*30.,dy*140.));                     // directional brush strokes along fall lines
    float face=smoothstep(.25,.75,w+(sn-.5)*.5+(st-.5)*.35*calm);  // 0 lit (sun-facing), 1 shadow
    // ledges: horizontal breaks that interrupt the fall lines in detailed areas
    float ledge=smoothstep(.62,.8,vn(vec2(u*5.,dy*45.))+(sn-.5)*.3)*calm;
    face=mix(face,1.-face*.5,ledge*.6);
    float sunSide=smoothstep(.2,-.3,dxA);                 // left flank faces the sunset
    vec3 shC=vec3(.19,.16,.20),miC=vec3(.28,.24,.28);
    vec3 liC=mix(vec3(.33,.28,.31),vec3(.46,.33,.31),sunSide);
    float k=mix(.3,.85,calm);                             // contrast: calm areas stay flat
    vec3 c=mix(miC,mix(liC,shC,face),k);
    c=mix(c,liC*1.12,.5*smoothstep(.06,.0,abs(w-.3))*(1.-face)*calm*sunSide); // sunlit crest strokes
    c*=.84+.24*sn+.14*(rg-.5)*calm+.1*(st-.5)*calm;
    c=mix(c,vec3(.33,.27,.31),smoothstep(.05,.15,dy)*.4);  // hazy lower slopes
    // ---- lava: 3 uneven rivers ----
    float r1=river(x,dy,1.55,1.8,1.,.01,.108,sn);       // main: down the right flank
    float r2=river(x,dy,-1.05,-2.5,7.,.006,.078,sn)*.9; // left of the cone, thinner, broken
    float r3=river(x,dy,.35,3.5,13.,.004,.05,sn)*.75;     // short centre tongue
    float br=river(x,dy-.045,1.9,-3.,21.,.0035,.06,sn)*step(.045,dy)*.8; // branch off the main
    float lv=max(max(r1,r2),max(r3,br));
    lv*=1.-.55*smoothstep(.55,.75,sn+st*.3-.15)*smoothstep(.02,.06,dy); // dark crust floating on the flow
    float halo=smoothstep(.0,1.,max(river(x,dy,1.55,1.8,1.,.02,.125,.5),river(x,dy,-1.05,-2.5,7.,.014,.09,.5)*.6));
    // flowing pulses
    float fl=.55*vn(vec2(x*60.,dy*50.-t*2.4))+.45*(.5+.5*sin(dy*85.-t*3.2+x*20.));
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.62,.09,.03),vec3(1.,.40,.06),clamp(heat*1.2+fl*.4,0.,1.));
    lc=mix(lc,vec3(1.,.80,.40),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.7+.5*fl;
    c+=vec3(.45,.12,.03)*halo*(.35+.3*fl)*(1.-face*.3);
    c=mix(c,lc,clamp(lv,0.,1.));
    // vent glow, flickering
    vec2 vd=vec2(dxA,(y-CRATER.y)*1.7);
    float fk=.78+.22*vn(vec2(t*6.,1.))+.12*sin(t*13.+vn(vec2(t*3.,4.))*6.);
    c+=vec3(1.,.52,.16)*exp(-length(vd)*42.)*fk*1.3;
    float sharp=mix(.009,.002,calm);                      // varied edge softness
    float a=smoothstep(vtop-sharp*.5,vtop+sharp,y+(sn-.5)*.006);
    o=vec4(c,a);
  }
  if(y<.585)return o;
  // ---------------- mist + ranges (back to front) ----------------
  float m1=fbm(vec2(P.x*4.5-t*.010,P.y*24.));             // drifting mist                        [5]
  float m2=vn(vec2(P.x*13.+t*.018,P.y*55.));
  vec3 mistC=mix(vec3(.46,.35,.37),vec3(.72,.47,.40),lit);
  float mb=smoothstep(.6,.65,y)*smoothstep(.55,.8,m1+m2*.25+(y-.63)*2.)*.6;
  o=over(o,vec4(mistC*(.85+.25*m2),mb));
  // range A: left peaks + right foothill ridge
  float rA=fbm3(vec2(x*4.,23.));                          //                                      [6]
  float tA=.684-(rA-.45)*.05-.018*mtn(x*6.,31.);
  float fh=.638+.045*smoothstep(.85,.58,x)+(rA-.5)*.025-.012*mtn(x*14.,4.);  // right foothill
  float wA=smoothstep(.5,.62,x);
  tA=mix(tA,min(tA,fh),wA);
  float sA=(mtn(x*6.,31.)-mtn(x*6.+.06,31.))*3.;
  sA=mix(sA,fh<tA?(mtn(x*14.,4.)-mtn(x*14.+.1,4.))*2.+.5:sA,wA);
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+mix(.006,.0015,calm),y+(sn-.5)*.005);
    o=over(o,vec4(rangeCol(x,y,tA,sA,sn,.5,lit),a));
  }
  float mA=smoothstep(.0,.03,y-tA)*smoothstep(.55,.78,m1+m2*.3+(y-.7)*3.)*.55;
  o=over(o,vec4(mistC*(.88+.25*m2),mA));
  // range B
  float rB=fbm3(vec2(x*3.5,41.));                         //                                      [7]
  float tB=.733-(rB-.45)*.05-.022*mtn(x*5.5+1.3,57.);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.003,y+(sn-.5)*.005);
    o=over(o,vec4(rangeCol(x,y,tB,(mtn(x*5.5+1.3,57.)-mtn(x*5.5+1.36,57.))*3.,sn,.28,lit),a));
  }
  float mB=smoothstep(.005,.025,y-tB)*smoothstep(.55,.78,m1*.7+m2*.45+(y-.745)*4.)*.45;
  o=over(o,vec4(mistC*.9,mB));
  // range C: low dark shore hills
  float tC=.759-.018*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.011*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.005*mtn(x*25.,5.);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,0.,sn,.06,lit)*.85,a));
  }
  return o;
}

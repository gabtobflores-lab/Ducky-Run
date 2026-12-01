// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
// painted look: broken fall-line facets (lit left faces / cool violet shadow), calm areas beside detailed ones,
// 3 uneven lava rivers with pulses running down them. noise budget: 7 fbm-class calls per pixel max, rest single vn().
float vTop(float x){                       // volcano silhouette (uv.y of the ridge line), y down
  float d=x-CRATER.x,l=-d,r=d;
  float L=.28*clamp(l-.03,0.,.105)+.2*clamp(l-.135,0.,.1)+.06*clamp(l-.235,0.,.05)  // steep top, shoulder,
         +.38*clamp(l-.285,0.,.1)+.1*max(l-.385,0.);                                   // drop, long foot
  float rr=max(r-.025,0.);float R=.52*rr-.35*rr*rr;
  float rim=.006*smoothstep(.05,.0,abs(d+.01))*smoothstep(.0,.03,abs(d+.004)) // crater dip
           +.004*smoothstep(.012,.0,abs(d-.012))                         // notch in the rim
           -.003*smoothstep(.02,.0,abs(d+.03));                          // higher left lip
  return CRATER.y+(d<0.?L:R)+rim;
}
// sharp-crested 1D ridge (cusps point up)
float crest(float x,float sd){float n=vn(vec2(x,sd));return 1.-abs(n*2.-1.);}
// one lava river: centre x as a function of depth below the vent
float river(float x,float dy,float a,float b,float sd,float wid,float len,float sn){
  float cx=CRATER.x+a*dy+b*dy*dy+(vn(vec2(dy*26.,sd))-.5)*.04*smoothstep(.0,.05,dy)+(vn(vec2(dy*80.,sd+2.))-.5)*.012*smoothstep(.0,.02,dy);
  float w=wid*(.5+dy*16.)*(.6+.8*vn(vec2(dy*45.,sd+5.)));
  float m=smoothstep(w,w*.55,abs(x-cx)+(sn-.5)*.012*(.3+dy*10.));
  return m*smoothstep(len,len*.7,dy)*(.55+.45*smoothstep(.35,.6,vn(vec2(dy*25.,sd+9.))+(1.-dy/len)*.5));
}
// jagged mountain line: 3 octaves of sharp crests
float mtn(float x,float sd){return crest(x,sd)+.38*crest(x*2.7+.4,sd+1.)+.14*crest(x*7.3,sd+2.);}
// row of jagged peaks: f peaks per unit x; returns height 0..1, lit=1 on the sun-facing (left) side of the peak
float peaks(float x,float f,float sd,out float lit){
  float X=x*f,best=-9.;lit=0.;
  for(int k=-1;k<=1;k++){
    float c=floor(X)+float(k);
    float px=c+.2+.6*hs(vec2(c,sd));
    float hg=.4+.6*hs(vec2(c,sd+1.));
    float d=X-px;
    float v=hg-(d<0.?-d*(1.+.5*hs(vec2(c,sd+2.))):d*(1.05+.6*hs(vec2(c,sd+3.))));
    if(v>best){best=v;lit=step(d,0.);}
  }
  return best+.12*crest(X*3.,sd+5.)+.06*crest(X*8.,sd+6.)+.025*crest(X*19.,sd+7.);
}
vec3 rangeCol(float x,float y,float top,float f,float sd,float sn,float fa,float lit){
  float h=y-top,side;
  float xw=x+(vn(vec2(x*35.,h*45.+sd))-.5)*min(h,.04)*3.+h*.5;       // ragged, leaning spine
  peaks(xw,f,sd,side);
  float p1=smoothstep(.42,.58,vn(vec2(x*70.+h*40.,h*60.)+sn*2.));     // broken strokes
  float face=side*exp(-h*mix(20.,50.,p1))*(.5+.5*p1);
  vec3 sh=mix(vec3(.21,.14,.17),vec3(.34,.24,.28),fa);
  vec3 li=mix(vec3(.42,.24,.22),vec3(.52,.32,.29),fa)*(.8+.35*lit);
  vec3 c=mix(sh,li,face*.65);
  c=mix(c,mix(vec3(.36,.25,.27),vec3(.52,.32,.29),lit),smoothstep(.008,.05,h)*(.35+.4*fa)); // haze toward the base
  return c*(.9+.18*sn)*mix(.95,1.05,p1);
}
vec4 volcanoL(vec2 uv,float asp,float t){
  float x=uv.x,y=uv.y;
  if(y>WATER+.004)return vec4(0.);
  float vt=vTop(x);
  if(y<vt-.012&&y<.6)return vec4(0.);
  vec2 P=vec2(x*asp,y);
  float sn=fbm(P*vec2(95.,140.));                         // shared paint-stroke texture         [1]
  float lit=1.-smoothstep(.0,.75,abs(x-SUN.x));          // warmer toward the sun
  float calm=smoothstep(.35,.7,vn(P*vec2(9.,14.)+3.));   // 1 = detailed area, 0 = calm area
  vec4 o=vec4(0.);
  // ---------------- volcano ----------------
  float ed=fbm3(vec2(x*40.,2.7));                        //                                      [2]
  float vtop=vt+(ed-.5)*.014*smoothstep(.0,.07,abs(x-CRATER.x))-.004*crest(x*22.,8.)*smoothstep(.04,.12,abs(x-CRATER.x));
  if(y>vtop-.006){
    float dy=max(y-CRATER.y,0.);
    float dxA=(x-CRATER.x)*asp;
    float u=dxA/pow(dy+.03,.68);                           // fall-line coordinate (radiates from vent)
    float wp=fbm3(vec2(u*1.6+3.,dy*5.));                  // wander                               [3]
    float rg=ridged(vec2(u*7.,dy*60.)+wp*2.);             // rocky chunks / small ridges          [4]
    float s=u*8.5+(wp-.5)*2.8;                             // a handful of major ridges + gullies
    float w=fract(s);
    float face=smoothstep(.25,.75,w+(rg-.6)*.5*calm+(sn-.5)*.35); // 0 lit (sun-facing), 1 shadow
    float sunSide=smoothstep(.2,-.3,dxA);                 // left flank faces the sunset
    vec3 shC=vec3(.19,.12,.14),miC=vec3(.40,.25,.23);
    vec3 liC=mix(vec3(.48,.29,.25),vec3(.60,.35,.26),sunSide);
    float k=mix(.5,.9,calm);                            // contrast: calm areas stay flat
    vec3 c=mix(miC,mix(liC,shC,face),k);
    float chunk=smoothstep(.58,.68,rg+(sn-.5)*.3)*calm;              // sunlit rock edges, only in detailed areas
    c=mix(c,liC*1.15,chunk*(1.-face*.7)*.55*(.4+.6*sunSide));
    c=mix(c,shC,smoothstep(.45,.3,rg)*.35*calm);
    // broken paint strokes: flat patches with crisp-ish edges, elongated along the fall lines
    vec2 q=vec2(u*38.,dy*48.)+sn*2.2;
    float p1=smoothstep(.44,.56,vn(q));
    float p2=smoothstep(.40,.60,vn(q*vec2(1.9,1.4)+7.3));
    c*=mix(.8,1.12,mix(.5,p1,.35+.65*calm))*mix(.92,1.06,p2);
    c=mix(c,mix(liC,vec3(.66,.38,.27),sunSide)*1.05,p1*p2*(1.-face)*.3*calm);
    c=mix(c,vec3(.42,.27,.27),smoothstep(.05,.15,dy)*.4);  // hazy lower slopes
    c+=vec3(.42,.12,.03)*exp(-dy*18.)*(.5+.5*smoothstep(-.1,.08,dxA))*(1.-face*.5); // red-orange glow over the upper slopes
    // ---- lava: 3 uneven rivers ----
    float r1=river(x,dy,1.55,1.8,1.,.01,.108,sn);       // main: down the right flank
    float r2=river(x,dy,-1.05,-2.5,7.,.006,.078,sn)*.9; // left of the cone, thinner, broken
    float r3=river(x,dy,.35,3.5,13.,.004,.05,sn)*.75;     // short centre tongue
    float br=river(x,dy-.045,1.9,-3.,21.,.0035,.06,sn)*step(.045,dy)*.8; // branch off the main
    float lv=max(max(r1,r2),max(r3,br));
    // many thinner streams in the gullies: braided field on the right flank, several on the left
    float rightF=smoothstep(-.02,.05,dxA);
    float s2=u*15.+(wp-.5)*3.5+(rg-.5)*.8;float w2=fract(s2),id2=floor(s2);
    float hh=hs(vec2(id2,3.3));
    float gl=mix(.04,.10,hs(vec2(id2,5.1)))*mix(1.,1.3,rightF);
    float gs=step(hh,mix(.55,.9,rightF))*smoothstep(gl,gl*.6,dy)*smoothstep(.0,.01,dy);
    float gw=mix(.06,.12,hh)*(1.+rightF*dy*8.);
    lv=max(lv,gs*smoothstep(gw,gw*.4,abs(w2-.5)+(sn-.5)*.08)*(.6+.4*smoothstep(.4,.6,vn(vec2(id2,dy*40.)))));
    float s3=s2*2.1+.7;float w3=fract(s3);                // braids on the right flank
    float fld=rightF*smoothstep(.01,.035,dy)*smoothstep(.13,.10,dy)*smoothstep(.0,.02,dxA-dy*.2)*smoothstep(.16,.10,dxA-dy*.45);
    lv=max(lv,fld*step(hs(vec2(floor(s3),8.)),.8)*smoothstep(.32,.12,abs(w3-.5)+(sn-.5)*.15+(rg-.6)*.2));
    lv*=1.-.55*smoothstep(.55,.75,sn+rg*.3-.15)*smoothstep(.02,.06,dy); // dark crust floating on the flow
    float halo=smoothstep(.0,1.,max(river(x,dy,1.55,1.8,1.,.022,.12,.5),river(x,dy,-1.05,-2.5,7.,.015,.085,.5)*.6));
    // flowing pulses
    float fl=.55*vn(vec2(x*60.,dy*50.-t*2.4))+.45*(.5+.5*sin(dy*85.-t*3.2+x*20.));
    float heat=exp(-dy*15.);
    vec3 lc=mix(vec3(.88,.22,.04),vec3(1.,.50,.10),clamp(heat*1.2+fl*.6+.15,0.,1.));
    lc=mix(lc,vec3(1.,.80,.40),smoothstep(.6,1.05,heat+fl*.3));
    lc*=.8+.4*fl;
    c+=vec3(.42,.11,.03)*(halo*halo+fld*.6+gs*.25)*(.3+.25*fl)*(1.-face*.3);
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
  vec3 mistC=mix(vec3(.52,.34,.33),vec3(.78,.46,.35),lit);
  float mb=smoothstep(.6,.65,y)*smoothstep(.56,.66,m1+m2*.25+(y-.63)*2.)*.6;
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mb));
  // range A: left peaks + right foothill ridge
  float dum;
  float rA=fbm3(vec2(x*4.,23.));                          //                                      [6]
  float tA=.70-(rA-.45)*.03-.035*peaks(x,6.,31.,dum);
  float fh=.668-.045*smoothstep(.62,.84,x)+.015*smoothstep(.86,1.,x)-.022*peaks(x,11.,4.,dum);  // right foothill
  bool useF=fh<tA&&x>.55;
  tA=useF?fh:tA;
  if(y>tA-.004){
    float a=smoothstep(tA-.002,tA+mix(.006,.0015,calm),y+(sn-.5)*.005);
    o=over(o,vec4(rangeCol(x,y,tA,useF?11.:6.,useF?4.:31.,sn,.75,lit),a));
  }
  float mA=smoothstep(.01,.04,y-tA)*smoothstep(.52,.64,m1+m2*.3+(y-.705)*3.);
  o=over(o,vec4(mistC*(.8+.35*m2)*(.9+.3*smoothstep(.5,.8,m1)),mA*.75));
  // range B
  float rB=fbm3(vec2(x*3.5,41.));                         //                                      [7]
  float tB=.745-(rB-.45)*.03-.042*peaks(x,5.5,57.,dum);
  if(y>tB-.004){
    float a=smoothstep(tB-.002,tB+.003,y+(sn-.5)*.005);
    o=over(o,vec4(rangeCol(x,y,tB,5.5,57.,sn,.45,lit),a));
  }
  float mB=smoothstep(.01,.03,y-tB)*smoothstep(.52,.64,m1*.7+m2*.45+(y-.75)*4.);
  o=over(o,vec4(mistC*(.85+.25*m2),mB*.65));
  // range C: low dark shore hills
  float tC=.764-.016*smoothstep(.0,.2,x)*smoothstep(.45,.22,x)-.01*smoothstep(.62,.85,x)*smoothstep(1.05,.88,x)
          -.012*peaks(x,9.,5.,dum);
  if(y>tC-.003){
    float a=smoothstep(tC-.002,tC+.003,y+(sn-.5)*.004);
    o=over(o,vec4(rangeCol(x,y,tC,9.,5.,sn,.15,lit)*.8,a));
  }
  return o;
}

/* Autumn: layered ranges in golden haze (concept A, polished). Receding ranges under a low sun at the left, each paler and cooler with distance, mist
   pooling at their feet; the nearer ranges break into a soft tree line rimmed by the sun; a calm luminous valley mist where the balls play, faint tree
   lines standing in it; two forested foreground hills framing the valley, a fine autumn forest seen from afar: rows of small crowns in crimson, amber
   and gold, each gently lit on its sunward shoulder, soft warm and cool variation, the crests glowing.
   variant 0: the ranges; variant 1: the valley mist; variant 2: the foreground hills (each shifts by its own parallax). sunp.xy: the sun (screen fractions).
   Ported unchanged from the standalone key-art comp: same noise, same coordinates (P = uv.x * aspect, uv.y) */
vec2 sunS(){return sunp.xy;}
vec3 hazeAt(vec2 uv){vec2 S=sunS();vec2 d=vec2((uv.x-S.x)*asp,uv.y-S.y);float g=exp(-length(d)*3.);
  return mix(vec3(.79,.70,.80),vec3(1.,.84,.64),g);}
float dth(){return (hs(gl_FragCoord.xy*1.37+.5)+hs(gl_FragCoord.xy*.91+17.3)-1.)/255.;}
float rangeTop(float x,float i){float sd=i*7.31+2.;float f=7.-i*.6;
  return .6*pow(vn(vec2(x*f,sd)),1.6)+.25*vn(vec2(x*f*2.3,sd+3.))+.1*vn(vec2(x*f*5.3,sd+7.))+.04*vn(vec2(x*f*13.,sd+9.));}
vec4 ranges(vec2 uv,vec2 P){
  vec3 c=vec3(0.);float al=0.;float x=P.x;vec2 S=sunS();
  float base[5];base[0]=.56;base[1]=.605;base[2]=.645;base[3]=.68;base[4]=.715;
  float amp[5];amp[0]=.15;amp[1]=.10;amp[2]=.075;amp[3]=.055;amp[4]=.04;
  float fade[5];fade[0]=.82;fade[1]=.68;fade[2]=.54;fade[3]=.42;fade[4]=.32;
  for(int k=0;k<5;k++){float i=float(k);
    float top0=base[k]-amp[k]*rangeTop(x,i);float top=top0;
    if(k>=2){top-=.006*(i-1.)*canopy(x,46.+i*14.,i+3.);                      // c1's tree line, kept
      top-=.0016*(i-1.)*canopy(x,150.+i*30.,i+13.);}                          // with a finer breakup of small crowns along it
    float cov=smoothstep(top-px,top+px,uv.y);
    if(cov>0.){vec3 hz=hazeAt(uv);
      vec3 dark=mix(vec3(.33,.22,.34),vec3(.48,.24,.20),i/4.);
      vec3 lc=mix(dark,hz,fade[k]);
      float sx=exp(-abs(uv.x-S.x)*3.);float dt=max(uv.y-top,0.),d0=max(uv.y-top0,0.);
      float rim=(.55*exp(-dt/.0025)+.45*exp(-d0/(.004+.002*i)))*sx;lc+=vec3(1.,.72,.42)*rim*(.45-i*.06); // the sun's rim: a fine line on the crowns, the glow from the smooth ridge
      if(k>=3){float wf=fbm3(vec2(x*22.,uv.y*30.+i));lc=mix(lc,lc*vec3(1.16,.96,.85),smoothstep(.45,.72,wf)*.20*(1.-sx));} // soft patches of warmer wood
      float m=smoothstep(top0+.01,top0+.055+.01*i,uv.y);lc=mix(lc,hz,m*(.55+.07*i));
      float na=cov+al*(1.-cov);c=(lc*cov+c*al*(1.-cov))/max(na,1e-4);al=na;}
  }
  return vec4(c+dth(),al);}
vec4 mist(vec2 uv,vec2 P){ // the valley mist and the faint ghost tree lines standing in it
  vec3 hz=hazeAt(uv);float mb=smoothstep(.70,.765,uv.y);float ms=fbm(vec2(P.x*3.-1.,uv.y*13.));
  float a=mb*(.6+.3*ms)*smoothstep(.95,.86,uv.y);vec3 c=mix(hz,vec3(1.,.92,.84),.3);
  vec3 col=c;float al=a;
  for(int k=0;k<2;k++){float i=float(k);float gt=.77+.035*i-.014*canopy(P.x,52.-i*14.,11.+i)-.012*vn(vec2(P.x*9.,i));
    float g=(.16+.12*i)*smoothstep(gt+.045,gt+.004,uv.y)*smoothstep(gt-px,gt+px,uv.y);vec3 gc=mix(vec3(.55,.42,.48),hz,.35);
    col=mix(col*al,gc,g);al=al+g*(1.-al);col=al>0.?col/al:col;}
  return vec4(col+dth(),al);}
float ridgeTopF(float x){float ux=x/asp;return .885-.15*smoothstep(.34,.0,ux)-.075*smoothstep(.70,1.,ux)-.012*canopy(x,34.,4.)-.006*canopy(x,80.,9.);}
vec4 hills(vec2 uv,vec2 P){ // the two foreground hills, their silhouette and colours as in c1; the canopy a fine forest seen from afar
  float top=ridgeTopF(P.x);float cov=smoothstep(top-px,top+px,uv.y);if(cov<=0.)return vec4(0.);
  float dep=uv.y-top;vec2 S=sunS();
  // a fine forest seen from afar: rows of small crowns stepping down the slope (finer than c1's), every crown its own tint, a gentle light on its
  // sunward shoulder, little darkening between rows so it never ripples
  float rr=-1.,rd=0.,cx=0.,cf=50.;
  for(int r=0;r<30;r++){float fr=float(r);float tr=top+fr*(.0074+.00048*fr)+.004+.003*(hs(vec2(fr,4.))-.5);
    float f=50.-fr*1.05;float xs=P.x+fr*.137;float t=tr-.017*(1.+fr*.04)*canopy(xs,f,fr*3.7+1.);
    if(r==0) t=top;
    if(uv.y>t){rr=fr;rd=uv.y-t;cx=xs;cf=f;}}
  float s=fbm3(P*vec2(9.,11.)+2.);float h=vn(vec2(cx*cf*1.3,rr*7.1)),h2=vn(vec2(cx*cf*1.1+5.,rr*5.3));
  vec3 crim=vec3(.74,.18,.12),amber=vec3(.95,.50,.16),gold=vec3(.98,.74,.30),spruce=vec3(.14,.17,.14);
  vec3 leaf=mix(crim,amber,smoothstep(.40,.56,s+.16*(h-.5)));leaf=mix(leaf,gold,smoothstep(.60,.74,s+.12*(h2-.5)));
  float sp=smoothstep(.66,.74,fbm3(P*vec2(30.,9.)+5.))*.55;leaf=mix(leaf,spruce,sp*step(.3,h));
  vec3 shade=mix(vec3(.26,.11,.11),vec3(.32,.17,.10),smoothstep(.4,.6,s));shade=mix(shade,vec3(.10,.11,.10),sp);
  shade=mix(shade,shade*vec3(.86,.92,1.14),.55*smoothstep(.45,.75,fbm3(P*vec2(6.,8.)+11.)));   // soft cool variation in the shade
  float e=.25/cf;float sunSide=clamp(.5+(canopy(cx+e,cf,rr*3.7+1.)-canopy(cx-e,cf,rr*3.7+1.))*2.2,0.,1.); // the crown's shoulder that faces the low sun
  float tex=fbm3(vec2(P.x*170.,uv.y*210.));
  vec3 c=mix(shade,leaf*.66,.48+.26*(h-.5)+.12*(tex-.5));
  c*=1.-.14*(1.-exp(-rd/.010));
  c=mix(c,leaf*1.06+vec3(.06,.03,0.),exp(-rd/.0042)*(.25+.55*sunSide)*(.5+.5*h2)*.62);
  c*=mix(1.,.80,smoothstep(.0,.16,dep));
  c+=vec3(1.,.62,.28)*exp(-dep/.005)*.4;
  c=mix(c,hazeAt(uv)*.85,.34*exp(-dep/.04)+.05);
  return vec4(c+dth(),cov);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5) return ranges(uv,P);
  if(variant<1.5) return mist(uv,P);
  return hills(uv,P);}

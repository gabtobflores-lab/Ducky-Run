/* 1.3 Inferno, painted as anime background art: a great asymmetric volcano whose whole lit face glows in its own fire, standing over a sea of
   cloud at night. Rendered once on the phone, in three layers, each painted the way a background artist works: a posterised underpainting,
   then flat-coloured brush strokes laid coarse to fine along the forms (each stroke takes one colour, picked where it starts), then crisp
   accents (molten cracks, rims).
   variant 0: the volcano: its lit face fiery orange to molten yellow, dark rock strokes clustered along the ridge, the far face in charcoal
              shadow, molten cracks running down from the crater, its foot lost in salmon mist
   variant 1: dark mountains standing out of the cloud on either side, rimmed by the eruption's light
   variant 2: the sea of cloud below: cel-shaded billows, salmon where the eruption lights them, charcoal-violet and calm where the balls play */
const float XS=.025,YS=.255;                                      /* the crater, in height units from the screen's middle (X=(uv.x-.5)*asp, Y=uv.y) */
float sat(float x){return clamp(x,0.,1.);}
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float volSky(float X){                                             /* the volcano's skyline: a long, even left flank; the right one steep, broken by a shoulder */
  float d=X-XS,y;
  if(d<0.){float e=-d;y=e<.012?pl(e,vec2(0.,.004),vec2(.012,-.002)):e<.05?pl(e,vec2(.012,-.002),vec2(.05,.068)):e<.1?pl(e,vec2(.05,.068),vec2(.1,.122)):e<.18?pl(e,vec2(.1,.122),vec2(.18,.198)):e<.28?pl(e,vec2(.18,.198),vec2(.28,.285)):pl(e,vec2(.28,.285),vec2(.4,.38));}
  else{y=d<.011?pl(d,vec2(0.,.004),vec2(.011,-.003)):d<.045?pl(d,vec2(.011,-.003),vec2(.045,.08)):d<.07?pl(d,vec2(.045,.08),vec2(.07,.1)):d<.095?pl(d,vec2(.07,.1),vec2(.095,.11)):d<.14?pl(d,vec2(.095,.11),vec2(.14,.158)):d<.2?pl(d,vec2(.14,.158),vec2(.2,.212)):pl(d,vec2(.2,.212),vec2(.3,.29));}
  y+=.0045*(vn(vec2(X*70.,1.))-.5)+.0025*(vn(vec2(X*190.,3.))-.5);      // a broken, rocky edge
  y+=.006*smoothstep(.03,.06,d)*(ridge(vec2(X*38.,5.),2)-.5);              // jagged outcrops down the right
  return YS+y;}
vec3 palV(float L,float cl){                                                /* the volcano's ramp: near-black maroon, volcanic red #A71918, fiery orange #FF4A16, molten yellow #FFD45A, white heat */
  L=clamp(L,0.,1.2);
  vec3 c=mix(vec3(.055,.035,.06),vec3(.17,.05,.075),smoothstep(0.,.14,L));
  c=mix(c,vec3(.38,.06,.075),smoothstep(.1,.26,L));
  c=mix(c,vec3(.655,.098,.094),smoothstep(.24,.4,L));
  c=mix(c,vec3(.9,.19,.08),smoothstep(.38,.53,L));
  c=mix(c,vec3(1.,.29,.086),smoothstep(.5,.63,L));
  c=mix(c,vec3(1.,.43,.12),smoothstep(.62,.75,L));
  c=mix(c,vec3(1.,.6,.19),smoothstep(.73,.86,L));
  c=mix(c,vec3(1.,.83,.353),smoothstep(.85,.98,L));
  c=mix(c,vec3(1.,.97,.82),smoothstep(.98,1.12,L));
  return mix(c,mix(vec3(.075,.066,.1),vec3(.2,.15,.22),smoothstep(0.,.3,L))+vec3(.35,.04,.02)*smoothstep(.25,.5,L),cl*(1.-smoothstep(.35,.55,L)));}   // in the far face's shadow: charcoal-violet
float postz(float L,float n){float q=L*n;return (floor(q)+smoothstep(.3,.7,fract(q)))/n;}   /* posterised value bands with soft, hand-like transitions */
float thR(float r){return .35+.06*sin(r*17.+1.)+.05*(vn(vec2(r*11.,2.))-.5);}   /* the ridge's angle from the crater (0 = straight down): it wanders */
vec2 volB(vec2 Q){                                                 /* the light value of the volcano's surface at Q (x), and how cool its shadow is (y): what every stroke is mixed from */
  vec2 d=Q-vec2(XS,YS);float r=length(d)+1e-4,th=atan(d.x,max(d.y,.002));
  float s=th-thR(r);                                               // < 0 on the lit face
  float sh=smoothstep(-.02,.03,s+.06*(vn(vec2(r*36.,th*8.))-.5));    // the far face, split from the lit one along a crisp, jagged ridge
  /* the lit face, laid out as a painter blocks it in: molten yellow high on the left flank and round the crater, fiery orange across the
     middle, a dark rib of rock running down from the ridge across the face, red-orange toward the foot */
  float e1=.14*(fbm3(vec2(th*5.,r*4.)+1.)-.5),e2=.1*(vn(vec2(th*14.,r*12.))-.5);  // edges broken like brushwork
  float face=.66-.06*smoothstep(.12,.34,d.y)+.12*exp(-r/.03)+.05*exp(-r/.08);
  face+=.24*smoothstep(-.22,-.42,s+e1)*smoothstep(.2,.06,d.y+e2*.5)*smoothstep(.0,.04,d.y);   // high on the left flank: molten yellow streaks
  face+=.12*smoothstep(-.02,-.1,s+e1)*smoothstep(.2,.04,d.y);           // and a bright streak beside the ridge
  float rib=exp(-pow((s+.22+.55*(d.y-.16)+e1*.8)/.07,2.))*smoothstep(.08,.16,d.y)*smoothstep(.36,.22,d.y);
  face-=.2*rib;                                                      // the dark rib
  float rv=fbm3(vec2(th*6.,r*4.5)+vec2(.3,1.7));face+=(rv-.5)*.28;    // broad bands along the fall lines
  /* lava: molten channels pouring from the crater down the lit face, fading as they cool */
  float lv=0.;
  for(int i=0;i<3;i++){float fi=float(i);float c=thR(r)-.07-.27*fi+.04*sin(r*(9.+3.*fi)+fi*2.)+.03*(vn(vec2(r*14.,fi*5.))-.5)-.1*fi*r;
    float lat=(th-c)*r,w=.002+.016*r*(1.-.3*fi);float run=smoothstep(.28-.07*fi,.06,r)*smoothstep(.0,.02,r);
    lv=max(lv,exp(-lat*lat/(w*w))*run*(1.-.25*fi));}
  face=min(face,.92)+lv*.26;
  /* dark rock: crusted outcrops in clusters, thickest along the ridge, in the rib, and round the lower face */
  float rk=fbm3(vec2(th*5.,r*3.6)+vec2(5.1,2.3))+.3*smoothstep(-.1,-.01,s)*smoothstep(.03,.1,d.y)+.12*smoothstep(.14,.3,d.y)+.25*rib-.4*lv-.2*exp(-r/.04)-.15*smoothstep(-.15,-.35,s)*smoothstep(.2,.1,d.y);
  float rock=smoothstep(.66,.72,rk+e2);
  face=mix(face,.06+.26*fbm3(Q*24.),rock*.92);
  /* the far face: charcoal-violet in its own shadow up high, maroon lower down, a few rock faces still catching red light */
  float fv=fbm3(vec2(th*8.,r*6.)+9.);
  float far=.05+.2*fv+.08*exp(-r/.04)+.3*smoothstep(.12,.28,d.y)*smoothstep(.5,.72,fv+.2*smoothstep(.15,.3,d.y));
  float cool=sh*(1.-.6*smoothstep(.1,.26,d.y));
  return vec2(mix(face,far,sh),cool);}
float SH;
float PRI;
vec4 strokesV(vec2 Q,float k,float hl,float hw,float dens,float jit,float sd){   /* one layer of brush strokes in log-polar space round the crater, so they run down the fall lines and
                                                                   grow with the slope: fine near the summit, broad and sweeping toward the foot. Each stroke is a tapered dab of one flat colour */
  vec2 d=Q-vec2(XS,YS-.02);float r=length(d);float th0=atan(d.x,d.y);vec2 g=vec2(th0*k,log(r+.03)*k*.5);   /* (cells twice as long down the slope as across it) */vec2 id=floor(g);float bp=-1.;vec4 res=vec4(0.);
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 c=id+vec2(float(i),float(j));
    float h0=hs(c+sd);if(h0>dens)continue;
    float h1=hs(c+sd+1.7),h2=hs(c+sd+4.3),h3=hs(c+sd+8.1),h4=hs(c+sd+2.9);
    vec2 cg=c+vec2(h1,h2);float an=(cg.x/k<thR(.15)?-.32:.12)+(h3-.5)*.45;vec2 fd=vec2(sin(an),cos(an));   /* (on the lit face swept down and to the left, as the painter's arm moves) */
    vec2 dd=g-cg;float a=dot(dd,fd),b=dot(dd,vec2(-fd.y,fd.x));
    float L=hl*(.55+.5*h4),Wd=hw*(.6+.7*h3);
    float ta=clamp(a,-L,L),tp=1.-.6*pow(abs(ta)/L,2.5)-.2*(ta/L);  // tapered, heavier where the brush landed
    float dist=length(vec2(a-ta,b))/(Wd*max(tp,.15));
    dist+=.35*(vn(vec2(a*7.,b*14.)+c*3.1)-.5);                      // a dry, ragged edge
    float cov=smoothstep(1.,.82,dist);
    if(cov>0.){float pr=hs(c+sd+5.5);if(pr>bp){bp=pr;float rc=exp(cg.y/(k*.5))-.03,tc=cg.x/k;vec2 ctr=vec2(XS,YS-.02)+rc*vec2(sin(tc),cos(tc));
      vec2 B=volB(ctr);B.x+=(h0/dens-.5)*jit;if(hs(c+sd+11.3)>.88)B.x-=.32;else if(hs(c+sd+12.7)>.86)B.x+=.14;   // now and then a dark stroke of rock, or a hot one
      vec3 col=palV(postz(B.x,9.),B.y);col*=1.+.07*(vn(vec2(a*3.,b*30.)+c)-.5);   // bristle streaks along the stroke
      res=vec4(col,cov);}}}
  return res;}
vec4 volcano(vec2 uv,vec2 P){
  float X=(uv.x-.5)*asp,Y=uv.y;vec2 Q=vec2(X,Y);
  float sk=volSky(X);if(Y<sk-.004)return vec4(0.);
  vec2 d=Q-vec2(XS,YS);float r=length(d),th=atan(d.x,max(d.y,.002));
  /* the underpainting: the value field in soft posterised bands */
  vec2 B=volB(Q);vec3 col=palV(postz(B.x,7.),B.y);
  /* strokes, coarse to fine */
  vec4 s1=strokesV(Q,3.5,.95,.24,.92,.2,1.);col=mix(col,s1.rgb,s1.a);
  vec4 s2=strokesV(Q,7.,.95,.2,.72,.18,7.);col=mix(col,s2.rgb,s2.a);
  vec4 s3=strokesV(Q,15.,.95,.18,.38,.22,13.);col=mix(col,s3.rgb,s3.a);
  /* molten cracks: thin zigzag lines of white-gold running down from the crater along the ridge's lit side, and their branches */
  float cr=0.;
  for(int i=0;i<4;i++){float fi=float(i);float r0=i==0?.008:.05+.045*fi,r1=i==0?.27:r0+.06+.03*fi;if(r<r0-.01||r>r1+.01)continue;
    float base=i==0?thR(r)-.035:thR(r0)-.06-.05*fi+(r-r0)*(fi-1.5)*.5;
    float u=r*24.+fi*3.7,n=floor(u),f=fract(u);float off=mix(hs(vec2(n,fi))-.5,hs(vec2(n+1.,fi))-.5,f)*.012+.004*(vn(vec2(r*90.,fi*7.))-.5);   // a crack's kinked path
    float dl=abs((th-base)*r-off);float w=.0013*(1.-.5*sat((r-r0)/(r1-r0)));
    float k=smoothstep(r0-.005,r0+.01,r)*smoothstep(r1+.01,r1-.04,r);
    cr=max(cr,(smoothstep(w*1.7,w*.5,dl)+.3*exp(-dl/.004))*k);}
  col=mix(col,vec3(1.,.88,.5),sat(cr));col+=vec3(.5,.2,.03)*sat(cr-1.)*.0;
  /* the crater: a lip of white heat, and its glow over the summit's rock */
  col+=vec3(1.,.55,.18)*exp(-r/.022)*.55;
  col=mix(col,vec3(1.,.93,.7),smoothstep(.006,.0,abs(Y-sk-.003))*exp(-abs(X-XS)/.012));
  /* the foot lost in salmon mist, which the sea of cloud below then covers */
  float mist=smoothstep(.62,.74,Y)*(.55+.45*fbm3(vec2(X*9.,Y*22.)));
  col=mix(col,mix(vec3(.94,.45,.36),vec3(.62,.3,.38),smoothstep(-.05,-.22,X)+smoothstep(.1,.24,X)),mist*.8);
  /* smoke drifting across the lower flanks, lit salmon by the fire beneath: soft, wind-stretched veils, as the painters lay them in */
  { float w=fbm(vec2(X*5.5+fbm3(vec2(X*3.,Y*9.))*.6,Y*16.));float band=exp(-pow((Y-.555-.04*sin(X*7.+1.))/.045,2.))*smoothstep(.2,-.1,X);
    float v=smoothstep(.5,.75,w)*band;col=mix(col,mix(vec3(.97,.52,.42),vec3(1.,.72,.56),smoothstep(.65,.85,w)),v*.75); }
  float a=smoothstep(sk-.0015,sk+.0015,Y);
  return vec4(col,a);}
/* ---- the dark mountains either side, standing in front of the sea of cloud, their feet lost in its mist ---- */
float mtnH(float X,float px0,float py0,float sl,float sr,float sd){  /* a rocky peak's skyline: steep, faceted, with notches and outcrops */
  float d=X-px0;float y=py0+(d<0.?-d*sl:d*sr);
  y+=.03*(ridge(vec2(X*9.+sd,sd),3)-.5)+.008*(vn(vec2(X*60.,sd))-.5)+.003*(vn(vec2(X*200.,sd))-.5);   // notches, outcrops, broken rock
  y-=.035*exp(-pow((d-(d<0.?-.075:.07))/.022,2.));                   // a lesser summit on its shoulder
  return y;}
vec4 mountains(vec2 uv,vec2 P){float X=(uv.x-.5)*asp,Y=uv.y;vec4 o=vec4(0.);
  for(int i=0;i<2;i++){float fi=float(i);
    float px0=i==0?-.2:.215,py0=i==0?.53:.495,sl=i==0?.5:1.4,sr=i==0?1.1:.5;
    float sk=mtnH(X,px0,py0,sl,sr,fi*7.3);if(Y<sk-.003)continue;
    float d=X-px0,dd=Y-sk;float tv=i==0?1.:-1.;                       // which way the volcano lies
    /* faceted planes: a ridge line running down from the summit splits the face toward the fire from the far one; gullies cut across */
    float rl=px0+(Y-py0)*(.35*tv+.25*(fbm3(vec2(Y*9.,fi))-.5));
    float faceT=smoothstep(-.002,.002,(X-rl)*tv);
    float gq=(X-px0)*30.+(Y-py0)*18.*tv;float g=fbm3(vec2(gq,Y*6.+fi*3.));
    float lt=faceT*(.45+.55*smoothstep(.45,.55,g))+(1.-faceT)*.35*smoothstep(.52,.6,g);
    vec3 c=mix(vec3(.05,.045,.065),vec3(.3,.08,.08),lt);              // charcoal; maroon where the fire reaches
    c=mix(c,vec3(.55,.14,.08),faceT*smoothstep(.62,.7,g)*exp(-dd/.04)*.8);   // rock faces catching red light high up
    c*=1.+.12*(vn(vec2(gq*3.,Y*120.))-.5);                            // dry-brush streaks down the slope
    c+=mix(vec3(.18,.15,.26),vec3(1.,.4,.15),faceT)*exp(-dd/.0022)*.55;   // the rim: fire-lit toward the volcano, cool on the far side
    float mist=smoothstep(.59,.67,Y+.02*(fbm3(vec2(X*8.,Y*12.))-.5));   // the feet lost in the cloud's mist (the sea of cloud covers them)
    c=mix(c,mix(vec3(.16,.13,.2),vec3(.45,.2,.25),exp(-abs(X-XS)/.12)),mist*.6);
    o=over(o,vec4(c,smoothstep(sk-.0012,sk+.0012,Y)));}
  return o;}
/* ---- the sea of cloud ---- */
float bump(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v);}
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float rowSD(vec2 p,float fj,float base,float s1,float A){            /* a row of cumulus as a signed distance (< 0 inside): big round heaps, smaller billows on their crowns, the bank's body below */
  float d=base+A*.35-p.y;                                             // the body
  float s2=s1*.42;
  for(int k=-2;k<=2;k++){float id=floor(p.x/s1)+float(k);vec3 h=vec3(hs(vec2(id,fj)),hs(vec2(id,fj+3.)),hs(vec2(id,fj+5.)));
    float r=s1*(.5+.4*h.y);vec2 c=vec2((id+.5+(h.x-.5)*.7)*s1,base-A*(.25+.75*h.z)+r*.55);
    d=smin(d,length((p-c)*vec2(1.,1.15))-r,r*.35);}
  for(int k=-2;k<=2;k++){float id=floor(p.x/s2)+float(k);vec3 h=vec3(hs(vec2(id,fj+7.)),hs(vec2(id,fj+9.)),hs(vec2(id,fj+2.)));
    float r=s2*(.45+.4*h.y);float bx=(id+.5+(h.x-.5)*.6)*s2;
    float hb=0.;for(int q=-1;q<=1;q++){float jd=floor(bx/s1)+float(q);vec3 g=vec3(hs(vec2(jd,fj)),hs(vec2(jd,fj+3.)),hs(vec2(jd,fj+5.)));float rr=s1*(.5+.4*g.y);float cx=(jd+.5+(g.x-.5)*.7)*s1;hb=max(hb,(A*(.25+.75*g.z)+rr*.4)*bump((bx-cx)/(rr*1.1)));}
    vec2 c=vec2(bx,base-hb-r*(.1+.5*h.z)+r*.5);
    d=smin(d,length((p-c)*vec2(1.,1.1))-r,r*.3);}
  return d;}
vec4 dabC(vec4 o,vec2 p,vec2 c,float r,float sd,float heat,float dep){   /* one billow of the sea of cloud, shaded as a sphere and laid over what is behind it */
  vec2 v=(p-c)*vec2(.82,1.15);float l=length(v);if(l>r*1.1)return o;
  float an=atan(v.y,v.x);float nb=6.+floor(4.*hs(vec2(sd,1.)));
  float re=r*(.94+.07*abs(sin(an*nb*.5+sd*3.))+.012*(vn(vec2(an*9.,sd))-.5));   // a cumulus outline: round bumps, sharp creases between them
  re*=1.-.3*smoothstep(.1,.9,v.y/r);                                 // flatter beneath
  if(l>re)return o;
  vec2 n2=v/re;float n2l=length(n2);vec3 n=vec3(n2,sqrt(max(0.,1.-n2l*n2l)));
  n.xy+=.16*vec2(vn(p*55.+sd)-.5,vn(p*55.+sd+7.)-.5);n=normalize(n);   // smaller billows within
  vec3 Lf=normalize(vec3(clamp((XS-c.x)*2.5,-1.,1.)*.6,-.85,.45)),Ls=normalize(vec3(-.25,-1.,.9));    // the fire beyond, above; the night sky, from above and in front
  float bn=.2*(vn(n2*vec2(2.2,3.2)+sd*3.)-.5)+.1*(vn(p*vec2(110.,38.)+sd)-.5);   // brush strokes following the billow
  float lf=dot(n,Lf)+bn,ls=dot(n,Ls)+bn;
  ls=(floor(ls*3.)+smoothstep(.3,.7,fract(ls*3.)))/3.;lf=(floor(lf*3.)+smoothstep(.3,.7,fract(lf*3.)))/3.;   // laid in as value bands, as paint is
  float a=smoothstep(re,re-mix(.009,.0018,sat(max(ls,lf*heat*2.)+.2)),l);   // crisp on the lit side, a lost, soft edge in the shadow
  vec3 cc=vec3(.085,.07,.11);                                       // the shadow: charcoal-violet
  cc=mix(cc,vec3(.18,.15,.235),smoothstep(-.1,.45,ls));               // soft half-light
  cc=mix(cc,vec3(.33,.3,.42),smoothstep(.62,.92,ls)*.8);             // lavender-grey crowns
  cc=mix(cc,mix(vec3(.36,.17,.22),vec3(.97,.55,.45),heat),smoothstep(.3,.65,lf)*smoothstep(.04,.3,heat));   // salmon on the faces toward the fire
  float rim=pow(sat(n2l),3.)*sat(dot(normalize(n2+1e-4),normalize(Lf.xy)));   // light glowing through the thin edges facing the fire
  cc+=mix(vec3(.2,.17,.27),vec3(1.,.62,.46),heat)*rim*.45;
  cc*=1.-.18*smoothstep(.8,1.,n2l)*(1.-smoothstep(.2,.6,max(lf,ls)));   // a soft shadow where each lobe turns away
  cc*=1.+.05*(vn(vec2(p.x*30.+p.y*40.,p.y*90.))-.5);                 // brush grain
  cc=mix(cc,mix(vec3(.17,.13,.22),vec3(.6,.3,.33),heat),dep*dep*.35);  // the far rows in the warm haze
  return vec4(mix(o.rgb,cc,a),max(o.a,a));}
vec4 cloudSea(vec2 uv,vec2 P){float X=(uv.x-.5)*asp,Y=uv.y;
  vec4 o=vec4(0.);
  for(int j=0;j<7;j++){float fj=float(j);float dep=1.-fj/6.;            // far rows first, the near ones painted over them (dep 1 = far)
    float base=.65+pow(fj/6.,1.35)*.41;float s=mix(.12,.032,dep);       // the row's base line, and the spacing of its billows
    if(Y<base-s*1.6)continue;
    float heat=exp(-abs(X-XS)*mix(2.5,3.5,dep))*pow(dep,1.6);           // the eruption's light: strongest on the far rows round the volcano, gone from the near ones
    float x=X+fj*.37,id0=floor(x/s);
    /* the row's body beneath its crowns: in shadow */
    { float b=smoothstep(base-.002,base+.002,Y);vec3 bc=mix(vec3(.075,.062,.1),vec3(.2,.1,.15),heat);bc=mix(bc,mix(vec3(.17,.13,.22),vec3(.6,.3,.33),heat),dep*dep*.35);
      bc=mix(bc,bc*.7,smoothstep(base,base+s*1.5,Y));o=vec4(mix(o.rgb,bc,b),max(o.a,b)); }
    for(int k=-2;k<=2;k++){float id=id0+float(k);
      for(int l=0;l<2;l++){float fl=float(l);float h1=hs(vec2(id,fj*3.+fl)),h2=hs(vec2(id+7.,fj+fl*5.)),h3=hs(vec2(id+3.,fj*2.+fl));
        float r=s*(fl<.5?.62+.5*h1:.45+.3*h1);float cx=(id+.5+(h2-.5)*.9+fl*.5)*s;float cy=base-r*(fl<.5?.2+.4*h3:-.1+.25*h3);
        o=dabC(o,vec2(x,Y),vec2(cx,cy),r,id*1.7+fl*9.+fj,heat,dep);}}}
  o.rgb*=mix(.62,1.,smoothstep(.95,.66,Y));                          // darker toward the viewer, so the light stays on the volcano
  { float calm=smoothstep(.68,.74,Y)*smoothstep(.92,.86,Y);o.rgb=mix(o.rgb,o.rgb*.85,calm*.4); }   // where the balls play: calmer, darker
  { float gl=exp(-pow((X-XS)/.2,2.))*exp(-pow((Y-.645)/.035,2.));o.rgb+=vec3(.5,.18,.12)*gl*.35*o.a; }   // the eruption's glow pooling on the cloud at the volcano's foot
  return o;}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5)return volcano(uv,P);
  if(variant<1.5)return mountains(uv,P);
  return cloudSea(uv,P);}

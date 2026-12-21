/* 1.3 Inferno's live sky, painted as anime background art: a charcoal-violet night, cumulus masses built from round billows and shaded as
   domes (lavender-grey where they face the sky, salmon where they face the fire, charcoal-violet in their shadow), and the eruption itself:
   a cream-yellow burst of billows boiling up out of the crater, each rising, swelling and melting into a great salmon-pink head, with dark
   ash smoke trailing in front of it. No aurora: the fire is the only light.
   bk: 1 while the scenery layers are drawn (the sky then leaves its own plain cone out). cam.x: the parallax, so the burst stays on the
   crater as the cone layer shifts. Cost: a few dozen circle distances and about ten value noises a pixel. */
uniform vec2 sp,ev;uniform float bk;
const float XS=.025,YS=.285;                                       /* the crater, as the scenery has it (X from the screen's middle, in height units) */
float sat1(float x){return clamp(x,0.,1.);}
float pl(float v,vec2 a,vec2 b){return mix(a.y,b.y,clamp((v-a.x)/(b.x-a.x),0.,1.));}
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float hh(float n){return fract(sin(n*91.3458)*47453.5453);}
float volSkyS(float X){float d=X-XS,e=-d;                           /* the volcano's skyline, coarsely (for the plain cone shown until the painted one is ready) */
  return YS+(d<0.?(e<.05?pl(e,vec2(0.,0.),vec2(.05,.068)):e<.1?pl(e,vec2(.05,.068),vec2(.1,.122)):e<.18?pl(e,vec2(.1,.122),vec2(.18,.198)):pl(e,vec2(.18,.198),vec2(.4,.38)))
    :(d<.045?pl(d,vec2(0.,0.),vec2(.045,.08)):d<.095?pl(d,vec2(.045,.08),vec2(.095,.11)):d<.14?pl(d,vec2(.095,.11),vec2(.14,.158)):pl(d,vec2(.14,.158),vec2(.3,.29))));}
/* ---- billows: each a round lobe shaded as a sphere, laid back to front like a painter's dabs, so the front lobes overlap the back ones
   with a clean outline and the light rounds over every one ---- */
vec3 COL;float AL;                                                  /* the colour being painted, and the alpha of the last dab */
vec2 E;                                                             /* where the eruption's light comes from */
void dab(vec2 p,vec2 c,float r,float sd,float dk,float warm){       /* one billow of a sky cloud */
  vec2 v=(p-c)*vec2(1.,1.08);float l=length(v);if(l>r*1.08)return;
  float an=atan(v.y,v.x);float re=r*(1.+.025*sin(an*7.+sd*7.)+.015*sin(an*15.+sd*3.));   // never a perfect circle
  re*=1.-.25*smoothstep(.2,.9,v.y/r);                                // flatter beneath
  float a=smoothstep(re,re-.0025,l);if(a<=0.)return;
  vec2 n2=v/re;vec3 n=vec3(n2,sqrt(max(0.,1.-dot(n2,n2))));
  vec2 tl=normalize(E-c);vec3 Lf=normalize(vec3(tl,.55)),Ls=normalize(vec3(-.3,-1.,.65));   // the fire's light; the night sky's, from above (y down)
  float near=exp(-length(c-E)/.13)*warm;
  float lf=dot(n,Lf)+.12*(vn(p*vec2(55.,30.)+sd)-.5),ls=dot(n,Ls)+.12*(vn(p*vec2(40.,25.)+sd+5.)-.5);
  vec3 cc=vec3(.11,.1,.15)*dk;                                    // the shadow: charcoal-violet
  cc=mix(cc,vec3(.22,.2,.29)*dk,smoothstep(.05,.45,ls));            // soft half-light
  cc=mix(cc,vec3(.41,.38,.48)*dk,smoothstep(.55,.8,ls)*.85);         // lavender-grey tops
  cc=mix(cc,mix(vec3(.4,.21,.25),vec3(.96,.55,.47),near),smoothstep(.3,.6,lf)*smoothstep(.02,.25,near));   // salmon on the faces toward the fire
  cc=mix(cc,vec3(1.,.76,.62),smoothstep(.75,.95,lf)*smoothstep(.35,.7,near)*.5);   // and its brightest rims
  cc*=1.-.18*smoothstep(.8,1.,length(n2))*(1.-smoothstep(.3,.6,max(lf,ls)));   // a soft shadow round each lobe's edge, where it turns away
  COL=mix(COL,cc,a);}
void mass(vec2 p,vec2 a,vec2 b,float r0,float r1,float sd,float dk,float warm){   /* a cumulus bank from a to b: a row of big crowns over a row of lower, nearer billows */
  float rm=max(r0,r1);vec2 lo=min(a,b)-vec2(rm*1.3,rm*1.6),hi=max(a,b)+vec2(rm*1.3,rm*2.2);if(p.x<lo.x||p.y<lo.y||p.x>hi.x||p.y>hi.y)return;
  for(int i=0;i<16;i++){float fi=float(i);float row=fi<8.?0.:1.;float u=(mod(fi,8.)+.5*row+(hh(fi+sd)-.5)*.6)/7.5;
    float h1=hh(fi*1.3+sd),h2=hh(fi*1.7+sd+3.);
    float r=mix(r0,r1,u)*(row<.5?.75+.5*h1:.6+.35*h1);vec2 c=mix(a,b,u)+vec2(0.,row<.5?-(h2-.3)*r*.6:r*.9+h2*r*.3);
    dab(p,c,r,fi+sd,dk,warm);}}
/* ---- the burst: billows rising out of the crater ---- */
vec2 axisB(float h){return vec2(.008*h/.1+1.4*h*h+.004*sin(t*.3),h);}   /* the column's axis: leaning right with the wind as it climbs */
float radB(float h){return .018+.5*h+.6*h*h;}                         /* widening fast as it rises */
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float X=(uv.x-.5)*asp,Y=uv.y;vec2 pY=vec2(X,Y);
  vec2 C=vec2(XS-cam.x*.0105*asp,YS-.003);                           // the crater, tracking the cone layer's parallax
  vec2 q=vec2(X-C.x,C.y-Y);                                          // from the crater: x right, y up
  float fl=.92+.05*sin(t*1.1)+.03*sin(t*2.7+1.);                     // the fire breathing
  /* the night: charcoal at the top, smoky violet lower down, warmed round the eruption */
  vec3 col=mix(vec3(.06,.058,.08),vec3(.15,.13,.19),smoothstep(.05,.62,Y));
  col+=vec3(.4,.14,.13)*.5/(1.+pow(length((pY-E)*vec2(.8,1.))/.18,2.))*fl;
  E=C+vec2(.05,-.14);COL=col;
  /* the cloud masses, back to front */
  float dr=.008*sin(t*.04);
  mass(pY,vec2(-.36,.0),vec2(-.06,.13),.11,.06,13.,.5,.7);          // high on the left: a great dark mass, its edge toward the burst warmed
  mass(pY,vec2(.12+dr,.35),vec2(.36+dr,.33),.045,.07,4.,.95,1.);     // right, behind the cone's shoulder
  mass(pY,vec2(-.38-dr,.34),vec2(-.06-dr,.4),.09,.05,1.,1.,1.);      // left, behind the cone's flank, lavender-grey
  col=COL;
  /* the head: a great salmon-pink cloud spreading over the top, soft inside like airbrushed paint, its edge lumpy */
  { vec2 hp=(pY-vec2(C.x+.1,.025))/vec2(.26,.16);float hr=length(hp);
    float hn=fbm3(pY*7.+vec2(-t*.01,t*.004));
    float F=1.-hr+.25*(hn-.5)+.08*(vn(pY*30.+vec2(0.,t*.02))-.5);
    float g=sat1(1.-length((pY-vec2(C.x+.04,.17))/vec2(.24,.18)));    // the light of the burst below it
    vec3 hc=mix(vec3(.58,.25,.32),vec3(.95,.47,.41),smoothstep(.0,.5,g+.3*(hn-.45)));
    hc=mix(hc,vec3(1.,.62,.5),smoothstep(.45,.85,g+.15*(hn-.5))*.8);
    hc=mix(hc,vec3(.33,.17,.25),smoothstep(.3,.0,F)*.6*(1.-g));       // its rims dusky
    col=mix(col,hc*fl,smoothstep(0.,.05,F)); }
  /* the burst: billows born at the vent, rising and swelling as they boil up, the oldest at the back, melting into the head */
  if(q.y>-.02&&q.y<.32&&q.x>-.2&&q.x<.32){
    for(int i=0;i<14;i++){float fi=float(i);float k=t*.05+fi/14.;float ph=fract(k),cy=floor(k);   // oldest first
      float ord=fract(-t*.05-fi/14.);                                // (painting order: the eldest dab first)
      float hgt=.21*pow(ph,.8)+.006;float R=radB(hgt);
      float r=R*(.5+.3*hh(fi+cy*3.1));vec2 c=axisB(hgt)+vec2((hh(fi*3.3+cy)-.5)*R*1.,(hh(fi*5.7+cy)-.5)*R*.3);
      vec2 v=q-c;float l=length(v);if(l>r*1.1)continue;
      float an=atan(v.y,v.x);float re=r*(1.+.06*sin(an*6.+fi*3.+cy)+.03*sin(an*13.+fi));
      float a=smoothstep(re,re-.002,l);if(a<=0.)continue;
      vec2 n2=v/re;vec3 n=vec3(n2,sqrt(max(0.,1.-dot(n2,n2))));
      float li=dot(n,normalize(vec3(-.5,-.3,.75)))+.12*(vn(q*vec2(50.,40.)+fi*7.)-.5);   // lit from the fire beneath and the front
      float hf=sat1(hgt/.2);
      vec3 lit=mix(vec3(1.,.97,.84),vec3(1.,.86,.72),hf),mid=mix(vec3(1.,.85,.56),vec3(.99,.69,.56),hf),shd=mix(vec3(.97,.6,.36),vec3(.88,.46,.45),hf);
      vec3 bc=mix(shd,mid,smoothstep(.15,.28,li));bc=mix(bc,lit,smoothstep(.6,.7,li));
      bc*=1.-.18*smoothstep(.8,1.,length(n2))*(1.-smoothstep(.3,.6,li));
      bc=mix(bc,vec3(1.,.99,.93),exp(-hgt/.02)*.8);                    // white heat at the vent
      float fade=smoothstep(.97,.78,ph);                               // the eldest melting into the head
      bc=mix(vec3(.93,.5,.44),bc,smoothstep(0.,.8,fade));
      col=mix(col,bc*fl,a*smoothstep(0.,.25,fade)); }}
  /* dark ash smoke trailing to the right in front of the head: ragged charcoal shapes with tendrils, their edges reddened by the fire */
  { float dx=X-C.x;
    float sn=fbm3(vec2(X*5.-t*.01,Y*7.)),sr=vn(vec2(X*16.-t*.015,Y*5.));
    float band=1.-abs(Y-(.2-.1*sat1(dx-.05)+.015*sin(X*8.+t*.05)))/.05;
    float F=band+.8*(sn-.5)+.5*(sr-.5);
    F*=smoothstep(.08,.16,dx);
    float rim=smoothstep(.2,0.,F)*smoothstep(.27,.14,Y);
    vec3 dc=mix(vec3(.085,.07,.1),vec3(.15,.11,.15),sn);dc+=vec3(.6,.17,.1)*rim*.4;
    col=mix(col,dc,smoothstep(0.,.025,F)); }
  /* the crater's light in the air */
  { vec2 g=(pY-C)*vec2(1.,1.3);float r=length(g);col+=vec3(1.,.5,.15)*(.22/(1.+pow(r/.012,2.))+.05/(1.+pow(r/.06,2.)))*fl; }
  if(bk<.5){float sk=volSkyS(X);if(Y>sk){col=mix(vec3(.85,.22,.08),vec3(.4,.07,.08),smoothstep(sk,sk+.3,Y));col=mix(col,vec3(.3,.18,.25),smoothstep(.58,.68,Y));}}   /* a plain cone until the painted one is ready */
  gl_FragColor=vec4(col+dith(),1.);}

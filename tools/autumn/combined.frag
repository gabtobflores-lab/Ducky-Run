precision highp float;uniform vec2 res;uniform float t;
// shared helpers. uv: 0..1, y DOWN (0 top). P = vec2(uv.x*asp, uv.y). t = seconds.
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
vec4 over(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
const vec2 SUN=vec2(.62,.42);   // uv of the low warm sun, glowing through the trees
const float HORIZON=.58;        // uv.y where the far valley meets the hills

// ---- SKY: late-afternoon anime sky. Luminous gradient, low gold sun with bloom + soft rays,
// painted cumulus built from flat overlapping lobes (painted terminators, lit rims; no 3D shading),
// cirrus wisps & horizontal flecks. ~1 fbm + 1 fbm3 per pixel.
vec3 skyGrad(vec2 uv,vec2 P,vec2 S){
  float y=uv.y;
  vec3 top=vec3(.13,.33,.70), mid=vec3(.33,.58,.88), low=vec3(.78,.83,.88);
  vec3 c=mix(top,mid,smoothstep(.0,.34,y));
  c=mix(c,low,smoothstep(.22,.56,y));
  float d=length((P-S)*vec2(.8,1.2));
  c=mix(c,vec3(1.,.87,.64),exp(-d*4.2)*.85*smoothstep(.05,.40,y)); // warm air around the low sun
  c=mix(c,vec3(1.,.84,.66),smoothstep(.38,.70,y)*.55);           // peach haze toward the horizon
  return c;
}
// one cumulus lobe painted flat: soft-crisp billowed silhouette, light/shadow split along a painted
// terminator blended with the cloud's vertical value plan, glowing lining on the sun side.
vec4 lobe(vec2 q,vec2 c,float r,float e,vec2 L,vec2 Ls,float sunW,float vy,vec3 skyc){
  vec2 v=q-c;float d=length(v)-r+e*(.6+r);
  float a=1.-smoothstep(-.014,.004,d);
  if(a<=0.)return vec4(0.);
  vec2 n=v/r;
  // painted crescent: lit shape = the lobe shape nudged toward the light, shrinking on the lower tiers
  float k=length(v-L*r*(.30+.25*vy))-r*(1.02-.42*vy)+e*1.3;
  float lit=(1.-smoothstep(-.012,.03,k))*.88+(1.-smoothstep(-.25*r,.2*r,k))*.12;
  vec3 sh=mix(vec3(.66,.62,.84),vec3(.90,.70,.74),sunW*.8);       // lavender -> rose shadow
  sh=mix(sh,skyc,.18+.18*vy);
  sh=mix(sh,vec3(.98,.82,.74),.25*smoothstep(.5,1.,vy));        // warm bounce on the belly                                       // shadow takes sky colour
  vec3 li=mix(vec3(1.,.97,.93),vec3(1.,.90,.72),sunW);              // cream -> gold
  vec3 col=mix(sh,li,lit);
  float rim=smoothstep(-.07,-.006,d)*smoothstep(-.1,.7,dot(n,L))*(1.-.6*vy);
  col=mix(col,mix(vec3(1.,1.,.98),vec3(1.,.95,.80),sunW),rim*.45);
  float gl=smoothstep(-.09,-.005,d)*smoothstep(.25,.85,dot(n,Ls));   // warm sun-side lining on edges
  col=mix(col,vec3(1.,.86,.62),gl*(.35+.5*sunW));
  return vec4(col,a);
}
vec4 cumulus(vec2 p,vec2 o,float s,float sd,vec2 S,float e,vec3 skyc,float W,float H,float hz){
  vec2 q=(p-o)/s;                                  // cloud space; base at y=0, towers upward (y<0)
  if(abs(q.x)>W+.6||q.y<-H-.7||q.y>.3)return vec4(0.);
  vec2 L=normalize(vec2((S.x-o.x)*1.5,-1.));
  float sunW=exp(-length(S-o)*2.5);
  vec2 Ls=normalize(S-o);
  vec4 acc=vec4(0.);
  for(int i=0;i<3;i++){float fi=float(i);            // body masses that bind the towers together
    acc=over(acc,lobe(q,vec2((fi-1.)*W*.45,-.35*H*(1.-.3*abs(fi-1.))),W*.42*(1.-.2*abs(fi-1.)),e,L,Ls,sunW,.35,skyc));}
  for(int i=0;i<24;i++){float fi=float(i);
    float tier=fi/23.;                              // back/top -> front/bottom
    float x=(hs(vec2(sd,fi))*2.-1.)*W*(.6+.25*tier);
    float prof=max(1.-(x*x)/(W*W),0.);
    float yy=-H*prof*(1.-tier)*(.75+.25*hs(vec2(fi,sd+3.)))-.08;
    float r=(.15+.16*hs(vec2(sd+fi,7.)))*(.75+.5*prof)*(1.-.15*tier)*min(1.,.45+.5*H);
    float vy=tier*.8+.2*smoothstep(-.4,0.,yy);
    acc=over(acc,lobe(q,vec2(x,yy),r,e,L,Ls,sunW,vy,skyc));}
  acc.a*=1.-smoothstep(-.02,.10,q.y+e*.8);         // soft flat base
  acc.rgb=mix(acc.rgb,mix(skyc,vec3(.93,.95,1.),.6),hz);                 // atmospheric perspective for distant clouds
  return acc;
}
vec4 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  vec3 c=skyGrad(uv,P,S);
  // high cirrus: brushed horizontal veils
  float ci=fbm(vec2(P.x*2.4+t*.005,P.y*14.)+vec2(0.,P.x*2.5));
  float cm=smoothstep(.56,.80,ci)*smoothstep(.03,.10,uv.y)*(1.-smoothstep(.20,.38,uv.y));
  c=mix(c,vec3(.94,.95,1.),cm*.40);
  // low sunset streaks glowing gold near the sun (reuse the same brush field)
  float sd0=length((P-S)*vec2(.7,1.6));
  float lm=smoothstep(.58,.70,ci)*smoothstep(.30,.36,uv.y)*(1.-smoothstep(.40,.47,uv.y));
  c=mix(c,mix(vec3(.98,.80,.72),vec3(1.,.93,.70),exp(-sd0*4.)),lm*.45);
  // small horizontal cloud flecks
  vec2 g=vec2(P.x*8.+t*.010,P.y*30.);vec2 gi=floor(g),gf=fract(g)-.5;float hr=hs(gi);
  float fl=step(.86,hr)*smoothstep(.5,.15,length((gf-vec2((hs(gi+3.)-.5)*.5,0.))*vec2(1.,3.4)/(.35+.6*hs(gi+7.))));
  c=mix(c,vec3(.97,.97,1.),fl*.7*smoothstep(.05,.12,uv.y)*(1.-smoothstep(.20,.30,uv.y)));
  // cumulus with shared billow-edge noise (cauliflower sub-lobes)
  float e=(fbm3(P*44.+vec2(t*.03,0.))-.5)*.13;
  float span=asp+1.4,dr=t*.0035;
  vec4 cl=vec4(0.);
  cl=over(cl,cumulus(P,vec2(mod(.80+dr*.7,span)-.55,.075),.085,8.,S,e*.6,c,1.7,.55,.22)); // small far
  cl=over(cl,cumulus(P,vec2(mod(1.02+dr,span)-.55,.215),.16,4.,S,e,c,1.3,1.2,0.));   // right mass
  cl=over(cl,cumulus(P,vec2(mod(.50+dr,span)-.55,.30),.17,2.,S,e,c,1.25,1.5,0.));    // left mass
  // sun bloom + gentle god rays behind the clouds, slow shimmer
  vec2 dv=P-S;float d=length(dv);
  vec2 dn=dv/max(d,1e-4);                          // seamless angular coordinate
  float ry=vn(dn*4.+vec2(t*.05,0.))*.65+vn(dn*9.+vec2(3.,-t*.07))*.35;
  c+=vec3(1.,.88,.66)*smoothstep(.45,.85,ry)*exp(-d*2.2)*smoothstep(.02,.12,d)*.13;
  c=mix(c,cl.rgb,cl.a);
  // sun disc + bloom (bloom spills over cloud edges)
  c+=vec3(1.,.70,.35)*exp(-d*9.)*.22+vec3(1.,.88,.62)*exp(-d*30.)*.45;
  c=mix(c,vec3(1.,.99,.95),smoothstep(.026,.020,d));
  return vec4(c,1.);
}

// FAR layer: misty distant ranges, glowing valley haze, rolling autumn canopy masses receding in depth.
// Pure 2D painting: overlapping silhouettes, crowns built from rounded leaf clumps painted in flat tones
// (shadow / mid / lit) with soft edges, painted rim light, atmospheric perspective. No normals, no relief.
// Cost: 1 fbm + 1 fbm3 + a few vn per pixel; canopy rows are composited front-to-back with early exit.
float fN1(float x){return vn(vec2(x,3.7));}
// haze colour: peach air, warm cream-gold toward the sun, slightly cooler lavender at the far sides
vec3 fHaze(vec2 uv,float g){vec3 c=mix(vec3(.84,.77,.84),vec3(.99,.83,.71),smoothstep(.7,.1,abs(uv.x-SUN.x)));return mix(c,vec3(1.,.93,.78),g);}
// rolling undulation of a canopy row's crest
float fRoll(float x,float j){return sin(x*7.+j*2.1)*.6+sin(x*15.3+j*4.7)*.4;}
// one row of a continuous canopy mass. returns rgb + coverage. d: 0 far .. 1 near.
vec4 fRow(vec2 P,vec2 S,float t,float top,float r,float d,float sd,float sunX,float roll){
  float w=r*1.2,i0=floor(P.x/w),bz=-1.,bi=0.,cov=0.;vec2 bc=vec2(0.);float br=1.;
  for(int k=-1;k<=1;k++){
    float i=i0+float(k),h1=hs(vec2(i,sd)),h2=hs(vec2(sd,i+.37)),h3=hs(vec2(i*1.7,sd+4.1));
    float rr=r*(.75+.55*h1);
    float cx=(i+.5+(h2-.5)*.7)*w;
    vec2 c=vec2(cx+sin(t*.5+i*1.3)*.0008*d,top+roll*fRoll(cx,sd)+rr+(h3-.4)*r*1.1);
    vec2 q=P-c;float an=atan(q.y,q.x);
    float rs=rr*(.9+.07*abs(sin(an*3.+h1*6.28))+.05*abs(sin(an*7.+h2*6.28)));   // lumpy leaf-mass outline
    float e=.001+.0006*d;
    float m=1.-smoothstep(-e,e,length(q)-rs);
    float f=step(0.,q.y)*step(abs(P.x-(i+.5)*w),w*.5+.0005);                      // mass continues down
    cov=max(cov,max(m,f));
    if(m>.5&&c.y>bz){bz=c.y;bc=c;br=rr;bi=i;}
  }
  if(cov<=0.)return vec4(0.);
  float h=hs(vec2(bi*3.1,sd+9.)),h4=hs(vec2(bi,sd+2.2));
  // palette: crimson, vermilion, orange, amber-gold, an occasional muted ochre
  vec3 base=h<.2?vec3(.66,.14,.10):h<.42?vec3(.84,.30,.11):h<.68?vec3(.91,.47,.13):h<.9?vec3(.92,.63,.20):vec3(.74,.44,.18);
  vec3 shd=base*vec3(.36,.25,.40)+vec3(.07,.04,.12);
  if(bz<0.)return vec4(shd*.8,cov);                                             // understory between crowns
  vec2 q=(P-bc)/br;
  float lx=clamp((S.x-bc.x)*6.,-1.,1.);                                         // which side faces the sun
  // leaf clumps inside the crown: jittered sub-grid, front-most (lowest) clump wins
  vec2 off=vec2(h*5.,h4*7.);vec2 sg=q*1.9+off;vec2 g0=floor(sg-.5);float sz=-9.;vec2 so=vec2(0.,2.),oc=vec2(0.);float sgh=0.;
  for(int u=0;u<2;u++)for(int v=0;v<2;v++){
    vec2 gc=g0+vec2(float(u),float(v));float gh=hs(gc+sd*.1);
    vec2 o=gc+.5+(vec2(gh,hs(gc+3.7))-.5)*.4;float rad=.64+.16*gh;
    vec2 s=(sg-o)/rad;float an=atan(s.y,s.x);
    float rl=.92+.08*abs(sin(an*3.+gh*6.28));                                   // small leafy bumps
    if(length(s)<rl&&o.y>sz){sz=o.y;so=s;oc=o;sgh=gh;}
  }
  // value plan: each clump takes one flat tone from where it sits in the crown (top / sun side lit),
  // plus a lit cap on its top and a darker underside -> rounded leaf clusters
  vec2 oq=(oc-off)/1.9;
  float lev=clamp(-oq.y*1.7+oq.x*lx*.45+.35+(sgh-.5)*.5,0.,2.);
  if(sz<-8.)lev=-.6;                                                            // gaps between clumps: dark accents
  float cap=1.-smoothstep(.80,.90,length(so-vec2(lx*.22,-.62)));
  float und=smoothstep(.30,.50,so.y-so.x*lx*.25);
  lev+=cap*smoothstep(.3,1.3,lev)-und*.7;
  vec3 lt=mix(base,vec3(1.,.87,.56),.5)*1.06,hl=mix(base,vec3(1.,.95,.75),.75)*1.08;
  vec3 col=lev<0.?mix(shd*.75,shd,lev+1.):lev<1.?mix(shd,base,smoothstep(.2,.8,lev)):lev<2.?mix(base,lt,smoothstep(1.2,1.8,lev)):mix(lt,hl,smoothstep(2.2,2.8,lev)*.6);
  // painted backlit rim on crown tops near the sun's column
  float rim=smoothstep(.72,.9,length(q))*smoothstep(-.1,-.35,q.y)*sunX*(.5+.5*h4)*step(-.5,lev-1.);
  col=mix(col,vec3(1.,.90,.64),rim*.7);
  return vec4(col,cov);
}
vec4 farL(vec2 uv,float asp,float t){
  if(uv.y<.43)return vec4(0.);
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  float sunX=exp(-pow((uv.x-SUN.x)/.2,2.));                         // sun column
  float sunG=exp(-length((uv-SUN)*vec2(1.6,1.))*4.5);               // sun glow
  float cal=(1.-smoothstep(.14,.26,abs(uv.x-.5)))*(1.-smoothstep(.70,.80,uv.y));  // calm centre band
  float mistN=fbm(vec2(P.x*5.-t*.012,P.y*16.+t*.004));             // drifting mist texture
  // --- canopy masses, composited front-to-back (near row first), early exit once opaque
  vec3 C=vec3(0.);float A=0.,dep=0.;
  for(int jj=0;jj<8;jj++){
    int j=7-jj;float fj=float(j),d=fj/7.;
    float top=j==0?.576:j==1?.591:j==2?.609:j==3?.633:j==4?.664:j==5?.704:j==6?.755:.825;
    float r=j==0?.0045:j==1?.0065:j==2?.010:j==3?.015:j==4?.022:j==5?.032:j==6?.047:.066;
    float roll=j==0?.003:j==1?.006:j==2?.010:j==3?.014:j==4?.018:j==5?.020:j==6?.018:.012;
    if(P.y<top-roll-r*.8)continue;
    vec4 rw=fRow(P,S,t,top,r,d,fj*13.7+2.,sunX,roll);
    if(rw.a<=0.)continue;
    vec3 h0=fHaze(uv,sunG*(1.-d*.5));
    vec3 c=mix(rw.rgb,h0,mix(.70,.03,pow(d,.6)));
    // mist pooling in the hollows below some rows: the mass dissolves into haze
    float gap=j==1?.03:j==3?.05:j==5?.075:j==2?.03:j==4?.045:.06;
    float mstr=j==1||j==3||j==5?.85:.45;
    float mz=smoothstep(top+r*1.7,top+r*1.7+gap,P.y)*(.45+.55*mistN)*(1.-d*.4)*mstr;
    c=mix(c,h0,mz);
    c=mix(c,mix(c,h0,.42),cal*(.15+.2*d));                             // calm centre: lower contrast
    if(A<.01)dep=d;
    C+=(1.-A)*rw.a*c;A+=(1.-A)*rw.a;
    if(A>.995)break;
  }
  vec3 col=vec3(0.);float a=0.;
  if(A<.995){
    float vdip=exp(-pow((uv.x-.6)/.24,2.));                          // valley opens under the sun
    // --- far range (very pale, partly transparent into the sky)
    float yA=.50+.032*fN1(P.x*6.+1.)+.012*fN1(P.x*17.+4.)+.03*vdip-.05*smoothstep(.3,0.,uv.x)-.035*smoothstep(.78,1.,uv.x);
    float mA=1.-smoothstep(-.0012,.0012,yA-P.y);
    if(mA>0.){
      vec3 h0=fHaze(uv,sunG);
      vec3 c=mix(vec3(.62,.62,.82),h0,.45);
      c=mix(c,h0,smoothstep(yA,yA+.06,P.y)*.85);
      c=mix(c,vec3(1.,.93,.80),(1.-smoothstep(0.,.004,P.y-yA))*sunX*.6);   // sunlit ridge line
      col=c;a=mA*.8;
    }
    // --- second range, mauve, a touch more defined, mist pooling at its feet
    float yB=.545+.018*fN1(P.x*10.+5.)+.007*fN1(P.x*29.)+.012*vdip-.03*smoothstep(.3,0.,uv.x)-.02*smoothstep(.75,1.,uv.x);
    float mB=1.-smoothstep(-.0012,.0012,yB-P.y);
    if(mB>0.){
      vec3 h0=fHaze(uv,sunG);
      vec3 c=mix(vec3(.56,.46,.64),h0,.36);
      c=mix(c,h0,smoothstep(yB+.002,yB+.032,P.y)*(.6+.4*mistN));
      c=mix(c,vec3(1.,.90,.72),(1.-smoothstep(0.,.003,P.y-yB))*sunX*.7);
      col=mix(col,c,mB);a=max(a,mB);
    }
    // --- valley floor: glowing golden haze band
    float yV=HORIZON-.008;
    if(P.y>yV){
      vec3 c=mix(fHaze(uv,sunG),vec3(1.,.91,.72),.3+.45*sunX);
      float mV=smoothstep(yV,yV+.004,P.y);
      col=mix(col,c,mV);a=max(a,mV);
    }
  }
  // canopy over the background
  float Ao=A+a*(1.-A);
  if(Ao<=0.)return vec4(0.);
  col=(C+col*a*(1.-A))/Ao;a=Ao;
  if(A<.01)dep=0.;
  // --- drifting mist veils across the valley
  float mistN2=fbm3(vec2(P.x*9.+t*.02,P.y*26.));
  float veil=smoothstep(.5,.85,mistN2*.55+mistN*.6)*(1.-dep*.75)*smoothstep(.55,.6,P.y);
  col=mix(col,fHaze(uv,sunG),veil*.4);
  // --- light shafts fanning down from the sun, breathing slowly
  vec2 v=P-S;float ang=atan(v.x,v.y);
  float ray=smoothstep(.45,.85,vn(vec2(ang*7.,t*.05)))*.7+smoothstep(.55,.9,vn(vec2(ang*17.+3.,t*.08)))*.4;
  ray*=exp(-length(v)*2.4)*step(0.,v.y)*(.75+.25*sin(t*.4))*(1.-dep*.5);
  col=mix(col,vec3(1.,.91,.70),clamp(ray*.45+sunG*.2*(1.-dep*.8),0.,1.));
  return vec4(col,a);
}

// near.glsl - FOREGROUND: autumn trees framing the edges, leaf-carpeted ground, a few falling leaves.
// Pure 2D painting: flat tones, overlapped clumps, painted rim bands. No normals, no relief.
mat2 nRot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// one small leaf per cell (>0 inside); h = per-leaf hash
float nLeaf(vec2 g,float seed,out float h){
  vec2 i=floor(g),f=fract(g)-.5;h=hs(i+seed);
  vec2 o=(vec2(hs(i+seed+3.1),hs(i+seed+7.3))-.5)*.16;
  vec2 d=nRot(h*6.28)*(f-o);d.x+=d.y*d.y*1.2;           // slight curl so it reads as a leaf, not a dot
  return 1.-length(d*vec2(1.,2.1))*2.3;
}
float nSeg(vec2 p,vec2 a,vec2 b,float w0,float w1,float bend,out float hh){
  vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);hh=h;
  vec2 nn=normalize(vec2(-ba.y,ba.x));pa-=nn*sin(h*3.1416)*bend;
  return length(pa-ba*h)-mix(w0,w1,h);
}

// ---- canopy: one tier of painted leaf clumps hugging a top corner (m = mirrored coords: x from the edge)
vec4 nCanopy(vec2 m,vec2 L,float side,float tier,float px){
  float back=1.-tier;
  float N=mix(11.,18.,tier);
  vec2 R=mix(vec2(.26,.40),vec2(.20,.52),tier);
  float pw=mix(2.4,2.1,tier);
  float e=fbm3(m*11.+vec2(side*7.,tier*3.))-.5;               // big painterly irregularity of clump outlines
  float sc=mix(48.,58.,tier);
  float lh,lf=nLeaf(nRot(.5)*m*sc,side*13.+tier*5.,lh);
  float lh2,lf2=nLeaf(nRot(-.4)*m*sc*1.2+.5,side*5.+tier*9.,lh2);
  if(lf2>lf){lf=lf2;lh=lh2;}
  float lp=max(lf,0.);
  vec4 acc=vec4(0.);float dmin=9.;float face=0.;
  for(int k=0;k<18;k++){
    float fk=float(k);if(fk>=N)break;
    float h=hs(vec2(fk*1.37,side*3.1+tier*11.));float h2=hs(vec2(fk+.3,side+tier));
    float s=.10+.90*((fk+.5)/N+(h-.5)*.7/N);
    vec2 c=vec2(R.x*pow(s,pw),R.y*pow(1.-s,1.6)-.05);
    vec2 tg=normalize(vec2(R.x*pw*pow(max(s,.02),pw-1.),-R.y*1.6*pow(1.-s,.6)));
    c+=vec2(-tg.y,tg.x)*(h2-.5)*.09*smoothstep(.1,.35,s)-vec2(.025*(1.-smoothstep(.1,.3,s)),0.);                         // scatter across the band, not a single row
    float r=mix(mix(.040,.075,smoothstep(.0,.45,s)),.050,smoothstep(.6,1.,s))*(.65+.7*hs(vec2(fk,7.+side+tier*2.)));
    vec2 d=(m-c)/r;d.y*=1.18;float dl=length(d);
    if(dl>1.5)continue;
    float dd=dl+e*.45-lp*.16;
    if(dd<dmin){dmin=dd;face=dot(d/max(dl,.01),L);}
    float a=1.-smoothstep(1.-px/r,1.+px/r,dd);
    if(a<=0.)continue;
    float hv=hs(vec2(fk,3.3+side*5.+tier));
    vec2 Lk=nRot((hv-.5)*1.6)*normalize(L+vec2(0.,-.6*hv));
    float off=mix(.45,.8,h2);
    float lit=smoothstep(off+.64,off+.69,length(d+Lk*off)+e*.2+lp*.1)*step(.3,hv);  // sun-side crescent (flat band)
    float top=smoothstep(1.02,.96,length(d+vec2(-L.x*.2,.55))+e*.2)*(1.-lit); // cool sky-lit cap
    vec3 sh,md,cp;
    if(back>.5){
      sh=mix(vec3(.66,.22,.10),vec3(.78,.40,.12),hv);
      md=mix(vec3(.95,.50,.18),vec3(1.,.70,.28),hv);
      cp=sh*.85+vec3(.10,.08,.12);
    }else{
      sh=mix(vec3(.31,.07,.07),vec3(.40,.15,.07),hv);
      md=mix(vec3(.50,.11,.07),vec3(.60,.24,.08),hv);
      cp=sh*.9+vec3(.08,.04,.08);
    }
    float v=lf>0.?(lh>.75?1.:(lh<.22?-1.:0.)):0.;              // flat leaf-stamp variation inside each tone
    vec3 col=mix(sh,cp,top*.8)*(1.+.16*v);
    col=mix(col,md*(1.+.12*v),lit);
    acc=over(acc,vec4(col,a));
  }
  if(acc.a<=0.)return acc;
  // translucent glow + hot rim only where the whole mass meets the light (outer silhouette, sun side)
  float sf=smoothstep(.0,.5,face);
  float edge=smoothstep(.70,.80,dmin);
  vec3 gl=back>.5?vec3(1.,.88,.58):vec3(1.,.66,.24);
  vec3 rimC=back>.5?vec3(1.,.95,.75):vec3(1.,.84,.46);
  float gy=1.-smoothstep(.05,.6,abs(m.y-.3));                   // stronger toward the sun's height
  acc.rgb=mix(acc.rgb,gl,edge*sf*(.45+.3*gy)*(lf>-.6?1.:.5));
  acc.rgb=mix(acc.rgb,rimC,smoothstep(.88,.93,dmin)*sf*(.7+.3*gy)*(lf>-.2?1.:.25));
  // a few bright backlit leaves sprinkled in the lit fringe
  if(lf>.15&&lh>.8)acc.rgb=mix(acc.rgb,rimC,smoothstep(.45,.75,dmin)*sf*.8);
  // small gaps in the mass where light pours through, fringed with glowing leaves
  float hn=vn(m*vec2(16.,12.)+side*5.+tier*2.)+lp*.10;
  float holeK=smoothstep(.2,.45,m.x+.5*(.5-m.y))*tier;
  float fr=smoothstep(.64,.68,hn)*holeK;
  acc.rgb=mix(acc.rgb,gl,fr*.85);
  acc.a*=1.-smoothstep(.71,.73,hn)*holeK;
  return acc;
}

float nTcx(float y,float side){return .010+.014*sin(y*4.2+side*2.5)+(.92-y)*.03;}
vec4 nTrunk(vec2 m,float side,float y,float px){
  float cx=nTcx(y,side);
  float hw=mix(.019,.031,smoothstep(.1,.9,y))+.035*pow(smoothstep(.80,.97,y),2.);
  float dx=m.x-cx;
  float a=1.-smoothstep(hw-px,hw+px,abs(dx));
  a*=smoothstep(.10,.16,y);
  if(a<=0.)return vec4(0.);
  float u=(dx+hw)/(2.*hw);                                   // 0 outer .. 1 sun-facing edge
  float bark=vn(vec2(m.x*110.+side*9.,y*7.));
  float bk=smoothstep(.45,.6,bark);
  vec3 col=mix(vec3(.10,.06,.08),vec3(.17,.09,.08),bk);
  // warm half-tone band, then thin hot rim on the sun side, broken by bark
  float sunH=1.-smoothstep(.1,.45,abs(y-.5));
  float b2=vn(vec2(m.x*60.+side*4.,y*22.));
  float band=smoothstep(.62,.66,u+(b2-.5)*.35);
  col=mix(col,mix(vec3(.24,.11,.08),vec3(.38,.16,.09),bk),band*(.5+.5*sunH));
  float rimW=1.-(.0022+.0022*sunH)/(2.*hw);
  float rim=smoothstep(rimW-.03,rimW,u+(bark-.5)*.06)*step(.35,b2);
  col=mix(col,mix(vec3(.95,.52,.22),vec3(1.,.80,.45),sunH),rim*(.55+.45*sunH));
  // ground-bounce at the base
  col=mix(col,col*1.4+vec3(.10,.04,.0),smoothstep(.84,.95,y)*.6);
  return vec4(col,a);
}

vec4 nBranches(vec2 m,float side,float px){
  vec4 acc=vec4(0.);float hh;
  float j=side*.012;vec2 m0=m;
  for(int q=0;q<2;q++){
  if(q==1)m=m0+vec2(.0035,.0015);
  float d=nSeg(m,vec2(nTcx(.42,side)+.006,.42),vec2(.085+j,.17),.009,.004,.018,hh);
  float d2=nSeg(m,vec2(nTcx(.31,side)+.004,.31),vec2(.13-j,.04),.009,.0035,-.012,hh);d=min(d,d2);
  d2=nSeg(m,vec2(.11,.12),vec2(.20,.03),.004,.002,.008,hh);d=min(d,d2);
  float a=1.-smoothstep(-px,px,d);
  if(q==0){if(a<=0.)return acc;acc=vec4(.11,.06,.07,a);}
  else acc.rgb=mix(acc.rgb,vec3(.95,.58,.27),(1.-a)*.8);           // flat rim band on the sun side
  }
  return acc;
}

vec4 nGround(vec2 uv,vec2 P,float asp,float t,float px){
  float gy=.872+.010*sin(uv.x*7.+1.)+.006*vn(vec2(uv.x*30.,1.))-.03*(pow(abs(uv.x-.5)*2.,6.));
  float lh,lf=nLeaf(vec2(P.x*90.,uv.y*45.),2.,lh);
  float edge=gy-.010*max(lf,0.)-.004;
  float a=1.-smoothstep(edge-px,edge+px,uv.y);
  a=1.-a;if(a<=0.)return vec4(0.);
  float z=clamp((uv.y-gy)/(1.-gy),0.,1.);                    // 0 far edge .. 1 bottom
  float sx=uv.x-SUN.x;
  // base: backlit glow at the far edge near the sun, deep warm rust in front
  float glow=exp(-sx*sx*7.)*(1.-z);
  vec3 far=mix(vec3(.62,.30,.15),vec3(1.,.70,.36),glow);
  vec3 near=vec3(.42,.17,.08);
  vec3 col=mix(far,near,smoothstep(0.,.8,z));
  float g=fbm(vec2(P.x*9.,uv.y*30.)+3.);
  // path: lighter dusty band receding toward the sun
  float pw=.07+.30*z;
  float path=1.-smoothstep(pw-.03,pw+.03,abs(uv.x-.54+(1.-z)*.06)+(g-.5)*.08);
  col=mix(col,mix(vec3(.98,.70,.42),vec3(.70,.42,.24),z),path*.75);
  // long soft shadow rays from unseen trees between us and the sun
  float an=atan(sx*asp,uv.y-gy+.06);
  float ray=smoothstep(.45,.62,vn(vec2(an*7.,2.))+(g-.5)*.4);
  float edgeSh=smoothstep(.22,.0,abs(uv.x-.5)*2.-.78)*0.;
  float shade=max(ray*.8,1.-smoothstep(.0,.22,min(uv.x,1.-uv.x)));
  // dappled light: soft flickering spots inside the shade
  float dp=vn(vec2(P.x*38.+sin(t*.6)*.6,uv.y*70.-t*.15)+vec2(t*.25,0.));
  float spot=smoothstep(.62,.70,dp)*(.6+.4*sin(t*1.3+P.x*20.));
  shade*=1.-spot*.85;
  col=mix(col,col*vec3(.50,.40,.52)+vec3(.04,.02,.05),shade*.85);
  // fallen leaves: perspective-scaled flat stamps
  float sc=1./(.30+.9*z);
  vec2 gp=vec2((uv.x-.5)*asp*34.,uv.y*34.)*sc;
  gp.y*=1.35;
  float l1h,l1=nLeaf(gp,11.,l1h);
  float l2h,l2=nLeaf(gp*1.3+vec2(.37,.61),23.,l2h);
  if(l2>l1){l1=l2;l1h=l2h;}
  float cover=mix(.85,.35,path);
  if(l1>0.&&hs(vec2(l1h*77.,3.))<cover){
    vec3 lc=l1h<.3?vec3(.80,.16,.07):(l1h<.6?vec3(.95,.45,.10):(l1h<.85?vec3(.98,.72,.22):vec3(.50,.22,.10)));
    float lit=(1.-shade*.8)*(.55+.45*glow+.25*(1.-z));
    lc*=mix(.45,1.15,lit);
    col=mix(col,lc,smoothstep(0.,.15,l1)*mix(.85,.6,z));
  }
  // rim of light along the far edge of the ground
  col+=vec3(1.,.62,.28)*glow*(1.-smoothstep(0.,.05,uv.y-gy))*.35;
  col*=1.-.25*smoothstep(.5,1.,z);
  return vec4(col,a);
}

vec4 nFalling(vec2 P,float asp,float t,float px){
  vec4 acc=vec4(0.);
  for(int k=0;k<6;k++){
    float fk=float(k);float h=hs(vec2(fk,41.));float h2=hs(vec2(fk,7.));
    float sp=.035+.025*h;
    float ph=fract(t*sp+h2);
    float y=-.05+ph*1.0;
    float bx=mix(.04,.42,fract(h*3.7+fk*.31));
    float x=bx+sin(t*(.6+.4*h)+fk*2.)*.035+ph*.04;
    vec2 d=P-vec2(x,y);
    float sz=.0075+.004*h2;
    if(dot(d,d)>sz*sz*9.)continue;
    float ang=t*(.8+h)+fk;float flip=cos(t*(1.7+h*1.4)+fk*3.);
    vec2 q=nRot(ang)*d;q.x/=max(abs(flip),.18);
    q.y+=q.x*q.x/sz*.5;
    float l=length(q*vec2(1.,2.))/sz;
    float a=(1.-smoothstep(.75,1.15,l))*.9;
    if(a<=0.)continue;
    vec3 c=flip>0.?mix(vec3(1.,.55,.18),vec3(1.,.75,.32),h2):mix(vec3(.70,.18,.08),vec3(.55,.20,.08),h2);
    acc=over(acc,vec4(c,a));
  }
  return acc;
}

vec4 nearL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y);float px=1.2/res.y;
  vec4 o=vec4(0.);
  if(uv.y>.84)o=nGround(uv,P,asp,t,px);
  float side=uv.x<.5?0.:1.;
  vec2 m=vec2(side<.5?P.x:asp-P.x,uv.y);
  // sun direction in mirrored space (inward and slightly down)
  vec2 sm=vec2(side<.5?SUN.x*asp:asp-SUN.x*asp,SUN.y);
  vec2 L=normalize(sm-vec2(.05,.2));
  // canopy sway: one coherent wind field, stronger away from the trunk
  float w=smoothstep(.0,.3,m.x+(.65-m.y)*.25);
  vec2 ms=m-vec2(sin(t*.8+m.y*5.+side*2.)*.005+sin(t*.37+side*2.)*.004,sin(t*.65+m.x*6.+side)*.003)*w;
  bool inCan=m.y<.7&&m.x<.36;
  if(inCan)o=over(o,nCanopy(ms,L,side,0.,px));
  if(m.x<.09)o=over(o,nTrunk(m,side,uv.y,px));
  if(inCan){
    o=over(o,nBranches(ms,side,px));
    o=over(o,nCanopy(ms,L,side,1.,px));
  }
  o=over(o,nFalling(P,asp,t,px));
  return o;
}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,farL(uv,asp,t));o=over(o,nearL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

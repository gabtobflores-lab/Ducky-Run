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

// FAR layer: misty distant ranges with painted ridges and tree lines, a glowing valley, and one dense autumn forest
// receding toward the hills. Pure 2D painting (anime background style): overlapping irregular crown silhouettes of very
// different sizes, grouped into clusters and emergent trees, a few dark conifers and bare trunks; each crown is painted
// in flat tones (deep shadow / body / lit leaf clusters) with a backlit rim on its sun-facing edge; depth comes only from
// overlap, value and atmospheric perspective. No normals, no relief.
// Cost: 1 fbm + 1 fbm3 + cheap hash / sin per crown; rows are composited front-to-back with early exit.
float fN1(float x){return vn(vec2(x,3.7));}
// haze colour: warm peach air, cream-gold toward the sun, a little cooler at the far sides
vec3 fHaze(vec2 uv,float g){vec3 c=mix(vec3(.86,.74,.76),vec3(1.,.82,.66),smoothstep(.7,.1,abs(uv.x-SUN.x)));return mix(c,vec3(1.,.92,.76),g);}
// autumn palette (crimson, scarlet, vermilion, orange, amber, gold, rust)
vec3 fPal(float h){
  return h<.16?vec3(.62,.10,.09):h<.32?vec3(.78,.18,.09):h<.50?vec3(.88,.34,.10):h<.66?vec3(.93,.50,.12)
        :h<.80?vec3(.95,.64,.18):h<.92?vec3(.86,.70,.26):vec3(.60,.30,.12);
}
// one row of the forest: a continuous canopy mass with an irregular crest. rgb + coverage. d: 0 far .. 1 near.
vec4 fRow(vec2 P,vec2 S,float t,float top,float r,float d,float sd,float sunX){
  float w=r*.82,i0=floor(P.x/w),cov=0.,bz=-9.,brs=0.,bh=0.,bk=0.,bcon=0.,bi=0.,brr=1.;vec2 bn=vec2(0.);
  float line=top+r*1.55;                                              // below this the row is solid forest
  for(int k=-2;k<=2;k++){
    float i=i0+float(k);
    float h1=hs(vec2(i,sd)),h2=hs(vec2(sd,i+.37)),h3=hs(vec2(i*1.7,sd+4.1)),h4=hs(vec2(i+9.1,sd*1.3));
    float grp=vn(vec2(i*.31,sd));                                      // clusters of tall trees and dips along the row
    float con=step(h4,.03+.05*d)*step(.2,d);                                     // an occasional dark conifer
    float rr=con>.5?r*(.55+.35*h1):r*(.45+1.15*h1*h1+.45*grp);         // mostly small crowns, a few large ones
    float cx=(i+.5+(h2-.5)*.95)*w+sin(t*.45+i*1.3)*.0005*d;
    float cy=top+r*(.9-2.*grp)+(h3-.5)*r*1.5+rr*.8;
    vec2 q=P-vec2(cx,cy);
    float m=0.,rs=1.;vec2 n=q/rr;
    if(con>.5){
      float yy=(n.y+1.9)/2.5;                                            // 0 at the tip .. 1 at the foot
      float tier=fract(yy*6.+h1);                                       // jagged tiers of drooping branches
      float wid=.5*clamp(yy,0.,1.)*(.45+.65*tier*tier)+.03*sin(n.y*31.+h2*6.);
      float e=(.0008+.0005*d)/rr;
      m=(1.-smoothstep(-e,e,abs(n.x)-wid))*step(0.,yy);
      rs=wid-abs(n.x);
    }else{
      n.x*=.92;
      // irregular leafy outline: low lobes + finer leaf clusters on near rows
      float an=atan(n.y,n.x);
      rs=.9+.09*sin(n.x*4.1+n.y*2.3+h1*6.28)+.06*sin(n.y*6.7-n.x*3.3+h2*6.28)
          +(.05+.04*d)*(abs(sin(an*(4.+floor(h3*3.))+h4*6.28))-.7)       // scalloped leaf-cluster edge (round bumps out)
          +.025*d*(abs(sin(an*11.+h1*6.28))-.7);
      float e=(.0008+.0006*d)/rr;
      m=1.-smoothstep(-e,e,length(n)-rs);
      rs=rs-length(n);
    }
    cov=max(cov,m);
    if(m>.5&&cy>bz){bz=cy;bn=n;brs=rs;bh=h3;bk=h4;bcon=con;bi=i;brr=rr/r;}
  }
  float under=smoothstep(line,line+.001,P.y);
  cov=max(cov,under);
  if(cov<=0.)return vec4(0.);
  vec3 base=fPal(hs(vec2(bi*3.1,sd+9.)));
  if(bz<-8.){
    // understory between crowns: deep shadow, with a few bare trunks catching light on near rows
    vec3 u=mix(vec3(.30,.09,.07),vec3(.40,.16,.08),vn(vec2(P.x/(r*2.),sd)))+vec3(.10,.04,.04)*(1.-d);
    float tw=r*1.4,ti=floor(P.x/tw),th=hs(vec2(ti,sd+5.));
    float tx=(ti+.5+(th-.5)*.6)*tw,tr=r*(.05+.04*th);
    float tk=(1.-smoothstep(tr*.6,tr,abs(P.x-tx)))*step(th,.55)*step(.35,d);
    u=mix(u,vec3(.10,.05,.06),tk);
    u=mix(u,vec3(.82,.46,.22),tk*step(0.,(P.x-tx)*(S.x-P.x))*smoothstep(tr*.2,tr*.9,abs(P.x-tx))*.55*sunX);
    return vec4(u,cov);
  }
  float lx=clamp((S.x-P.x)*5.,-1.,1.);                               // which side faces the sun
  float shim=1.+.05*sin(t*1.1+bi*2.7+sd);                            // slow shimmer of light in the leaves
  vec3 col;
  if(bcon>.5){
    // conifer: deep evergreen, a lit edge on the sun side
    vec3 cg=mix(vec3(.16,.16,.13),vec3(.25,.19,.12),bh);
    col=cg;
    float lit=smoothstep(.10,.0,brs)*step(0.,bn.x*lx);
    col=mix(col,vec3(.78,.52,.26),lit*(.35+.5*sunX));
    return vec4(col,cov);
  }
  vec3 shd=base*vec3(.36,.18,.26)+vec3(.05,.015,.06);                  // deep wine-purple shadow
  vec3 bod=mix(base,base*vec3(1.08,.86,.70)+vec3(.04,.01,0.),.4);    // saturated backlit body
  bod=mix(bod,vec3(1.,.48,.12),sunX*.18);                             // leaves glow when the sun shines through
  vec3 lit=mix(base,vec3(1.,.82,.45),.30)*1.08*shim;
  // leaf clusters inside the crown: jittered sub-grid, the front-most (lowest) cluster wins; each takes one flat tone
  float csc=1.5+1.3*clamp(brr-.45,0.,1.4);
  vec2 off=vec2(bh*5.,bk*7.);vec2 sg=bn*csc+off;vec2 g0=floor(sg-.5);float sz=-9.;vec2 so=vec2(0.,2.),oc=vec2(0.);float sgh=0.;
  for(int u=0;u<2;u++)for(int v=0;v<2;v++){
    vec2 gc=g0+vec2(float(u),float(v));float gh=hs(gc+sd*.1+bi);
    vec2 o=gc+.5+(vec2(gh,hs(gc+3.7+bi))-.5)*.5;float rad=.62+.2*gh;
    vec2 s=(sg-o)/rad;
    float rl=.9+.08*sin(s.x*5.+s.y*3.+gh*6.28)+.05*sin(s.y*9.-s.x*7.);
    if(length(s)<rl&&o.y>sz){sz=o.y;so=s;oc=o;sgh=gh;}
  }
  vec2 oq=(oc-off)/csc;
  float lev=-oq.y*1.6+oq.x*lx*.5+.05+(sgh-.5)*.7;                      // top / sun side clusters are lit
  if(sz<-8.)lev=-.8;                                                  // gaps between clusters: dark accents
  float cap=1.-smoothstep(.72,.86,length(so-vec2(lx*.25,-.6)));      // lit cap of each cluster
  float und=smoothstep(.25,.55,so.y-so.x*lx*.2);                       // shaded underside of each cluster
  lev+=cap*.55*smoothstep(.0,1.,lev)-und*.55;
  lev-=smoothstep(-.1,.6,bn.y)*.8;                                    // the crown's lower part sinks into shadow
  col=lev<.2?mix(shd*.82,shd,smoothstep(-.6,.1,lev)):lev<.95?mix(shd,bod,smoothstep(.25,.45,lev)):mix(bod,lit,smoothstep(1.,1.2,lev));
  // backlit rim along the crown edge facing the sun (top and sun side), brightest near the sun's column
  float face=clamp(-bn.y*.9+bn.x*lx*.55+.15,0.,1.);
  float rim=smoothstep(.07,.015,brs)*face*face*(.1+.9*sunX)*(.6+.4*shim)*step(.35,fract(bk*7.3+bi*.37));
  col=mix(col,vec3(1.,.88,.58),clamp(rim*1.2,0.,.9));
  return vec4(col,cov);
}
vec4 farL(vec2 uv,float asp,float t){
  if(uv.y<.43)return vec4(0.);
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  float sunX=exp(-pow((uv.x-SUN.x)/.2,2.));                          // sun column
  float sunG=exp(-length((uv-SUN)*vec2(1.6,1.))*4.5);                // sun glow
  float cal=(1.-smoothstep(.16,.24,abs(uv.x-.5)))*(1.-smoothstep(.72,.82,uv.y));  // calm centre band (play lane)
  float mistN=fbm(vec2(P.x*5.-t*.012,P.y*16.+t*.004));              // drifting mist texture
  // --- forest rows, composited front-to-back (near row first), early exit once opaque
  vec3 C=vec3(0.);float A=0.,dep=0.;
  for(int jj=0;jj<9;jj++){
    int j=8-jj;float fj=float(j),d=fj/8.;
    float top=j==0?.574:j==1?.587:j==2?.602:j==3?.621:j==4?.645:j==5?.674:j==6?.709:j==7?.751:.80;
    float r=j==0?.0042:j==1?.0060:j==2?.0084:j==3?.0115:j==4?.0155:j==5?.020:j==6?.026:j==7?.033:.040;
    if(P.y<top-r*1.8)continue;
    vec4 rw=fRow(P,S,t,top,r,d,fj*13.7+2.,sunX);
    if(rw.a<=0.)continue;
    vec3 h0=fHaze(uv,sunG*(1.-d*.5));
    vec3 c=mix(rw.rgb,h0,mix(.74,.0,pow(d,.5)));                       // atmospheric perspective
    // mist pooling in the hollows below some rows: the mass dissolves into warm haze
    float mz=smoothstep(top+r*(1.7+1.4*mistN),top+r*(3.4+1.4*mistN),P.y)*smoothstep(.45,.75,mistN+.25*sin(P.x*7.+fj*2.))*(1.-d*.6)*.5;
    c=mix(c,h0,mz);
    c=mix(c,mix(c,h0,.4),cal*(.12+.22*d));                              // calm centre: lower contrast
    if(A<.01)dep=d;
    C+=(1.-A)*rw.a*c;A+=(1.-A)*rw.a;
    if(A>.995)break;
  }
  vec3 col=vec3(0.);float a=0.;
  if(A<.995){
    float vdip=exp(-pow((uv.x-.6)/.24,2.));                           // valley opens under the sun
    vec3 hz=fHaze(uv,sunG);
    // --- far range: pale, partly transparent into the sky, with a softer ridge layered in front of it
    float yA=.50+.032*fN1(P.x*6.+1.)+.012*fN1(P.x*17.+4.)+.004*fN1(P.x*55.)+.03*vdip-.05*smoothstep(.3,0.,uv.x)-.035*smoothstep(.78,1.,uv.x);
    float mA=1.-smoothstep(-.0012,.0012,yA-P.y);
    if(mA>0.){
      vec3 c=mix(vec3(.64,.60,.80),hz,.42);
      float yA2=yA+.012+.014*fN1(P.x*9.+7.);                            // a nearer fold of the same range
      c=mix(c,mix(c,hz,.3),smoothstep(yA2,yA2+.002,P.y));
      c=mix(c,vec3(1.,.93,.80),(1.-smoothstep(0.,.0025,yA2-P.y+.0012))*step(yA2-.0012,P.y)*sunX*.35);
      c=mix(c,hz,smoothstep(yA,yA+.06,P.y)*.8);
      c=mix(c,vec3(1.,.93,.80),(1.-smoothstep(0.,.004,P.y-yA))*sunX*.6);    // sunlit ridge line
      col=c;a=mA*.82;
    }
    // --- second range: mauve, tree line along its crest, inner ridges, mist pooling at its feet
    float yB=.545+.018*fN1(P.x*10.+5.)+.007*fN1(P.x*29.)+.012*vdip-.03*smoothstep(.3,0.,uv.x)-.02*smoothstep(.75,1.,uv.x);
    float tl=.0035*smoothstep(.35,.75,vn(vec2(P.x*150.,1.3)))+.0015*vn(vec2(P.x*400.,4.1));   // distant treetops
    float yBt=yB-tl;
    float mB=1.-smoothstep(-.0009,.0009,yBt-P.y);
    if(mB>0.){
      vec3 c=mix(vec3(.54,.40,.56),hz,.32);
      c=mix(c,mix(vec3(.66,.36,.38),hz,.38),smoothstep(.4,.8,vn(vec2(P.x*40.,P.y*90.)))*.5);   // patches of distant autumn colour
      float yB2=yB+.009+.012*fN1(P.x*14.+2.);                           // inner ridge
      c=mix(c,mix(c,hz,.28),smoothstep(yB2,yB2+.0015,P.y));
      c=mix(c,vec3(1.,.88,.70),(1.-smoothstep(0.,.0025,P.y-yB2))*step(yB2,P.y)*sunX*.3);
      c=mix(c,hz,smoothstep(yB+.004,yB+.034,P.y)*(.55+.45*mistN));
      c=mix(c,vec3(1.,.90,.72),(1.-smoothstep(0.,.003,P.y-yBt))*sunX*.7);  // backlit crest
      col=mix(col,c,mB);a=max(a,mB);
    }
    // --- valley floor: glowing golden haze band
    float yV=HORIZON-.008;
    if(P.y>yV){
      vec3 c=mix(hz,vec3(1.,.91,.72),.3+.45*sunX);
      float mV=smoothstep(yV,yV+.004,P.y);
      col=mix(col,c,mV);a=max(a,mV);
    }
  }
  // forest over the background
  float Ao=A+a*(1.-A);
  if(Ao<=0.)return vec4(0.);
  col=(C+col*a*(1.-A))/Ao;a=Ao;
  if(A<.01)dep=0.;
  // --- drifting mist veils across the valley
  float mistN2=fbm3(vec2(P.x*9.+t*.02,P.y*26.));
  float veil=smoothstep(.5,.85,mistN2*.55+mistN*.6)*(1.-dep*.8)*smoothstep(.55,.6,P.y);
  col=mix(col,fHaze(uv,sunG),veil*.4);
  // --- light shafts fanning down from the sun through the mist, breathing slowly
  vec2 v=P-S;float ang=atan(v.x,v.y);
  float ray=smoothstep(.45,.85,vn(vec2(ang*7.,t*.05)))*.7+smoothstep(.55,.9,vn(vec2(ang*17.+3.,t*.08)))*.4;
  ray*=exp(-length(v)*2.4)*step(0.,v.y)*(.75+.25*sin(t*.4))*(1.-dep*.55);
  col=mix(col,vec3(1.,.91,.70),clamp(ray*.42+sunG*.2*(1.-dep*.8),0.,1.));
  return vec4(col,a);
}

// near.glsl - FOREGROUND: autumn trees framing the edges, a leaf-carpeted path, falling leaves.
// Pure 2D painting: flat tones, overlapping clumps painted back-to-front, flat lit crescents, painted rims.
// No normals, no relief: depth comes only from overlap, value and warm/cool temperature.
mat2 nRot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// leaf silhouettes in leaf-local units (leaf radius ~1); >0 inside
float nMaple(vec2 q){
  float an=atan(q.x,-q.y);
  float rr=.50+.50*pow(abs(cos(an*2.5)),.65);                     // five pointed lobes
  rr*=1.-.35*smoothstep(.55,1.,abs(an)/3.1416);                     // the two bottom lobes are smaller, notch at the stem
  return rr-length(q)*1.05;
}
float nOval(vec2 q){q.x+=q.y*q.y*.25;return 1.-length(q*vec2(1.9,1.));} // pointed-ish oval (elm / birch leaf), long axis = y
float nLeafS(vec2 q,float kind){return kind<.45?nMaple(q):nOval(q);}
// one small leaf dab per cell (>0 inside), used to break flat-tone edges into leaves; h = per-dab hash
float nDab(vec2 g,float seed,out float h){
  vec2 i=floor(g),f=fract(g)-.5;h=hs(i+seed);
  vec2 o=(vec2(hs(i+seed+3.1),hs(i+seed+7.3))-.5)*.25;
  vec2 d=nRot(h*6.28)*(f-o);d.x+=d.y*d.y*1.2;
  return 1.-length(d*vec2(1.,2.0))*2.4;
}
float nSeg(vec2 p,vec2 a,vec2 b,float w0,float w1,float bend,out float hh){
  vec2 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);hh=h;
  vec2 nn=normalize(vec2(-ba.y,ba.x));pa-=nn*sin(h*3.1416)*bend;
  return length(pa-ba*h)-mix(w0,w1,h);
}

// ---------------- canopy ----------------
// m: mirrored coords (x measured from the screen edge, aspect units). Clump CENTRES live left of this boundary;
// clump radius keeps edges out of the play lane (uv x .3-.7 below y .12 = m.x < ~.138).
float nCF(vec2 c,float side,float tier){
  float y=c.y;
  float b=mix(.090,.205+.03*(1.-tier),smoothstep(.13,-.07,y));      // wide at the very top (the arch)
  b-=.060*smoothstep(.30,.56,y);                                    // tapers down toward the trunk
  b+=.014*sin(y*21.+side*4.+tier*2.3)+.008*sin(y*47.+side*9.);      // lobed outline
  b-=.03*(1.-tier)*smoothstep(.3,.6,y);                             // back tier hangs a little shorter
  return min(b-c.x,.50-.04*tier-y+.03*sin(c.x*40.+side*3.));
}
vec3 nPal(float h,float tier){
  vec3 c=h<.25?vec3(.78,.13,.06):(h<.50?vec3(.90,.28,.06):(h<.72?vec3(.96,.46,.09):(h<.88?vec3(.98,.64,.16):vec3(.70,.20,.07))));
  return tier>.5?c:mix(c,vec3(1.,.72,.30),.28);                     // back tier: lighter, golden
}
// shadow / mid / lit / glow tones of one leaf colour
void nTones(vec3 base,float tier,out vec3 shd,out vec3 mid,out vec3 lit){
  if(tier>.5){
    shd=base*vec3(.50,.25,.24)+vec3(.05,.01,.04);                   // backlit: deep saturated red, a breath of violet
    mid=base*vec3(.80,.52,.42)+vec3(.04,.01,.01);
    lit=mix(base*1.10,vec3(1.,.72,.32),.35);
  }else{
    shd=base*vec3(.70,.46,.42)+vec3(.10,.05,.08);
    mid=base*vec3(.90,.72,.62)+vec3(.05,.03,.03);
    lit=mix(base*1.05,vec3(1.,.86,.52),.40);
  }
}
// paint one clump; d = local offset / r, dl = leafy distance (1 = edge), dn = unit direction
vec3 nClump(vec2 d,float dl,vec2 dn,float h,float hp,float ex,float tier,vec2 L,float lf,float lh){
  vec3 shd,mid,lit;nTones(nPal(hp,tier),tier,shd,mid,lit);
  float an=atan(d.y,d.x);
  // flat lit crescent on the sun side, its boundary broken into leaves
  float q=length(d+L*.55)+.05*sin(an*5.+h*40.)+.035*sin(an*11.+h*17.);
  float bnd=abs(q-1.05);
  float dab=lf>0.?smoothstep(.0,.12,lf)*(1.-smoothstep(.10,.28,bnd)):0.;
  q+=(lh>.5?.10:-.10)*dab;                                         // single leaves poke across the light/shadow edge
  float litM=smoothstep(1.03,1.06,q);
  // cool sky-light on the upper part (only where not sunlit)
  float cap=smoothstep(1.02,1.06,length(d+vec2(-L.x*.2,.60))+.04*sin(an*7.+h*21.))*(1.-litM);
  vec3 col=mix(shd,shd*.78,smoothstep(.0,.9,d.y)*(1.-litM));       // darker underside, where the next clump tucks in
  col=mix(col,mix(col,vec3(.50,.42,.62),tier>.5?.14:.12),cap);
  col=mix(col,mix(mix(shd,mid,.6),lit,ex),litM*mix(.30,1.,ex));
  // translucent leaves at the sun-facing edge of the most exposed clumps
  float sf=smoothstep(.35,.85,dot(dn,L));
  col=mix(col,tier>.5?vec3(1.,.70,.30):vec3(1.,.86,.55),smoothstep(.82,1.,dl)*sf*ex*ex*.6);
  return col;
}
vec4 nCanopy(vec2 m,vec2 L,float side,float tier,float px){
  float g=tier>.5?.050:.056;
  float seed=side*17.+tier*31.;
  float lh,lf=nDab(nRot(.6)*m*78.,seed,lh);                          // leaf-sized dabs, used to make every edge leafy
  float lh2,lf2=nDab(nRot(-.5)*m*104.+.5,seed+4.,lh2);
  if(lf2>lf){lf=lf2;lh=lh2;}
  float lp=max(lf,0.);
  // the crown's body: everything between the clumps is deep foliage shadow, not sky
  float Fm=nCF(m,side,tier)+.024;
  float ed=fbm3(m*vec2(14.,11.)+seed)-.5;
  float bodyD=Fm+ed*.03+lp*.003;
  float hole=smoothstep(.70,.74,vn(m*vec2(19.,15.)+seed))*smoothstep(.02,.06,Fm);   // a few sky holes deep in the crown
  vec2 ci=floor(m/g);
  float b1=-9.,b2=-9.;
  vec4 k1=vec4(0.),k2=vec4(0.);                                      // (d.x,d.y,dl,a)
  vec3 e1=vec3(0.),e2=vec3(0.);                                      // (h,expo,palette)
  float dU=-bodyD;
  for(int jy=-1;jy<=1;jy++)for(int jx=-1;jx<=1;jx++){
    vec2 j=ci+vec2(float(jx),float(jy));
    float h=hs(j+seed);
    vec2 c=(j+.5+(vec2(h,hs(j+seed+5.3))-.5)*.8)*g;
    float F=nCF(c,side,tier);
    if(F<0.)continue;
    float r=g*(.55+.55*hs(j+seed+9.1))*mix(1.,.8,smoothstep(.3,.6,c.y));
    vec2 d=(m-c)/r;
    float an=atan(d.y,d.x);
    float dl=length(d)*(1.+.05*sin(an*5.+h*30.)+.03*sin(an*9.+h*7.))-lp*.02*g/r; // leafy clump outline
    dU=min(dU,(dl-1.)*r);
    float a=1.-smoothstep(1.-px/r,1.+px/r,dl);
    if(a<=0.)continue;
    float ex=smoothstep(.06,-.015,nCF(c+L*.055,side,tier));           // exposed = near the sun-facing edge of the crown
    float hp=clamp(vn(c*6.+seed)*1.15-.08+(h-.5)*.25,0.,.99);           // colour drifts in patches across the crown
    float pr=c.y+c.x*.7+h*.05;                                       // lower / inner clumps in front (lit tops over dark)
    if(pr>b1){b2=b1;k2=k1;e2=e1;b1=pr;k1=vec4(d,dl,a);e1=vec3(h,ex,hp);}
    else if(pr>b2){b2=pr;k2=vec4(d,dl,a);e2=vec3(h,ex,hp);}
  }
  // small leaf clusters along the crown's edge: a finer, leafier silhouette
  float g2=g*.42;vec2 cj=floor(m/g2);
  float f1=-9.;vec4 kf=vec4(0.);vec3 ef=vec3(0.);
  for(int jy=-1;jy<=1;jy++)for(int jx=-1;jx<=1;jx++){
    vec2 j=cj+vec2(float(jx),float(jy));
    float h=hs(j+seed+50.);
    vec2 c=(j+.5+(vec2(h,hs(j+seed+55.3))-.5)*.8)*g2;
    float F=nCF(c,side,tier);
    if(F<-.012||F>.022||hs(j+seed+52.7)<.35)continue;
    float r=g2*(.55+.45*hs(j+seed+59.1));
    vec2 d=(m-c)/r;
    float an=atan(d.y,d.x);
    float dl=length(d)*(1.+.06*sin(an*5.+h*30.));
    dU=min(dU,(dl-1.)*r);
    float a=1.-smoothstep(1.-px/r,1.+px/r,dl);
    if(a<=0.)continue;
    float pr=h;
    if(pr>f1){f1=pr;kf=vec4(d,dl,a);
      ef=vec3(h,smoothstep(.06,-.015,nCF(c+L*.05,side,tier)),clamp(vn(c*6.+seed)*1.15-.08+(h-.5)*.25,0.,.99));}
  }
  float bodyA=smoothstep(-px,px,bodyD)*(1.-hole);
  if(b1<-8.&&f1<-8.&&bodyA<=0.)return vec4(0.);
  // body tone: deepest shade of this tier, slightly varied in big flat patches
  vec3 bs,bm,bl;nTones(nPal(step(.5,vn(m*6.+seed))*.3+.05,tier),tier,bs,bm,bl);
  vec4 o=vec4(bs*.85,bodyA);
  if(b2>-8.)o=over(o,vec4(nClump(k2.xy,k2.z,normalize(k2.xy+1e-4),e2.x,e2.z,e2.y,tier,L,lf,lh),k2.w));
  if(b1>-8.)o=over(o,vec4(nClump(k1.xy,k1.z,normalize(k1.xy+1e-4),e1.x,e1.z,e1.y,tier,L,lf,lh),k1.w));
  if(f1>-8.){o=over(o,vec4(nClump(kf.xy,kf.z,normalize(kf.xy+1e-4),ef.x,ef.z,ef.y,tier,L,lf,lh),kf.w));if(b1<-8.){k1=kf;e1=ef;b1=0.;}}
  if(b1<-8.)e1.y=smoothstep(.06,-.01,nCF(m+L*.04,side,tier));
  // a thin painted rim of light only on the crown's silhouette where it faces the sun, broken by leaves
  vec2 dn=b1>-8.?normalize(k1.xy+1e-4):L;
  float rim=smoothstep(-.0040,-.0010,dU)*(1.-smoothstep(-.0004,.0008,dU));
  float face=smoothstep(.2,.7,dot(dn,L));
  vec3 rimC=tier>.5?vec3(1.,.82,.45):vec3(1.,.94,.74);
  o.rgb=mix(o.rgb,rimC,rim*face*e1.y*(lf>-.4?.95:.35));
  return o;
}

// ---------------- trunk + branches ----------------
float nTcx(float y,float side){return .010+.014*sin(y*4.2+side*2.5)+(.92-y)*.03;}
vec4 nTrunk(vec2 m,float side,float y,float px,float t){
  float cx=nTcx(y,side);
  float hw=mix(.019,.031,smoothstep(.1,.9,y))+.035*pow(smoothstep(.80,.97,y),2.);
  float dx=m.x-cx;
  float a=1.-smoothstep(hw-px,hw+px,abs(dx));
  a*=smoothstep(.10,.18,y);
  if(a<=0.)return vec4(0.);
  float u=(dx+hw)/(2.*hw);                                         // 0 outer .. 1 sun-facing edge
  // bark: long vertical strokes in three flat values
  float st=vn(vec2(u*9.+side*7.,y*5.))*.6+vn(vec2(u*21.+side*3.,y*13.))*.4;
  vec3 col=st<.42?vec3(.085,.05,.065):(st<.62?vec3(.13,.075,.075):vec3(.18,.10,.085));
  float sunH=1.-smoothstep(.1,.45,abs(y-.5));
  // warm reflected half-tone on the sun side, with a broken painted edge
  float band=smoothstep(.60,.64,u+(st-.5)*.3);
  col=mix(col,mix(vec3(.30,.13,.08),vec3(.46,.20,.10),step(.55,st)),band*(.45+.55*sunH));
  // thin hot rim
  float rimW=1.-(.0026+.0024*sunH)/(2.*hw);
  float rim=smoothstep(rimW-.035,rimW,u+(st-.5)*.05)*step(.38,st);
  col=mix(col,mix(vec3(.95,.52,.22),vec3(1.,.82,.48),sunH),rim*(.6+.4*sunH));
  // a dark knot, and a soft cool sky tone on the outer edge
  vec2 kn=vec2((u-.45)*2.*hw,y-.62-side*.06);kn.x*=1.6;
  col=mix(col,vec3(.05,.03,.04),(1.-smoothstep(.006,.009,length(kn)))*.8);
  col=mix(col,vec3(.20,.16,.24),smoothstep(.18,.0,u)*.35);
  // leaf-dappled light sliding down the trunk
  float dp=smoothstep(.70,.76,vn(vec2(u*3.+side*5.,y*14.-t*.12)+vec2(sin(t*.5)*.3,0.)))*band;
  col=mix(col,vec3(1.,.66,.32),dp*.55*sunH);
  col=mix(col,col*1.35+vec3(.10,.04,.0),smoothstep(.84,.96,y)*.5); // warm ground bounce at the root
  return vec4(col,a);
}
vec4 nBranches(vec2 m,float side,float px){
  vec4 acc=vec4(0.);float hh;
  float j=side*.012;vec2 m0=m;
  for(int q=0;q<2;q++){
    if(q==1)m=m0+vec2(.0035,.0015);
    float d=nSeg(m,vec2(nTcx(.42,side)+.006,.42),vec2(.080+j,.20),.009,.004,.016,hh);
    float d2=nSeg(m,vec2(nTcx(.31,side)+.004,.31),vec2(.105-j,.07),.009,.0035,-.010,hh);d=min(d,d2);
    float a=1.-smoothstep(-px,px,d);
    if(q==0){if(a<=0.)return acc;acc=vec4(.10,.055,.065,a);}
    else acc.rgb=mix(acc.rgb,vec3(.95,.58,.27),(1.-a)*.8);           // flat rim band on the sun side
  }
  return acc;
}

// ---------------- ground ----------------
vec4 nGround(vec2 uv,vec2 P,float asp,float t,float px){
  float gy=.872+.010*sin(uv.x*7.+1.)+.006*vn(vec2(uv.x*30.,1.))-.03*(pow(abs(uv.x-.5)*2.,6.));
  float edge=gy-.0035-.005*vn(vec2(P.x*150.,.5))*vn(vec2(P.x*41.,2.));  // soft leafy far edge (small rounded bumps)
  float a=smoothstep(edge-px,edge+px,uv.y);
  if(a<=0.)return vec4(0.);
  float z=clamp((uv.y-gy)/(1.-gy),0.,1.);                          // 0 far edge .. 1 bottom
  float dz=uv.y-.852;
  vec2 W=vec2((uv.x-.54)*asp/dz,.33/dz);                            // ground-plane coords (perspective, gently squashed)
  float sx=uv.x-SUN.x;
  float glow=exp(-sx*sx*7.)*(1.-z);
  // base: backlit gold at the far edge, deep warm rust in front; broad flat-ish patches, no grain
  float bp=fbm3(W*vec2(.35,.5)+3.);
  vec3 far=mix(vec3(.66,.32,.15),vec3(1.,.72,.38),glow);
  vec3 col=mix(far,vec3(.44,.17,.08),smoothstep(0.,.85,z));
  col*=.92+.16*smoothstep(.35,.65,bp);
  // the path: a lighter dusty band receding toward the sun
  float pw=.06+.30*z;
  float path=1.-smoothstep(pw-.035,pw+.035,abs(uv.x-.54+(1.-z)*.06)+(bp-.5)*.07);
  col=mix(col,mix(vec3(1.,.76,.48),vec3(.76,.46,.26),z),path*.8);
  // long tree shadows fanning toward us from the sun, flat bands with soft painted edges
  float an=atan(sx*asp,dz+.02);
  float ray=smoothstep(.46,.56,vn(vec2(an*6.5,1.7))+(bp-.5)*.25);
  float shade=max(ray*.85,1.-smoothstep(.02,.24,min(uv.x,1.-uv.x)));
  // dappled light: soft elliptical spots on the ground plane, slowly breathing as the canopy sways
  float dpn=vn(W*vec2(1.6,2.2)+vec2(sin(t*.4)*.25,cos(t*.33)*.2));
  float spot=smoothstep(.66,.72,dpn)*(.75+.25*sin(t*1.1+W.x*3.));
  shade*=1.-spot*.9;
  vec3 shC=vec3(.48,.37,.50);
  col=mix(col,col*shC+vec3(.04,.02,.05),shade*.8);
  // fallen leaves: two overlapping layers of readable leaves, clustered into drifts, each with a soft contact shadow
  float dens=smoothstep(.28,.60,vn(W*.55+7.))*mix(1.,.40,path)+.30;
  for(int L=0;L<2;L++){
    float fl=float(L);
    vec2 gw=W*vec2(1.,1.)/(.30+.04*fl)+fl*vec2(.37,.61);
    vec2 i=floor(gw),f=fract(gw)-.5;
    float h=hs(i+fl*13.);
    if(hs(i+fl*13.+4.4)>dens)continue;
    vec2 o=(vec2(hs(i+fl*13.+1.1),hs(i+fl*13.+2.2))-.5)*.35;
    float kind=hs(i+fl*13.+3.3);
    float ang=h*6.28;
    float sc=.34+.10*hs(i+fl*13.+5.5);
    vec2 q=nRot(ang)*(f-o)/sc;
    float lv=nLeafS(q,kind);
    vec2 qs=nRot(ang)*(f-o-vec2(-.04,.07))/sc;                       // contact shadow, offset away from the sun
    float sv=nLeafS(qs,kind);
    float pxl=px*8./max(dz,.02);
    col=mix(col,col*vec3(.55,.45,.55),smoothstep(-.15,.1,sv)*(1.-smoothstep(-.05,.05,lv))*.55);
    float la=smoothstep(-pxl,pxl,lv);
    if(la<=0.)continue;
    float ph=hs(vec2(h*57.,fl));
    vec3 lc=ph<.28?vec3(.80,.15,.07):(ph<.55?vec3(.95,.42,.10):(ph<.82?vec3(.98,.68,.20):vec3(.56,.24,.10)));
    // two flat halves split by the midrib: the sun-facing half lighter
    lc*=mix(.86,1.08,step(0.,q.x));
    float lit=(1.-shade*.75)*(.55+.40*glow+.25*(1.-z));
    lc*=mix(.50,1.15,lit);
    lc=mix(lc,vec3(1.,.82,.5),spot*shade*.25+glow*(1.-z)*.15);
    col=mix(col,lc,la*mix(.95,.75,1.-z));
  }
  // a line of light along the far edge, then darker toward the bottom of the screen
  col+=vec3(1.,.62,.28)*glow*(1.-smoothstep(0.,.05,uv.y-gy))*.35;
  col*=1.-.22*smoothstep(.55,1.,z);
  return vec4(col,a);
}

// ---------------- falling leaves ----------------
vec4 nFalling(vec2 P,float asp,float t,float px){
  vec4 acc=vec4(0.);
  for(int k=0;k<9;k++){
    float fk=float(k);float h=hs(vec2(fk,41.));float h2=hs(vec2(fk,7.));
    float sp=.030+.022*h;
    float ph=fract(t*sp+h2);
    float y=-.05+ph*1.0;
    float bx=fract(h*3.7+fk*.37)*asp;
    float x=bx+sin(t*(.5+.35*h)+fk*2.)*.03+sin(t*1.3+fk)*.006+ph*.05;
    vec2 d=P-vec2(x,y);
    float sz=.0085+.0045*h2;
    if(dot(d,d)>sz*sz*4.)continue;
    float ang=t*(.6+.8*h)+fk;float flip=cos(t*(1.4+h*1.2)+fk*3.);
    vec2 q=nRot(ang)*d/sz;q.x/=max(abs(flip),.15);
    float kind=step(.5,h2);
    float lv=nLeafS(q*1.15,kind<.5?0.:1.);
    float a=smoothstep(-px/sz*1.5,px/sz*1.5,lv)*.95;
    if(a<=0.)continue;
    vec3 c=flip>0.?mix(vec3(1.,.50,.14),vec3(1.,.72,.28),h2):mix(vec3(.66,.16,.07),vec3(.52,.18,.07),h2);
    c*=mix(.9,1.06,step(0.,q.x));
    // glint: a warm flash when the leaf turns its face to the sun
    float gl=smoothstep(.88,1.,flip)*smoothstep(.55,.25,abs(y-SUN.y));
    c=mix(c,vec3(1.,.92,.62),gl*.8);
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
  vec2 ms=m-vec2(sin(t*.8+m.y*5.+side*2.)*.004+sin(t*.37+side*2.)*.004,sin(t*.65+m.x*6.+side)*.0025)*w;
  bool inCan=m.y<.72&&m.x<.28;
  vec4 bc=vec4(0.);
  if(inCan){bc=nCanopy(ms,L,side,0.,px);o=over(o,bc);}
  if(m.x<.09)o=over(o,nTrunk(m,side,uv.y,px,t));
  if(inCan){
    vec4 br=nBranches(ms,side,px);br.a*=max(smoothstep(.0,.6,bc.a),smoothstep(.07,.04,m.x));   // limbs only show inside the crown
    o=over(o,br);
    o=over(o,nCanopy(ms,L,side,1.,px));
  }
  o=over(o,nFalling(P,asp,t,px));
  return o;
}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,farL(uv,asp,t));o=over(o,nearL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

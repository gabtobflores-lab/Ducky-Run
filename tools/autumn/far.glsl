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

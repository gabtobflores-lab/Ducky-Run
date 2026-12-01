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

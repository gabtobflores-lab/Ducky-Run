precision highp float;uniform vec2 res;uniform float t;
// shared helpers. uv: 0..1, y DOWN (0 top). P = vec2(uv.x*asp, uv.y). t = seconds.
float hs(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hs(i),hs(i+vec2(1,0)),f.x),mix(hs(i+vec2(0,1)),hs(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
vec4 over(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
const vec2 SUN=vec2(.78,.16);   // uv of the sun, upper right
const float CLOUDSEA=.68;       // uv.y of the top of the sea of cloud

// ---- SKY: luminous anime sky, sun + rays, cirrus, towering cumulus, faint distant islands ----
// pure 2D painter's illusions: flat shapes, crescent light caps, vertical washes, haze blending.

vec3 skyGrad(float y,float x){
  vec3 c=mix(vec3(.07,.24,.66),vec3(.18,.45,.88),smoothstep(0.,.28,y));
  c=mix(c,vec3(.42,.70,.96),smoothstep(.18,.48,y));
  c=mix(c,vec3(.74,.90,.99),smoothstep(.40,.62,y));
  c=mix(c,vec3(.93,.97,1.),smoothstep(.58,.72,y));
  // warmer, brighter toward the sun side
  c=mix(c,c*vec3(1.04,1.02,.97)+.03,smoothstep(.2,1.,x)*.6);
  return c;
}

// one billow: a flat painted disc (absolute-unit cauliflower edge) with a sun-side crescent cap
void sbBillow(inout vec3 col,vec2 p,vec2 c,float r,float fj,float lt,float e,vec2 SP,vec3 hz,float haze){
  float dd=length(p-c)-r+e;
  float m=smoothstep(.0025,-.0035,dd);
  if(m<=0.)return;
  vec2 dir=normalize(SP-c);
  float ds=(length(p-c+dir*r*.75)-r+e*.8)/r;   // >0 : inside the sun-facing crescent
  float lit=smoothstep(-.04,.10,ds);
  vec3 sh=mix(vec3(.53,.58,.83),vec3(.74,.77,.94),fj*fj);
  sh=mix(sh,vec3(.64,.62,.86),.25*(1.-fj));                 // lavender in the deep body
  vec3 li=mix(vec3(1.,.91,.77),vec3(1.,.985,.95),smoothstep(.05,.35,ds));
  vec3 b=mix(sh,li,lit*lt);
  // warm peach terminator band between light and shadow
  b=mix(b,vec3(.97,.83,.80),smoothstep(-.25,-.04,ds)*(1.-lit)*lt*.5);
  b=mix(b,hz,haze);
  col=mix(col,b,m);
}

void sbTower(inout vec3 col,vec2 p,vec2 base,float hgt,float w,float sd,float e,vec2 SP,vec3 hz){
  if(p.y<base.y-hgt-w*.6||abs(p.x-base.x)>w*1.9)return;
  // solid shadowed core so the billows read as one mass
  float fy=(base.y-p.y)/hgt;
  float chw=w*(.2+.8*sqrt(max(1.-fy/.9,0.)));
  float cm=smoothstep(.003,-.003,abs(p.x-base.x)-chw+e)*step(fy,.92);
  vec3 cc=mix(vec3(.56,.60,.85),vec3(.68,.71,.92),fy);
  col=mix(col,mix(cc,hz,smoothstep(.45,0.,fy)*.5),cm);
  for(int j=0;j<18;j++){
    float fj=1.-float(j)/17.;                // 1 = top (drawn first, furthest back)
    float h1=hs(vec2(sd,float(j)));float h2=hs(vec2(float(j),sd+3.1));
    float hw=w*(.25+1.*sqrt(1.-fj));        // dome envelope: narrow crown, broad base
    vec2 c=base+vec2((h1-.5)*1.7*hw,-hgt*fj+(h2-.5)*w*.25);
    float r=w*(.30+.22*(1.-fj))*(.75+.5*h2);
    // macro light: crown and sun side get the most sun
    float lt=clamp(.45+.75*fj+.3*sign(SP.x-c.x)*(1.-fj),0.,1.);
    float haze=smoothstep(base.y-hgt*.55,base.y+.03,c.y)*.5;
    sbBillow(col,p,c,r,fj,lt,e,SP,hz,haze);
  }
}

vec4 skyL(vec2 uv,float asp,float t){
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 SP=vec2(SUN.x*asp,SUN.y);
  vec2 dv=p-SP;float d=length(dv);
  vec3 col=skyGrad(uv.y,uv.x);
  vec3 hz=skyGrad(.64,uv.x);

  // ---- soft cinematic light rays fanning from the sun ----
  vec2 nd=dv/max(d,1e-4);                                      // seam-free angular coordinate
  float ry=vn(nd*3.2+vec2(t*.05,-t*.04))*.6+vn(nd*8.5+vec2(4.-t*.08,t*.07))*.4;
  ry=smoothstep(.4,1.,ry);
  float rfall=exp(-d*1.7)*smoothstep(.03,.2,d);
  col+=vec3(1.,.95,.84)*ry*rfall*.17;

  // ---- thin high cirrus streaks: brushed ridged filaments, broken into patches ----
  vec2 cq=vec2(p.x*.96-p.y*.28,p.y*.96+p.x*.28);              // slight diagonal tilt
  float cw=vn(cq*vec2(5.,2.5)+vec2(t*.01,0.));
  float ci=fbm(vec2(cq.x*3.-t*.006,cq.y*26.+cw*2.2));
  float ri=1.-abs(ci-.5)*2.;
  float cs=pow(ri,5.)*smoothstep(.35,.75,cw);
  float cmask=smoothstep(.02,.10,uv.y)*smoothstep(.44,.26,uv.y)*mix(.35,1.,smoothstep(.1,.4,abs(uv.x-.42)));
  col=mix(col,mix(vec3(.90,.95,1.),vec3(1.,.97,.9),exp(-d*4.)),clamp(cs*cmask*.85,0.,.7));

  // ---- tiny distant floating islands / spires in the haze ----
  for(int k=0;k<4;k++){
    float fk=float(k);
    vec2 ic=vec2(.30+fract(fk*.37+.12)*.42+.02*sin(t*.01+fk*1.7),.43+.10*hs(vec2(fk,7.))+.003*sin(t*.3+fk*2.));
    float s=(.008+.006*hs(vec2(fk,2.)))*(.6+.8*(ic.y-.43)/.1);
    vec2 q=(p-vec2(ic.x*asp,ic.y))/s;
    float isl=0.;
    if(abs(q.x)<1.6&&q.y>-2.6&&q.y<1.6){
      // flat top, rounded rocky underside (not a cone)
      float top=smoothstep(1.05,.95,abs(q.x))*smoothstep(-.1,0.,q.y);
      float bot=(.3+.6*(1.-q.x*q.x))*(.8+.4*vn(vec2(q.x*6.,fk*3.)));
      isl=top*smoothstep(bot+.06,bot-.06,q.y);
      // a little cluster of towers and one tall spire
      for(int sp=0;sp<4;sp++){
        float fs=float(sp);
        float sx=(hs(vec2(fk,fs+1.))-.5)*1.4;
        float bh=.25+.55*hs(vec2(fs,fk+5.))+(sp==0?1.1:0.);
        float bw=sp==0?.07:.12+.1*hs(vec2(fs+2.,fk));
        float tip=clamp((q.y+bh+bw*2.)/(bw*3.),0.,1.);   // tapered roof/spire tip
        isl=max(isl,step(abs(q.x-sx),bw*tip)*step(-bh-bw*2.,q.y)*step(q.y,.02));
      }
    }
    vec3 ico=mix(hz,vec3(.52,.66,.86),.42);
    col=mix(col,ico,isl*.45);
  }

  // ---- towering cumulus at the sides (Shinkai style) ----
  float n=fbm3(p*vec2(38.,36.)+vec2(t*.015,-t*.008));
  float ce=(n-.5)*.045+(vn(p*11.+vec2(-t*.01,4.))-.5)*.02;   // cauliflower edge, absolute units
  float dr=sin(t*.025)*.03;
  sbTower(col,p,vec2(.03+dr*.4,.66),.40,.115,1.,ce,SP,hz);      // big left tower
  sbTower(col,p,vec2(.13+dr*.4,.67),.20,.075,4.,ce,SP,hz);      // smaller left companion
  sbTower(col,p,vec2(asp-.02-dr*.3,.67),.30,.10,7.,ce,SP,hz);   // right tower under the sun
  sbTower(col,p,vec2(asp*.62-dr*.3,.69),.11,.05,9.,ce,SP,hz);   // low distant right

  // ---- distant horizon cloud bank (atmospheric, pale) ----
  float px=p.x+t*.003;
  float hp=.585+.025*vn(vec2(px*14.,1.))+.018*vn(vec2(px*37.,3.))-.012*(n-.5);
  float bm=smoothstep(hp-.004,hp+.006,p.y);
  float bl=smoothstep(.03,.0,p.y-hp);
  vec3 bcol=mix(vec3(.74,.80,.94),vec3(1.,.96,.88),bl*.85);
  bcol=mix(bcol,vec3(.94,.97,1.),smoothstep(hp,.72,p.y)*.8);
  col=mix(col,bcol,bm*.9);

  // ---- the sun: brilliant core + bloom (over everything, light wraps cloud edges) ----
  col+=vec3(1.,.93,.78)*exp(-d*5.)*.22;
  col+=vec3(1.,.97,.9)*exp(-d*16.)*.55;
  col+=vec3(1.)*exp(-d*55.)*.6;
  col=mix(col,vec3(1.,1.,.98),smoothstep(.024,.016,d));
  // haze lift near the horizon
  col=mix(col,vec3(.96,.98,1.),smoothstep(.62,.78,uv.y)*.5);
  return vec4(clamp(col,0.,1.),1.);
}

// FLOATING ISLANDS + ARCHITECTURE. Pure 2D painter's illusion: flat cel tones (lit / half / shadow),
// rim bands, overlapping silhouettes and atmospheric perspective. No normals, no relief, no raymarch.
float cSat(float x){return clamp(x,0.,1.);}
vec3 cHaze(vec2 p,float asp){vec2 s=vec2(SUN.x*asp,SUN.y);float g=exp(-length(p-s)*4.5);
  return mix(mix(vec3(.70,.79,.93),vec3(.80,.85,.94),cSat(p.y*1.4)),vec3(1.,.90,.76),g*.8);}

// ---- one building of a castle; q.x right, q.y UP from the base; L=+1 when sun is to the right
vec4 cBuild(vec2 q,float bx,float w,float h,float ty,float sd,float L,float ps,float t,float det){
  float dx=q.x-bx,ax=abs(dx);
  float rt=h;vec4 o=vec4(0.);
  // roof / crown
  float roof=0.,spH=0.;
  if(ty<1.){ // cone roof with flared eave
    float ew=w*1.18,rh=w*2.9;float yy=q.y-h;
    roof=cSat((ew*(1.-yy/rh)-ax)/ps)*step(-.012,yy)*cSat((rh-yy)/ps);rt=h+rh;spH=.22;
  }else if(ty<2.){ // dome on drum + lantern
    float r=w*.95;float dd=length(vec2(dx,(q.y-h)*1.08));
    roof=cSat((r-dd)/ps)*step(h-.01,q.y);
    float lan=cSat((w*.22-ax)/ps)*step(h,q.y)*cSat((h+r*1.45-q.y)/ps);
    roof=max(roof,lan);rt=h+r*1.45;spH=.14;
  }else{ // crenellated top + small turret cone
    float cr=step(.5,fract(dx/.05+.25))*step(q.y,h+.035)*step(h-.01,q.y)*step(ax,w);
    float tw=w*.45,th=w*2.2;float yy=q.y-h;
    float tc=cSat((tw*(1.-yy/th)-ax)/ps)*step(0.,yy);
    roof=max(cr,tc);rt=h+th;spH=.12;
  }
  float sy=q.y-rt;float spire=cSat((.010*(1.-sy/spH)-ax)/ps)*step(-.01,sy)*step(sy,spH);
  float tier=h*.40;float wb=q.y<tier?w*1.22:w;
  float ledge=step(abs(q.y-tier-.012),.014)*cSat((w*1.32-ax)/ps);
  float body=max(cSat((wb-ax)/ps)*cSat((h-q.y)/ps)*step(-.2,q.y),ledge);
  float flag=0.;
  if(w>.13){vec2 fq=vec2(q.x-bx,q.y-rt-spH*.78);float fl=fq.x*-L;
    float wave=.012*sin(fl*60.-t*5.)*cSat(fl/.03);
    flag=step(0.,fl)*step(fl,.16)*step(abs(fq.y-wave+fl*.08),.032*(1.-fl/.18));}
  float m=max(max(max(body,roof),spire),flag);
  if(m<.002)return o;
  bool lit=dx*L>-w*.05;
  if(flag>.5&&body<.5&&roof<.5)return vec4(mix(vec3(.86,.30,.28),vec3(1.,.55,.42),step(.5,fract((q.x-bx)*14.-t*2.))*.0+.3),1.);
  vec3 c;
  if(body>.5&&q.y<h){
    float tone=hs(vec2(sd,3.3));
    vec3 cl=mix(vec3(.98,.92,.82),vec3(.95,.88,.80),tone),cs=mix(vec3(.58,.58,.74),vec3(.62,.58,.72),tone);
    c=lit?cl:cs;
    if(!lit)c=mix(c,vec3(.74,.62,.64),cSat(1.-q.y/h)*.35);                 // warm bounce low on shadow face
    if(lit&&ax>wb-.014)c=vec3(1.,.96,.86)+.04;                             // sun rim strip
    if(q.y>h-.04)c*=.80;                                                   // eave shadow
    if(abs(dx*L+w*.05)<.006)c*=.9;                                        // corner line
    if(ledge>.5){c=lit?vec3(.90,.84,.76):vec3(.48,.48,.64);if(q.y>tier+.018)c=lit?vec3(1.,.95,.84):vec3(.66,.64,.78);}
    else if(q.y<tier&&q.y>tier-.03)c*=.82;                                // shadow under ledge
    if(det>.5&&ledge<.5){ // windows: narrow arched slots, sparse, some warmly lit
      float nc=w>.11?2.:1.;float cxw=nc>1.5?sign(dx)*w*.42:0.;
      float fy=fract((q.y-tier)/.20);vec2 id=vec2(cxw,floor((q.y-tier)/.20));
      float fx=(dx-cxw)/.015;
      float win=step(abs(fx),1.)*step(.22,fy)*step(fy,.80)*step(length(vec2(fx,max(fy-.66,0.)*7.)),1.);
      win*=step(tier+.04,q.y)*step(q.y,h-.10);
      if(q.y<tier){float f2=fract(q.y/.17);float fx2=(dx-sign(dx)*wb*.5)/.014;
        win=step(abs(fx2),1.)*step(.3,f2)*step(f2,.72)*step(.05,q.y);id=vec2(sign(dx),floor(q.y/.17)+9.);}
      // round rose window under the eave of the big keep
      float rr=length(vec2(dx,q.y-h+.13));if(w>.13&&rr<.04){win=step(rr,.03);id=vec2(77.);if(win<.5)c=lit?vec3(.80,.72,.64):vec3(.46,.44,.60);}
      if(win>.5){float hh=hs(id+sd*7.1);
        float tw=.8+.2*sin(t*(.7+1.6*hh)+hh*50.);tw*=step(.05,fract(t*.04+hh*7.))*.35+.65;
        c=hh>.45?vec3(1.,.72,.38)*tw:(lit?vec3(.48,.52,.66):vec3(.30,.32,.47));}
    }
  }else if(spire>.5&&roof<.5){c=lit?vec3(1.,.86,.52):vec3(.62,.50,.42);}
  else{ // roof: slate teal, cel split
    c=lit?vec3(.42,.64,.70):vec3(.20,.29,.43);
    if(ty<1.)c*=1.-.10*step(.72,fract((q.y-h)/.055));                      // shingle courses
    if(lit&&ty<1.&&ax>w*.9*(1.-(q.y-h)/(w*2.9))-.012)c=vec3(.80,.86,.80);  // rim on cone edge
    if(ty>=1.&&ty<2.&&lit&&length(vec2(dx,(q.y-h)*1.08))>w*.95-.02&&q.y>h+.005)c=vec3(.82,.88,.82);
  }
  return vec4(c,m);
}

// ---- a castle on an island top; q in castle units (x right, y up)
vec4 cCastle(vec2 q,float sd,float L,float ps,float t,float det){
  vec4 o=vec4(0.);
  if(abs(q.x)>1.2||q.y>2.5||q.y<-.3)return o;
  // rear row of towers, painted paler (atmospheric depth inside the castle itself)
  for(int i=0;i<3;i++){
    float fi=float(i);float h1=hs(vec2(fi,sd+5.1));
    float bx=(fi-1.)*.42+(h1-.5)*.1;float h=(fi==1.?1.55:1.05)*(.85+.3*h1);
    vec4 b=cBuild(q-vec2(0.,.15),bx,.075+.03*h1,h,fi==1.?0.:mod(fi+floor(h1*2.),3.),sd+fi+20.,L,ps,t,0.);
    b.rgb=mix(b.rgb,vec3(.78,.83,.93),.42);o=over(o,b);
  }
  // main hall mass behind the towers (unifies the silhouette)
  {float ax=abs(q.x);float hb=cSat((.62-ax)/ps)*cSat((.52-q.y)/ps)*step(-.3,q.y);
   float rf=step(.5,q.y)*cSat((.27*(1.-ax/.68)-(q.y-.5))/ps);
   float m=max(hb,rf);
   if(m>.01){vec3 c;
     if(rf>.5&&q.y>.515){c=q.x*L>0.?vec3(.40,.60,.67):vec3(.21,.30,.44);if(q.x*L>0.&&abs(q.x)<.012)c=vec3(.8,.85,.8);}
     else{c=q.x*L<-.38?vec3(.62,.60,.75):vec3(.90,.84,.78);if(q.y>.47)c*=.8;
       vec2 g=vec2(q.x/.1+.5,q.y/.22);vec2 f=fract(g);
       if(step(abs(f.x-.5),.14)*step(.3,f.y)*step(length(vec2(f.x-.5,max(f.y-.6,0.))),.14)*step(f.y,.78)*step(.05,q.y)*step(q.y,.44)>.5){
         float hh=hs(floor(g)+sd);c=hh>.55?vec3(1.,.72,.40)*(.85+.15*sin(t*.9+hh*40.)):vec3(.34,.35,.50);}}
     o=over(o,vec4(c,m));}}
  for(int i=0;i<7;i++){
    float fi=float(i);float sg=mod(fi,2.)<.5?1.:-1.;float k=floor((fi+1.)/2.);
    float h1=hs(vec2(fi,sd)),h2=hs(vec2(fi,sd+1.3)),h3=hs(vec2(fi,sd+2.7));
    float bx=sg*k*.27+(h1-.5)*.07;
    float h=(1.30-.30*k)*(.78+.42*h2);float w=(i==0?.15:.07+.05*h3);
    float ty=i==0?0.:floor(h3*2.99);
    if(i==1)ty=1.;
    o=over(o,cBuild(q,bx,w,h,ty,sd+fi,L,ps,t,det));
  }
  // front terrace wall with arcade
  float wh=.24;float ax=abs(q.x);
  float wall=cSat((.98-ax)/ps)*cSat((wh-q.y)/ps)*step(-.3,q.y);
  float cren=step(.5,fract(q.x/.045))*step(wh,q.y)*step(q.y,wh+.03)*step(ax,.98);
  float wm=max(wall,cren);
  if(wm>.01){
    vec3 c=vec3(.88,.82,.76);
    if(q.x*L<-.45)c=vec3(.66,.64,.76);
    if(q.y>wh-.03&&q.y<wh)c*=.8;
    float f=fract(q.x/.11+.5),cx=f-.5;vec2 aid=vec2(floor(q.x/.11+.5),sd);
    float arch=step(abs(cx),.3)*step(.02,q.y)*step(length(vec2(cx*1.,max(q.y/.11-1.05,0.)*.9)),.3)*step(q.y,.17);
    if(arch>.5){float hh=hs(aid);c=hh>.62?vec3(1.,.76,.45)*(.85+.15*sin(t*1.3+hh*30.)):vec3(.36,.36,.50);}
    o=over(o,vec4(c,wm));
  }
  // cypress trees in front of the wall
  for(int j=0;j<4;j++){
    float fj=float(j);float hh=hs(vec2(fj,sd+11.));
    float tx=-.85+fj*.55+(hh-.5)*.18;float th=.20+.14*hh;
    vec2 d=vec2((q.x-tx)/.05,(q.y+.02)/th);
    float e=length(vec2(d.x,(d.y-.5)*2.));
    float tm=cSat((1.-e)*.05/ps*2.);
    if(tm>.01){vec3 c=(q.x-tx)*L>-.01?vec3(.38,.55,.30):vec3(.13,.27,.25);o=over(o,vec4(c,tm));}
  }
  return o;
}

float cBot(float u,float ty,float D,float sd){float A=max(1.-u*u,0.);
  return ty+D*(.26*sqrt(A)+.74*pow(A,3.)*(.55+.6*vn(vec2(u*2.3,sd))))
           +D*.30*pow(vn(vec2(u*9.,sd+2.)),3.)*A+D*.05*vn(vec2(u*38.,sd+4.))*A;}
// ---- floating island. a=(cx,ty,W) b=(D,S,seed); hz = haze 0..1; det = detail level
vec4 cIsland(vec2 p,vec3 a,vec3 b,float hz,float t,float det,float asp,float wf){
  float cx=a.x,ty=a.y,W=a.z,D=b.x,S=b.y,sd=b.z;
  float ps=.0014;
  float L=sign(SUN.x*asp-cx);
  vec4 o=vec4(0.);
  if(p.x<cx-W*1.05||p.x>cx+W*1.05||p.y<ty-S*2.6||p.y>ty+D*2.)return o;
  float u=(p.x-cx)/W,au=abs(u);
  // architecture
  if(p.y<ty+.01&&S>0.){
    o=cCastle(vec2((p.x-cx)/S,(ty+.006-p.y)/S),sd,L,ps/S,t,det);
  }
  // rock body
  float A=max(1.-u*u,0.);
  float ytop=ty+W*.22*smoothstep(.78,1.02,au)+W*.012*(vn(vec2(u*7.,sd+9.))-.5);
  float bot=cBot(u,ty,D,sd);float sl=abs(cBot(u+.01,ty,D,sd)-bot)/(.01*W);
  float bh=W*.07*pow(vn(vec2(u*11.,sd+6.)),2.)*step(au,.9)*A;              // bushes on the rim
  float ytg=ytop-bh;
  float rm=cSat((p.y-ytg)/ps+.5)*cSat((bot-p.y)/(ps*sqrt(1.+sl*sl))+.5);
  // grass cap + hanging greenery
  float gl=W*.03*(.6+.8*vn(vec2(u*9.,sd+5.)));
  float vl=pow(vn(vec2(u*75.,sd+7.)),7.)*D*.45*A+pow(vn(vec2(u*17.,sd+8.)),3.)*D*.10*A;
  if(rm>.002){
    float yn=cSat((p.y-ty)/D);float s=u*L;
    float n1=vn(vec2(u*5.,yn*1.3)+sd*3.1);
    float col=floor(u*7.+(vn(vec2(yn*2.2,sd))-.5)*1.4);float fo=(hs(vec2(col,sd))-.5)*.38;
    float v=s*.8-yn*.95+fo+(n1-.5)*.3+.16;
    vec3 cL=mix(vec3(.92,.76,.58),vec3(.84,.64,.52),yn),cM=mix(vec3(.62,.50,.52),vec3(.50,.42,.50),yn),cS=vec3(.30,.28,.42);
    vec3 c=mix(cS,mix(cM,cL,smoothstep(.10,.13,v)),smoothstep(-.26,-.23,v));
    if(det>.5)c*=.93+.14*fbm3(vec2(u*5.,p.y*26.)+sd);
    float n2=vn(vec2(u*30.,yn*2.)+sd*5.7);
    c*=1.-.22*smoothstep(.70,.76,n2);                                         // thin vertical crevices
    if(v>.12)c=mix(c,vec3(1.,.86,.66),.35*step(.86,fract(u*7.+(vn(vec2(yn*2.2,sd))-.5)*1.4)));  // lit facet edges
    float e=(bot-p.y)/D;
    if(v>-.1&&e<.045&&s>.0)c=mix(c,vec3(1.,.84,.60),.85);                    // sun rim on the underside
    else if(e<.03)c=mix(c,vec3(.60,.64,.82),.55);                             // cool cloud-sea bounce
    if(au>.8&&s>.0&&p.y-ytop<W*.07*smoothstep(.8,1.,au)+.004)c=mix(c,vec3(1.,.86,.62),.7); // lit shoulder
    // greenery
    float gy=ytop+gl,gv=gy+vl;
    if(p.y<gv){
      float gn=vn(vec2(u*6.,sd+3.));bool gli=s+(gn-.5)*.6>-.15;
      vec3 gc=gli?vec3(.54,.69,.35):vec3(.16,.32,.31);
      if(p.y<ytop){gc=gli?vec3(.47,.64,.34):vec3(.15,.30,.30);if(gli&&p.y-ytg<.003)gc=vec3(.80,.88,.52);}
      else if(p.y>gy)gc=mix(gc,vec3(.14,.27,.28),.5);
      else if(gli&&p.y-ytop<.003)gc=vec3(.86,.90,.56);
      c=mix(c,gc,cSat((gv-p.y)/ps));
    }
    // subtle mist on the deep underside
    c=mix(c,cHaze(p,asp),.28*smoothstep(.35,1.,yn));
    o=over(o,vec4(c,rm));
  }
  // waterfalls spilling off the top
  for(int k=0;k<2;k++){
    if(float(k)>=wf)break;
    float uw=(k==0?.66:-.12)+(hs(vec2(sd,float(k)))-.5)*.1;uw*=L;
    float Aw=max(1.-uw*uw,0.);
    float x0=cx+uw*W,yt=ty+W*.012;float yy=p.y-yt;
    float len=D*1.25;
    if(yy>0.&&yy<len){
      float ww=W*(.028+.045*yy/len);float dxw=p.x-x0-W*.01*sin(yy*40.);
      float m=cSat((ww-abs(dxw))/ps);
      if(m>.01){
        float st=vn(vec2(dxw/ww*3.,yy*30.-t*3.));float st2=vn(vec2(dxw/ww*7.,yy*60.-t*5.));
        float fade=1.-smoothstep(len*.45,len,yy);
        float al=m*fade*(.7+.3*st)*(.85+.15*st2);
        vec3 wc=mix(vec3(.80,.88,.96),vec3(1.,.97,.90),step(0.,dxw*L))*(.92+.12*st2);
        if(abs(dxw)>ww*.7)al*=.6;
        o=over(o,vec4(wc,al));
      }
    }
    // mist puff at the fall's end
    vec2 mp=(p-vec2(x0,yt+len*.72))/vec2(W*.2,D*.3);float md=dot(mp,mp);
    if(md<1.){float mm=(1.-md)*(.35+.3*vn(mp*3.+vec2(0.,-t*.6)));o=over(o,vec4(vec3(.95,.96,.99),mm*.6));}
  }
  o.rgb=mix(o.rgb,cHaze(p,asp),hz);
  return o;
}

// ---- thin stone bridge from a to b (P space), arched up by ar
vec4 cBridge(vec2 p,vec2 a,vec2 b,float ar,float th,float hz,float asp){
  if(p.x<min(a.x,b.x)||p.x>max(a.x,b.x))return vec4(0.);
  float f=(p.x-a.x)/(b.x-a.x);
  float yd=mix(a.y,b.y,f)-ar*sin(3.14159*f);
  float n=floor(abs(b.x-a.x)/(th*5.))+1.;
  float sc=abs(sin(3.14159*f*n));
  float yb=yd+th+th*1.6*(1.-sqrt(sc));
  float ps=.0012;
  float m=cSat((p.y-(yd-th*.55))/ps+.5)*cSat((yb-p.y)/ps+.5);
  if(m<.01)return vec4(0.);
  vec3 c=vec3(.84,.78,.74);
  if(p.y<yd-th*.2)c=vec3(.98,.90,.76);              // lit parapet top
  else if(p.y>yd+th*.6)c=vec3(.52,.50,.64);         // arch underside in shadow
  if(p.y<yd&&p.y>yd-th*.2)c*=.8;
  vec4 o=vec4(c,m);o.rgb=mix(o.rgb,cHaze(p,asp),hz);return o;
}

vec4 cityL(vec2 uv,float asp,float t){
  vec2 p=vec2(uv.x*asp,uv.y);
  float X=asp; // screen width in P units
  vec4 o=vec4(0.);
  float b1=sin(t*.31)*.004,b2=sin(t*.23+2.)*.0035,b3=sin(t*.19+4.)*.002,b4=sin(t*.27+1.)*.0025;
  // far haze islands near the horizon
  o=over(o,cIsland(p,vec3(X*.46,.585+b3,.040),vec3(.05,.022,3.),.78,t,0.,asp,0.));
  o=over(o,cIsland(p,vec3(X*.72,.615-b3,.028),vec3(.035,.016,7.),.82,t,0.,asp,0.));
  o=over(o,cIsland(p,vec3(X*.20,.630+b4*.5,.032),vec3(.04,.0,5.),.84,t,0.,asp,0.));
  o=over(o,cBridge(p,vec2(X*.46+.033,.586+b3),vec2(X*.72-.02,.612-b3),.012,.0016,.82,asp));
  // mid-far island at the top
  o=over(o,cIsland(p,vec3(X*.50,.115+b4,.055),vec3(.075,.040,11.),.50,t,1.,asp,1.));
  // right hero (mid depth, low right)
  o=over(o,cIsland(p,vec3(X*.95,.575+b2,.105),vec3(.16,.085,17.),.14,t,1.,asp,1.));
  // small satellite rocks + bridges
  vec3 sa=vec3(X*.62,.600+b4,.019);
  o=over(o,cIsland(p,sa,vec3(.045,.0,23.),.22,t,1.,asp,0.));
  o=over(o,cBridge(p,vec2(sa.x+.013,sa.y+.001),vec2(X*.95-.088,.586+b2),.007,.0036,.16,asp));
  vec3 sb=vec3(X*.47,.415+b1*.7,.020);
  o=over(o,cIsland(p,sb,vec3(.045,.0,29.),.18,t,1.,asp,0.));
  o=over(o,cBridge(p,vec2(X*.12+.11,.398+b1),vec2(sb.x-.014,sb.y+.001),.006,.0042,.10,asp));
  // left hero (nearest)
  o=over(o,cIsland(p,vec3(X*.12,.39+b1,.125),vec3(.27,.125,41.),0.,t,1.,asp,2.));
  // a few small birds gliding on the breeze (left side, well away from the play lane)
  if(uv.x<.42&&uv.y>.05&&uv.y<.30){
    for(int i=0;i<4;i++){float fi=float(i);float h=hs(vec2(fi,4.2));
      vec2 bp=vec2(mod(.02+fi*.045+t*(.006+.002*h),.30)-.04,.11+.035*fi+.012*sin(t*.5+fi*2.));
      vec2 d=(p-vec2(bp.x,bp.y))/.006;float fl=sin(t*(6.+2.*h)+fi*3.);
      float ax=abs(d.x);float wy=d.y+ax*(.25+.55*fl)-.35*ax*ax;
      float bm=step(ax,1.)*smoothstep(.34,.12,abs(wy)+ax*.12);
      o=over(o,vec4(vec3(.25,.27,.38),bm*.85));}
  }
  return o;
}

// SEA OF CLOUDS + foreground wisps. Pure 2D painter's layering: every row is a silhouette of rounded
// domes (union of circle profiles along x), painted in flat tones: lit top band, lavender shadow body,
// luminous mist where the next row overlaps. No normals, no volumetrics. Rows composited front-to-back with early exit.

// union of rounded domes along x (x in cell units). returns heights at x and at x+sh (shifted copy for the light/shadow split)
vec2 cdome(float x,float sh,float seed,float tt){
  sh=clamp(sh,-.9,.9);float i=floor(x);vec2 h=vec2(0.);
  for(int k=-2;k<=2;k++){
    float c=i+float(k);
    float r1=hs(vec2(c,seed)),r2=hs(vec2(seed+3.1,c));
    float cx=c+.5+(r1-.5)*.6;
    float rad=(.62+.42*r2)*(1.+.09*sin(tt+r1*6.283));        // billows breathe gently
    float tall=.5+.7*r1*r1;                                   // each dome its own height
    vec2 u=(vec2(x,x+sh)-cx)/rad;
    h=max(h,rad*tall*sqrt(max(vec2(0.),1.-u*u)));
  }
  return h;
}

// one cloud row: straight colour + coverage
vec4 cloudRow(vec2 P,vec2 uv,float t,float z,float id,float n){
  float w=mix(.012,.26,pow(z,1.7));                           // billow cell width (perspective: far small)
  float sq=mix(.3,.8,z);                                      // far rows flatter
  float yb=CLOUDSEA+.008+(1.14-CLOUDSEA)*pow(z,1.75);         // row baseline
  yb+=(vn(vec2(P.x*4.+id*9.1+t*(.002+.028*z*z)*4.,id))-.5)*.5*(1.14-CLOUDSEA)*1.75*pow(z,.75)/10.; // rows undulate
  float hu=w*sq;                                              // dome unit height in uv
  if(uv.y<yb-hu*4.4)return vec4(0.);
  float spd=.002+.028*z*z;                                    // parallax drift (P units / s)
  float x=(P.x+t*spd)/w+id*17.3;
  float tt=t*.22+id;
  float lx=SUN.x-uv.x;                                        // light comes from the sun side
  float sh=-clamp(lx*1.2,-.45,.45);                           // shadow silhouette shifted away from the sun
  vec2 hb=cdome(x,sh,id*7.1,tt);
  vec2 hd=cdome(x*2.7+3.,sh*2.7,id*7.1+40.,tt*1.3)*mix(.22,.4,z); // smaller cauliflower billows riding the domes
  float env=vn(vec2(x*.21,id*3.7+t*.008));                    // groups: big mounds and low valleys along the row
  float amp=.4+mix(.7,2.1,smoothstep(.12,.4,z)*smoothstep(.9,.55,z))*env*env*env; // towering heads mid-distance, front stays low
  float fl=.1+.35*vn(vec2(x*.7,id*5.3));                      // valley floor undulates (no flat straight runs)
  if(z>.45)hd+=cdome(x*6.9+7.,sh*2.,id*7.1+60.,tt*1.7)*.12*smoothstep(.45,.8,z); // fine billows on near rows
  float H=(max(hb.x,fl)+hd.x*smoothstep(0.,.3,hb.x))*amp;
  float H2=(max(hb.y,fl)+hd.y*smoothstep(0.,.3,hb.y))*amp;
  float ytop=yb-H*hu+(n-.5)*hu*.05*z;                         // tiny painterly wobble on near edges
  float d=uv.y-ytop;                                          // depth below top edge (uv)
  float px=1.3/852.;
  float e=max(px*(1.+1.5*(1.-z)),hu*mix(.16,.012,z));                          // crisp-soft painted edge (softer when far/hazy)
  float cov=smoothstep(-e,e,d);
  if(cov<=0.)return vec4(0.);
  // light/shadow terminator: same silhouette shrunk, shifted, sitting a band lower; brush-wobbled
  float sx=exp(-abs(lx)*3.);                                  // sun proximity along x
  float band=hu*mix(.26,.2,z)*(.75+.6*sx);
  float ysh=yb-H2*hu+band+(n-.5)*hu*.1;
  float lit=smoothstep(hu*.014+px,-hu*.014-px,uv.y-ysh);
  float lg=clamp((uv.y-ytop)/max(ysh-ytop,1e-4),0.,1.);       // position within the lit band
  // lower billows inside the body: second silhouette with its own dimmer lit rim
  vec2 hs2=cdome(x*1.35+.5,sh*1.35,id*7.1+80.,tt*.8);
  float ysub=yb+hu*.5-max(hs2.x,.08)*hu*.8*amp;
  float dsub=uv.y-ysub;
  float sube=smoothstep(-e,e,dsub);
  float sub=sube*smoothstep(hu*.24,hu*.2,dsub+(n-.5)*hu*.2);
  // colours
  float haze=pow(1.-z,1.5);
  vec3 hazeC=mix(vec3(.82,.84,.93),vec3(1.,.9,.8),sx*.65);
  vec3 litC=mix(vec3(.99,.98,.95),vec3(1.,.89,.72),sx*.65);
  vec3 shC=mix(vec3(.5,.53,.77),vec3(.64,.58,.76),sx*.45);
  shC*=.96+.08*n;                                             // faint brush variation in shadow
  vec3 midC=mix(shC,litC,.38)+vec3(.03,0.,.02);
  vec3 mistC=mix(vec3(.86,.82,.92),vec3(1.,.86,.74),sx);
  float deep=smoothstep(ysh,ysh+hu*1.5,uv.y);
  vec3 c=mix(shC,mistC,deep*.8);                              // shadow body glowing into luminous mist below
  c=mix(c,shC*.9,sube*(1.-sub)*(1.-deep)*.5);                 // shade tucked under an inner billow
  c=mix(c,midC,sub);                                          // inner billow rims catch reflected light
  c=mix(c,litC*mix(vec3(1.),vec3(.95,.91,.93),lg*lg),lit);   // lit band warms/cools slightly toward the terminator
  float rim=exp(-max(d,0.)/(hu*.05+px))*(.2+.8*sx);           // silver lining on the very top edge
  c+=vec3(1.,.86,.62)*rim*.25*z;
  c=mix(c,hazeC,haze*.9);                                     // atmospheric perspective
  return vec4(c,cov*mix(.6,1.,smoothstep(0.,.3,z)));
}

vec4 wisp(vec2 uv,float asp,float t,vec2 cen,vec2 sz,float sd){
  vec2 q=(uv-cen)/sz;
  float m=1.-dot(q,q);
  if(m<=0.)return vec4(0.);
  float n=fbm(vec2(uv.x*asp*2.6-t*.025+sd,uv.y*19.+sd)+vec2(0.,t*.01));
  float a=smoothstep(.45,.85,n*.8+m*.5)*sqrt(m);
  vec3 c=mix(vec3(1.,.97,.9),vec3(.68,.68,.86),smoothstep(-.3,.9,q.y));
  return vec4(c,a*.85);
}

vec4 cloudsL(vec2 uv,float asp,float t){
  if(uv.y<CLOUDSEA-.13)return vec4(0.);
  vec2 P=vec2(uv.x*asp,uv.y);
  float n=fbm3(vec2(P.x*24.+t*.01,uv.y*60.));                // shared brush-texture noise
  vec3 col=vec3(0.);float T=1.;
  const int N=11;
  for(int i=N-1;i>=0;i--){                                    // front-to-back
    float z=float(i)/float(N-1);
    vec4 r=cloudRow(P,uv,t,z,float(i),n);
    col+=T*r.a*r.rgb;T*=1.-r.a;
    if(T<.004)break;
  }
  // thin haze lying on the far edge of the sea
  float hz=pow(smoothstep(CLOUDSEA-.06,CLOUDSEA+.012,uv.y),2.)*.3;
  vec3 hzC=mix(vec3(.84,.86,.94),vec3(1.,.9,.8),exp(-abs(SUN.x-uv.x)*3.));
  col+=T*hz*hzC;T*=1.-hz;
  vec4 o=vec4(col/max(1.-T,1e-4),1.-T);
  // soft wisps drifting in front at the edges
  float wx=sin(t*.045)*.05;
  o=over(o,wisp(uv,asp,t,vec2(.03+wx,.655),vec2(.34,.04),3.));
  o=over(o,wisp(uv,asp,t,vec2(1.-wx,.83),vec2(.36,.045),11.));
  return o;
}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,cityL(uv,asp,t));o=over(o,cloudsL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

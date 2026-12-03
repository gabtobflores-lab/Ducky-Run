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

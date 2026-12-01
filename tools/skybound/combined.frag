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

// one billow drawn as a flat painted disc with a sun-side crescent cap
void sbBillow(inout vec3 col,vec2 p,vec2 c,float r,float fj,float n,vec2 SP,vec3 hz,float haze){
  float e=(n-.5)*.42;
  float dd=length(p-c)/r+e;
  float m=smoothstep(1.,.9,dd);
  if(m<=0.)return;
  vec2 dir=normalize(SP-c);
  float ds=length(p-c+dir*r*.42)/r+e*.8;
  float lit=smoothstep(.93,1.06,ds);
  // shadow body: blue-lavender, darker low in the billow and low in the tower
  float ly=(p.y-c.y)/r;
  vec3 sh=mix(vec3(.50,.56,.80),vec3(.66,.70,.90),fj);
  sh*=mix(1.03,.88,smoothstep(-.3,.95,ly));
  // sunlit cap: cream -> near-white at the very rim
  vec3 li=mix(vec3(1.,.93,.80),vec3(1.,.99,.95),smoothstep(1.02,1.2,ds));
  float la=lit*(.45+.55*fj);
  vec3 b=mix(sh,li,la);
  // soft warm transition band between light and shadow (painted terminator)
  b+=vec3(.10,.05,.02)*smoothstep(.8,.95,ds)*(1.-lit)*fj;
  b=mix(b,hz,haze);
  col=mix(col,b,m);
}

void sbTower(inout vec3 col,vec2 p,vec2 base,float hgt,float w,float sd,float n,vec2 SP,vec3 hz){
  if(p.y<base.y-hgt-w*.8||abs(p.x-base.x)>w*1.6)return;
  for(int j=0;j<9;j++){
    float fj=1.-float(j)/8.;                 // 1 = top (drawn first, furthest back)
    float h1=hs(vec2(sd,float(j)));float h2=hs(vec2(float(j),sd+3.1));
    vec2 c=base+vec2((h1-.5)*w*(.5+.7*(1.-fj))+sin(fj*2.6+sd)*w*.18,-hgt*fj*(.92+.12*h2));
    float r=w*mix(.66,.30,fj)*(.85+.3*h2);
    float haze=smoothstep(base.y-hgt*.45,base.y+.02,c.y+r*.3)*.55;
    sbBillow(col,p,c,r,fj,n,SP,hz,haze);
  }
}

vec4 skyL(vec2 uv,float asp,float t){
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 SP=vec2(SUN.x*asp,SUN.y);
  vec2 dv=p-SP;float d=length(dv);
  vec3 col=skyGrad(uv.y,uv.x);
  vec3 hz=skyGrad(.64,uv.x);

  // ---- soft cinematic light rays fanning from the sun ----
  float ang=atan(dv.y,dv.x);
  float ry=vn(vec2(ang*7.,t*.12))*.65+vn(vec2(ang*19.+4.,-t*.21))*.35;
  ry=smoothstep(.35,.95,ry);
  float rfall=exp(-d*2.4)*smoothstep(.02,.12,d);
  col+=vec3(1.,.95,.82)*ry*rfall*.16;

  // ---- thin high cirrus streaks (calmer in the centre) ----
  vec2 cq=vec2(p.x*2.2+p.y*.9-t*.004,p.y*20.-p.x*3.);
  float cw=vn(p*vec2(6.,3.)+t*.01);
  float ci=fbm(cq+vec2(cw*1.6,0.));
  float cmask=smoothstep(.02,.12,uv.y)*smoothstep(.46,.24,uv.y)*mix(.45,1.,abs(uv.x-.45)*2.);
  float cs=smoothstep(.52,.78,ci)*cmask;
  col=mix(col,mix(vec3(.92,.96,1.),vec3(1.,.97,.9),exp(-d*4.)),cs*.42);

  // ---- tiny distant floating islands / spires in the haze ----
  for(int k=0;k<4;k++){
    float fk=float(k);
    vec2 ic=vec2(fract(.18+fk*.29+t*.0012)*1.2-.1,.47+.03*hs(vec2(fk,7.))+.004*sin(t*.3+fk*2.));
    float s=.012+.008*hs(vec2(fk,2.));
    vec2 q=(p-vec2(ic.x*asp,ic.y))/s;
    float isl=0.;
    if(abs(q.x)<2.&&q.y>-3.5&&q.y<2.5){
      float top=smoothstep(1.1,.9,abs(q.x))*smoothstep(-.15,0.,q.y);
      float bot=1.6*(1.-abs(q.x))*(.75+.5*vn(vec2(q.x*5.,fk)));
      isl=top*smoothstep(bot+.05,bot-.05,q.y);
      for(int sp=0;sp<3;sp++){
        float fs=float(sp);
        float sx=(hs(vec2(fk,fs+1.))-.5)*1.2;float sh=1.+2.*hs(vec2(fs,fk+5.));
        float sw=.13*(1.-clamp(-q.y/sh,0.,1.))+.02;
        isl=max(isl,smoothstep(sw,sw*.6,abs(q.x-sx))*step(-sh,q.y)*step(q.y,.05));
      }
    }
    vec3 ico=mix(hz,vec3(.52,.66,.86),.42);
    col=mix(col,ico,isl*.55);
  }

  // ---- towering cumulus at the sides (Shinkai style) ----
  float n=fbm3(p*vec2(26.,24.)+vec2(t*.015,-t*.008));
  float dr=t*.0025;
  sbTower(col,p,vec2(.03+dr*.4,.66),.40,.115,1.,n,SP,hz);      // big left tower
  sbTower(col,p,vec2(.13+dr*.4,.67),.20,.075,4.,n,SP,hz);      // smaller left companion
  sbTower(col,p,vec2(asp-.02-dr*.3,.67),.30,.10,7.,n,SP,hz);   // right tower under the sun
  sbTower(col,p,vec2(asp*.62-dr*.3,.69),.11,.05,9.,n,SP,hz);   // low distant right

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

vec4 cityL(vec2 uv,float asp,float t){return vec4(0.);}

vec4 cloudsL(vec2 uv,float asp,float t){return vec4(0.);}

void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=skyL(uv,asp,t);o.a=1.;o=over(o,cityL(uv,asp,t));o=over(o,cloudsL(uv,asp,t));
  vec3 c=o.rgb;c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

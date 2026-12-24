// Autumn, rendered for real: a valley at golden hour. A heightfield world (eroded hills, a lake, far ridges) carries a forest of
// thousands of individual crowns (maples, oaks, birches, a few evergreens), each its own colour, lit by a low sun with soft
// shadows, translucent backlit leaves, valley mist, aerial perspective, and a sky of golden-hour clouds. Baked offline (bake.js);
// variant 0 = the picture, variant 1 = the animation mask (R water, G mist, B sky clouds, A sunlit leaf shimmer).
const float ASP=1800./2600.;
const float WL=0.;                                        /* lake level */
const float CS=7.5;                                       /* forest cell size (m) */
vec3 L;
float hsh(vec2 p){vec3 p3=fract(vec3(p.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float vn(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hsh(i),hsh(i+vec2(1,0)),f.x),mix(hsh(i+vec2(0,1)),hsh(i+vec2(1,1)),f.x),f.y);}
vec3 noised(vec2 x){vec2 p=floor(x),f=fract(x);vec2 u=f*f*(3.-2.*f),du=6.*f*(1.-f);
  float a=hsh(p),b=hsh(p+vec2(1,0)),c=hsh(p+vec2(0,1)),d=hsh(p+vec2(1,1));
  return vec3(a+(b-a)*u.x+(c-a)*u.y+(a-b-c+d)*u.x*u.y,du*(vec2(b-a,c-a)+(a-b-c+d)*u.yx));}
const mat2 M2=mat2(.8,-.6,.6,.8);
float fbm(vec2 p){float v=0.,a=.5;for(int k=0;k<5;k++){v+=a*vn(p);p=M2*p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
float fbm3(vec2 p){float v=0.,a=.5;for(int k=0;k<3;k++){v+=a*vn(p);p=M2*p*2.03+vec2(1.7,9.2);a*=.5;}return v;}
/* eroded terrain: derivative-damped fbm (ridges stay sharp, slopes smooth, like real weathered hills) */
float efbm(vec2 p,int oct){float a=0.,b=1.;vec2 d=vec2(0.);for(int i=0;i<9;i++){if(i>=oct)break;vec3 n=noised(p);d+=n.yz;a+=b*n.x/(1.+dot(d,d));b*=.5;p=M2*p*2.;}return a;}
float valleyX(float z){return 120.*sin(z/900.+1.)+60.*sin(z/370.);}
float terr(vec2 xz,int oct){
  float h=efbm(xz/1100.+vec2(3.7,1.2),oct)*330.;
  float v=abs(xz.x-valleyX(xz.y));
  float val=smoothstep(60.,900.,v);
  h=h*mix(.10,1.,val)+mix(4.,150.,val)-30.+12.*vn(xz/90.);           /* a broad valley floor */
  float rv=abs(xz.x-valleyX(xz.y)+40.*sin(xz.y/210.));h-=34.*smoothstep(105.,12.,rv)*smoothstep(-200.,300.,xz.y);  /* a winding river */
  h-=34.*smoothstep(560.,200.,length((xz-vec2(valleyX(1800.),1800.))*vec2(.85,.42)));                              /* widening into a lake */
  h+=smoothstep(2500.,9000.,xz.y)*(1.-smoothstep(9000.,16000.,xz.y)*.3)*1100.*efbm(xz/2600.+vec2(9.1,4.),oct>4?oct-2:2); /* far blue ranges */
  return h;}
/* forest: one crown per cell (most cells), shaped by species; returns crown height above ground, plus per-tree info */
float forestDens(vec2 xz){return smoothstep(.32,.5,vn(xz/260.)+.25*vn(xz/60.));}
float canopy(vec2 xz,float g,out vec4 info){
  info=vec4(0.);if(g<WL-4.||g>720.)return 0.;                  /* trees right down to the shore, crowns leaning over the water */
  float best=0.;vec2 c0=floor(xz/CS);
  float dn=forestDens(xz)*mix(.5,1.,smoothstep(-3.,10.,g-WL))*smoothstep(720.,520.,g);
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 c=c0+vec2(float(i),float(j));float hs=hsh(c);if(hs>.42+.55*dn)continue;
    vec2 o=(vec2(hsh(c+3.1),hsh(c+7.7))-.5)*CS*.75;vec2 cp=(c+.5)*CS+o;
    float sp=vn(cp/140.+5.)+.35*(hsh(c+9.)-.5);                         /* species patches */
    float ever=step(.73-.55*smoothstep(330.,560.,g),vn(cp/140.+5.)+.12*vn(cp/35.))*step(.12,hsh(c+4.4));   /* evergreens grow in whole stands */            /* evergreens grow in patches */
    float R=CS*(.62+.36*hsh(c+1.3));float Ht=(14.+7.*hsh(c+5.5)+3.*vn(cp/60.))*mix(.35,1.,smoothstep(-2.,14.,g-WL));   /* lower, scrubbier trees along the banks */   /* crowns merge into one soft canopy */
    vec2 dv=(xz-cp)/R;float r=length(dv)*(1.+.42*(vn(dv*2.2+hs*40.)-.5)+.18*(vn(dv*5.5+hs*17.)-.5));if(r>=1.)continue;   /* an irregular crown outline */
    float h;if(ever>.5){h=Ht*(1.-.55*pow(r,2.));}else{float Rv=R*.62;h=Ht-Rv+Rv*sqrt(1.-r*r);}
    if(h>best){best=h;info=vec4(hsh(c+2.2),sp,r,ever);}}
  return best;}
float H(vec2 xz,int oct,out vec4 info,out float g){g=terr(xz,oct);float c=canopy(xz,g,info);float lf=0.;
  if(c>0.){lf=((fbm3(xz*.3+info.x*9.)-.5)*.75+(vn(xz*1.5)-.5)*.15)*(1.-info.w*.4);}           /* leaf clumps: the crown's surface breaks into clusters */
  return max(g+c+lf*step(.01,c),WL);}
float Hs(vec2 xz,int oct){vec4 i;float g;return H(xz,oct,i,g);}
float Hc(vec2 xz){float g=terr(xz,5);vec4 i;return max(g+canopy(xz,g,i),WL);}  /* cheap: for shadows */
float march(vec3 ro,vec3 rd,float tmax,out float tr){float t=1.;tr=0.;float lh=0.,ly=0.;
  for(int i=0;i<520;i++){vec3 p=ro+rd*t;float oc=t<3000.?7.:5.;float h=Hs(p.xz,int(oc));float d=p.y-h;
    if(d<.002*t){tr=t;break;}
    t+=max(d*(t<1500.?.32:.45),.01+t*.0015);if(t>tmax)break;}
  return t;}
float shadow(vec3 p){float s=1.,t=.6;for(int i=0;i<56;i++){vec3 q=p+L*t;float h=Hc(q.xz);float d=q.y-h;s=min(s,7.*d/t);if(s<.01)break;t+=clamp(d*.6,.4,40.);if(t>2500.)break;}return clamp(s,0.,1.);}
vec3 sunCol(){return vec3(1.,.62,.33)*5.2;}
vec3 skyBase(vec3 rd){float y=rd.y;float sd=max(dot(rd,L),0.);
  float az=dot(normalize(rd.xz),normalize(L.xz))*.5+.5;
  vec3 zen=vec3(.05,.15,.46),mid=vec3(.18,.38,.78),hor=mix(vec3(.62,.66,.74),vec3(1.30,.82,.48),pow(az,4.));
  vec3 c=mix(hor,mid,smoothstep(0.,.12,y));c=mix(c,zen,smoothstep(.08,.5,y));
  c+=vec3(1.,.52,.22)*pow(sd,22.)*.35*(1.-smoothstep(0.,.4,y)*.5)+vec3(1.,.68,.38)*pow(sd,320.)*.45+vec3(1.,.85,.6)*pow(sd,5000.)*1.6;
  c+=vec3(.9,.45,.2)*.22*pow(az,6.)*exp(-y*9.);                       /* the warm band low along the horizon toward the sun */
  return c;}
vec4 clouds(vec3 ro,vec3 rd,out float cm){cm=0.;if(rd.y<.005)return vec4(0.);
  float tc=(2600.-ro.y)/rd.y;vec2 uv=(ro+rd*tc).xz;
  vec2 q=uv/5200.;q+=vec2(fbm3(q*1.7),fbm3(q*1.7+4.))*.5;
  float cov=.6+.1*vn(uv/20000.);
  float d=fbm(q*1.6+vec2(2.,7.))*.65+fbm(q*5.+vec2(5.,1.))*.35;float dd=smoothstep(cov-.06,cov+.16,d);
  float ci=smoothstep(.62,.95,fbm(vec2(uv.x/9000.,uv.y/2500.)+vec2(9.,3.)))*.45;      /* thin streaks of cirrus higher up */
  dd=max(dd,ci*(1.-dd));
  vec2 sdir=normalize(L.xz);float dl=fbm((q+sdir*.04)*1.6+vec2(2.,7.))*.65+fbm((q+sdir*.04)*5.+vec2(5.,1.))*.35;float lit=clamp(.45+(d-dl)*9.,0.,1.); /* side toward the sun lit, far side in shade */
  float sd=max(dot(rd,L),0.);
  vec3 sh=vec3(.30,.33,.46),li=vec3(1.55,.90,.55)*1.15;
  vec3 col=mix(sh,li,lit*.85+.15)*(1.+pow(sd,8.)*2.5*(1.-dd*.6));        /* silver lining near the sun */
  col=mix(col,vec3(1.3,.85,.6)*1.2,(1.-dd)*.5*smoothstep(.3,1.,lit));
  float fade=smoothstep(.005,.10,rd.y);dd*=fade;cm=dd;
  return vec4(col,dd*.95);}
vec3 sky(vec3 ro,vec3 rd,out float cm){vec3 c=skyBase(vec3(rd.x,max(rd.y,0.),rd.z));vec4 cl=clouds(ro,rd,cm);c=mix(c,cl.rgb,cl.a);
  float sd=dot(rd,L);c+=(vec3(26.,20.,13.)*smoothstep(.999955,.99998,sd)+vec3(1.,.75,.45)*pow(max(sd,0.),20000.)*2.5)*(1.-cl.a*.85);  /* the sun's disc */
  return c;}
/* aerial perspective + valley mist (height fog integrated along the ray) */
vec3 atmo(vec3 c,vec3 ro,vec3 rd,float t,out float mist){float sd=max(dot(rd,L),0.);
  vec3 fc=mix(vec3(.36,.52,.86),vec3(1.25,.86,.58),pow(sd,14.)*.8);
  float fa=1.-exp(-t*.00004-pow(t/11000.,1.6));            /* clear air near, a gentle blue veil on the far ranges */
  float b=1./22.;float y0=ro.y-WL-2.;float ry=abs(rd.y)<1e-4?1e-4:rd.y;
  float mi=.00025*exp(-y0*b)*(1.-exp(-t*ry*b))/(ry*b);                   /* exponential mist hugging the valley floor */
  vec3 pm=ro+rd*min(t,3000.)*.6;mi*=smoothstep(.35,.75,fbm3(pm.xz/380.+vec2(3.,1.)))*2.;
  mist=1.-exp(-mi);
  c=mix(c,fc*1.05,fa);
  vec3 mc=mix(vec3(.72,.77,.90),vec3(1.6,1.08,.70),pow(sd,8.)*.9);
  return mix(c,mc,mist*.85);}
vec3 leafCol(vec4 info,vec2 xz){float k=info.x;
  vec3 crim=vec3(.26,.022,.02),scar=vec3(.38,.045,.018),burnt=vec3(.42,.12,.022),amber=vec3(.44,.22,.04),gold=vec3(.42,.28,.07),ever=vec3(.035,.075,.04);
  if(info.w>.5)return ever*(.85+.3*k);
  float pt=vn(xz/95.+3.)*.6+vn(xz/32.+8.)*.4;                               /* colour comes in soft masses, as stands of the same trees */
  float s=smoothstep(.22,.78,mix(pt,k,.14));vec3 c;
  if(s<.25)c=mix(crim,scar,s/.25);else if(s<.5)c=mix(scar,burnt,(s-.25)/.25);else if(s<.78)c=mix(burnt,amber,(s-.5)/.28);else c=mix(amber,gold,(s-.78)/.22);
  c=mix(c,vec3(.22,.20,.07),step(.78,fract(k*5.31))*.6);                 /* some crowns still olive */
  c=mix(c,vec3(.24,.12,.05),step(.86,fract(k*9.73))*.7);                  /* some already brown */
  c*=(.85+.3*k);                                                           /* each crown its own value */                                              /* gentle tone variation, no speckle */
  return c;}
vec3 shadeLand(vec3 p,vec3 rd,float t,out float shim){shim=0.;vec4 info;float g;int oc=t<2500.?8:6;
  float h=H(p.xz,oc,info,g);float e=max(.04,t*.0009);
  vec3 n=normalize(vec3(Hs(p.xz-vec2(e,0.),oc)-Hs(p.xz+vec2(e,0.),oc),2.*e,Hs(p.xz-vec2(0.,e),oc)-Hs(p.xz+vec2(0.,e),oc)));
  float et=14.+t*.004;vec3 nT=normalize(vec3(terr(p.xz-vec2(et,0.),6)-terr(p.xz+vec2(et,0.),6),2.*et,terr(p.xz-vec2(0.,et),6)-terr(p.xz+vec2(0.,et),6)));
  float slopeL=clamp(dot(nT,L)*2.2+.3,.12,1.25);
  bool tree=h>g+.6&&h>WL+.01;float sh=shadow(p+vec3(0.,.4,0.));
  float dif=clamp(dot(n,L),0.,1.);
  /* occlusion: how far the surface sits below its neighbours (gaps between crowns fall into deep shade) */
  float ao=0.;float r=2.2+t*.002;for(int k=0;k<6;k++){float a=float(k)*1.047;ao+=clamp((Hs(p.xz+vec2(cos(a),sin(a))*r,5)-h)/r,0.,1.5);}
  ao=clamp(1.-ao/6.*.8,0.,1.);
  vec3 alb,c;
  if(tree){alb=leafCol(info,p.xz);
    float wall=smoothstep(.05,2.2,h-p.y);n=normalize(mix(n,normalize(vec3(-rd.x,.6,-rd.z)),wall));  /* under the crown edge: no stretched texture, just soft shade */
    float wrap=clamp((dot(n,L)+.22)/1.22,0.,1.);
    float bk=pow(clamp(dot(rd,L),0.,1.),3.)*(1.-info.w*.7);                 /* light glowing through backlit leaves */
    float rim=0.;
    c=alb*sunCol()*(wrap*mix(.22,1.,sh)*.8*slopeL)+(alb*vec3(.28,.38,.66)+alb*alb*.5)*(.6+.4*n.y)*mix(.7,1.,ao)*1.05+alb*vec3(1.,.48,.14)*sunCol()*.06*wrap*sh*slopeL+alb*vec3(1.,.55,.25)*sunCol()*.35*(bk+rim*.4)*sh;
    c*=mix(.7,1.,ao);
    c*=mix(1.,.55,wall);                 /* the hidden lower crown and trunks: deep shade under the canopy */
    
    shim=clamp(dif*sh*ao*1.4,0.,1.)*(1.-info.w)*smoothstep(4000.,600.,t);
  }else{float sl=1.-n.y;vec2 xz=p.xz;
    vec3 grass=mix(vec3(.30,.20,.07),vec3(.45,.30,.10),vn(xz*.08));         /* dry golden grass and fallen leaves */
    vec3 rock=mix(vec3(.18,.16,.15),vec3(.30,.27,.24),vn(xz*.3));
    alb=mix(grass,rock,smoothstep(.25,.55,sl+.2*vn(xz*.05)));
    alb=mix(alb,vec3(.42,.12,.03),smoothstep(.55,.8,vn(xz*.25))*.5*(1.-sl));
    float sh2=smoothstep(4.5,.8,p.y-WL);vec3 grav=mix(vec3(.34,.31,.27),vec3(.48,.44,.38),vn(xz*.7));grav=mix(grav,vec3(.16,.15,.14),smoothstep(.62,.8,vn(xz*1.3+3.))*.8);  /* gravel and rocks at the water's edge */
    alb=mix(alb,grav,sh2);
    c=alb*sunCol()*dif*sh*slopeL+alb*vec3(.30,.38,.55)*(.4+.6*n.y)*ao*.8;c*=mix(.4,1.,ao);}
  return c;}
vec3 water(vec3 p,vec3 rd,float t,out float wm){wm=1.;
  vec2 q=p.xz;float e=.6;float w0=fbm3(q*vec2(.05,.12));
  vec3 n=normalize(vec3((fbm3((q+vec2(e,0.))*vec2(.05,.12))-w0)*.35,1.,(fbm3((q+vec2(0.,e))*vec2(.05,.12))-w0)*.7));
  n=normalize(mix(n,vec3(0.,1.,0.),smoothstep(300.,3500.,t)*.7));
  vec3 rr=reflect(rd,n);rr.y=abs(rr.y);
  float tr;float tt=march(p+vec3(0.,.5,0.),rr,9000.,tr);vec3 rc;float cm;
  if(tr>0.){vec3 pp=p+rr*tt;float sm;rc=shadeLand(pp,rr,tt,sm);float mi;rc=atmo(rc,p,rr,tt,mi);}
  else rc=sky(p,rr,cm);
  float fr=.02+.98*pow(1.-clamp(dot(n,-rd),0.,1.),5.);
  vec3 c=mix(vec3(.02,.03,.03),rc,clamp(fr*1.5+.25,0.,1.));
  float gl=pow(clamp(dot(reflect(rd,n),L),0.,1.),900.)*60.+pow(clamp(dot(reflect(rd,n),L),0.,1.),60.)*1.2;  /* the sun's glitter path */
  c+=sunCol()*gl*shadow(p+vec3(0.,.5,0.));
  return c;}
vec3 aces(vec3 x){x*=.55;return clamp((x*(2.51*x+.03))/(x*(2.43*x+.59)+.14),0.,1.);}
vec4 render(vec2 uv){
  L=normalize(vec3(.17,.17,1.));                                           /* a low golden sun, ahead and to the right */
  vec3 ro=vec3(85.,0.,-400.);ro.y=max(terr(ro.xz,8)+60.,330.);
  vec3 ta=vec3(0.,ro.y-150.,2600.);vec3 ww=normalize(ta-ro),uu=normalize(cross(ww,vec3(0.,1.,0.))),vv=cross(uu,ww);
  vec2 s=vec2((uv.x-.5)*ASP,(.5-uv.y));vec3 rd=normalize(s.x*uu+s.y*vv+1.05*ww);
  float tr;float t=march(ro,rd,24000.,tr);vec3 c;float cm=0.,mist=0.,wm=0.,shim=0.;
  if(tr>0.){vec3 p=ro+rd*t;if(Hs(p.xz,6)<WL+.05){p.y=WL;c=water(p,rd,t,wm);}else c=shadeLand(p,rd,t,shim);c=atmo(c,ro,rd,t,mist);}
  else{c=sky(ro,rd,cm);float m2;vec3 ch=atmo(c,ro,rd,24000.,m2);c=mix(c,ch,.3*exp(-max(rd.y,0.)*40.));}  /* haze only low on the horizon */
  if(variant>1.5)return vec4(vec3(shim),1.);if(variant>.5)return vec4(wm,mist,cm,1.);
  vec3 col=aces(c);
  col=pow(col,vec3(1./2.2));
  col=mix(col,col*vec3(1.04,.99,.92),.5);                                   /* warm grade */
  float lum=dot(col,vec3(.299,.587,.114));col=mix(vec3(lum),col,.86);col=col*.98+.01;          /* gentle contrast, lifted blacks, film-like */
  col*=1.-.22*pow(length((uv-vec2(.5,.45))*vec2(1.,.8))*1.3,2.5);          /* lens fall-off */
  return vec4(col,1.);}
void main(){vec4 acc=vec4(0.);int n=int(SS);for(int j=0;j<3;j++)for(int i=0;i<3;i++){if(i>=n||j>=n)continue;vec2 o=(vec2(float(i),float(j))+.5)/SS;vec2 fc=gl_FragCoord.xy-.5+o;
  vec2 uv=vec2(fc.x/res.x,1.-fc.y/res.y);acc+=render(uv);}
  acc/=SS*SS;
  if(variant<.5)acc.rgb+=(hsh(gl_FragCoord.xy*1.3)-.5)*.018;                 /* fine film grain */
  gl_FragColor=acc;}

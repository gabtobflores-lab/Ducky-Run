// The Rubber Ducks card's hero: our own toy duck, modelled as a distance field and lit like a product photograph on a sunlit lake.
precision highp float; uniform vec2 res, org; uniform float seed;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*f*(f*(f*6.-15.)+10.); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<5;i++){ s+=a*vn(p); p=mat2(1.6,1.2,-1.2,1.6)*p+7.3; a*=.5; } return s; }
mat2 R(float a){ float c=cos(a),s=sin(a); return mat2(c,-s,s,c); }
float smin(float a,float b,float k){ float h=max(k-abs(a-b),0.)/k; return min(a,b)-h*h*k*.25; }
float smax(float a,float b,float k){ return -smin(-a,-b,k); }
float ell(vec3 p,vec3 r){ float k0=length(p/r),k1=length(p/(r*r)); return k0*(k0-1.)/k1; }
float cone(vec3 p,vec3 a,vec3 b,float r1,float r2){ vec3 ba=b-a; float h=clamp(dot(p-a,ba)/dot(ba,ba),0.,1.); return length(p-a-ba*h)-mix(r1,r2,h*h*(3.-2.*h)); }
const vec3 HD=vec3(.44,1.34,0.);
// one duck in its own frame, facing +x, floating with the water at y=0. x: distance, y: material (1 vinyl, 2 bill)
vec2 duck1(vec3 p){ vec3 q=vec3(p.x,p.y,abs(p.z));
  float b=ell(p-vec3(-.06,.26,0.),vec3(1.02,.62,.76)); b=smin(b,ell(p-vec3(.38,.36,0.),vec3(.62,.60,.64)),.30);
  b=smin(b,cone(p,vec3(-.62,.42,0.),vec3(-1.22,.98,0.),.40,.055),.34); b=smax(b,-(p.y+.27),.16);
  { vec3 w=q-vec3(-.16,.50,.655); w.xy=R(-.30)*w.xy; w.xz=R(.16)*w.xz; float t=clamp(-w.x*1.1+.2,0.,1.); float wg=ell(w,vec3(.52,.27-.07*t,.15)); wg=smin(wg,cone(w,vec3(-.30,.02,0.),vec3(-.64,.15,-.03),.13,.035),.12); b=smin(b,wg,.055); } // the wings, pressed out of the same mould
  float h=length(p-HD)-.565; h=smin(h,ell(p-HD-vec3(.13,-.16,0.),vec3(.47,.36,.50)),.16); float d=smin(b,h,.13);
  d=smin(d,cone(p,HD+vec3(-.06,.50,0.),HD+vec3(-.20,.665,0.),.10,.03),.12); // a little tuft
  vec3 m=p-HD-vec3(.60,-.10,0.); float cu=.55*m.x*m.x, wd=.30+.10*smoothstep(-.1,.25,m.x);
  float up=ell(vec3(m.x-.05,m.y-cu+.02-.10*m.z*m.z,m.z),vec3(.36,.085,wd)); up=smin(up,ell(m-vec3(-.12,.05,0.),vec3(.22,.12,.22)),.12);
  float lo=ell(vec3(m.x+.0,m.y-cu*.35+.135-.12*m.z*m.z,m.z),vec3(.27,.062,wd*.80)); float bl=min(up,lo);
  return d<bl?vec2(d,1.):vec2(bl,2.); }
vec3 P1=vec3(-1.75,0.,-2.6), P2=vec3(1.72,0.,-3.9), P3=vec3(-.35,0.,-7.2);
vec3 L0(vec3 p){ p.xz=R(.72)*p.xz; p.xy=R(.035)*p.xy; return p; }
vec3 L1(vec3 p){ p=(p-P1)/.50; p.xz=R(.15)*p.xz; p.xy=R(-.03)*p.xy; return p; }
vec3 L2(vec3 p){ p=(p-P2)/.50; p.xz=R(2.6)*p.xz; return p; }
vec3 L3(vec3 p){ p=(p-P3)/.50; p.xz=R(.9)*p.xz; return p; }
vec3 map(vec3 p){ vec3 r=vec3(duck1(L0(p)),0.); vec2 a; // z: which duck
  if(length(p-P1-vec3(0.,.4,0.))<1.4){ a=duck1(L1(p))*vec2(.5,1.); if(a.x<r.x) r=vec3(a,1.); } else r.x=min(r.x,length(p-P1-vec3(0.,.4,0.))-1.1);
  if(length(p-P2-vec3(0.,.4,0.))<1.4){ a=duck1(L2(p))*vec2(.5,1.); if(a.x<r.x) r=vec3(a,2.); } else r.x=min(r.x,length(p-P2-vec3(0.,.4,0.))-1.1);
  if(length(p-P3-vec3(0.,.4,0.))<1.4){ a=duck1(L3(p))*vec2(.5,1.); if(a.x<r.x) r=vec3(a,3.); } else r.x=min(r.x,length(p-P3-vec3(0.,.4,0.))-1.1);
  return r; }
vec3 nrm(vec3 p){ vec2 e=vec2(.0016,0.); return normalize(vec3(map(p+e.xyy).x-map(p-e.xyy).x,map(p+e.yxy).x-map(p-e.yxy).x,map(p+e.yyx).x-map(p-e.yyx).x)); }
const vec3 SUN=vec3(-.52,.62,.42);
float puff(vec2 u,vec2 c,float r){ return r-length((u-c)*vec2(1.,1.12)); }
float cum(vec2 u){ float b=-1.; // two great heaps of cumulus and a small one, each a pile of round puffs
  b=max(b,puff(u,vec2(-.30,.115),.075)); b=max(b,puff(u,vec2(-.225,.150),.088)); b=max(b,puff(u,vec2(-.135,.120),.074)); b=max(b,puff(u,vec2(-.065,.098),.050)); b=max(b,puff(u,vec2(-.180,.205),.052)); b=max(b,puff(u,vec2(-.36,.09),.06));
  b=max(b,puff(u,vec2(.335,.150),.080)); b=max(b,puff(u,vec2(.255,.112),.058)); b=max(b,puff(u,vec2(.300,.215),.052)); b=max(b,puff(u,vec2(.195,.092),.036)); b=max(b,puff(u,vec2(.40,.11),.08));
  b=max(b,puff(u,vec2(.085,.262),.022)); b=max(b,puff(u,vec2(.115,.268),.026)); b=max(b,puff(u,vec2(.150,.260),.018)); return b; }
vec3 sky(vec3 d,float soft){ vec3 s=normalize(SUN); float y=max(d.y,0.); vec3 c=mix(vec3(.60,.85,1.0),vec3(.09,.38,.90),smoothstep(0.,.42,y)); c=mix(c,vec3(1.,.97,.88),.42*exp(-y*16.));
  vec2 u=vec2(atan(d.x,-d.z),y); vec2 w=u+.020*(vec2(fbm(u*17.),fbm(u*17.+8.))-.5)+.007*(vec2(fbm(u*52.),fbm(u*52.+3.))-.5); float b=cum(w); float m=smoothstep(-.004,.010,b)*smoothstep(.052,.085,u.y);
  float lit=clamp(.5+(cum(w)-cum(w+vec2(-.020,.030)))*15.,0.,1.); vec3 cc=mix(vec3(.52,.68,.92),vec3(.98,.96,.92),smoothstep(.10,.75,lit)); cc=mix(vec3(.80,.90,1.),cc,smoothstep(.055,.13,u.y)); if(d.z<0.) c=mix(c,cc,m*.97);
  if(d.z>0.) c=mix(c,vec3(1.02,1.0,.97),.55*smoothstep(.45,.75,fbm(u*2.+4.))); // behind us: what the vinyl and the water mirror
  c+=vec3(1.,.86,.62)*(.35*pow(max(dot(d,s),0.),10.)+(soft>.5?0.:4.*smoothstep(.9965,.9992,dot(d,s)))); return c; }
vec3 land(vec3 d,vec3 c){ float x=atan(d.x,-d.z)*3.2; // a far shore, far out of focus: a pale ridge, then a line of spring trees
  float h1a=.060+.022*sin(x*1.3+.6)+.010*sin(x*3.7+.4), h2=.026+.007*sin(x*5.1)+.005*sin(x*13.7+2.)+.004*sin(x*29.); c=mix(c,vec3(.46,.74,.95),.75*smoothstep(h1a+.003,h1a-.003,d.y)); vec3 g=mix(vec3(.20,.56,.30),vec3(.66,.86,.36),smoothstep(-.2,.9,sin(x*7.3)*.6+sin(x*17.)*.4)); g=mix(g,vec3(1.2,.86,.94),.8*smoothstep(.70,.98,sin(x*11.+2.2)*sin(x*3.1+.7))); c=mix(c,g*1.05,.96*smoothstep(h2+.002,h2-.002,d.y)); return mix(c,vec3(1.1,1.1,1.),.30*exp(-max(d.y,0.)*140.)); }
vec3 env(vec3 d,float soft){ return land(d,sky(d,soft)); }
float ring(vec2 p,vec2 c,float r0){ float r=length((p-c)*vec2(1.,1.25))-r0; return r<0.?0.:sin(r*8.5-.6)*exp(-r*1.15)*smoothstep(0.,.10,r); }
float wav(vec2 p){ float d=.020*(fbm(p*vec2(1.0,1.7)+3.)-.5)*2.+.0085*(fbm(p*vec2(3.1,5.4)+11.)-.5)*2.; d+=.022*ring(p,vec2(-.05,0.),.95)+.012*ring(p,P1.xz,.5)+.012*ring(p,P2.xz,.5)+.010*ring(p,P3.xz,.5); return d; }
vec3 wn(vec2 p,float t){ float e=.006+.0012*t; float a=wav(p); float k=1./(1.+.035*t*t); return normalize(vec3(-(wav(p+vec2(e,0.))-a)/e*k,1.,-(wav(p+vec2(0.,e))-a)/e*k)); }
float march(vec3 o,vec3 d,float tm,out vec3 m){ float t=.01; m=vec3(0.); for(int i=0;i<110;i++){ m=map(o+d*t); if(m.x<.0008*(1.+t*.4)) return t; t+=m.x*.88; if(t>tm) break; } return -1.; }
float shadow(vec3 o,vec3 d){ float r=1.,t=.03; for(int i=0;i<34;i++){ float h=map(o+d*t).x; r=min(r,9.*h/t); t+=clamp(h,.03,.25); if(r<.005||t>4.) break; } r=clamp(r,0.,1.); return r*r*(3.-2.*r); }
float ao(vec3 p,vec3 n){ float o=0.,s=1.; for(int i=0;i<5;i++){ float h=.02+.13*float(i); o+=(h-map(p+n*h).x)*s; s*=.72; } return clamp(1.-.95*o,0.,1.); }
vec3 shadeDuck(vec3 p,vec3 d,vec3 m,bool cheap){ vec3 n=nrm(p),s=normalize(SUN),v=-d; vec3 q=m.z<.5?L0(p):m.z<1.5?L1(p):m.z<2.5?L2(p):L3(p);
  float dif=dot(n,s),sh=cheap?1.:shadow(p+n*.012,s),a=cheap?.85:ao(p,n); float wrap=clamp((dif+.38)/1.38,0.,1.);
  bool bill=m.y>1.5; vec3 al=bill?vec3(1.,.36,.035):vec3(1.,.735,.035), ss=bill?vec3(.98,.16,.02):vec3(1.,.44,.01); float gl=1.;
  vec3 e=q-HD; vec3 ed=normalize(vec3(e.x,e.y,abs(e.z))); vec3 E=normalize(vec3(.700,.235,.560)); vec3 T=normalize(cross(vec3(0,1,0),E)),B=cross(E,T); vec2 ep=vec2(dot(ed,T),dot(ed,B)); float eye=length(ep/vec2(.118,.165)); float on=(!bill&&dot(ed,E)>.8&&length(e)>.45)?1.:0.;
  float k=on*smoothstep(1.03,.97,eye); 
  vec3 amb=mix(vec3(.30,.44,.52),env(vec3(n.x,abs(n.y)*.8+.2,n.z),1.),.55+.45*n.y)*.62; amb=mix(amb,vec3(.95,.66,.22),.30*(1.-n.y)*.5); // sky from above, the duck's own yellow and the water from below
  vec3 c=al*(vec3(1.62,1.46,1.18)*wrap*mix(.42,1.,sh)*mix(.6,1.,a)+amb*a); c=mix(c,c*ss*1.35,.46*(1.-wrap*sh)); // light scattering in the vinyl: the shadows stay warm and saturated
  c+=ss*.16*pow(1.-max(dot(n,v),0.),2.2)*(.4+.6*max(dot(-v,s)*.5+.5,0.));
  vec3 ink=vec3(.018,.014,.016); c=mix(c,ink+.05*amb,k);
  vec3 r=reflect(d,n); float fr=.045+.955*pow(1.-max(dot(n,v),0.),5.); vec3 re=r.y>0.?env(r,1.):mix(vec3(.10,.38,.55),env(vec3(r.x,-r.y,r.z),1.),.4); c+=re*fr*(.62+.5*k)*a; 
  float sp=pow(max(dot(r,s),0.),420.)*7.+pow(max(dot(r,s),0.),46.)*.55; c+=vec3(1.,.97,.90)*sp*sh*gl; 
  vec3 w=normalize(vec3(-.30,.55,.80)); float win=smoothstep(.945,.985,dot(r,w)); c+=vec3(.95,.98,1.)*win*.16*(1.-k)+vec3(1.)*win*.55*k; // a soft window of sky, as polished toys show
  c+=vec3(1.)*k*smoothstep(1.,.86,length((ep-vec2(-.036,.062))/vec2(.034,.042)))*1.1; return c; }
vec3 col(vec3 o,vec3 d){ vec3 m; float t=march(o,d,16.,m), tw=d.y<0.?-o.y/d.y:1e5; 
  if(t>0.&&t<tw) return shadeDuck(o+d*t,d,m,false); if(d.y>=0.) return env(d,1.)*1.45;
  if(tw<60.){ vec3 p=o+d*tw; vec3 n=wn(p.xz,tw),r=reflect(d,n); r.y=abs(r.y)+.002; float fr=.03+.97*pow(1.-max(dot(n,-d),0.),4.6); vec3 m2; float t2=march(p+vec3(0.,.004,0.),r,8.,m2); vec3 re=t2>0.?shadeDuck(p+r*t2,r,m2,true):env(r,.7)*1.38;
    vec3 dp=mix(vec3(.03,.50,.60),vec3(.015,.36,.62),smoothstep(6.,20.,tw)); float s2=tw<14.?shadow(p+vec3(0.,.01,0.),normalize(SUN)):1.; float ca=fbm(p.xz*2.6+fbm(p.xz*4.)*1.4); ca=pow(1.-abs(ca-.5)*2.,9.); dp+=vec3(.10,.24,.20)*ca*smoothstep(13.,4.,tw)*s2; dp*=mix(.55,1.,s2);
    vec3 rf=refract(d,n,.75); vec3 m3; float t3=march(p+rf*.01,rf,1.6,m3); if(t3>0.){ vec3 q=p+rf*t3; vec3 nn=nrm(q); vec3 u=vec3(.95,.62,.05)*(.42+.5*max(dot(nn,normalize(SUN)),0.)); dp=mix(dp,u*vec3(.55,.95,.80),exp(-2.4*t3-1.6*max(-q.y,0.))); }
    vec3 c=mix(dp,re,clamp(fr*1.05+.05,0.,1.)); vec3 s=normalize(SUN); float gl=pow(max(dot(reflect(d,n),normalize(vec3(-.30,.36,-.80))),0.),260.); c+=vec3(1.,.95,.82)*gl*2.2; 
    float edge=map(vec3(p.x,.0,p.z)).x; c+=vec3(.85,.97,1.)*.36*smoothstep(.030,.004,abs(edge-.016)); // the bright lip of water where it meets the vinyl
    return mix(c,env(vec3(d.x,.012,d.z),1.)*1.45,smoothstep(15.,34.,tw)*.80); }
  return env(vec3(d.x,max(d.y,.012),d.z),1.)*1.45; }
void main(){ vec2 fc=gl_FragCoord.xy+org; vec2 j=vec2(h1(fc*.013+seed*1.37),h1(fc.yx*.017+seed*2.11+4.)); vec2 uv=(fc+j-.5*res)/res.y; 
  vec3 o=vec3(-.30,1.75,9.2), ta=vec3(.10,.92,0.); vec3 f=normalize(ta-o),x=normalize(cross(f,vec3(0,1,0))),y=cross(x,f); vec3 d=normalize(f*1.62+x*uv.x+y*(uv.y+.035));
  float an=6.2832*h1(fc*.019+seed*3.7),rr=sqrt(h1(fc.yx*.023+seed*5.3)); vec3 F=o+d*(8.55/dot(d,f)); vec3 o2=o+(x*cos(an)+y*sin(an))*rr*.075; d=normalize(F-o2);
  vec3 c=col(o2,d); c*=.86; c=c*(1.+c*.10)/(1.+c*.40); c=pow(clamp(c*1.10,0.,1.),vec3(1.02)); c=mix(vec3(dot(c,vec3(.3,.59,.11))),c,1.10); gl_FragColor=vec4(c,1.); }

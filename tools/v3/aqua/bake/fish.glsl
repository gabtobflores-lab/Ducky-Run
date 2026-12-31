/* tropical fish, painted once, held straight, one kind a row (clownfish, blue tang, yellow tang), swimming to the right; the game bends them as they swim (life.glsl) */
const float PI=3.14159265;
float kn(float i,vec4 a,vec4 b){return i<.5?a.x:i<1.5?a.y:i<2.5?a.z:i<3.5?a.w:i<4.5?b.x:i<5.5?b.y:i<6.5?b.z:b.w;}
float prof(float x,vec4 a,vec4 b){ /* a smooth outline through eight heights from tail root (0) to snout (1) */
  float u=clamp(x,0.,1.)*7.,i=min(floor(u),6.),f=u-i,p0=kn(max(i-1.,0.),a,b),p1=kn(i,a,b),p2=kn(i+1.,a,b),p3=kn(min(i+2.,7.),a,b);return max(p1+.5*f*(p2-p0+f*(2.*p0-5.*p1+4.*p2-p3+f*(3.*(p1-p2)+p3-p0))),.012);}
uniform float K;float KD,PH;
vec3 bend(vec3 p){float u=clamp((.9-p.x)/1.8,0.,1.);float A=0.;p.z-=A*sin(PH-u*3.6);return p;}   /* (A=.015+.20*u*u: the wave life.glsl sends down them) */
/* x: distance, y: part (0 body, 1 fin, 2 eye) */
vec2 fish(vec3 p0){vec3 p=bend(p0);float x=(p.x+.62)/1.40;float hu,hd,wd;
  if(KD<.5){hu=prof(x,vec4(.10,.15,.24,.31),vec4(.335,.31,.235,.05));hd=prof(x,vec4(.10,.15,.24,.31),vec4(.34,.30,.21,.05));wd=prof(x,vec4(.035,.07,.12,.155),vec4(.17,.165,.13,.04));}
  else if(KD<1.5){hu=prof(x,vec4(.055,.12,.27,.37),vec4(.40,.36,.235,.045));hd=prof(x,vec4(.055,.12,.26,.36),vec4(.38,.33,.20,.045));wd=prof(x,vec4(.025,.05,.09,.12),vec4(.14,.14,.11,.035));}
  else{hu=prof(x,vec4(.05,.14,.33,.46),vec4(.47,.36,.17,.045));hd=prof(x,vec4(.05,.14,.32,.44),vec4(.44,.32,.14,.045));wd=prof(x,vec4(.02,.045,.08,.10),vec4(.12,.12,.09,.03));}
  float h=p.y>0.?hu:hd;float r=length(vec2(p.y/h,p.z/wd));float d=(r-1.)*wd*.85;d=max(d,abs(p.x-.08)-.70);float m=0.;
  /* fins: thin rays, their edges scalloped */
  float ray=.004*sin(p.y*90.+p.x*20.),fz=abs(p.z)-.008-ray*.6;float f=9.;
  {vec2 q=vec2(-p.x-.58,p.y);float tl=KD<.5?.30:.36;float a=atan(q.y,q.x+.22);float rr=length(q+vec2(.22,0.));float ed=KD<.5?.50+.012*cos(a*26.):.44+.20*smoothstep(.15,.62,abs(a))+.008*cos(a*30.);f=min(f,max(max(fz,(rr-ed)*.8),max((abs(a)-(KD<.5?.62:.66))*.35,-q.x-.03)));}
  {float u=(p.x+.50)/(.95),top;if(KD<.5)top=.10*pow(sin(clamp(u,0.,1.)*PI),.5)*(1.-.45*exp(-pow((u-.52)/.10,2.)));else if(KD<1.5)top=.115*pow(sin(clamp(u*.92+.05,0.,1.)*PI),.45);else top=.17*pow(sin(clamp(u*.9+.02,0.,1.)*PI),.5)*(1.2-.5*u);float q=p.y-hu*.93;f=min(f,max(fz,max(-q-.02,q-top-.004*cos(p.x*60.))*.75+step(1.,abs(u*2.-1.))*.1));}
  {float u=(p.x+.50)/(KD<.5?.55:.78),bt=(KD<.5?.13:KD<1.5?.10:.17)*pow(sin(clamp(u*.9+.05,0.,1.)*PI),.5);float q=-p.y-hd*.93;f=min(f,max(fz,max(-q-.02,q-bt-.004*cos(p.x*60.))*.75+step(1.,abs(u*2.-1.))*.1));}
  {vec3 q=p0-vec3(.30,-.10,0.);q.z=abs(q.z)-wd*.9;float fl=.45+.35*sin(PH*1.+.6);float c=cos(fl),s=sin(fl);q.xz=mat2(c,s,-s,c)*q.xz;vec2 e=q.xy-vec2(-.13,-.02);e=mat2(.90,.43,-.43,.90)*e;float o=length(e/vec2(.165,.105))-1.;f=min(f,max(abs(q.z)-.007,o*.08));}
  if(f<d){d=f;m=1.;}
  {vec3 q=p-vec3(.56,.055,0.);q.z=abs(q.z);float ew=prof((.56+.62)/1.40,vec4(0.),vec4(0.,.165,.13,.04));float e=length(q-vec3(0.,0.,KD<.5?.105:KD<1.5?.088:.070))-.050;if(e<d){d=e;m=2.;}}
  return vec2(d*.62,m);}
vec3 paint(vec3 p0,float m,out float gl){vec3 p=bend(p0);gl=1.;float x=p.x,y=p.y;vec3 c;
  if(KD<.5){vec3 o=mix(vec3(1.,.30,.02),vec3(1.,.50,.05),smoothstep(-.25,.25,y));c=o;float w=.04*y;float b1=abs(x-.36+.10*y*y-.02)-.070,b2=abs(x-.0-.07*exp(-pow(y/.16,2.)))-.075,b3=abs(x+.50)-.045;float b=min(min(b1,b2),b3);c=mix(c,vec3(.03,.02,.03),smoothstep(.024,.014,b));c=mix(c,vec3(1.,.98,.95),smoothstep(.004,-.006,b));
    if(m>.5){float ed=x<-.62?smoothstep(.40,.47,length(vec2(-x-.36,y))):smoothstep(.055,.085,max(y-.30*1.,-y-.30));c=mix(c,vec3(.03,.02,.03),ed*.9);}}
  else if(KD<1.5){c=mix(vec3(.02,.16,.86),vec3(.10,.42,1.),smoothstep(-.35,.25,y));float k=abs(y-.12-.10*sin(x*3.4+.5))-.085*smoothstep(-.62,-.25,x)*smoothstep(.62,.30,x);float hole=length((vec2(x-.10,y-.06))/vec2(.22,.085))-1.;float bl=smoothstep(.02,-.015,k)*smoothstep(-.06,.06,hole);c=mix(c,vec3(.01,.015,.05),bl);
    if(m>.5&&x>-.60&&abs(y)>.2)c=mix(c,vec3(.01,.02,.10),.65);if(x<-.56){float a=abs(y)/max(-x-.38,.05);c=mix(vec3(1.,.82,.05),vec3(.01,.015,.06),smoothstep(.50,.62,a));}}
  else{c=mix(vec3(1.,.72,.02),vec3(1.,.90,.12),smoothstep(-.35,.35,y));c=mix(c,vec3(1.,1.,.85),.5*smoothstep(.05,.0,abs(y+.0)-.012)*smoothstep(-.5,-.3,x)*smoothstep(.45,.2,x));}
  if(m<.5){vec2 q=vec2(x*26.+mod(floor(y*30.),2.)*.5,y*30.);vec2 f=fract(q)-.5;c*=.93+.12*smoothstep(.55,.2,length(f));}
  if(m>.5&&m<1.5){c*=.86+.16*sin(y*95.+x*30.);gl=.35;}
  if(m>1.5){float r=length(p.xy-vec2(.56,.055));c=mix(vec3(.01),mix(vec3(1.,.72,.25),vec3(.95),step(.5,KD)*.4),smoothstep(.026,.031,r));gl=1.6;}
  if(m<.5&&x>.60&&y<-.03)c*=.80;
  return c;}
void main(){vec2 fc=gl_FragCoord.xy+org+vec2(hs(vec2(seed,3.)),hs(vec2(seed,7.)))-.5;vec2 g=vec2(1.,3.),c=fc/res*g;vec2 id=floor(c);KD=2.-id.y;PH=3.4;vec2 q=(fract(c)*2.-1.)*vec2(1.18,1.18*(res.y/3.)/res.x);
  float yw=.42,pt=.10;mat2 Y=mat2(cos(yw),sin(yw),-sin(yw),cos(yw));vec3 ro=vec3(q,3.),rd=vec3(0.,0.,-1.);ro.yz=mat2(cos(pt),-sin(pt),sin(pt),cos(pt))*ro.yz;rd.yz=mat2(cos(pt),-sin(pt),sin(pt),cos(pt))*rd.yz;ro.xz=Y*ro.xz;rd.xz=Y*rd.xz;ro.x-=.045;
  float s=1.6;vec2 m=vec2(1.);bool hit=false;for(int i=0;i<150;i++){m=fish(ro+rd*s);if(m.x<.0008){hit=true;break;}s+=min(m.x,.05);if(s>4.6)break;}
  if(!hit){gl_FragColor=vec4(0.);return;}vec3 P=ro+rd*s;vec2 e=vec2(.003,0.);vec3 n=normalize(vec3(fish(P+e.xyy).x-fish(P-e.xyy).x,fish(P+e.yxy).x-fish(P-e.yxy).x,fish(P+e.yyx).x-fish(P-e.yyx).x));
  float gl;vec3 a=paint(P,m.y,gl);vec3 v=-rd,l=normalize(vec3(-.25,.88,.45));l.xz=Y*l.xz;float nl=dot(n,l),fr=pow(1.-max(dot(n,v),0.),3.);vec3 h=normalize(l+v);
  vec3 col=a*(vec3(1.25,1.18,1.02)*(max(nl,0.)*.85+.15*max(nl*.5+.5,0.))+vec3(.28,.46,.58)*(.60+.40*n.y)+vec3(.10,.22,.24)*max(-n.y,0.));if(m.y>.5&&m.y<1.5)col+=a*vec3(.35)*max(-nl*.5+.5,0.);
  col+=vec3(1.,.98,.92)*pow(max(dot(n,h),0.),60.)*.60*gl+vec3(.45,.75,.95)*fr*.38*min(gl,1.);if(m.y>1.5)col+=vec3(1.)*smoothstep(.93,.97,dot(n,normalize(l+v*.6)));
  col=col/(1.+max(col-.80,0.)*.6);gl_FragColor=vec4(clamp(col,0.,1.),1.);}

/* the seabed, painted once: hills of real grass, sand in ripples, coral. MODE 0: colour and cover; MODE 1: how far away (1/s) */
uniform float MODE;
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);float n=i.z*37.;return mix(mix(mix(hs(i.xy+n),hs(i.xy+vec2(1,0)+n),f.x),mix(hs(i.xy+vec2(0,1)+n),hs(i.xy+vec2(1,1)+n),f.x),f.y),mix(mix(hs(i.xy+n+37.),hs(i.xy+vec2(1,0)+n+37.),f.x),mix(hs(i.xy+vec2(0,1)+n+37.),hs(i.xy+vec2(1,1)+n+37.),f.x),f.y),f.z);}
float cap(vec3 p,vec3 a,vec3 b,float r0,float r1){vec3 pa=p-a,ba=b-a;float h=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length(pa-ba*h)-mix(r0,r1,h);}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
mat2 R2(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float gm(vec2 q){float h=land(q);float a=smoothstep(.42,.60,h+.34*(vn(q*.95+2.)-.5)+.18*(vn(q*4.)-.5));float path=smoothstep(.10,.34,abs(q.x-.35-.55*sin(q.y*.75+.4))/(q.y*.11)+.30*(vn(q*2.6)-.5));return a*mix(path,1.,smoothstep(8.5,11.,q.y));}
float sandh(vec2 q){float r=sin(dot(q,vec2(2.4,12.))+2.6*vn(q*1.2)+1.4*vn(q*3.7));return .012*r*(1.-gm(q));}
float gh(vec2 q){return -HB+land(q)+sandh(q);}
/* blades: a cell of the meadow at a time */
float mead(vec3 p,float y0,vec2 gr,out float tl){tl=0.;float y=p.y-y0;vec2 q=p.xz;float m=gm(q);if(y>.40)return y-.32;if(m<.02)return 1.;float s=length(p),g=s<9.?.050:.080,d=1.;vec2 c=floor(q/g);for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++){vec2 k=c+vec2(i,j);float a=hs(k),b=hs(k+7.3),e=hs(k+3.1);vec2 o=(k+.5+(vec2(a,b)-.5)*.9)*g;float mm=gm(o);if(e>mm+.02)continue;float w=vn(o*1.7),w2=vn(o*.8+9.);vec2 l=(vec2(b,e)-.5)*.10+vec2(.085,.02)*(w-.25);float cl=smoothstep(.50,.78,vn(o*.9+17.));float ht=(.070+.085*a*(.5+w2)+.12*cl*(.4+.6*b))*(.40+.60*mm)*(g/.050*.35+.65);vec3 A=vec3(o.x,y0+dot(gr,o-q)-.01,o.y),M=A+vec3(l.x*.4,ht*.62,l.y*.4),B=A+vec3(l.x*1.35,ht,l.y*1.35);float r=g*.20,f=min(cap(p,A,M,r,r*.78),cap(p,M,B,r*.78,r*.10));if(f<d){d=f;tl=clamp((p.y-A.y)/ht,0.,1.);}}return d;}
float twig(vec3 p,float a0){float d=9.,s=1.;for(int i=0;i<6;i++){float f=float(i);d=smin(d,cap(p,vec3(0.),vec3(0.,.26,0.),.052,.040)/s,.02/s);p.y-=.25;p.xz=R2(1.7+a0+f*.6)*p.xz;p.x=abs(p.x);p.xy=R2(.44+.05*sin(f*3.+a0))*p.xy;p*=1.23;s*=1.23;}return d;}
float tubes(vec3 p){float d=9.;for(int i=0;i<6;i++){float f=float(i),a=f*1.13;vec2 o=vec2(cos(a),sin(a))*(.05+.07*fract(f*.6));float h=.34+.30*fract(f*.618+.2);vec3 b=vec3(o.x*1.9,h,o.y*1.9),q=p;float c=cap(q,vec3(o.x,-.05,o.y),b,.055,.074);c=max(c,-cap(q,b-vec3(0.,.10,0.)+vec3(o.x,0.,o.y)*.1,b+vec3(o.x,1.2,o.y)*.12,.040,.056));d=min(d,c);}return d-.006*n3(p*26.);}
float brain(vec3 p,float r){float l=length(p*vec3(1.,1.18,1.))-r;if(l<.08){vec3 q=normalize(p)*r*9./.3*.3;float w=n3(q*2.2)*2.4+n3(q*4.1+3.);l-=.012*(.5+.5*sin(w*8.));}return l*.7;}
float anem(vec3 p,out float tl){tl=0.;float d=cap(p,vec3(0.,-.06,0.),vec3(0.,.08,0.),.20,.17);if(p.y>.50||length(p.xz)>.52)return max(length(p-vec3(0.,.2,0.))-.42,.03);for(int i=0;i<56;i++){float f=float(i),a=f*2.39996,r=.175*sqrt((f+.5)/56.);vec3 A=vec3(cos(a)*r,.09,sin(a)*r);float b=r*1.5,h=.30-.45*r;vec3 u=vec3(cos(a+.5*sin(f)),0.,sin(a+.5*sin(f)));vec3 M=A+u*b*.55+vec3(.02,h*.62,0.),B=A+u*b*1.25+vec3(.045,h+.03*sin(f*7.),0.);float k=min(cap(p,A,M,.021,.018),cap(p,M,B,.018,.022));if(k<d){d=k;tl=clamp((p.y-.09)/h,0.,1.);}}return d;}
float star(vec3 p){p.xz=R2(.5)*p.xz;float a=atan(p.z,p.x),k=6.2832/5.;a=mod(a+k*.5,k)-k*.5;float r=length(p.xz);vec3 q=vec3(r*cos(a),p.y,r*sin(a));return cap(q*vec3(1.,1.5,1.),vec3(0.,.02,0.),vec3(.15,.0,0.),.046,.016)*.7;}
#define AT(X_,Z_,sc) ((p-vec3(X_,gh(vec2(X_,Z_)),Z_))/sc)
float bed3(vec3 p,out float id,out float tl){id=0.;tl=0.;vec2 q=p.xz;float y0=gh(q);float d=(p.y-y0)*.75;vec2 e=vec2(.03,0.);float t1;if(p.y-y0<.42){vec2 gr=vec2(land(q+e.xy)-land(q-e.xy),land(q+e.yx)-land(q-e.yx))/.06;float m=mead(p,y0,gr,t1);if(m<d){d=m;id=1.;tl=t1;}}else d=min(d,(p.y-y0)*.75-.20);
  if(p.z<8.6&&p.y<.35){float k;
#define P1(X_,Z_,sc,f,i) if(abs(p.x-(X_))<.9*sc+.2&&abs(p.z-(Z_))<.9*sc+.2){k=f(AT(X_,Z_,sc))*sc;if(k<d){d=k;id=i;}}else d=min(d,max(max(abs(p.x-(X_)),abs(p.z-(Z_)))-.80*sc,.15));
#define TW(X_,Z_,sc,i,a) if(abs(p.x-(X_))<.9*sc+.2&&abs(p.z-(Z_))<.9*sc+.2){k=twig(AT(X_,Z_,sc),a)*sc;if(k<d){d=k;id=i;}}else d=min(d,max(max(abs(p.x-(X_)),abs(p.z-(Z_)))-.80*sc,.15));
#define BR(X_,Z_,sc,i) if(abs(p.x-(X_))<.9*sc+.2&&abs(p.z-(Z_))<.9*sc+.2){k=brain(AT(X_,Z_,sc)-vec3(0.,.10,0.),.30)*sc;if(k<d){d=k;id=i;}}else d=min(d,max(max(abs(p.x-(X_)),abs(p.z-(Z_)))-.80*sc,.15));
#define AN(X_,Z_,sc,i) if(abs(p.x-(X_))<.9*sc+.2&&abs(p.z-(Z_))<.9*sc+.2){k=anem(AT(X_,Z_,sc),t1)*sc;if(k<d){d=k;id=i;tl=t1;}}else d=min(d,max(max(abs(p.x-(X_)),abs(p.z-(Z_)))-.80*sc,.15));
    TW(-1.42,6.50,.74,3.,0.) P1(-.86,6.80,.98,tubes,5.) AN(-1.00,5.98,.92,7.) BR(-1.72,6.02,1.10,8.)
    TW(1.72,6.75,1.0,4.,1.1) BR(1.20,6.35,1.05,9.) AN(1.62,6.02,.86,6.) P1(.50,5.72,1.05,star,10.)
    BR(3.05,6.4,1.4,8.) P1(3.55,6.8,1.1,tubes,5.) AN(-3.1,6.2,.9,6.) TW(3.0,7.3,1.1,3.,.6)
  }return d;}
void main(){vec2 fc=gl_FragCoord.xy+org+vec2(hs(vec2(seed,3.)),hs(vec2(seed,7.)))-.5,v=fc/res;vec2 p=vec2((v.x-.5)*1.,-.5+v.y*.38);vec3 d=ray(p);float s=4.2,id,tl;bool hit=false;for(int i=0;i<230;i++){vec3 P=d*s;float h=bed3(P,id,tl);if(h<.0009*s){hit=true;break;}s+=max(h*.80,.0016*s);if(s>25.)break;}
  if(!hit){gl_FragColor=vec4(0.);return;}if(MODE>.5){gl_FragColor=vec4(vec3((1./s-.04)/.21),1.);return;}
  vec3 P=d*s,n;float a,b,e=.0016+.0006*s;n=normalize(vec3(bed3(P+vec3(e,0.,0.),a,b)-bed3(P-vec3(e,0.,0.),a,b),bed3(P+vec3(0.,e,0.),a,b)-bed3(P-vec3(0.,e,0.),a,b),bed3(P+vec3(0.,0.,e),a,b)-bed3(P-vec3(0.,0.,e),a,b)));
  vec3 l=normalize(-L()+vec3(.10,0.,-.62));vec2 q=P.xz;float E=.22,l0=land(q);vec3 n1=normalize(vec3(l0-land(q+vec2(E,0.)),E,l0-land(q+vec2(0.,E))));
  float sh=1.;{float k=.03;for(int i=0;i<34;i++){float h=bed3(P+n*.006+l*k,a,b);sh=min(sh,.5+.5*h/(.05*k));if(sh<0.)break;k+=clamp(h,.012,.16);if(k>2.2)break;}sh=max(sh,0.);sh=sh*sh*(3.-2.*sh);}
  float ao=0.,kk=1.;for(int i=0;i<5;i++){float h=.015+.055*float(i);ao+=(h-min(bed3(P+n*h,a,b),h))*kk;kk*=.72;}ao=clamp(1.-1.9*ao,0.,1.);
  float nl=max(dot(n,l),0.),y=P.y+HB;vec3 al,em=vec3(0.);
  if(id<.5){float gmm=gm(q);al=mix(vec3(.74,.60,.41),vec3(.90,.76,.55),vn(q*2.1))*(.90+.16*hs(floor(q*70.)));al=mix(al,vec3(.10,.30,.04),smoothstep(.1,.7,gmm)*.7);}
  else if(id<1.5){float v1=vn(q*.55+5.),v2=hs(floor(q/.05));float v3=vn(q*.8+31.);vec3 lo=mix(vec3(.02,.13,.05),vec3(.05,.20,.03),v1),hi=mix(vec3(.16,.44,.07),vec3(.52,.72,.13),clamp(v1*1.5-.25+.35*(v2-.5),0.,1.));hi=mix(hi,vec3(.08,.40,.24),.60*smoothstep(.55,.8,v3));al=mix(lo,hi,tl*tl*.35+tl*.65);float w=max(dot(n1,l)*.6+.4,0.);nl=mix(nl,w,.62);em=al*vec3(.8,.9,.2)*tl*.10;}
  else if(id<3.5)al=mix(vec3(1.25,.13,.18),vec3(1.60,.44,.34),smoothstep(.10,1.05,y-land(q)));
  else if(id<4.5)al=mix(vec3(1.40,.42,.06),vec3(1.50,.88,.36),smoothstep(.1,.7,y-land(q)));
  else if(id<5.5)al=mix(vec3(.72,.18,.88),vec3(1.20,.62,1.10),smoothstep(.1,.6,y-land(q)));
  else if(id<6.5)al=mix(vec3(.90,.46,.12),vec3(1.50,1.02,.52),smoothstep(.30,1.,tl));
  else if(id<7.5)al=mix(vec3(1.05,.16,.44),vec3(1.50,.66,.90),smoothstep(.30,1.,tl));
  else if(id<8.5)al=vec3(1.38,.78,.16)*(.8+.3*n3(P*9.));else if(id<9.5)al=vec3(1.38,.46,.50)*(.8+.3*n3(P*9.));else al=mix(vec3(1.,.42,.10),vec3(1.05,.70,.30),n3(P*40.));
  vec3 c=al*(vec3(1.24,1.16,.98)*nl*mix(.22,1.,sh)+vec3(.30,.52,.62)*(.62+.38*n.y)*ao+vec3(.10,.26,.22)*ao)+em;if(id>2.5)c+=al*vec3(.35,.5,.55)*pow(1.-max(dot(n,-d),0.),2.5)*.5;
  vec3 tr=exp(-s*vec3(.040,.012,.012));float m=1.-exp(-pow(max(s-4.,0.)*.056,2.));vec3 fg=body(normalize(vec3(d.x,max(d.y,.02),d.z)));c=mix(c*tr*1.12+fg*(1.-tr)*.30,fg,m);
  gl_FragColor=vec4(film(c),1.);}

/* 4.0 what never changes, painted once and only looked up after that, unrolled round the axis. kd 0: the Earth's ground (a: where there is water). 1: its cloud (r), the lights of its cities (g), how thick the cloud is just beside (b). 2: the light of deep space. 3: the Moon (r: how bright its ground; g, b: which way it leans east and north) */
uniform vec2 kd;uniform sampler2D ea;
float n3(vec3 p){float i=floor(p.z),f=p.z-i;f=f*f*(3.-2.*f);return mix(vn(p.xy+i*vec2(37.1,17.7)),vn(p.xy+(i+1.)*vec2(37.1,17.7)),f);}
float f3(vec3 p){return n3(p)*.53+n3(p*2.07+3.1)*.27+n3(p*4.3+7.7)*.20;}
float f6(vec3 p){return f3(p)*.80+(n3(p*8.9+1.3)*.55+n3(p*18.3+5.9)*.28+n3(p*37.+2.7)*.17)*.20;}
float rdg(vec3 p){float a=1.-abs(2.*n3(p)-1.),b=1.-abs(2.*n3(p*2.1+4.)-1.),c=1.-abs(2.*n3(p*4.4+9.)-1.);return a*a*.55+b*b*.28+c*c*.17;}
vec3 on(vec2 ll){float c=cos(ll.x);return vec3(c*cos(-ll.y),sin(ll.x),c*sin(-ll.y));} /* a place on the globe from its latitude and longitude */
vec3 at3(vec3 m){return texture2D(ea,vec2(.5-atan(m.z,m.x)*.1591549,.5-asin(clamp(m.y,-1.,1.))*.3183099)).rgb;}
float swirl(inout vec3 m,vec2 ll,float R,float k){vec3 c=on(ll);float d=acos(clamp(dot(m,c),-1.,1.)),w=exp(-d*d/(R*R)),a=k*w*(1.+.45*log(1.+R/(d+.02*R)));m=m*cos(a)+cross(c,m)*sin(a)+c*dot(c,m)*(1.-cos(a));return w;} /* the air, wound round a storm */
float cloud(vec3 m){float la=asin(clamp(m.y,-1.,1.)),A=abs(la);vec3 p=m;float e=0.;
  e+=swirl(p,vec2(.92,-.62),.20,2.1);e+=swirl(p,vec2(1.02,-2.7),.19,2.4);e+=swirl(p,vec2(.78,-1.30),.13,1.7)*.7;e+=swirl(p,vec2(-.90,.25),.21,-2.2);e+=swirl(p,vec2(-1.0,1.35),.17,-2.0);e+=swirl(p,vec2(-.84,2.3),.19,-2.3);e+=swirl(p,vec2(-.95,-.62),.18,-1.9);e+=swirl(p,vec2(-.88,-1.75),.20,-2.2);e+=swirl(p,vec2(.42,-1.02),.075,4.4)*1.2;e+=swirl(p,vec2(-.28,1.12),.06,-4.2)*1.1;e+=swirl(p,vec2(.36,2.45),.08,4.4)*1.2;e+=swirl(p,vec2(.90,1.05),.17,1.9);e+=swirl(p,vec2(.86,.12),.12,1.6)*.6;
  vec3 q=vec3(p.x,p.y*1.9,p.z),w=vec3(f3(q*2.3+3.),f3(q*2.3+11.),f3(q*2.3+19.))-.5,w2=vec3(f3(q*7.+w*2.),f3(q*7.+5.+w*2.),f3(q*7.+13.))-.5;
  float big=f3(q*2.0+w*1.5+7.),mid=f6(q*5.2+w*2.6+w2*.7+2.),fin=f6(q*15.+w2*3.2+4.),cum=f3(m*46.+w2*5.);
  float band=.30*exp(-pow((la-.10)/.13,2.))-.20*exp(-pow((A-.42)/.17,2.))+.17*smoothstep(.55,.95,A)+.16*min(e,1.);
  float c=big*.52+mid*.40+fin*.16+band*.62-.545;float thick=smoothstep(.0,.34,c),wisps=smoothstep(-.09,.17,c+(fin-.5)*.34)*.55;
  float pop=smoothstep(.55,.80,cum)*smoothstep(-.20,.03,c)*(1.-thick)*.75;return clamp(max(max(thick,wisps*(.35+.9*fin)),pop),0.,1.);}
float crat(vec3 m,float f,float s){vec3 p=m*f,i=floor(p);float o=0.;for(int z=-1;z<2;z++)for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec3 c=i+vec3(float(x),float(y),float(z));float h=h12(c.xy+c.z*vec2(17.3,9.1)+s),g=h12(c.yz+c.x*vec2(5.3,27.9)+s);if(h>.62)continue;vec3 q=c+.5+(vec3(g,fract(h*7.7),fract(g*9.1))-.5)*.8;float l=length(q);if(abs(l-f)>.5)continue;float R=.14+.34*g*g,d=length(p-q/l*f)/R;if(d<2.2)o+=R*(d<1.?max((d*d-1.)*.62,-.40)+.20:.20*exp(-(d-1.)*3.2));}return o/f;} /* what has fallen on it: bowls with raised rims */
float moonH(vec3 m){return crat(m,3.1,1.)*.75+crat(m,7.3,5.)+crat(m,16.,9.)+crat(m,37.,14.)+.010*f3(m*9.)+.0028*f3(m*41.);}
void main(){vec2 q=gl_FragCoord.xy/res;float lo=(q.x-.5)*6.2831853,la=(q.y-.5)*3.1415927,cl=cos(la);vec3 m=vec3(cl*cos(lo),sin(la),cl*sin(lo));
  if(kd.x<.5){vec3 jt=vec3(n3(m*21.),n3(m*21.+7.),n3(m*21.+15.))-.5,j2=vec3(n3(m*63.),n3(m*63.+7.),n3(m*63.+15.))-.5;vec3 T=at3(normalize(m+jt*.012+j2*.006)),T2=at3(normalize(m+jt*.10));float sd=(T.r-.5)*6.;
    float land=smoothstep(-.10,.10,sd+(n3(m*110.)-.5)*.34),A=abs(la),rg=rdg(m*13.+jt),r2=rdg(m*34.+j2*2.),n=f6(m*9.+jt),dry=clamp(T2.b+(n-.5)*.34+(r2-.4)*.10,0.,1.);
    vec3 wood=mix(vec3(.026,.060,.022),vec3(.055,.088,.030),n),save=mix(vec3(.150,.135,.060),vec3(.200,.160,.080),r2),sand=mix(vec3(.46,.33,.19),vec3(.62,.47,.29),n*.6+r2*.5),rock=vec3(.30,.20,.13);
    vec3 g=mix(wood,save,smoothstep(.30,.50,dry));g=mix(g,rock,smoothstep(.46,.60,dry)*.8);g=mix(g,sand,smoothstep(.54,.76,dry));g*=.72+.62*rg;
    float cold=smoothstep(1.02,1.20,A+(n-.5)*.22),ice=max(smoothstep(1.13,1.24,A+(n-.5)*.10),exp(-pow(length(vec2((la-1.27)*1.0,(lo-.72)*cl))/.27,4.)));if(la<-1.02)ice=1.;g=mix(g,vec3(.17,.155,.125),cold*.8);
    float hy=la-.50+.20*(-lo-1.50),hi=.9*exp(-pow(hy/.040,2.)-pow((-lo-1.50)*cl/.20,4.))+.35*exp(-pow(length(vec2((la-.58)*1.8,(lo+1.52)*cl))/.25,4.))+.55*exp(-pow((la-.81)/.022,2.)-pow((lo+.18)*cl/.065,4.))+.5*exp(-pow((-lo+1.225-.09*sin(la*4.))*cl/.030,2.)-pow((la+.42)/.42,6.))+.35*exp(-pow((-lo+2.02+.25*(la-.75))*cl/.07,2.)-pow((la-.85)/.28,4.));hi=clamp(hi,0.,1.);g=mix(g,vec3(.23,.19,.15)*(.6+.8*rg),hi*.8);ice=max(ice,hi*smoothstep(.30,.62,rg+hi*.10)*.95);
    g=mix(g,vec3(.80,.85,.92)*(.86+.22*rg),clamp(ice,0.,1.));
    float sh=smoothstep(-1.15,-.02,sd+(n3(m*30.)-.5)*.7);vec3 w=mix(vec3(.0045,.016,.055),vec3(.008,.034,.090),n)*(.75+.5*f3(m*3.+5.));w+=vec3(.010,.10,.115)*sh*sh*smoothstep(.75,.35,A)*.95+vec3(.004,.030,.045)*sh;
    float seaice=smoothstep(1.20,1.30,A+(n-.5)*.16+(r2-.4)*.08);w=mix(w,vec3(.72,.80,.88),seaice);
    vec3 c=mix(w,g,land);gl_FragColor=vec4(sqrt(clamp(c,0.,1.)),(1.-land)*(1.-seaice));return;}
  if(kd.x<1.5){float c=cloud(m);vec3 j2=vec3(n3(m*63.),n3(m*63.+7.),n3(m*63.+15.))-.5;vec3 T=at3(normalize(m+j2*.010));float land=smoothstep(.485,.515,T.r),pop=T.g,L=0.;
    for(int k=0;k<3;k++){float f=k==0?70.:k==1?150.:290.;vec3 z=m*f,i=floor(z),o;z-=i+.5;float h=h12(i.xy+i.z*vec2(17.3,9.1)),h2=h12(i.yz+i.x*vec2(5.3,27.9));o=(vec3(h2,fract(h*7.7),fract(h2*9.1))-.5)*.62;float d=length(z-o);L+=step(1.-pow(pop,.75)*1.1-.018,h)*(.25+.95*h2*h2)*(exp(-d*d*(k==0?26.:15.))*(k==0?1.:.75)+.10*exp(-d*3.));}
    float web=pow(1.-abs(2.*n3(m*88.+j2*3.)-1.),9.)*.8+pow(1.-abs(2.*n3(m*47.+j2*2.+5.)-1.),12.);L+=(web*smoothstep(.10,.50,pop)*.55+pop*pop*.26)*(.35+1.2*n3(m*120.));
    gl_FragColor=vec4(c,clamp(L*land*.62,0.,1.),0.,1.);return;}
  if(kd.x>2.5){vec3 e=normalize(vec3(-m.z,0.,m.x)+1e-5),nt=cross(e,m);float h=moonH(m),k=.0035,hx=moonH(normalize(m+e*k)),hy=moonH(normalize(m+nt*k));vec2 sl=vec2(hx-h,hy-h)/k;
    float w=f3(m*2.3+4.),sea=smoothstep(.455,.57,f3(m*1.35+(w-.5)*1.1+1.7)*.8+w*.2)*smoothstep(1.,.6,abs(m.y)),al=mix(.60,.185,sea)*(.74+.52*f6(m*7.))*(.92+.16*n3(m*60.));
    for(int i=0;i<5;i++){vec3 c=i==0?vec3(.42,-.72,.55):i==1?vec3(.75,.18,-.62):i==2?vec3(-.80,.35,.48):i==3?vec3(-.25,-.30,-.92):vec3(.10,.62,.78);c=normalize(c);float d=length(m-c);if(d>1.1)continue;vec3 v=(m-c)/(d+1e-4);float ry=pow(n3(v*9.+float(i)*7.),2.6)*2.4*exp(-d*3.4)*smoothstep(.03,.10,d);al+=(i==0?.40:.26)*(ry+.55*exp(-d*d/.0032));} /* the young craters, and the bright dust they threw across half the globe */
    gl_FragColor=vec4(sqrt(clamp(al,0.,1.)),clamp(sl*.40+.5,0.,1.),1.);return;}
  vec3 w=vec3(f3(m*2.1),f3(m*2.1+5.),f3(m*2.1+11.))-.5;float mw=dot(m,normalize(vec3(.42,.62,-.66)))+.16*(f3(m*2.6+w)-.5),bd=exp(-mw*mw*8.),co=exp(-mw*mw*60.),a=f6(m*3.1+w*1.7+2.),b=f6(m*6.7+w*3.1+a*1.5),h=f3(m*2.3+w*1.2+7.),dk=smoothstep(.47,.66,f6(m*5.6+w*3.6+9.)),fi=pow(1.-abs(2.*f6(m*4.4+w*2.6+4.)-1.),7.);
  vec3 c=mix(vec3(.045,.080,.27),vec3(.29,.055,.21),smoothstep(.38,.62,h))*smoothstep(.28,.78,b)*(.20+1.05*bd);c+=vec3(.024,.18,.20)*smoothstep(.46,.76,f6(m*4.3+w*2.+9.))*(.25+.8*bd);   /* blue, rose and teal gas */
  c+=mix(vec3(.10,.28,.62),vec3(.85,.26,.42),smoothstep(.42,.60,h))*fi*smoothstep(.40,.66,a)*(.05+.42*bd);                                                                                         /* its bright threads */
  c+=vec3(.42,.35,.40)*co*(.25+.9*b)*.42;c+=vec3(.95,.72,.55)*co*pow(b,3.)*.45;c*=1.-.72*dk*(.35+.65*bd);gl_FragColor=vec4(sqrt(clamp(c*1.6,0.,1.)),1.);}   /* the Milky Way along the middle, cut by its dark lanes */

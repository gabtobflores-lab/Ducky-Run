/* 3.0 Crown's titanium, live: the very rock on the share card, as real geometry (crMesh), wearing the card's own metal. Three crystals grown together, each cut by up to fifteen planes, with five corners cleaved off.
   Every pixel asks two things of the exact shape: does the sun reach it, and what does it mirror there: open space, or the rest of the fragment */
varying vec3 vp,vf,vk;varying vec4 vw,vq,vv,vi,vt;uniform sampler2D tx;uniform vec4 PL[45],NT[15],BS[3];uniform vec3 np,vz;uniform vec4 lm; /* lm: the Earth's edge: how high, how it leans (cos, sin), how much of its air there is */
const vec3 SUN=vec3(.7115,.6886,-.1377);
vec3 W(vec3 v){return v+2.*cross(vq.xyz,cross(vq.xyz,v)+vq.w*v);}
vec3 Wi(vec3 v){return v+2.*cross(vq.xyz,cross(vq.xyz,v)-vq.w*v);}
vec3 env(vec3 d,float ro){float k=dot(d,SUN),s2=.030+2.*ro*ro; /* what the metal mirrors, already as soft as it is rough: black space, the sun and a broad light round it, a long strip on the far side, the Earth's blue below */
  vec3 c=vec3(.010,.012,.018)+vec3(1.,.95,.86)*(7.*(.030/s2)*exp((k-1.)*2./s2)+1.5*smoothstep(.55-ro*.5,.98,k)+.22*smoothstep(-.1,.8,k));
  float w=.10+ro*.8;c+=vec3(.70,.82,1.)*(.115/w)*smoothstep(w,0.,abs(d.x+.62-.18*d.y))*smoothstep(-.35,.15,d.y)*smoothstep(1.,.7,d.y);
  float b=.167+ro*.6,y=(d.y+.42)/b;return c+vec3(.16,.42,1.)*(.62*(.167/b)*exp(-y*y)*(.35+.65*smoothstep(-.7,.6,d.x))+.045*smoothstep(-.3,-.8,d.y));}
float shade(vec3 o,vec3 sun){float r=0.;for(int j=0;j<3;j++){if(abs(float(j)-vw.w)<.1)continue;vec3 e=o-BS[j].xyz;float h=dot(e,sun);if(dot(e,e)-h*h>BS[j].w)continue; /* how much metal is between here and the sun */
    float a=0.,b=1e4,cn=j==0?np.x:j==1?np.y:np.z;for(int k=0;k<15;k++){if(float(k)>=cn)break;vec4 P=PL[j*15+k];float n=dot(sun,P.xyz),D=dot(o,P.xyz)-P.w;if(n<0.){a=max(a,-D/n);}else if(D>0.){b=-1.;break;}else b=min(b,-D/(n+1e-5));}
    float l=b-a;if(l<=0.)continue;for(int i=0;i<5;i++){float c=0.,d=1e4;for(int k=0;k<3;k++){vec4 P=NT[i*3+k];float n=dot(sun,P.xyz),D=dot(o,P.xyz)-P.w;if(n<0.)c=max(c,-D/n);else d=min(d,-D/(n+1e-5));}l-=max(0.,min(b,d)-max(a,c));}r=max(r,l);}return 1.-smoothstep(0.,.05,r);}
float seen(vec3 o,vec3 d,out vec3 hn,out float wd){float best=1e4;wd=0.;hn=vec3(0.,0.,1.);for(int j=0;j<3;j++){if(abs(float(j)-vw.w)<.1)continue;vec3 e=o-BS[j].xyz;float h=dot(e,d);if(dot(e,e)-h*h>BS[j].w)continue; /* the first face of the fragment a reflection meets, if it meets one */
    float a=0.,b=1e4,cn=j==0?np.x:j==1?np.y:np.z;vec3 an=vec3(0.);for(int k=0;k<15;k++){if(float(k)>=cn)break;vec4 P=PL[j*15+k];float n=dot(d,P.xyz),D=dot(o,P.xyz)-P.w;if(n<0.){float q=-D/n;if(q>a){a=q;an=P.xyz;}}else if(D>0.){b=-1.;break;}else b=min(b,-D/(n+1e-5));}
    if(b-a<.004)continue;for(int i=0;i<5;i++){float x=1e4,in1=1.;vec3 en=an;vec3 q=o+d*a;for(int k=0;k<3;k++){vec4 P=NT[i*3+k];float n=dot(d,P.xyz),D=dot(q,P.xyz)-P.w;if(D>.0004)in1=0.;if(n>0.&&-D/n<x){x=-D/n;en=P.xyz;}}if(in1>.5){a+=x;an=-en;}}
    if(b-a<.004||a>=best)continue;best=a;hn=an;wd=b-a;}return best<9e3&&dot(hn,hn)>.5?best:-1.;}
void main(){float D=-vv.z,un=D/(vz.x*vv.w),pxl=un/res.y,bl=vi.w*un,det=min(vi.z,1.),heat=max(0.,vi.z-1.);vec3 V=normalize(vv.xyz);
  float soft=max(pxl,bl*2.),near=vw.x*step(0.,vw.x);vec3 n=W(vf),k=W(vk),nb=normalize(n+k*near),nn=normalize(n+k*max(0.,1.-(1.-near)*.036/max(.007,soft*.8)));
  float edge=clamp((1.-dot(n,nb))*5.,0.,1.),ao=vw.y,ns=dot(n,SUN);vec3 sl=Wi(SUN);float sh=ns<-.12?0.:det<.4?1.:shade(vp+vf*.006,sl);
  vec3 u=normalize(cross(vf,vec3(.31,.87,.38))),v=cross(vf,u);vec2 st=vec2(dot(vp,u),dot(vp,v))/2.4+fract(vf.xy*7.31+vf.z*3.7);
  vec4 K=vec4(.5);if(det>.05){K=texture2D(tx,st);vec4 K2=texture2D(tx,st*4.3+.31);vec2 g2=((K.xy-.5)*.40+(K2.xy-.5)*.08)/1.5*det;nn=normalize(nn-W(u*g2.x+v*g2.y));K=mix(vec4(.5),vec4(K.xy,mix(K.b,K2.b,.22),K.a),det);}
  float g=K.b,ro=mix(.07,.26,smoothstep(.35,.75,g))*(1.-.5*edge)+bl*.5;vec3 r=reflect(V,nn);if(dot(r,n)<0.)r=reflect(r,n);vec3 L=env(r,ro);
  if(det>.7){vec3 hn,r2=reflect(V,normalize(mix(nb,nn,.18)));float wd,h=seen(vp+vf*.006,Wi(r2),hn,wd);if(h>0.){vec3 q=W(hn);L=mix(vt.rgb*(.175*env(reflect(r2,q),ro+.12)+.30*max(dot(q,SUN),0.)),L,1.-(1.-smoothstep(1.1,2.4,h)*.6)*smoothstep(0.,.05+h*(.10+ro*1.6),wd));}} /* it mirrors its own other faces, dim, in the clefts */
  else L=mix(vt.rgb*.10,L,mix(.25,1.,smoothstep(.12,.55,ao)));
  float fr=1.-max(dot(nn,-V),0.);fr*=fr*fr*fr*fr;float df=max(dot(nn,SUN),0.)*sh;vec3 c=mix(vt.rgb,vec3(1.),fr)*L*.92+vt.rgb*vec3(1.,.95,.87)*df*(.76+.66*g+.5*(K.a-.5));c+=vec3(1.,.96,.9)*edge*(.05+1.5*sh*smoothstep(-.15,.5,dot(nb,SUN))); /* edges are worn, and round, and catch the light */
  if(det>.6&&sh>0.){vec2 cq=st*168.,ce=floor(cq);if(h12(ce)>.955){vec3 cn=normalize(nn+.7*(vec3(h12(ce+1.7),h12(ce+2.9),h12(ce+4.3))-.5));c+=vec3(1.,.97,.92)*smoothstep(.42,.10,length(fract(cq)-.5))*smoothstep(.75,.98,dot(reflect(V,cn),SUN))*2.6*sh;}} /* crystal faces catching the sun as it turns */
  c=c*mix(.45,1.,ao)+vt.rgb*vec3(.020,.019,.020)*(.6+.8*g);if(heat>0.){float f=1.-max(dot(nn,-V),0.);c+=vec3(1.,.50,.18)*(f*f*f*1.3+edge*.45)*heat;} /* the ones to dodge carry a thin rim of warm light */
  float ar=step(1.5,vi.y),hz=vi.y-2.*ar;c=mix(c,vec3(.030,.040,.065),hz)*vt.w;float al=vw.z; /* far off, it pales into space */
  if(ar>.5){vec2 q=(gl_FragCoord.xy-.5*res)/res.y;q=vec2(lm.y*q.x+lm.z*q.y,lm.y*q.y-lm.z*q.x)-vec2(.10,lm.x);float dn=1.735-length(q);c=mix(c,vec3(.018,.070,.170)+vec3(.10,.34,.72)*exp(-max(dn,0.)*26.),smoothstep(-.012,.075,dn)*.94*lm.w);al*=1.-smoothstep(.045,.150,dn)*lm.w;} /* going down, it sinks into the blue of the air, its foot first */
  if(bl>pxl)al=al*al*(3.-2.*al);c=c*(1.+c*.10)/(1.+c*.62);c=pow(clamp(c*1.16,0.,1.),vec3(.80));gl_FragColor=vec4(c+dith(),1.)*(al*vi.x);}

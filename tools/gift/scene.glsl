/* Mirror Fractal, the moment it is given: two lights fall as mirror images, meet, and become a cut stone; mirrors open around it, and it is everywhere. All of it is worked out, nothing is a picture */
precision highp float;
uniform vec2 res,cen; uniform float T,size,spin,tilt,zoom,roll,fade,flash,ring,line,aura,seam,dust; uniform vec3 s1,s2,s3,k1,k2; uniform vec4 op; uniform vec4 fall; varying vec2 v;
#define PI 3.14159265
mat2 R(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float h1(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
/* the title's own colours, round and round */
vec3 hue(float x){vec3 a=vec3(.36,.88,.95),b=vec3(.66,.55,1.),c=vec3(1.,.55,.80),e=vec3(1.,.87,.60);x=fract(x)*4.;return x<1.?mix(a,b,x):x<2.?mix(b,c,x-1.):x<3.?mix(c,e,x-2.):mix(e,a,x-3.);}
/* the studio around the stone: dark, with a few lights whose edges are crisp, so that every facet flashes as it turns */
float box(vec3 d,vec3 n,vec3 u,vec2 s,float e){float z=dot(d,n);if(z<=0.)return 0.;vec3 r=cross(n,u);vec2 q=abs(vec2(dot(d,r),dot(d,u))/z)-s;return smoothstep(e,-e,max(q.x,q.y))*(.62+.38*clamp(dot(q/s,vec2(-.5))+.2,0.,1.)+.35*dot(d,u));}
vec3 env(vec3 d){
  vec3 c=mix(vec3(.030,.016,.085),vec3(.11,.075,.24),smoothstep(-1.,1.,d.y));
  c+=vec3(1.,.96,.94)*3.8*box(d,vec3(-.229,.917,.321),vec3(1,0,0),vec2(.42,.62),.05);
  c+=vec3(1.,.36,.62)*3.4*box(d,vec3(-.934,.140,.327),vec3(0,1,0),vec2(.18,1.2),.04);
  c+=vec3(.16,.90,1.)*3.4*box(d,vec3(.953,.095,.286),vec3(0,1,0),vec2(.18,1.2),.04);
  c+=vec3(.58,.38,1.)*2.4*box(d,vec3(.191,-.858,.477),vec3(1,0,0),vec2(.8,.25),.08);
  c+=vec3(1.,.82,.52)*3.0*box(d,vec3(.504,.458,-.733),vec3(0,1,0),vec2(.13,.5),.03);
  c+=vec3(.66,.54,1.)*2.2*box(d,vec3(-.440,-.176,-.880),vec3(0,1,0),vec2(.35,.10),.03);
  c+=vec3(1.)*9.*pow(max(dot(d,vec3(-.433,.692,.577)),0.),420.);
  c+=vec3(1.)*7.*pow(max(dot(d,vec3(.621,-.250,.741)),0.),600.);
  return c;}
/* the stone: thirty-two facets, exact, four at a time (which way they face around the axis; how far they lean; how far from its middle) */
void pl(vec4 cx,vec4 cz,float c,float y,float D,vec3 o,vec3 d,inout float tn,inout float tf,inout vec3 nn,inout vec3 nf,inout float t2){
  vec4 dn=(cx*d.x+cz*d.z)*c+y*d.y,t=(D-(cx*o.x+cz*o.z)*c-y*o.y)/dn;
  #define FC(i) if(dn.i>0.){if(t.i<tf){tf=t.i;nf=vec3(cx.i*c,y,cz.i*c);}}else if(t.i>tn){t2=tn;tn=t.i;nn=vec3(cx.i*c,y,cz.i*c);}else if(t.i>t2)t2=t.i;
  FC(x) FC(y) FC(z) FC(w)}
void stone(vec3 o,vec3 d,out float tn,out float tf,out vec3 nn,out vec3 nf,out float t2){tn=t2=-1e3;tf=1e3;nn=nf=vec3(0,1,0);
  vec4 C0=vec4(1.,.7071068,0.,-.7071068),S0=vec4(0.,.7071068,1.,.7071068),C1=vec4(.9238795,.3826834,-.3826834,-.9238795),S1=vec4(.3826834,.9238795,.9238795,.3826834);
  pl(C0,S0,.848,.530,.530,o,d,tn,tf,nn,nf,t2);pl(-C0,-S0,.848,.530,.530,o,d,tn,tf,nn,nf,t2);
  pl(C0,S0,.848,-.530,.530,o,d,tn,tf,nn,nf,t2);pl(-C0,-S0,.848,-.530,.530,o,d,tn,tf,nn,nf,t2);
  pl(C1,S1,.940,.342,.556,o,d,tn,tf,nn,nf,t2);pl(-C1,-S1,.940,.342,.556,o,d,tn,tf,nn,nf,t2);
  pl(C1,S1,.940,-.342,.556,o,d,tn,tf,nn,nf,t2);pl(-C1,-S1,.940,-.342,.556,o,d,tn,tf,nn,nf,t2);}
vec4 gem(vec2 p,float px,float sp,float tl){ /* p in the stone's own size: it is one high from its middle to its tip */
  vec3 o=vec3(p,4.),d=normalize(vec3(p*.06,-1.));mat2 A=R(tl),B=R(sp),Bi=R(-sp),Ai=R(-tl);o.yz=A*o.yz;d.yz=A*d.yz;o.xz=B*o.xz;d.xz=B*d.xz;
  float tn,tf,t2,ec;vec3 nn,nf;stone(o,d,tn,tf,nn,nf,t2);if(tf<=tn)return vec4(0.);ec=smoothstep(.030+px,0.,tn-t2);
  float al=smoothstep(0.,px*2.5,tf-tn),F0=.13;vec3 q=o+d*tn,c=vec3(0.),r=reflect(d,nn);float F=F0+(1.-F0)*pow(1.-max(-dot(d,nn),0.),5.);r.xz=Bi*r.xz;r.yz=Ai*r.yz;c+=env(r)*F*(1.+ec);c+=ec*(vec3(.55,.50,.75)*.16+env(normalize(r+vec3(0.,.35,.2)))*.22);
  vec3 w=refract(d,nn,.476),th=vec3(1.-F),eta=vec3(1.97,2.10,2.26);
  for(int i=0;i<6;i++){vec3 q2=q+w*1e-3;stone(q2,w,tn,tf,nn,nf,t2);q=q2+w*tf;vec3 m=-nf,ex=vec3(0.),Fr=vec3(1.),e;float ci=max(-dot(w,m),0.);th*=exp(-tf*vec3(.16,.20,.06));
    vec3 s2=eta*eta*(1.-ci*ci); /* inside, a facet is a mirror; where light does get out, each colour leaves in its own direction */
    if(s2.x<1.){e=refract(w,m,eta.x);Fr.x=F0+(1.-F0)*pow(1.-sqrt(1.-s2.x),5.);e.xz=Bi*e.xz;e.yz=Ai*e.yz;ex.x=env(e).x*(1.-Fr.x);}
    if(s2.y<1.){e=refract(w,m,eta.y);Fr.y=F0+(1.-F0)*pow(1.-sqrt(1.-s2.y),5.);e.xz=Bi*e.xz;e.yz=Ai*e.yz;ex.y=env(e).y*(1.-Fr.y);}
    if(s2.z<1.){e=refract(w,m,eta.z);Fr.z=F0+(1.-F0)*pow(1.-sqrt(1.-s2.z),5.);e.xz=Bi*e.xz;e.yz=Ai*e.yz;ex.z=env(e).z*(1.-Fr.z);}
    c+=th*ex;th*=Fr;w=reflect(w,m);}
  return vec4(c+th*vec3(.16,.12,.28),al);}
/* where the lights fall: down either side, and in towards each other, faster and faster */
vec2 way(float u){float k=clamp(u,0.,1.);return vec2(.300*pow(max(1.-k*k*k,0.),.80),1.18*pow(1.-k,1.75));}
void main(){
  vec2 p=(v-cen)*res/res.y*2.;float px=2./res.y,W=res.x/res.y;
  vec3 c=vec3(.0022,.0012,.0070)+vec3(.010,.006,.034)*exp(-dot(p,p)*1.1)*(.35+aura);
  /* dust, slowly turning in the light */
  if(dust>0.){for(int i=0;i<3;i++){float f=float(i),s=7.+f*5.;vec2 q=R(.12*f+T*.012*(1.+f))*p*s+vec2(f*7.3,T*(.05+.04*f)),g=floor(q),w=fract(q)-.5;float h=h1(g+f*17.);vec2 o=(vec2(h1(g+3.1),h1(g+9.7))-.5)*.7;float r=length(w-o);c+=hue(h*3.+f*.3)*dust*step(.72,h)*(.5+.5*sin(T*(1.+h*2.)+h*40.))*.00012/(r*r+.0009)*smoothstep(.5,.1,r);}}
  /* the stone; and, once the camera goes in, its own light between mirrors: they open like a fan (op.x of them), and each ring of it holds the next, without end (op.y: how far in that begins) */
  float r=length(p),z=exp(-zoom),S=size/z,rw=r/max(S,1e-4);vec2 q=p/max(S,1e-4);float in1=op.z,ed=0.,lv=0.;
  {vec2 u=q*vec2(.95,.80);float h=smoothstep(-.9,.9,q.x);c+=mix(mix(vec3(1.,.16,.40),vec3(.34,.16,.92),smoothstep(0.,.5,h)),vec3(.04,.62,.80),smoothstep(.5,1.,h))*exp(-dot(u,u)*.95)*aura*.125*(1.-in1);}
  if(size>0.){
    if(op.x>0.){float a=abs(atan(p.x,p.y)),sec=PI/op.x,k=a/sec,f=fract(k*.5)*2.,b=(f>1.?2.-f:f)*sec,w=min(b,sec-b);ed=exp(-w*r/(px*1.3+.0013))*seam;lv=floor(k);
      float R0=op.y*.52,Lp=.80;if(rw<R0){float l=log(R0/max(rw,1e-5))/Lp,g=fract(l*.5)*2.;lv+=2.*floor(l);l=g>1.?2.-g:g;ed+=exp(-min(l,1.-l)*Lp*r/(px*1.6+.0022))*seam*.12;rw=R0*exp(-l*Lp);}
      q=R(roll)*(rw*vec2(sin(b),cos(b)));}
    vec4 g=gem(q,min(px/S,.02),spin,tilt);vec3 k=mix(vec3(1.),hue(lv*.17+T*.12+rw*.4)*1.5,in1*.72);
    vec3 gc=g.rgb;float gm=max(gc.r,max(gc.g,gc.b))+1e-3;gc=mix(gc,gc/gm*(1.-exp(-gm*.95))*1.25,in1);gc=mix(gc,pow(gc+1e-4,vec3(1.3)),in1);float gy=dot(gc,vec3(.3,.55,.15));gc=mix(gc,vec3(gy),.16*in1);gc+=vec3(.10,.085,.16)*in1*max(0.,gc.b-gc.r-gc.g);gc*=mix(1.,.52+.62*pow(1.-clamp(q.y*.95+q.x*.9,0.,1.),1.2)+.34*smoothstep(.0,.9,sin(q.x*5.+q.y*3.+T*1.1+lv*1.7)),in1);c=mix(c,gc*k*mix(1.,1.15,in1),g.a);c+=mix(hue(lv*.2+.2),vec3(1.),.55)*ed;
    c+=(vec3(1.,.93,.97)*exp(-r*r*mix(120.,14.,min(op.w,1.))*exp(-max(op.w-1.,0.)*3.6))*(1.7+1.6*max(op.w-1.,0.))+hue(r*.55-T*.3)*exp(-r*2.4)*.55)*min(op.w,1.35);}
  for(int i=0;i<3;i++){vec3 u=i==0?s1:i==1?s2:s3;if(u.z<=.01)continue;vec2 z=(p-u.xy)*(1./.0085);float d=dot(z,z);if(d>9e2)continue;vec2 a=abs(z);c+=mix(hue(float(i)*.3+.1),vec3(1.),.75)*u.z*(1.6/(1.+d*2.2)+.9*exp(-a.x*2.6-a.y*.20)+.9*exp(-a.y*2.6-a.x*.20)+.05/(1.+d*.06))*smoothstep(9e2,2e2,d);}
  /* the two lights and the paths they draw */
  if(fall.y>0.){float u=fall.x;vec2 s=vec2(abs(p.x),p.y);vec3 k=mix(k1,k2,smoothstep(-.16,.16,p.x));vec2 a=way(u);float bd=9.,ba=0.;
    for(int i=1;i<27;i++){float t=u-float(i)*.030;if(t<0.)break;vec2 b=way(t),w=b-a,z=s-a;float h=clamp(dot(z,w)/max(dot(w,w),1e-6),0.,1.),d=length(z-w*h),ag=(float(i)-1.+h)/26.;if(d*(1.+ag)<bd){bd=d*(1.+ag);ba=ag;}a=b;}
    bd/=1.+ba;float wd=mix(.0105,.0012,ba),g=pow(1.-ba,1.6)*(smoothstep(wd+px,wd-px,bd)*1.1+.00060/(bd*bd+wd*wd*.6)+.0045/(bd+.03));
    c+=(k*.9+.10)*min(g,3.)*fall.y;}
  c+=vec3(.78,.70,1.)*line*(exp(-abs(p.x)*mix(260.,60.,line))*exp(-p.y*p.y*.9)*2.2+exp(-abs(p.x)*9.)*.10*exp(-p.y*p.y*2.));
  if(ring>0.&&ring<1.){float r=length(p),w=.012+.09*ring,e=(r-ring*1.35)/w;c+=hue(atan(p.x,p.y)/PI*.5+.1)*exp(-e*e)*(1.-ring)*(1.-ring)*1.1;}
  c+=(vec3(1.)*exp(-dot(p,p)*(26.-20.*min(flash,1.)))*2.6+vec3(.60,.46,1.)*exp(-dot(p,p)*1.3)*.55)*flash;
  c*=fade;gl_FragColor=vec4(sqrt(min(c*.2,1.))+(h1(gl_FragCoord.xy+fract(T)*61.)-.5)/200.,1.);}

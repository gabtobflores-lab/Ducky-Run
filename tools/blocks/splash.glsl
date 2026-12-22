precision highp float; uniform vec2 res,ext; uniform float K,V,seed; // Supernova's death: a ball of molten rock bursting. V = the moment (0 to 1); one unit is the ball's radius
#define NF 13
#define ND 16
const mat3 R3=mat3(.00,.80,.60,-.80,.36,-.48,-.60,-.48,.64);
float h1(vec3 p){ p=fract(p*vec3(.1031,.1030,.0973)); p+=dot(p,p.yxz+33.33); return fract((p.x+p.y)*p.z); }
vec3 g3(vec3 i){ return normalize(vec3(h1(i),h1(i+19.7),h1(i+47.3))*2.-1.+1e-4); }
float gn(vec3 p){ vec3 i=floor(p),f=fract(p),u=f*f*f*(f*(f*6.-15.)+10.); vec2 e=vec2(0.,1.);
  return mix(mix(mix(dot(g3(i),f),dot(g3(i+e.yxx),f-e.yxx),u.x),mix(dot(g3(i+e.xyx),f-e.xyx),dot(g3(i+e.yyx),f-e.yyx),u.x),u.y),mix(mix(dot(g3(i+e.xxy),f-e.xxy),dot(g3(i+e.yxy),f-e.yxy),u.x),mix(dot(g3(i+e.xyy),f-e.xyy),dot(g3(i+e.yyy),f-e.yyy),u.x),u.y),u.z); }
float fbm(vec3 p){ float a=.5,s=0.; for(int i=0;i<4;i++){ s+=a*gn(p); p=R3*p*2.03+7.1; a*=.52; } return s; }
float smin(float a,float b,float k){ float h=clamp(.5+.5*(b-a)/k,0.,1.); return mix(b,a,h)-k*h*(1.-h); }
float r1(float n){ return fract(sin(n*127.1+3.7)*43758.5453); }
float T,KK,HR; vec3 D[NF],B[NF],X[ND]; vec4 F[NF],Q[NF]; float XR[ND];
void setup(){ float g=1.-pow(1.-clamp(T/.72,0.,1.),3.1); // how far it has been flung: fast, then slowed by its own weight
  HR=.98*(1.-.96*smoothstep(.02,.56,T)); if(T>.66) HR=0.; KK=mix(.55,.13,smoothstep(0.,.60,T));
  for(int j=0;j<NF;j++){ float n=float(j),a=6.2832*(n+.55*(r1(n)-.5))/float(NF)+.2,dn=.5-.5*sin(a),z=(r1(n+20.)-.38)*1.15; D[j]=normalize(vec3(cos(a)*1.22,sin(a)*.86,z)); // out to the sides and down: there is a block above it
    float L=(1.45+1.55*r1(n+40.))*(.80+.32*dn); float s=min(max(.2,L*g*1.46),3.05),w=(.24+.17*r1(n+60.)); 
    F[j]=vec4(s,w*mix(1.35,.40,smoothstep(0.,.75,T)),smoothstep(.30,.72,T+.20*(r1(n+80.)-.5)),2.+floor(2.6*r1(n+100.))); // length, thickness, how far the strand has broken up, into how many drops
    Q[j]=vec4(mix(.12,.62,smoothstep(.38,1.,T))*s,6.2832*r1(n+120.),(.24+.16*r1(n+140.))*mix(.75,1.,g)*(1.-.35*smoothstep(.5,1.,T)),1.); B[j]=(vec3(r1(n+160.),r1(n+180.),r1(n+200.))-.5)*.62; }
  for(int j=0;j<ND;j++){ float n=float(j)+300.,a=6.2832*r1(n),z=r1(n+20.)*1.3-.5,v=2.1+2.5*r1(n+40.); vec3 d=normalize(vec3(cos(a),sin(a)*.8-.12,z)); float q=1.-exp(-2.1*T); X[j]=d*(.5+v*q)+vec3(0.,-2.3*T*T,0.); XR[j]=(.05+.13*r1(n+60.)*r1(n+61.))*smoothstep(.02,.10,T)*(1.-.45*T); } }
float map(vec3 p){ if(K>.5){ float n=floor(V)*13.7; vec3 q=p; q.xy=mat2(.8,.6,-.6,.8)*q.xy; float d=length(q*vec3(.92,1.22,1.05))-.92-gn(q*.95+n)*.62-gn(q*2.1+n)*.20; return d*.72; } float d=HR>.02?length(p*vec3(1.,1.06,1.))-HR:9.; float m=d;
  for(int j=0;j<NF;j++){ vec3 e=D[j]; float s=F[j].x,u=clamp(dot(p,e)/s,0.,1.); vec3 q=p; q.y+=2.1*T*T*u*u; q-=B[j]*sin(u*3.1416)*s*.55; float a=clamp(dot(q,e),Q[j].x,s); u=a/s; vec3 r=q-e*a;
    float br=F[j].z, w=F[j].y*(1.-.42*u)*(1.+.12*sin(u*17.+Q[j].y)); w=mix(w,w*1.35*(cos(u*F[j].w*6.2832+Q[j].y)*1.25-.18),br); float f=length(r)-w; f=min(f,smin(f,length(q-e*s)-Q[j].z,.16)); d=smin(d,f,KK); }
  for(int j=0;j<ND;j++) d=min(d,length(p-X[j])-XR[j]);
  return d; }
float surf(vec3 p){ float d=map(p); if(d<.22){ vec3 q=p/(.7+1.3*T); d-=(gn(q*3.1+4.)*.085+gn(q*7.3)*.030*(.4+T))*smoothstep(.22,.0,d-.0); } return d; }
vec3 nrm(vec3 p){ vec2 e=vec2(.012,0.); return normalize(vec3(surf(p+e.xyy)-surf(p-e.xyy),surf(p+e.yxy)-surf(p-e.yxy),surf(p+e.yyx)-surf(p-e.yyx))); }
vec3 hot(float h){ h=clamp(h,0.,1.); vec3 c=mix(vec3(.030,.010,.010),vec3(.42,.035,.008),smoothstep(0.,.26,h)); c=mix(c,vec3(1.05,.17,.018),smoothstep(.20,.46,h)); c=mix(c,vec3(1.35,.50,.07),smoothstep(.42,.68,h)); c=mix(c,vec3(1.55,1.00,.36),smoothstep(.64,.86,h)); return mix(c,vec3(1.7,1.45,1.0),smoothstep(.84,1.,h)); }
vec3 env(vec3 d){ vec3 c=vec3(.030,.026,.040)+vec3(.95,.34,.08)*pow(max(d.y,0.),3.)*.55; c+=vec3(1.5,1.35,1.15)*smoothstep(.90,.97,dot(d,normalize(vec3(-.52,.62,.60)))); c+=vec3(.16,.20,.40)*smoothstep(.55,.95,dot(d,normalize(vec3(.75,-.25,.45)))); return c; }
void main(){ float k=seed-1.; vec2 j=(vec2(mod(k,4.),floor(k/4.))+.5)/4.; vec2 uv=(gl_FragCoord.xy-.5+j)/res*2.*ext-ext; T=clamp(V+(k/16.-.5)*.032,0.,1.); if(K>.5) T=fract(V); else setup(); // each sample a moment apart: true motion blur
  vec3 o=vec3(uv,6.),d=normalize(vec3(uv*.055,-1.)); float t=1.4; bool hit=false; for(int i=0;i<90;i++){ float h=surf(o+d*t); if(h<.004){ hit=true; break; } t+=h*.78; if(t>10.5)break; } if(!hit){ gl_FragColor=vec4(0.); return; }
  vec3 p=o+d*t,n=nrm(p),r=reflect(d,n); vec3 po=K>.5?vec3(floor(V)*5.1):vec3(0.); float nv=max(-dot(n,d),0.),fr=.05+.95*pow(1.-nv,5.); vec3 q=(p+po)/(.7+1.3*T); if(K>.5) q=p*.85+po; float R=K>.5?1.2:length(p);
  float th=clamp(-surf(p-n*.16)/.16,0.,1.); // how much hot rock lies behind this spot: thin strands and rims chill first
  float ns=fbm(q*2.3+9.),fine=fbm(q*6.5+2.); float h=.99-.60*T-.13*smoothstep(.5,3.2,R)+.34*ns+.14*fine-.20*(1.-th); h*=mix(.50,1.,pow(nv,.75)); // looking along the skin you see the cooler surface, face on the glow from within: that is what gives it its roundness
  float cr=smoothstep(.08,.50,T*1.05-.40+.80*ns+.18*(1.-th)-.22*smoothstep(1.,.0,R)); float ck=1.-smoothstep(.0,.055+.05*(1.-T),abs(gn(q*4.3+31.)+.35*gn(q*9.+5.))); // a crust forming in plates, molten rock showing between them
  vec3 c=hot(h)*(.94+.20*fine); vec3 S=normalize(vec3(-.52,.62,.60)); float nl=max(dot(n,S),0.); vec3 rock=vec3(.085,.070,.072)*(.22+1.25*nl)*(.8+.9*fine)+hot(h*.40)*.35; rock+=vec3(.55,.16,.04)*pow(max(n.y,0.),2.)*.10; c=mix(c,rock+hot(h*.80+.10)*ck*1.05,cr);
  vec3 b=normalize(n+.10*vec3(gn(q*8.),gn(q*8.+9.),gn(q*8.+21.))*cr); c+=env(reflect(d,b))*(fr+.05)*mix(1.25,.35,cr); c+=vec3(1.,.95,.85)*pow(max(dot(reflect(d,b),S),0.),90.)*mix(.85,.14,cr);
  c=c*(1.+c*.10)/(1.+c*.42); c=pow(clamp(c*1.30,0.,1.),vec3(.86)); float fade=1.-smoothstep(.72,1.,T); if(K>.5) fade=1.; gl_FragColor=vec4(c*fade,fade); }

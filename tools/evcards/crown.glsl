// The Crown card's hero: a great fragment of raw titanium tumbling over the rim of the Earth, the belt streaming away behind it.
precision highp float; uniform vec2 res, org; uniform float seed; uniform vec4 PL[45]; uniform vec4 NT[15]; uniform vec3 TURN;
float h1(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float h3(vec3 p){ p=fract(p*.3183099+.1); p*=17.; return fract(p.x*p.y*p.z*(p.x+p.y+p.z)); }
float vn(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h1(i),h1(i+vec2(1,0)),f.x),mix(h1(i+vec2(0,1)),h1(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=.5,s=0.; for(int i=0;i<5;i++){ s+=a*vn(p); p=mat2(1.6,1.2,-1.2,1.6)*p+7.3; a*=.5; } return s; }
float n3(vec3 x){ vec3 i=floor(x),f=fract(x); f=f*f*(3.-2.*f); return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z); }
mat3 rot(vec3 a){ vec3 c=cos(a),s=sin(a); return mat3(c.y,0.,-s.y,0.,1.,0.,s.y,0.,c.y)*mat3(1.,0.,0.,0.,c.x,s.x,0.,-s.x,c.x)*mat3(c.z,s.z,0.,-s.z,c.z,0.,0.,0.,1.); }
mat3 transpose3(mat3 m){ return mat3(m[0].x,m[1].x,m[2].x,m[0].y,m[1].y,m[2].y,m[0].z,m[1].z,m[2].z); }
const vec3 SUN=vec3(.62,.60,-.12);
float sdf(vec3 p){ float d=1e5; for(int j=0;j<3;j++){ float e=-1e5; for(int k=0;k<15;k++){ vec4 q=PL[j*15+k]; e=max(e,dot(p,q.xyz)-q.w); } d=min(d,e); } for(int k=0;k<5;k++){ float n=max(max(dot(p,NT[k*3].xyz)-NT[k*3].w,dot(p,NT[k*3+1].xyz)-NT[k*3+1].w),dot(p,NT[k*3+2].xyz)-NT[k*3+2].w); d=max(d,-n); } return d; }
float dent(vec3 p){ vec3 i=floor(p),f=p-i; float m=1.; for(int x=-1;x<=1;x++)for(int y=-1;y<=1;y++)for(int z=-1;z<=1;z++){ vec3 g=vec3(x,y,z),c=g+.2+.6*vec3(h3(i+g),h3(i+g+31.7),h3(i+g+57.3))-f; m=min(m,dot(c,c)); } return m; }
float raw(vec3 p){ return smoothstep(.42,.60,n3(p*1.6+5.)); } // where its old skin is left, pressed full of hollows by the heat, and where it broke clean
float bump(vec3 p){ float w=raw(p); return .020*(n3(p*3.1+2.)-.5)+.011*(n3(p*vec3(9.,5.,7.))-.5)+.0045*(n3(p*19.)-.5)*(.3+1.2*w)+.0016*(n3(p*52.)-.5)*(.3+1.6*w)+.014+w*.075*max(.60-dent(p*3.4+3.),0.); }
float map(vec3 p){ float d=sdf(p); return d>.10?d-.004:d+bump(p)*.8; }
vec4 crys(vec3 p,vec3 n){ // the metal's own grain, as a clean break shows it: thin plates grown along four directions, each leaning a little from the next, so that each takes the light in its turn
  float a=n3(p*2.1+11.),b=n3(p*2.1+43.); vec3 N=.57735*(a>.5?(b>.5?vec3(1.,1.,1.):vec3(-1.,1.,1.)):(b>.5?vec3(1.,-1.,1.):vec3(1.,1.,-1.))),T=normalize(cross(N,vec3(.31,.87,.38))); float k0=1.-smoothstep(.62,.88,abs(dot(n,N))),w=dot(p,N)*27.+1.6*n3(p*4.3); float i=floor(w),f=w-i,j=floor(dot(p,T)*2.6+7.*h3(vec3(i,3.,1.))); vec3 k=vec3(i,j,a>.5?1.:4.)+(b>.5?.5:0.); return vec4((vec3(h3(k),h3(k+9.3),h3(k+17.9))*2.-1.)*k0,mix(1.,smoothstep(0.,.14,min(f,1.-f)),k0)); }
vec3 nrm(vec3 p,float h){ vec2 e=vec2(h,0.); return normalize(vec3(map(p+e.xyy)-map(p-e.xyy),map(p+e.yxy)-map(p-e.yxy),map(p+e.yyx)-map(p-e.yyx))); }
vec3 env(vec3 d,vec3 s){ // what the metal mirrors: black space, the sun, a broad soft light above it and a long strip on the far side, the Earth's blue below
  float k=dot(d,s); vec3 c=vec3(.010,.012,.018)+vec3(.34,.44,.62)*.20*pow(clamp(dot(d,vec3(-.52,.50,.69)),0.,1.),2.)+vec3(.62,.72,.95)*.30*smoothstep(.93,.99,dot(d,vec3(-.35,.62,.70))); c+=vec3(1.,.95,.86)*(26.*smoothstep(.975,.995,k)+2.6*smoothstep(.55,.98,k)+.22*smoothstep(-.1,.8,k)); float st=smoothstep(.10,.0,abs(d.x+.62-.18*d.y))*smoothstep(-.35,.15,d.y)*smoothstep(1.,.7,d.y); c+=vec3(.70,.82,1.)*1.15*st; c+=vec3(.16,.42,1.)*(.62*exp(-pow((d.y+.42)*6.,2.))*(.35+.65*smoothstep(-.7,.6,d.x))+.045*smoothstep(-.3,-.8,d.y)); return c; }
float march(vec3 o,vec3 d,float t,float tm){ for(int i=0;i<96;i++){ float h=map(o+d*t); if(h<.0009) return t; t+=h*.93; if(t>tm) break; } return -1.; }
vec3 metal(vec3 p,vec3 d,mat3 M,vec3 tint,vec2 rn){ vec3 s=M*normalize(SUN); vec3 n=nrm(p,.0016),nb=nrm(p,.034); vec4 cr=crys(p,nb); float cl=1.-.85*raw(p); n=normalize(n+.085*cl*(cr.xyz-n*dot(cr.xyz,n))); float edge=clamp((1.-dot(n,nb))*5.,0.,1.);
  float g=.55*n3(p*7.)+.45*n3(p*26.); float ro=mix(.06,.24,smoothstep(.35,.75,g))*(1.-.5*edge)*mix(1.25,.80,cl); tint*=1.+cl*(.20*cr.x-.22*(1.-cr.w)); float a=6.2832*rn.x,r=sqrt(rn.y)*ro; vec3 u=normalize(cross(n,vec3(.31,.87,.38))),v=cross(n,u); vec3 m=normalize(n+(u*cos(a)+v*sin(a))*r);
  vec3 rf=reflect(d,m); if(dot(rf,n)<0.) rf=reflect(rf,n); float tr=march(p+n*.006,rf,.01,2.4); vec3 W=transpose3(M)*rf; vec3 L=env(W,normalize(SUN)); if(tr>0.){ vec3 q=p+rf*tr; vec3 nq=nrm(q,.004); L=tint*(.5*env(transpose3(M)*reflect(rf,nq),normalize(SUN))*.35+.30*max(dot(nq,s),0.)); }
  float sh=march(p+n*.006,s,.01,2.4)>0.?0.:1.; float dif=max(dot(n,s),0.)*sh; float fr=pow(1.-max(dot(n,-d),0.),5.);
  vec3 c=mix(tint,vec3(1.),fr)*L*.92; c+=tint*vec3(1.,.95,.87)*dif*(.55+.55*g); c+=vec3(1.,.96,.9)*edge*(.05+1.5*sh*smoothstep(-.15,.5,dot(nb,s))); 
  vec3 cq=p*70.,ce=floor(cq); float sp=step(.955,h3(ce))*smoothstep(.42,.10,length(fract(cq)-.5))*smoothstep(.45,.95,h3(ce+7.)*.4+.8*max(dot(reflect(d,normalize(n+.7*(vec3(h3(ce+1.),h3(ce+2.),h3(ce+3.))-.5))),s),0.)); c+=vec3(1.,.97,.92)*sp*3.2*sh; // crystal faces catching the sun
  float ao=clamp(.5+.5*sdf(p+n*.12)/.12,0.,1.); return c*mix(.45,1.,ao); }
bool sph(vec3 o,vec3 d,vec3 c,float r,out float t){ vec3 q=o-c; float b=dot(q,d),h=b*b-dot(q,q)+r*r; t=0.; if(h<0.) return false; t=max(0.,-b-sqrt(h)); return -b+sqrt(h)>0.; }
vec3 back(vec3 d,vec2 uv){ vec3 s=normalize(SUN); vec3 c=mix(vec3(.004,.005,.010),vec3(.010,.014,.028),smoothstep(-.5,.4,uv.y)); float mw=dot(uv-vec2(-.05,.12),normalize(vec2(.55,1.))); float n=fbm(uv*5.+3.); c+=vec3(.16,.17,.24)*exp(-mw*mw/.018)*smoothstep(.42,.78,n)*.32;
  for(int l=0;l<2;l++){ float f=l==0?90.:46.; vec2 g=uv*f,i=floor(g); float h=h1(i+float(l)*17.); if(h>.955){ vec2 q=fract(g)-.5-.6*(vec2(h1(i+3.),h1(i+5.))-.5); float r=length(q); c+=mix(vec3(.75,.85,1.),vec3(1.,.88,.74),h1(i+9.))*(.16+2.2*pow(h1(i+11.),9.))*exp(-r*r/(l==0?.011:.0034)); } }
  vec2 E=vec2(.10,-1.92); float R=1.735,r=length(uv-E)-R; float lit=smoothstep(-.42,.34,uv.x+.05); // the Earth: a dark limb, its air a thin bright blue line, brighter toward the sun
  if(r<0.){ vec2 q=uv*vec2(5.,16.); float cl=smoothstep(.45,.78,fbm(q+fbm(q*2.)*1.2)); c=mix(vec3(.004,.012,.035),vec3(.018,.07,.17),exp(r*13.))*(.35+.9*lit)+vec3(.30,.42,.58)*cl*.30*lit*exp(r*7.); }
  float air=exp(-abs(r)*(r>0.?46.:30.)); c+=mix(vec3(.04,.22,.85),vec3(.35,.72,1.),lit)*air*(.20+1.05*lit); c+=vec3(.85,.96,1.)*exp(-abs(r)*260.)*(.15+1.4*lit*lit); 
  return c; }
vec3 belt(vec3 o,vec3 d,vec3 c,vec2 rn){ // the belt: fragments along a wide ring, in depth; only those the ray's near are looked at
  float bt=1e5; vec3 bc=c; for(int i=0;i<74;i++){ float fi=float(i); float r1=h1(vec2(fi,1.3)),r2=h1(vec2(fi,2.7)),r3=h1(vec2(fi,4.1)),r4=h1(vec2(fi,6.9)); float u=(fi+r1)/74.; vec3 q=mix(vec3(-1.35,-1.05,.2),vec3(4.6,4.3,-22.),pow(u,1.1)); q.y-=1.1*sin(u*3.14159); q+=(vec3(r2,r3,r4)-.5)*vec3(1.9,.9,2.6)*(.45+1.5*u); float sz=(.045+.20*pow(r4,3.))*(1.+1.6*u); 
    if(i==0){ q=vec3(-.92,-.80,1.1); sz=.27; } if(i==1){ q=vec3(1.02,1.12,-1.8); sz=.30; } if(i==2){ q=vec3(.80,-.78,.2); sz=.13; }
    float t; if(!sph(o,d,q,sz*1.22,t)||t>bt) continue; mat3 M=rot(vec3(r1,r2,r3)*6.28); vec3 lo=M*(o-q)/sz,ld=M*d; float t2=march(lo,ld,t/sz,t/sz+2.6); if(t2<0.) continue; bt=t2*sz; vec3 m=metal(lo+ld*t2,ld,M,mix(vec3(.50,.48,.46),vec3(.72,.68,.62),r2),rn); bc=mix(m,vec3(.030,.040,.065),.62*smoothstep(5.,26.,bt)); }
  return bc; }
void main(){ vec2 fc=gl_FragCoord.xy+org; vec2 j=vec2(h1(fc*.013+seed*1.37),h1(fc.yx*.017+seed*2.11+4.)); vec2 uv=(fc+j-.5*res)/res.y; vec2 rn=vec2(h1(fc*.021+seed*3.1),h1(fc.yx*.031+seed*1.9+2.));
  vec3 o=vec3(0.,0.,6.); vec3 d=normalize(vec3(uv*vec2(1.,1.),-1.75)); float an=6.2832*h1(fc*.019+seed*3.7),rr=sqrt(h1(fc.yx*.023+seed*5.3)); vec3 F=o+d*(6./-d.z*1.),o2=o+vec3(cos(an),sin(an),0.)*rr*.050; vec3 dd=normalize(F-o2);
  vec3 c=back(dd,uv); c=belt(o2,dd,c,rn);
  { mat3 M=rot(vec3(.35,.60,.10)+TURN); vec3 q=vec3(.02,.06,0.); float sz=.90,t; if(sph(o2,dd,q,sz*1.3,t)){ vec3 lo=M*(o2-q)/sz,ld=M*dd; float t2=march(lo,ld,t/sz,t/sz+2.8); if(t2>0.) c=metal(lo+ld*t2,ld,M,vec3(.74,.70,.64),rn); } } // the hero
  { vec2 s=vec2(.36,.335); vec2 q=uv-s; float r=length(q); c+=vec3(1.,.93,.80)*(.0065/(r*r+.0010)*.10+.10*exp(-r*5.)+.6*exp(-abs(q.y)*330.)*exp(-abs(q.x)*7.)*.35); } // the sun, just out of the picture's edge, flaring in the lens
  c=c*(1.+c*.10)/(1.+c*.62); c=pow(clamp(c*1.16,0.,1.),vec3(.80)); gl_FragColor=vec4(c,1.); }

// The special blocks as real objects: the game's block (70 x 44 units, corners of 12) modelled and lit once, offline, in one studio, so they belong together.
// node tools/blocks/bake.js out name[,name] ; python3 tools/blocks/pack.py out
precision highp float;
uniform vec2 res; uniform float seed, K, V; uniform vec2 ext;
float h1(vec3 p){ p=fract(p*vec3(.1031,.1030,.0973)); p+=dot(p,p.yxz+33.33); return fract((p.x+p.y)*p.z); }
float vn(vec3 p){ vec3 i=floor(p),f=fract(p); f=f*f*f*(f*(f*6.-15.)+10.);
  return mix(mix(mix(h1(i),h1(i+vec3(1,0,0)),f.x),mix(h1(i+vec3(0,1,0)),h1(i+vec3(1,1,0)),f.x),f.y),mix(mix(h1(i+vec3(0,0,1)),h1(i+vec3(1,0,1)),f.x),mix(h1(i+vec3(0,1,1)),h1(i+vec3(1,1,1)),f.x),f.y),f.z); }
const mat3 R3=mat3(.00,.80,.60,-.80,.36,-.48,-.60,-.48,.64);
float fbm(vec3 p){ float a=.5,s=0.; for(int i=0;i<5;i++){ s+=a*vn(p); p=R3*p*2.03+7.1; a*=.5; } return s; }
vec3 g3(vec3 i){ return normalize(vec3(h1(i),h1(i+19.7),h1(i+47.3))*2.-1.+1e-4); }
float gn(vec3 p){ vec3 i=floor(p),f=fract(p),u=f*f*f*(f*(f*6.-15.)+10.); vec2 e=vec2(0.,1.);
  return mix(mix(mix(dot(g3(i),f),dot(g3(i+e.yxx),f-e.yxx),u.x),mix(dot(g3(i+e.xyx),f-e.xyx),dot(g3(i+e.yyx),f-e.yyx),u.x),u.y),mix(mix(dot(g3(i+e.xxy),f-e.xxy),dot(g3(i+e.yxy),f-e.yxy),u.x),mix(dot(g3(i+e.xyy),f-e.xyy),dot(g3(i+e.yyy),f-e.yyy),u.x),u.y),u.z); }
float bil(vec3 p){ float n=gn(p)*1.55; return 1.-sqrt(n*n+.004)*1.55; } // round billows with soft creases between them
float smin(float a,float b,float k){ float h=clamp(.5+.5*(b-a)/k,0.,1.); return mix(b,a,h)-k*h*(1.-h); }
float rbox(vec3 p,vec3 b,float r,float e){ vec2 q=abs(p.xy)-b.xy+r; float d=length(max(q,0.))+min(max(q.x,q.y),0.)-r; vec2 w=vec2(d+e,abs(p.z)-b.z+e); return min(max(w.x,w.y),0.)+length(max(w,0.))-e; }
float caps(vec3 p,vec3 a,vec3 b,float r){ vec3 pa=p-a,ba=b-a; return length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.))-r; }
float ell(vec3 p,vec3 r){ float k0=length(p/r),k1=length(p/(r*r)); return k0*(k0-1.)/k1; }
const vec3 SUN=vec3(-.46,.72,.52);
// the studio: a broad softbox overhead, a tall one at the left, a faint strip at the right, a cool floor
vec3 env(vec3 d){ vec3 c=mix(vec3(.05,.055,.08),vec3(.30,.33,.42),smoothstep(-.5,.9,d.y));
  float top=smoothstep(.50,.62,d.y)*smoothstep(.98,.90,d.y)*smoothstep(.92,.74,abs(d.x)); c+=vec3(1.,.985,.96)*3.0*top;
  float lf=smoothstep(-.52,-.60,d.x)*smoothstep(-.95,-.88,d.x)*smoothstep(-.35,-.20,d.y)*smoothstep(.62,.46,d.y); c+=vec3(.86,.92,1.)*1.7*lf;
  float rt=smoothstep(.70,.76,d.x)*smoothstep(.93,.87,d.x)*smoothstep(.55,.3,abs(d.y+.05)); c+=vec3(.80,.86,1.)*.75*rt; return c; }
float mat, BW=0.; vec3 BC; // which part was hit; the glowing bar, laid in last so it stays pure
float loop1(vec3 p,float s){ p.x*=s; p-=vec3(9.2,27.2,6.); float a=.34; p.xy=mat2(cos(a),-sin(a),sin(a),cos(a))*p.xy; float b=-.86; p.yz=mat2(cos(b),-sin(b),sin(b),cos(b))*p.yz; float pin=mix(.30,1.,smoothstep(-8.6,2.5,p.x)); vec2 q=p.xy/vec2(8.6,5.0*mix(.62,1.,pin)); float l=length(q); float d=abs(l-1.)*5.2*mix(.70,1.,abs(q.y)/max(l,.01))-.40; vec2 w=vec2(d,abs(p.z)-4.6*pin); return (min(max(w.x,w.y),0.)+length(max(w,0.))-.28)*.60; }
// titanium: an ingot with a broad cut edge, and a slot milled into its face for the light
float ingot(vec3 p){ vec2 q=abs(p.xy)-vec2(35.,22.)+12.; float a=length(max(q,0.))+min(max(q.x,q.y),0.)-12.,b=abs(p.z)-9.+.0011*dot(p.xy*vec2(.55,1.),p.xy*vec2(.55,1.)); float d=max(max(a,b),(a+b+3.6)*.7071); d=-smin(-d,-max(a,b),.5); d=max(d,-1e3);
  vec2 g=p.xy-vec2(0.,-.4); float sl=length(vec2(max(abs(g.x)-16.4,0.),g.y))-5.0, h=p.z-6.0; float cut=max(sl+.45*max(p.z-8.,0.)*-1.,-h); mat=0.; if(-cut>d){ d=-cut; mat=1.; } return d; }
float map(vec3 p){ mat=0.; if(K>7.5) return ingot(p)*.85;
  if(K<3.5||(K>5.5&&K<7.5)){ float dm=K>2.5&&K<3.5?5.2:K<1.5||K>5.5?2.4:1.2; vec2 g=clamp(1.-pow(abs(p.xy)/vec2(36.,23.),vec2(2.4)),0.,1.); p.z-=dm*sqrt(g.x*g.y+1e-4)*step(0.,p.z); return rbox(p,vec3(35.,22.,9.),12.,K>2.5&&K<3.5?8.4:6.5)*.86; } // the face is gently domed, so the studio's light runs across it
  if(K<4.5){ float d=rbox(p-vec3(0.,-5.,0.),vec3(33.6,17.,8.4),5.,2.6), lid=rbox(p-vec3(0.,14.6,0.),vec3(35.,7.4,9.6),4.6,2.6); if(lid<d){ d=lid; mat=1.; }
    float rb=min(rbox(p-vec3(0.,-5.,0.),vec3(4.6,17.4,9.),1.,.7),rbox(p-vec3(0.,14.6,0.),vec3(4.6,7.8,10.2),1.,.7)); rb=min(rb,rbox(p-vec3(0.,-7.,0.),vec3(34.2,3.7,9.),1.,.7)); if(rb<d){ d=rb; mat=2.; }
    float bw=min(loop1(p,1.),loop1(p,-1.)); for(int i=0;i<2;i++){ float s=i==0?1.:-1.; vec3 q=p; q.x*=s; float tl=max(abs(dot(q.xy-vec2(5.4,20.5),normalize(vec2(1.,.9)))-.0)-2.1,max(abs(q.z-10.6-.6*sin(q.y*.7))-.55,max(abs(q.y-19.)-5.2,-(q.x+.2)))); bw=min(bw,tl*.7); }
    bw=min(bw,ell(p-vec3(0.,24.2,8.),vec3(3.7,3.3,4.6))); if(bw<d){ d=bw; mat=3.; } return d; }
  // snow: mounds along the block's top edge, hanging over the front in a few soft drops
  float d=1e3; for(int i=0;i<9;i++){ float f=float(i),x=-29.+f*7.25,r=h1(vec3(f,V*7.+1.,3.)),q=h1(vec3(f,V*5.+2.,9.)); float edge=1.-pow(abs(x)/33.,6.);
    d=smin(d,ell(p-vec3(x+2.*(q-.5),20.6+1.2*r-1.8*(1.-edge),0.),vec3(8.6,4.2+3.2*r*edge,10.6)),4.2);
    float L=1.4+6.2*q*q*(.35+.65*edge); d=smin(d,caps(p,vec3(x,20.6,7.2),vec3(x+.5*(r-.5),20.6-L,8.4),2.7+1.5*r),5.2); }
  d+=.42*(vn(p*.32+V*9.)-.5)+.16*(vn(p*1.1)-.5); return d; }
vec3 nrm(vec3 p){ vec2 e=vec2(.05,0.); float m=mat; vec3 n=normalize(vec3(map(p+e.xyy)-map(p-e.xyy),map(p+e.yxy)-map(p-e.yxy),map(p+e.yyx)-map(p-e.yyx))); mat=m; return n; }
float shad(vec3 o,vec3 d,float k){ float t=.4,s=1.; for(int i=0;i<34;i++){ float h=map(o+d*t); s=min(s,.5+.5*h*k/t); if(s<0.||t>46.)break; t+=clamp(h,.25,3.); } s=max(s,0.); return s*s*(3.-2.*s); }
float ao(vec3 p,vec3 n){ float a=0.,w=1.; for(int i=1;i<6;i++){ float h=1.1*float(i); a+=w*(h-map(p+n*h)); w*=.62; } return clamp(1.-.16*a,0.,1.); }
// ---- cloud
float cshape(vec3 p){ p.x*=V>.5?-1.:1.; float d=length(p-vec3(-21.,-2.,0.))-12.5; d=smin(d,length(p-vec3(-4.,7.5,-1.))-16.5,3.); d=smin(d,length(p-vec3(16.,2.5,1.))-14.5,3.); d=smin(d,length(p-vec3(29.,-6.,0.))-8.6,3.); d=smin(d,length(p-vec3(-32.,-8.,0.))-7.2,3.); d=smin(d,length(p-vec3(4.,-4.,6.))-14.,4.); d=smin(d,length((p-vec3(0.,-9.,0.))*vec3(.40,1.,.8))-11.5,5.);
  d=max(d,-(p.y+18.5)*.8); return d; }
float cden(vec3 p,float lo){ float d=cshape(p); if(d>7.)return 0.; vec3 q=p+vec3(V*37.,0.,11.); float b=bil(q*.105)*4.6+bil(R3*q*.22+3.)*2.5; if(lo<.5) b+=bil(R3*R3*q*.46+9.)*.90+bil(q*.95+5.)*.38; d-=b-5.6; d+=1.1; return smoothstep(.30,-2.2,d); }
float pden(vec3 p,float lo){ float e=fract(V)*10./6., sh=floor(V); vec3 q=p+vec3(sh*31.,sh*17.,5.); float r=length(p*vec3(1.,1.08,1.)); float d=r-(16.5+7.*e); d-=bil(q*.115)*6.2+bil(R3*q*.24)*3.1+(lo<.5?bil(R3*R3*q*.50)*1.5+bil(q*1.0)*.7:0.)-7.0; d+=(gn(q*.105+40.)*22.+gn(q*.23+11.)*9.+5.)*e; return smoothstep(.3,-2.6-2.*e,d)*(1.-.55*e); }
vec4 cloud(vec3 o){ vec3 d=vec3(0.,0.,-1.),S=normalize(vec3(-.50,.74,.42)); float T=1.; vec3 L=vec3(0.); float dt=.72,j=h1(vec3(gl_FragCoord.xy,seed)); bool pf=K>6.5;
  for(int i=0;i<76;i++){ vec3 p=o+d*(27.-0.+(-1.)*(-dt*(float(i)+j)))*1.; p.z=27.-dt*(float(i)+j); float r=pf?pden(p,0.):cden(p,0.); vec3 gl=vec3(0.);
        if(r>.004){ float s=0.,st=1.1; vec3 q=p; for(int k=0;k<7;k++){ q+=S*st; s+=(pf?pden(q,1.):cden(q,1.))*st; st*=1.42; } float be=exp(-s*.24)*.74+.26*exp(-s*.045); float pw=1.-.38*exp(-r*3.2); float a=1.-exp(-r*dt*.62);
      float hy=smoothstep(-20.,20.,p.y); vec3 am=mix(vec3(.72,.64,.98),vec3(.86,.86,1.06),hy); float oc=exp(-(pf?0.:max(-cshape(p)-1.,0.))*.16); vec3 c=vec3(1.05,1.0,.965)*be*pw*.66+am*mix(.48,.54,oc); L+=T*a*c; T*=1.-a; }
    L+=T*gl*dt*(r>.004?1.:.0); if(T<.004)break; }
  return vec4(L,1.-T); }
// ---- inside glass
float bar(vec2 p,float w,float r){ return length(vec2(max(abs(p.x)-w,0.),p.y))-r; }
vec3 film(float c,float th){ vec3 ph=th*c/vec3(.65,.53,.44); return .5+.5*cos(6.2832*ph+vec3(0.,.35,.7)); }
void main(){ float k=seed-1.; vec2 j=(vec2(mod(k,4.),floor(k/4.))+.5)/4.; vec2 uv=(gl_FragCoord.xy-.5+j)/res*2.*ext-ext; if(K<4.5&&K>3.5) uv.y+=8.; if(K>4.5&&K<5.5) uv.y+=0.; vec3 o=vec3(uv,40.),d=vec3(0.,0.,-1.);
  if(K<.5||(K>6.5&&K<7.5)){ vec4 c=cloud(vec3(uv,27.)); vec3 q=clamp(c.rgb/max(c.a,1e-3),0.,1.); if(K<.5){ vec2 b=uv-vec2(0.,-1.6); float bd=bar(b,16.,2.9),g=exp(-max(bd,0.)*.20); q*=mix(vec3(1.),vec3(1.,.70,.40),g*.80); q*=1.-.30*exp(-max(bd,0.)*1.3); vec3 bc=mix(mix(vec3(.985,.55,.12),vec3(1.,.70,.25),smoothstep(-2.8,0.,b.y)),vec3(1.,.91,.62),smoothstep(0.,2.8,b.y)); bc+=vec3(.0,.14,.22)*exp(-b.y*b.y*1.6)*smoothstep(16.,0.,abs(b.x)); q=mix(q,bc,smoothstep(.35,-.35,bd)); } gl_FragColor=vec4(q*c.a,c.a); return; } // (the bar: a golden light set into the cloud)
  float t=0.; bool hit=false; for(int i=0;i<120;i++){ float h=map(o+d*t); if(h<.012){ hit=true; break; } t+=h*.8; if(t>64.)break; }
  if(!hit){ if(K>4.5&&K<5.5){ if(abs(uv.x)<35.&&uv.y<22.&&uv.y>-22.){ vec3 q=vec3(uv,9.05); float s=shad(q,normalize(vec3(-.30,.80,.62)),7.); float e=smoothstep(35.,31.,abs(uv.x)); gl_FragColor=vec4(vec3(.05,.07,.16)*(1.-s)*.62*e,(1.-s)*.62*e); return; } } gl_FragColor=vec4(0.); return; }
  vec3 p=o+d*t; float m=(map(p),mat); vec3 n=nrm(p),r=reflect(d,n),S=normalize(SUN); float nv=max(n.z,0.),fr=pow(1.-nv,5.),nl=max(dot(n,S),0.),ed=1.-nv; vec3 c=vec3(0.);
  if(K<1.5){ // alien: a slab of dark iridescent glass with light living inside it
    vec3 rf=refract(d,n,1./1.45); vec2 q=p.xy+rf.xy/max(-rf.z,.2)*11.; float u=q.x/70.+.5,w=q.y/44.+.5; vec3 A=mix(vec3(.30,.13,.72),vec3(.05,.46,.70),smoothstep(0.,1.,u*.8+w*.25)),B=mix(vec3(.05,.44,.72),vec3(.06,.62,.48),smoothstep(0.,1.,u*.8+w*.25)); vec3 body=mix(A,B,V);
    float ne=fbm(vec3(q*.050,V*3.)+fbm(vec3(q*.09,4.))*1.2); float vein=pow(1.-abs(ne*2.-1.),5.); c=body*(.16+.30*smoothstep(-24.,24.,q.y)+.62*vein); float bd=bar(q-vec2(0.,-.6),15.6,3.); c+=mix(vec3(.50,.62,1.),vec3(.46,1.,.92),V)*(.50*exp(-max(bd,0.)*.17)); BW=smoothstep(.55,-.55,bd); BC=mix(mix(vec3(.80,.86,1.),vec3(.80,1.,.97),V),vec3(1.),smoothstep(-2.4,.8,q.y+.6));
    float ca=smoothstep(.0,1.,dot(normalize(uv+1e-3),normalize(vec2(.62,-.78))))*smoothstep(.20,.75,ed)*smoothstep(1.,.80,ed); c+=mix(vec3(.45,.60,1.),vec3(.40,1.,.86),V)*ca*.95; // light gathered at the far edge
    vec3 tf=film(nv,1.35+.55*V+.012*p.x+.02*p.y); c+=tf*(.10+.95*smoothstep(.10,.85,ed))*.62*(.5+.5*env(r)); c+=env(r)*(.05+.95*fr)*.72; c+=pow(max(dot(r,S),0.),260.)*3.; }
  else if(K<2.5){ // Proton: a block of light: white glass lit from inside, strands of the ribbon running through it
    vec3 rf=refract(d,n,1./1.35); vec2 q=p.xy+rf.xy/max(-rf.z,.2)*9.; float yy=q.y-9.*sin(q.x*.036+.5)-.0016*q.x*q.x*4.; float st=0.; for(int i=0;i<4;i++){ float f=float(i); st+=pow(vn(vec3(yy*(.40+.62*f)+f*31.,q.x*.010+f,2.)),3.2)*(.44-.07*f); } st*=smoothstep(26.,4.,abs(yy-2.));
    float bd=bar(q-vec2(0.,-.4),15.4,2.9); c=mix(vec3(.84,.885,.985),vec3(1.),smoothstep(-26.,10.,q.y-.18*q.x)); c-=vec3(.15,.105,.030)*st; c*=1.-.20*smoothstep(.12,.62,ed)*(1.-.6*smoothstep(-.4,.7,dot(n,S))); c-=vec3(.16,.11,.02)*exp(-max(bd,0.)*.55); vec3 bc=mix(vec3(.36,.52,1.),vec3(.62,.76,1.),smoothstep(-3.,3.,q.y+.4)); c=mix(c,bc,smoothstep(.45,-.45,bd)); c+=vec3(.8)*exp(-pow((q.y+1.1)/.55,2.))*smoothstep(15.,3.,abs(q.x))*smoothstep(.2,-.4,bd);
    c+=vec3(1.)*smoothstep(.55,.95,ed)*.55+env(r)*(.02+.4*fr)*.5; }
  else if(K<3.5){ // sugar: peppermint white, red stripes winding round it, a clear gloss over all
    float a=atan(p.y,p.z+3.); float u=p.x*.92+p.y*.86+(9.-p.z)*1.1; float s=mod(u+2.,19.); float red=smoothstep(0.,.5,s)*smoothstep(9.2,8.7,s),fine=smoothstep(11.6,12.,s)*smoothstep(13.6,13.2,s)+.0*a; vec3 al=mix(vec3(.985,.955,.92),vec3(.80,.035,.065),max(red,fine*.92)); al*=.97+.06*fbm(p*.35);
    float w=dot(n,S)*.5+.5; vec3 sss=mix(vec3(.62,.20,.20),vec3(1.),smoothstep(.10,.75,w)); c=al*(w*w*1.05*sss+.20*mix(vec3(.70,.50,.55),vec3(.85,.92,1.1),n.y*.5+.5)); c*=mix(.72,1.,smoothstep(-24.,2.,p.y)); vec3 nb=normalize(n+.018*(vec3(vn(p*.6),vn(p*.6+9.),0.)-.5)); vec3 rr=reflect(d,nb); c+=env(rr)*(.055+.9*fr)*.95; c+=pow(max(dot(rr,S),0.),420.)*4.; float gy=p.y-14.6+.0022*p.x*p.x; c=mix(c,vec3(1.),.62*smoothstep(1.7,.9,abs(gy))*smoothstep(27.,20.,abs(p.x+2.))*smoothstep(-26.,-10.,-p.x+0.)); }
  else if(K<4.5){ // a wrapped present: printed paper, a lid, satin ribbon, a bow
    vec3 pa=V<.5?vec3(.66,.045,.075):V<1.5?vec3(.035,.30,.17):V<2.5?vec3(.055,.13,.42):vec3(.80,.52,.16),rb=V<.5?vec3(1.,.76,.34):V<1.5?vec3(.80,.07,.10):V<2.5?vec3(.90,.93,1.):vec3(.72,.05,.09); float a=ao(p,n),s=shad(p+n*.15,S,9.); vec3 q=p; float cr=(fbm(vec3(q.xy*.10,2.))-.5); vec3 al=pa;
    if(m<1.5){ vec2 g=vec2(q.x,q.y)/vec2(8.2,7.4); g.x+=.5*mod(floor(g.y),2.); vec2 f=(fract(g)-.5)*vec2(8.2,7.4); float an=atan(f.y,f.x),st=length(f)*(1.+.42*cos(an*4.)*1.); float foil=smoothstep(1.35,1.0,st); if(V>2.5) foil=smoothstep(.60,.75,abs(fract((q.x+q.y*.8)/7.)-.5)*2.); vec3 fo=V>2.5?vec3(.98,.80,.46):mix(vec3(1.,.82,.48),vec3(.92,.95,1.),step(1.5,V)); vec3 nn=normalize(n+vec3(cr*.30,(fbm(vec3(q.xy*.09,8.))-.5)*.30,0.)); al=mix(pa,fo*.75,foil*.85); float w=max(dot(nn,S),0.); c=al*(w*s*1.02+.34*a*mix(vec3(.60,.50,.55),vec3(.90,.95,1.08),n.y*.5+.5)); vec3 rr=reflect(d,nn); c+=env(rr)*(.030+.55*fr+.24*foil)*a*mix(.45,1.,s); }
    else { vec3 T=m>2.5?vec3(0.,0.,1.):(abs(p.x)<5.?vec3(1.,0.,0.):vec3(0.,1.,0.)); float sh=.92+.10*vn(vec3(p.x*(abs(p.x)<5.?3.2:.2),p.y*(abs(p.x)<5.?.2:3.2),p.z*2.6)); vec3 H=normalize(S+vec3(0.,0.,1.)); float th=dot(T,H),sp=pow(max(1.-th*th,0.),22.)*max(dot(n,H),0.); al=rb*sh; float w=dot(n,S)*.5+.5; c=al*(w*w*mix(.45,1.,s)*1.10+.24*a); c*=mix(.50,1.,a); c+=mix(rb,vec3(1.),.45)*sp*.55*mix(.3,1.,s)+env(r)*rb*.16*a+env(r)*.4*fr*a; if(m>2.5&&nv<.25) c*=.82; } }
  else if(K<5.5){ // snow: light sinks in and comes back blue
    vec3 Q=normalize(vec3(-.30,.80,.62)); float a=ao(p,n),s=shad(p+n*.2,Q,6.); vec3 nn=normalize(n+.22*(vec3(vn(p*1.9),vn(p*1.9+7.),vn(p*1.9+13.))-.5)); float w=clamp(dot(nn,Q)*.62+.38,0.,1.); c=mix(vec3(.50,.62,.88),vec3(1.,.995,.985),smoothstep(.05,.80,w*mix(.62,1.,s))); c*=mix(.80,1.,a); c+=.10*fr; float g=h1(floor(p*3.1)); c+=step(.985,g)*.35*w; }
  else if(K<7.5){ // struck by lightning: a dark glass block with the charge crawling inside it
    vec3 rf=refract(d,n,1./1.45); vec2 q=p.xy+rf.xy/max(-rf.z,.2)*9.; vec2 wq=q+7.*vec2(fbm(vec3(q*.07,1.))-.5,fbm(vec3(q*.07,5.))-.5)*2.4; float v1=abs(vn(vec3(wq*.105,3.))-.5),v2=abs(vn(vec3(wq*.21+9.,7.))-.5); float ve=exp(-v1*46.)*1.1+.55*exp(-v2*52.)*smoothstep(.22,.0,v1); c=mix(vec3(.035,.055,.17),vec3(.10,.19,.46),smoothstep(-22.,22.,q.y)); c+=vec3(.12,.34,1.)*(.55*exp(-v1*11.))+vec3(.62,.84,1.)*ve*1.15; float bd=bar(q-vec2(0.,-.6),15.6,3.); c=mix(c,c*.35+vec3(.10,.26,.75)*.5,smoothstep(5.,1.,bd)); c+=vec3(.30,.58,1.)*.62*exp(-max(bd,0.)*.22); BW=smoothstep(.5,-.5,bd); BC=mix(vec3(.70,.87,1.),vec3(1.),smoothstep(-2.4,1.2,q.y+.6));
    c+=vec3(.42,.70,1.)*smoothstep(.22,.82,ed)*.85+env(r)*(.05+.9*fr)*.7+pow(max(dot(r,S),0.),260.)*3.; }
  if(K>7.5){ BW=0.; // satin titanium, brushed along its length: the studio smears out across the grain; the cut edge is polished
    vec3 F=vec3(.66,.625,.585); float a=ao(p,n), pol=smoothstep(.10,.24,ed)*(1.-step(.5,m)), gr=vn(vec3(p.x*.045,p.y*5.2,V*9.))*.55+vn(vec3(p.x*.16+7.,p.y*11.,V*5.))*.45, big=vn(vec3(p.x*.05,p.y*.05,V*3.+2.)); vec3 L=vec3(0.); float W=0.;
    for(int i=0;i<9;i++){ float f=float(i)/4.-1.,w=exp(-f*f*1.8); vec3 nn=normalize(n+vec3(0.,1.,0.)*(f*mix(.34,.035,pol)+(gr-.5)*mix(.20,.02,pol))+vec3(1.,0.,0.)*(big-.5)*.10); vec3 rr=reflect(d,nn); L+=w*(env(rr)+vec3(1.,.95,.88)*1.9*exp(-pow((rr.x+.30+.10*rr.y)/.16,2.))*smoothstep(-.6,.2,rr.y)); W+=w; } L/=W;
    L+=vec3(1.,.985,.96)*(1.-pol)*(.52+.62*smoothstep(-22.,22.,p.y+.25*p.x)+.30*exp(-pow((p.x+.55*p.y+9.)/11.,2.)));c=F*L*mix(.66,1.10,pol)*(.80+.40*gr); /* the open face: a broad light from in front, and a sheen that leans across it */ c+=F*.075*mix(vec3(.55,.70,1.),vec3(1.,.93,.84),n.y*.5+.5); c*=mix(.52,1.,a); c*=mix(.70,1.04,smoothstep(-24.,20.,p.y)); float sc=step(.965,h1(vec3(floor(p.y*4.2),floor(p.x*.035+h1(vec3(floor(p.y*4.2),1.,2.))*9.),3.)))*(1.-pol); c*=1.+.16*sc;
    float bd=bar(uv-vec2(0.,-.4),16.2,3.05); c+=vec3(1.,.52,.13)*.50*exp(-max(bd,0.)*.32)*(m>.5?1.9:.75); if(m>.5){ c*=.55; c+=vec3(1.,.47,.10)*.34; } c=c*(1.+c*.10)/(1.+c*.42); c=pow(clamp(c,0.,1.),vec3(.88));
    BW=smoothstep(.42,-.42,bd); BC=mix(mix(vec3(.96,.50,.09),vec3(1.,.70,.26),smoothstep(-3.,0.,uv.y+.4)),vec3(1.,.93,.72),smoothstep(-.4,2.4,uv.y+.4)); BC+=vec3(0.,.12,.22)*exp(-pow((uv.y+.1)/1.1,2.))*smoothstep(16.,4.,abs(uv.x)); }
  if(K<1.5||(K>5.5&&K<7.5)||(K>2.5&&K<4.5)) c=c*(1.+c*.12)/(1.+c*.12+max(c-.72,0.)*.55); c=clamp(c,0.,1.); if(K>2.5&&K<4.5) c=pow(c,vec3(.82)); c=mix(c,BC,BW); gl_FragColor=vec4(c,1.); }

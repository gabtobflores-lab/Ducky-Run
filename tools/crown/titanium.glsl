// Raw titanium seen from close by: a skin of crystal grains, each tilted its own way, over broken, forged faces. Nothing here is random per pixel, so the pictures are clean.
vec4 grain(vec3 x){ vec3 i=floor(x),f=fract(x); float a=9.,b=9.; vec3 id=vec3(0.); for(int k=-1;k<2;k++)for(int j=-1;j<2;j++)for(int l=-1;l<2;l++){ vec3 g=vec3(float(l),float(j),float(k)),c=i+g; vec3 h=vec3(h3(c+.5),h3(c.yzx+17.3),h3(c.zxy+41.7)); vec3 r=g+.15+.7*h-f; float d=dot(r,r); if(d<a){ b=a; a=d; id=vec3(h3(c.zyx+5.1),h3(c.yxz+29.2),h3(c.xzy+63.4)); } else if(d<b) b=d; } return vec4(id-.5,sqrt(b)-sqrt(a)); }
float ridge(vec3 p){ return 1.-abs(2.*n3(p)-1.); }
float ledge(float h){ float f=fract(h); return f*(1.-smoothstep(.80,1.,f)); } // growth steps: a slow rise, then a break
float relief(vec3 p){ float a=n3(p*2.1+2.),b=n3(p*4.7+11.),m=n3(p*1.3+40.); return .036*(a-.5)+.022*(ridge(p*vec3(2.6,3.7,2.9)+7.)-.6)+.046*(ledge(dot(p,vec3(1.55,-2.5,1.2))+a*.30)-.4)*smoothstep(.40,.60,m)+.030*(ledge(dot(p,vec3(-3.6,-1.5,2.4))+b*.16)-.4)*smoothstep(.56,.40,m)+.006*(ridge(p*7.7+3.)-.6)+.0032*(n3(p*21.)-.5); } // straight steps, in two directions, as a crystal breaks
float fine(vec3 p){ return .0024*(ridge(p*vec3(34.,52.,34.))-.5)+.0009*(n3(p*130.)-.5); }
vec3 around(vec3 d,vec3 s,float ro){ // what it mirrors, already softened by how rough it is: the sun, a tall soft light behind it, a cool strip, black space, and the Earth's bright limb below
  float k=dot(d,s),w=ro*ro; vec3 c=vec3(.012,.014,.020); c+=vec3(1.,.93,.82)*(3.4/(1.+w*34.)*exp((k-1.)/(.012+w*.9))+.62*smoothstep(.10-ro,.98,k));
  c+=vec3(.92,.94,1.)*.34*smoothstep(.05-ro,.85,d.y)*(.35+.65*smoothstep(-.9,.7,d.x)); float q=(d.x+.66-.20*d.y)/(.09+ro*.6); c+=vec3(.66,.80,1.)*.50*exp(-q*q)*smoothstep(-.4,.3,d.y)/(1.+ro*2.);
  float l=(d.y+.34)/(.05+ro*.42); c+=vec3(.20,.50,1.)*(.62/(1.+ro*3.)*exp(-l*l)+.16*smoothstep(-.18+ro,-.75,d.y))*(.45+.55*smoothstep(-.8,.5,d.x)); return c; }
vec3 metal2(vec3 p,vec3 d,mat3 M,vec3 tint){ vec3 s=M*normalize(SUN),n0=nrm(p,.0030),nb=nrm(p,.040); float edge=clamp((1.-dot(n0,nb))*3.2,0.,1.);
  vec2 e=vec2(.0016,0.); vec3 fg=vec3(fine(p+e.xyy)-fine(p-e.xyy),fine(p+e.yxy)-fine(p-e.yxy),fine(p+e.yyx)-fine(p-e.yyx))/(2.*e.x); vec3 n=normalize(n0+(fg-n0*dot(fg,n0))*.55);
  vec3 w=p+.05*(vec3(n3(p*5.),n3(p*5.+9.),n3(p*5.+21.))-.5); vec4 g1=grain(w*vec3(6.,8.2,6.6)),g2=grain(w*vec3(17.,21.,18.)+3.),g3=grain(w*vec3(46.,58.,50.)+11.); float rough=smoothstep(.30,.72,n3(p*3.3+31.)); // here the grains show, there the skin is matt
  vec3 l1=normalize(g1.yzx+.01),l2=normalize(g2.zxy+.01); float st=sin(dot(p,l1)*300.+6.*n3(p*30.))*.55+sin(dot(p,l2)*620.)*.45; // each grain is etched with its own fine parallel lines
  n=normalize(n+(g1.xyz*.30+g2.xyz*.26+g3.xyz*.12)*mix(1.,.40,rough)+l1*st*.050*(1.-.6*rough)); float ro=mix(.12,.34,rough)*(1.+.7*g2.x);
  vec3 rf=reflect(d,n); if(dot(rf,n0)<.02) rf=normalize(rf-n0*(dot(rf,n0)-.02)); mat3 T=transpose3(M); vec3 L=around(T*rf,normalize(SUN),ro); float tr=march(p+n0*.014,rf,.01,2.4); if(tr>0.){ vec3 q=p+rf*tr; vec3 nq=nrm(q,.006); L=mix(L*.12,tint*(.30*around(T*reflect(rf,nq),normalize(SUN),.5)+.22*max(dot(nq,s),0.)),.75); }
  float sh=march(p+n0*.022,s,.01,2.4)>0.?0.:1.,nl=max(dot(n,s),0.)*sh,fr=pow(1.-max(dot(n,-d),0.),5.); float alb=.74+.16*(g1.x+g2.y)+.30*(n3(p*2.4+13.)-.5)+.05*st;
  float ao=clamp(.45+.55*sdf(p+n0*.16)/.16,0.,1.); // hollows are dark
  vec3 c=mix(tint*alb,vec3(1.),fr*.8)*L*1.15; c+=tint*alb*vec3(1.,.95,.87)*nl*.44; vec3 hv=normalize(s-d); float sp=pow(max(dot(n,hv),0.),mix(90.,22.,rough))*sh; c+=vec3(1.,.95,.87)*sp*mix(2.4,.6,rough); c+=vec3(1.,.95,.88)*edge*(.03+.75*sh*smoothstep(-.10,.55,dot(nb,s)))*(.55+.9*n3(p*24.));
  vec3 P=T*p; c*=mix(.42,1.12,smoothstep(-.95,.95,dot(P,normalize(vec3(.75,.65,.1))))); c+=tint*vec3(.10,.24,.55)*.20*smoothstep(.1,-1.,(T*n).y)*(.6+.8*alb); // light falls off across it; the Earth lights it from below
  return c*ao; }

/* 3.2 The crown itself: solid gold, exact to the pixel. The belt has melted into a ring round the top of the Earth; it is thrown up in points as a drop throws up a splash, sets, and is polished; its gems are the game's two colours.
   One shape described by its distance (map), walked along each line of sight. What makes it gold is what it mirrors: a dark studio with a broad light above, long lights at its sides, the Earth's blue from below and the sun behind */
uniform vec3 cp,rx,ry,rf;uniform vec4 su,rg,gf,gt; /* gf: the band, how high its points stand, how hot it is, its gems; gt: how far it has turned, how liquid it is, seconds, how much of it shows */
const float YB=.832,NP=8.,SEC=.785398;
float n3(vec3 p){float i=floor(p.z),f=p.z-i;f=f*f*(3.-2.*f);return mix(vn(p.xy+i*vec2(37.1,17.7)),vn(p.xy+(i+1.)*vec2(37.1,17.7)),f);}
float smn(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
vec3 gl_;float gd_; /* the nearest gem: where on it, how far */
float gem(float x,float h){return clamp(x*5.-h*3.2,0.,1.);}
float map(vec3 p){float y=p.y-YB,r=length(p.xz),a=(atan(p.z,p.x)-gt.x)/SEC,i=floor(a+.5),fa=a-i,u=fa*SEC*r,f=abs(fa)*2.,yc=clamp(y,-.05,.62),dr=r-(.560+.07*yc+.30*yc*yc);
  float h1=hs(i+.5+NP*step(i,-.5)),lq=gt.y,hh=gf.y*(1.+lq*(h1-.5)*.75),s=max(0.,1.-f),wv=lq*.012*sin(a*SEC*3.+gt.z*7.)+lq*.008*sin(a*SEC*7.-gt.z*9.);
  float pk=pow(s,1.55),top=-.035+gf.x*.195+wv+hh*.285*pk,sl=hh*.285*1.55*pow(s+1e-3,.55)*2./(SEC*max(r,.3)),w=.0125+.006*lq;
  vec2 q=vec2(max((y-top)/sqrt(1.+sl*sl),-y-.05),abs(dr)-w)+.010;float d=min(max(q.x,q.y),0.)+length(max(q,0.))-.010;
  float k=.010+.055*lq;d=smn(d,length(vec2(y-.004,dr))-.022*gf.x,k);d=smn(d,length(vec2(y-(gf.x*.195-.045)+wv*-1.,dr))-.0165*gf.x,k); /* two rolled edges */
  float yt=-.035+gf.x*.195+hh*.285;d=smn(d,max(length(vec2(u,dr-.012))-.0105,max(y-yt,.10-y)),.012+.03*lq); /* a rib up each point */
  float br=.0335*min(1.,gf.y*1.4)*(1.+.25*lq),yb=yt+.024+lq*(.05+.09*h1)*gf.y;d=smn(d,length(vec3(u,y-yb,dr))-br,.012+.045*lq); /* a bead at its tip: a drop, about to leave, that did not */
  float ub=(abs(fa)-.5)*SEC*r,ys=-.035+gf.x*.195+.020;d=smn(d,length(vec3(ub,y-ys-.012*gf.y,dr))-.019*min(1.,gf.y),.010+.03*lq);
  gd_=9.;float ge=gem(gf.w,h1*.6);if(ge>0.){float b=ge*(1.+.5*sin(ge*3.1416)*(1.-ge));vec3 g=vec3(u,(y-.074)*.92,(dr-.016)*1.55);float gr=.0385*b;d=smn(d,length(vec2(length(g.xy)-gr*1.12,g.z))-.0072*b,.006); /* set in a collar */
    gl_=vec3(g.xy/gr,i);gd_=(length(g)-gr)*.62;vec3 g2=vec3(u,(y-.215)*.8,(dr-.022)*1.4);float r2=.0165*b,d2=(length(g2)-r2)*.7;if(d2<gd_){gd_=d2;gl_=vec3(g2.xy/r2,99.);}vec3 g3=vec3(ub,y-.074,(dr-.013)*1.4);float r3=.0135*b,d3=(length(g3)-r3)*.7;if(d3<gd_){gd_=d3;gl_=vec3(g3.xy/r3,98.);}}
  return min(d,gd_);}
vec3 env(vec3 r,float ro){vec3 c=vec3(dot(r,rx),dot(r,ry),-dot(r,rf));float w=.05+ro*.9;vec3 S=normalize(vec3(su.xy,-rg.x)); /* in front of the camera, z toward us */
  vec3 L=vec3(.010,.012,.026)+vec3(.020,.020,.055)*smoothstep(-.2,1.,c.y);
  L+=vec3(1.,.965,.90)*2.7*smoothstep(.40-w,.40+w,c.y)*smoothstep(.93+w,.93-w,c.y)*smoothstep(.80+w,.80-w,abs(c.x+.10));                 /* the broad light above */
  L+=vec3(1.,.93,.82)*2.3*smoothstep(.085+w,.085-w*.5,abs(c.x+.70+.12*c.y))*smoothstep(-.55,-.1,c.y)*smoothstep(.95,.5,c.y);              /* a long one on the left */
  L+=vec3(.55,.72,1.)*1.5*smoothstep(.055+w,.055-w*.5,abs(c.x-.78+.10*c.y))*smoothstep(-.6,-.2,c.y)*smoothstep(.9,.4,c.y);                /* a thinner, colder one on the right */
  L+=vec3(.16,.42,1.)*(.95*exp(-pow((c.y+.30)/(.10+w),2.))+.10*smoothstep(-.25,-.7,c.y));                                                   /* the Earth's bright edge, and its night */
  float k=max(dot(c,S),0.);L+=vec3(1.,.74,.42)*su.z*(5.*pow(k,mix(60.,10.,ro))+.7*pow(k,5.));return L;}
const vec3 AU=vec3(1.,.700,.270);
void main(){vec2 q0=camUV(UV());float asp=res.x/res.y;vec2 uv=vec2((q0.x-.5)*asp+cam.x*.004,.5-q0.y);float L=rg.x,px=1./(L*res.y);vec3 rd=normalize(rf*L+rx*uv.x+ry*uv.y);
  float b=dot(cp,rd),h=b*b-dot(cp,cp)+1.,tE=h>0.&&b<0.?-b-sqrt(h):1e4; /* the Earth hides its far foot */
  const float RO=.80;float A=dot(rd.xz,rd.xz),B=dot(cp.xz,rd.xz),C=dot(cp.xz,cp.xz)-RO*RO,D=B*B-A*C;gl_FragColor=vec4(0.);if(D<0.)return;D=sqrt(D);float t0=(-B-D)/A,t1=(-B+D)/A,ya=(YB-.07-cp.y)/rd.y,yb=(YB+.64-cp.y)/rd.y;t0=max(t0,min(ya,yb));t1=min(min(t1,max(ya,yb)),tE);if(t1<=t0)return;
  float s=t0,d=1.,e=px*.45;vec3 P;bool hit=false;for(int i=0;i<72;i++){P=cp+rd*s;d=map(P);if(d<e*s){hit=true;break;}s+=d*.82;if(s>t1)break;}if(!hit)return;
  float gg=gd_;vec3 gp=gl_;bool jw=gg<=d+1e-5&&gf.w>0.;vec2 E=vec2(max(px*s*.7,.0007),0.);vec3 n=normalize(vec3(map(P+E.xyy)-map(P-E.xyy),map(P+E.yxy)-map(P-E.yxy),map(P+E.yyx)-map(P-E.yyx)));
  float r=length(P.xz),y=P.y-YB;vec3 rad=vec3(P.xz/r,0.).xzy;float inn=smoothstep(.2,-.4,dot(n,rad))*step(r,.56+.07*y+.30*y*y);
  float ao=1.;{float a=0.;a+=max(0.,.018-map(P+n*.018))/.018*.55;a+=max(0.,.055-map(P+n*.055))/.055*.45;ao=clamp(1.-a*.85,.06,1.);}
  vec3 c;float fr=pow(1.-max(dot(n,-rd),0.),5.);
  if(jw){vec2 g=gp.xy;float rr=length(g),an=atan(g.y,g.x);bool big=gp.z<90.;vec3 T=normalize(cross(vec3(0.,1.,0.),rad)),U=cross(rad,T);
    float fa=floor(an/.7854+.5)*.7854,fb=(floor(an/.7854)+.5)*.7854;vec2 o1=vec2(cos(fa),sin(fa)),o2=vec2(cos(fb),sin(fb));float tb=step(rr,.52);vec3 fn=normalize(mix(rad+.75*(T*o1.x+U*o1.y)*mix(1.,1.35,step(.80,rr)),rad,tb)); /* cut: a table, eight faces round it, and the back faces seen through them */
    vec3 bn=normalize(rad+(tb>.5?1.05:.55)*(T*o2.x+U*o2.y)),bn2=normalize(rad-.8*(T*o1.x+U*o1.y));vec3 q=refract(rd,fn,.55),r1=reflect(q,bn),r2=reflect(q,bn2);
    vec3 tn=big?(mod(gp.z,2.)<.5?vec3(1.,.10,.26):vec3(.04,.78,.92)):vec3(.93,.96,1.);vec3 li=env(r1,.10)*.75+env(r2,.06)*.75;li+=vec3(1.)*3.*pow(max(0.,dot(r1,normalize(rx*sin(gt.z*.7+an)+ry*.9-rf*.7))),26.); /* it flashes as it turns */
    c=tn*tn*(.10+li*(big?1.25:.9))+tn*.05;c+=env(reflect(rd,fn),.03)*(.05+.95*pow(1.-max(dot(fn,-rd),0.),4.));c*=mix(1.,.45,smoothstep(.86,1.,rr));c*=.6+.4*ao;}
  else{float lq=gt.y,nz=n3(P*46.),nz2=n3(P*vec3(30.,220.,30.));vec3 nn=normalize(n+lq*.22*(vec3(n3(P*17.+gt.z),n3(P*17.+7.-gt.z),n3(P*17.+19.))-.5)+(1.-lq)*.030*(vec3(nz,n3(P*46.+9.),n3(P*46.+21.))-.5));
    float flat_=smoothstep(.035,.05,y)*smoothstep(.125,.11,y),ro=mix(.045+.05*nz,.24+.10*nz2,flat_*(1.-lq)*.8);vec3 rr=reflect(rd,nn),l=env(rr,ro);                 /* polished; the band's face is brushed, so that its edges and gems stand out */
    float up=smoothstep(-.1,.5,nn.y);vec3 oth=AU*(.22+.30*env(reflect(rr,rad),.35));l=mix(l,oth,inn*(1.-.75*smoothstep(.25,.75,rr.y))*.85);                       /* inside, it mirrors its own far wall */
    c=l*mix(AU,vec3(1.),fr)*1.08;c=mix(c,c*AU,(1.-ao)*.8)*mix(.30,1.,ao);c+=AU*vec3(.055,.040,.030)*(.4+.6*ao);
    c+=vec3(1.,.80,.50)*su.z*.9*pow(1.-max(dot(n,-rd),0.),3.)*smoothstep(-.25,.6,dot(n,normalize(rf*rg.x+rx*su.x+ry*su.y)))*ao;                                    /* the sun behind it runs along its edges */
    float te=gf.z*1.55-.50*clamp(y/.5,0.,1.)*(1.-lq)-.42*n3(P*13.+vec3(0.,-gt.z*.6,0.))*(1.2-gf.z);if(te>0.){vec3 bb=vec3(smoothstep(0.,.30,te),smoothstep(.10,.85,te)*.80,smoothstep(.45,1.25,te)*.72)*(.35+2.6*te*te);c=mix(c,c*.35,smoothstep(0.,.5,te))+bb*(.45+.55*max(dot(n,-rd),0.));}}
  c=c*(1.+c*.10)/(1.+c*.62);c=pow(clamp(c*1.16,0.,1.),vec3(.80));gl_FragColor=vec4(c+dith(),1.)*gt.w;}

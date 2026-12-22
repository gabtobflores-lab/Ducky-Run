/* 1.3 Inferno's mountain and foreground, rendered once: painted flat shapes with crisp edges, as concept art lays them. A blazing lit face running
   from molten yellow through orange and red into dusky rose; a broken ridge of dark, angular rock falling away to the right; a dark buttress low on
   the slope; thin gold cracks; rose mist round its foot; and near-black hills with small pines in front. */
const float XS=.02,YS=.3;
float C(float x,float a,float b){return clamp((x-a)/(b-a),0.,1.);}
float sL(float d){return .010*C(d,0.,.012)+.046*C(d,.012,.050)+.040*C(d,.050,.078)+.006*C(d,.078,.100)+.052*C(d,.100,.112)+.104*C(d,.112,.158)+.086*C(d,.158,.205)+.070*C(d,.205,.268)+.09*C(d,.268,.42);}
float sR(float d){return .006*C(d,0.,.014)+.050*C(d,.014,.046)+.046*C(d,.046,.088)+.046*C(d,.088,.124)+.004*C(d,.124,.166)+.080*C(d,.166,.202)+.075*C(d,.202,.275)+.20*C(d,.275,.5);}
float rX(float d){return .010-.014*C(d,0.,.055)+.052*C(d,.055,.142)+.044*C(d,.142,.200)+.066*C(d,.200,.305)+.10*C(d,.305,.38);}
vec3 shard(vec2 q){vec2 g=floor(q),f=fract(q);float a=9.,b=9.;vec2 id=g;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 o=vec2(float(i),float(j)),h=vec2(hs(g+o),hs(g+o+17.3));vec2 r=abs(o+h-f);float d=r.x*1.1+r.y*.8+.35*abs(r.x-r.y);if(d<a){b=a;a=d;id=g+o;}else if(d<b)b=d;}
  return vec3(hs(id+3.7),b-a,hs(id+9.1));}   /* angular planes: a flat value for each, and how near its edge we are */
float dabs(vec2 q,float pr,float sd){vec2 g=floor(q);float m=0.;for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 c=g+vec2(float(i),float(j));if(hs(c+sd)>pr)continue;vec2 h=vec2(hs(c+sd+5.),hs(c+sd+11.));vec2 r=q-c-.2-.6*h;r.x+=r.y*(h.x-.5)*.5;
    float L=.35+.55*h.y,u=r.y/L;if(abs(u)>1.)continue;float w=(.07+.16*h.x)*(1.-u*u)*(1.-.45*u);m=max(m,smoothstep(w,w*.55,abs(r.x+.06*sin(u*3.+h.x*6.))));}return m;}   /* a painter's quick tapered dabs, lying down the slope */
float sg(vec2 p,vec2 a,vec2 b){vec2 u=p-a,v=b-a;return length(u-v*clamp(dot(u,v)/dot(v,v),0.,1.));}
float un(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float ci(vec2 p,float x,float y,float r){return length((p-vec2(x,y))*vec2(1.,1.15))-r;}
float hill(float X){float a=.795+.62*max(X+.231,0.)+.05*C(X,-.16,-.10),b=.900-.092*exp(-pow((X+.012)/.034,2.))-.052*exp(-pow((X+.072)/.034,2.))-.030*exp(-pow((X-.055)/.05,2.)),c=.735+.95*max(.231-X,0.)-.02*C(X,.15,.2);
  return min(min(a,b),c)+.006*(fbm(vec2(X*46.,3.))-.5)+.0035*abs(vn(vec2(X*120.,7.))-.5);}
float pine(vec2 p,vec2 b,float s){vec2 q=(p-b)/s;q.y=-q.y;if(q.y<-.1||q.y>1.||abs(q.x)>.4)return 0.;float k=q.y*5.5,f=fract(k),w=(.30-.26*q.y)*(1.-.62*f)*step(.18,q.y)*(.8+.4*hs(vec2(floor(k),b.x*99.)));w=max(w,.03);
  return smoothstep(px/s*1.2,-px/s*1.2,abs(q.x+.03*sin(q.y*6.))-w)*step(q.y,.98);}
vec4 scene(vec2 uv,vec2 P){float X=P.x-.5*asp,Y=P.y;vec4 o=vec4(0.);if(Y<.285)return o;
  vec2 j=vec2(vn(vec2(X,Y)*70.),vn(vec2(Y,X)*70.+5.))-.5;float x=X+j.x*.0035,y=Y+j.y*.0035,d=y-YS,dx=x-XS;
  float sky=YS+(dx<0.?sL(-dx):sR(dx))+.0050*(vn(vec2(X*95.,2.))-.5)+.0025*(vn(vec2(X*260.,4.))-.5)-.006*smoothstep(.006,.0,abs(dx-.013))-.004*smoothstep(.005,.0,abs(dx+.010));
  float r=length(vec2(dx,d)),a=dx/(d+.055),s=dx-rX(d);vec2 sw=vec2(vn(vec2(X,Y)*14.),vn(vec2(X,Y)*14.+6.))-.5;vec2 st=vec2(a*13.+d*(dx<0.?16.:-12.)+sw.x*mix(2.0,.7,smoothstep(.12,.3,d)),log(max(d,0.)+.035)*7.5+sw.y*1.2);
  if(Y>sky-.003){
    /* the lit face */
    float n=fbm(st*vec2(.55,.5)+2.),n2=fbm(st*vec2(1.6,.6)+8.);
    float k=d/.50+(n-.5)*.46+.40*smoothstep(-.045,-.16,s)*smoothstep(.04,.2,d);
    vec3 c=mix(vec3(1.,.87,.36),vec3(1.,.66,.16),smoothstep(.10,.30,k));c=mix(c,vec3(1.,.43,.09),smoothstep(.27,.46,k));c=mix(c,vec3(.965,.245,.085),smoothstep(.50,.78,k));c=mix(c,vec3(.80,.19,.17),smoothstep(.80,1.08,k));
    c=mix(c,vec3(1.,.50,.10),.75*exp(-pow((s+.052)/.030,2.))*smoothstep(.03,.14,d)*smoothstep(.36,.26,d)*smoothstep(.36,.55,n2));     /* a molten tongue down its middle */
    c=mix(c,c*vec3(1.05,1.22,1.25),smoothstep(.56,.62,n2)*.45);c=mix(c,c*vec3(.90,.62,.60),smoothstep(.43,.38,n2)*.50);              /* broad strokes, lighter and darker */
    float fade=smoothstep(.40,.26,d);
    c=mix(c,vec3(.80,.10,.07),dabs(st*vec2(1.25,.95),.20,1.)*.75*smoothstep(.03,.10,d));c=mix(c,vec3(.43,.055,.085),dabs(st*vec2(1.7,1.05)+3.3,.13,2.)*.9*smoothstep(.06,.14,d));
    c=mix(c,vec3(1.,.80,.30),dabs(st*vec2(1.9,.9)+7.7,.20,4.)*.85*fade*smoothstep(.55,.2,k));
    /* beyond the ridge: big masses first (the dark spine, the cold shoulder, the red slope between and below them), then long brush strokes raked down across them */
    vec2 sq=mat2(.74,.67,-.67,.74)*(vec2(dx,d)+sw*.014);float m0=fbm(sq*vec2(6.,24.)+3.),m1=fbm(sq*vec2(8.,74.)+vec2(m0*1.2,9.)),m2=vn(sq*vec2(22.,150.)+5.);
    float spine=smoothstep(.062,.010,s+.05*(m1-.5))*smoothstep(.02,.09,d)*smoothstep(.40,.30,d),cold=smoothstep(.095,.030,Y-sky+.07*(m1-.5))*smoothstep(.098,.118,dx)*smoothstep(.30,.20,dx);
    float tn=.60+.62*(m1-.5)+.16*(m0-.5)+.10*(m2-.5)-.30*max(spine,cold)-.05*smoothstep(.10,.02,d)+.06*smoothstep(.16,.30,d);
    vec3 q=mix(vec3(.105,.052,.078),vec3(.230,.045,.068),smoothstep(.30,.40,tn));q=mix(q,vec3(.50,.052,.058),smoothstep(.425,.455,tn));q=mix(q,vec3(.76,.095,.062),smoothstep(.535,.575,tn));q=mix(q,vec3(.93,.20,.080),smoothstep(.665,.71,tn)*.9);
    q=mix(q,vec3(.058,.074,.092)+.03*m1,cold*smoothstep(.50,.36,tn)*.9);                                                              /* the cold shoulder against the sky */
    float ed=smoothstep(-.0015,.0015,s+.050*(m1-.5)+.008*(m2-.5)+.055*smoothstep(.17,.26,d));c=mix(c,q,ed);
    /* the buttress, low on the slope */
    {vec2 b=vec2(X-.086,Y-.500)+sw*.010;float l=b.y-(b.x<0.?-b.x*1.95:b.x*1.12)+.035*(m1-.5)+.006*(m2-.5);if(l>-.01){
      vec2 bq=mat2(.50,.87,-.87,.50)*b;float u0=fbm(bq*vec2(7.,18.)+7.),u1=fbm(bq*vec2(12.,72.)+u0*1.2);float fc=smoothstep(-.006,.010,b.x+.16*b.y*(u0-.35)-.002);        /* two planes meeting at its crest: the left one takes the fire, the right one lies in shadow */
      float ut=.45+.62*(u1-.5)+.26*(u0-.5)+mix(.07,-.09,fc)+.16*smoothstep(.07,.25,b.y);
      vec3 u=mix(vec3(.115,.052,.075),vec3(.215,.072,.090),smoothstep(.28,.38,ut));u=mix(u,vec3(.385,.105,.112),smoothstep(.45,.49,ut));u=mix(u,vec3(.58,.185,.180),smoothstep(.57,.62,ut)*.85);
      float m=smoothstep(-.001,.0015,l)*smoothstep(.36,.20,b.y);c=mix(c,u,m);c=mix(c,vec3(.97,.33,.11),smoothstep(.0055,.0,abs(l-.0022))*smoothstep(.012,-.004,b.x)*smoothstep(.13,.02,b.y)*.75*step(0.,l));}}
    /* the summit: white heat; and the cracks */
    c=mix(c,vec3(1.,.42,.10),exp(-r/.020)*.9);c=mix(c,vec3(1.,.95,.70),exp(-r/.011)*.95);
    vec2 p=vec2(X,Y)+j*.002+(vec2(vn(vec2(X,Y)*48.),vn(vec2(X,Y)*48.+9.))-.5)*.010*smoothstep(0.,.03,d);float g=sg(p,vec2(.021,.303),vec2(.027,.328));g=min(g,sg(p,vec2(.027,.328),vec2(.036,.362)));g=min(g,sg(p,vec2(.036,.362),vec2(.027,.394)));g=min(g,sg(p,vec2(.027,.394),vec2(.045,.420)));g=min(g,sg(p,vec2(.045,.420),vec2(.090,.468))+.0002);g=min(g,sg(p,vec2(.090,.468),vec2(.126,.520))+.0005);
    g=min(g,sg(p,vec2(.045,.420),vec2(.020,.446))+.0004);g=min(g,sg(p,vec2(.020,.446),vec2(-.008,.466))+.0008);
    float cw2=.0013*smoothstep(.22,.0,d)+.0004;c=mix(c,vec3(1.,.40,.10),exp(-g/.0040)*.55);c=mix(c,vec3(1.,.93,.62),smoothstep(cw2+px,cw2-px*.3,g));
    c=mix(c,vec3(.56,.200,.235),smoothstep(.32,.41,d+.05*(n-.5))*.70);c=mix(c,vec3(.235,.090,.145),smoothstep(.395,.50,d+.04*(n-.5))*.88);                                                                /* its foot melting into rose dusk */
    o=vec4(c,smoothstep(sky-px,sky+px,Y));
    float gl2=exp(-max(sky-Y,0.)/.003);}
  /* mist: flat rose-grey billows, crisp on top, dissolving below */
  {vec2 w=vec2(vn(vec2(X,Y)*26.),vn(vec2(X,Y)*26.+8.))-.5;vec2 p=vec2(X,Y)+w*.012;
   float m=ci(p,.012,.722,.030);m=un(m,ci(p,-.032,.728,.034),.006);m=un(m,ci(p,-.085,.742,.036),.008);m=un(m,ci(p,-.02,.765,.05),.02);m=un(m,ci(p,-.13,.775,.04),.015);
   o=over(o,vec4(mix(vec3(.66,.36,.38),vec3(.27,.125,.185),smoothstep(.70,.78,Y))+.07*exp(m/.012),smoothstep(px,-px-.003,m)*smoothstep(.83,.725,Y)*mix(.35,.80,smoothstep(-.15,-.02,X))));
   m=ci(p,.150,.700,.026);m=un(m,ci(p,.185,.682,.030),.006);m=un(m,ci(p,.230,.690,.034),.006);m=un(m,ci(p,.112,.738,.026),.006);m=un(m,ci(p,.17,.75,.06),.02);
   o=over(o,vec4(mix(vec3(.53,.43,.52),vec3(.27,.20,.28),smoothstep(.67,.80,Y))+vec3(.10,.09,.10)*exp(m/.014),smoothstep(px,-px-.002,m)*smoothstep(.87,.72,Y)*.95));
   m=ci(p,-.215,.655,.030);m=un(m,ci(p,-.175,.672,.024),.006);m=un(m,ci(p,-.22,.70,.045),.015);
   o=over(o,vec4(mix(vec3(.50,.40,.50),vec3(.42,.24,.30),smoothstep(.65,.74,Y))+.06*exp(m/.012),smoothstep(px,-px-.002,m)*smoothstep(.76,.66,Y)*.85));}
  /* the hills in front, near black, with small pines and one last vein of lava */
  float h=hill(X);
  {float m=0.;m=max(m,pine(vec2(X,Y),vec2(-.196,hill(-.196)+.004),.040));m=max(m,pine(vec2(X,Y),vec2(-.180,hill(-.180)+.004),.030));m=max(m,pine(vec2(X,Y),vec2(-.142,hill(-.142)+.004),.046));m=max(m,pine(vec2(X,Y),vec2(-.126,hill(-.126)+.004),.034));
   m=max(m,pine(vec2(X,Y),vec2(.030,hill(.030)+.004),.028));m=max(m,pine(vec2(X,Y),vec2(.176,hill(.176)+.006),.042));m=max(m,pine(vec2(X,Y),vec2(.196,hill(.196)+.006),.034));m=max(m,pine(vec2(X,Y),vec2(.154,hill(.154)+.006),.026));
   o=over(o,vec4(.030,.026,.040,m));}
  if(Y>h-.003){vec3 v=shard(vec2(X*26.+Y*14.,Y*22.-X*10.));vec3 c=mix(vec3(.030,.027,.042),vec3(.062,.056,.088),v.x*smoothstep(.10,.0,Y-h));c=mix(c,vec3(.13,.115,.175),smoothstep(.012,.0,Y-h)*.55);c=mix(c,vec3(.40,.10,.09),smoothstep(.006,.0,Y-h)*smoothstep(.12,.0,abs(X+.06))*.5);c*=mix(1.,.55,smoothstep(.88,1.,Y));
    vec2 p=vec2(X,Y);p+=(vec2(vn(p*60.),vn(p*60.+3.))-.5)*.007;float g=sg(p,vec2(-.070,.866),vec2(-.066,.875));g=min(g,sg(p,vec2(-.066,.875),vec2(-.044,.880)));g=min(g,sg(p,vec2(-.044,.880),vec2(-.030,.889))-.0004);g=min(g,sg(p,vec2(-.030,.889),vec2(-.052,.902))+.0002);g=min(g,sg(p,vec2(-.052,.902),vec2(-.090,.908))+.0009);g=min(g,sg(p,vec2(-.030,.889),vec2(-.006,.900))+.0010);
    c+=vec3(.75,.12,.03)*exp(-g/.006)*.5;c=mix(c,vec3(1.,.46,.16),smoothstep(.0014+px,.0010-px*.3,g));
    o=over(o,vec4(c,smoothstep(h-px,h+px,Y)));}
  return o;}

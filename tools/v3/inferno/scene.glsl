/* 1.3 Inferno's mountain and foreground, rendered once: painted flat shapes with crisp edges, as concept art lays them. A blazing lit face running
   from molten yellow through orange and red into dusky rose; a broken ridge of dark, angular rock falling away to the right; a dark buttress low on
   the slope; thin gold cracks; rose mist round its foot; and near-black hills with small pines in front. */
const float XS=.02,YS=.3;
float C(float x,float a,float b){return clamp((x-a)/(b-a),0.,1.);}
float sL(float d){return .004*C(d,0.,.022)+.050*C(d,.022,.050)+.062*C(d,.050,.082)+.006*C(d,.082,.094)+.086*C(d,.094,.122)+.150*C(d,.122,.186)+.125*C(d,.186,.29)+.12*C(d,.29,.5);}
float sR(float d){return .003*C(d,0.,.018)+.052*C(d,.018,.044)+.050*C(d,.044,.076)+.040*C(d,.076,.100)+.006*C(d,.100,.128)+.078*C(d,.128,.160)+.085*C(d,.160,.225)+.25*C(d,.225,.5);}
float rX(float d){return -.006*C(d,0.,.05)+.030*C(d,.05,.12)+.036*C(d,.12,.19)+.060*C(d,.19,.30)+.075*C(d,.30,.38);}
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
  float sky=YS+(dx<0.?sL(-dx/1.14):sR(dx/1.06))+.0035*(vn(vec2(X*150.,2.))-.5);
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
    /* beyond the ridge: deep red rock, long broken strokes raked down and away, massed into dark and light */
    vec2 sq=mat2(.78,.62,-.62,.78)*(vec2(dx,d)+sw*.018);float m0=fbm(sq*vec2(9.,26.)+3.),m1=fbm(sq*vec2(17.,85.)+vec2(m0*2.,9.)),m2=vn(sq*vec2(38.,210.)+5.);
    float tn=m0*.55+m1*.50+(m2-.5)*.13;                                                                                                 /* tone: posterised into four paints */
    float near=smoothstep(.085,.0,s-.010),cold=smoothstep(.085,.03,Y-sky+.05*(m1-.5))*smoothstep(.088,.10,dx)*smoothstep(.26,.16,dx);tn-=.10*near+.13*cold-.07*smoothstep(.10,.30,d);
    vec3 q=vec3(.115,.055,.080);q=mix(q,vec3(.30,.045,.065),smoothstep(.415,.425,tn));q=mix(q,vec3(.60,.065,.060),smoothstep(.478,.490,tn));q=mix(q,vec3(.83,.125,.070),smoothstep(.548,.562,tn));q=mix(q,vec3(.97,.30,.10),smoothstep(.625,.64,tn)*smoothstep(.36,.2,d));
    q=mix(q,vec3(.060,.075,.092)+.03*m1,cold*smoothstep(.52,.47,tn)*.85);                                                              /* a cold shoulder against the sky */
    float ed=smoothstep(-.0015,.0015,s+.040*(m1-.5)+.012*(m2-.5));
    q=mix(q,vec3(.74,.12,.10),smoothstep(.22,.38,d)*smoothstep(.35,.6,n)*.6*smoothstep(.0,.04,s));c=mix(c,q,ed);
    /* the buttress, low on the slope */
    {vec2 b=vec2(X-.082,Y-.505)+sw*.012;float l=b.y-(b.x<0.?-b.x*2.0:b.x*.80)+.05*(m1-.5)+.012*(m2-.5);if(l>-.01){
      vec2 bq=mat2(.60,.80,-.80,.60)*b;float u0=fbm(bq*vec2(13.,34.)+7.),u1=fbm(bq*vec2(24.,100.)+u0*2.),ut=u0*.55+u1*.5;float fc=smoothstep(-.012,.012,b.x+.10*b.y*(u0-.2)-.006);                /* two planes, meeting at its crest: the left one takes the fire, the right one is in shadow */
      ut+=mix(.050,-.055,fc)+.16*smoothstep(.06,.24,b.y);
      vec3 u=vec3(.120,.055,.078);u=mix(u,vec3(.235,.080,.095),smoothstep(.43,.44,ut));u=mix(u,vec3(.42,.125,.125),smoothstep(.50,.515,ut));u=mix(u,vec3(.66,.25,.24),smoothstep(.585,.60,ut));u=mix(u,vec3(.80,.42,.40),smoothstep(.67,.69,ut)*.7);
      float m=smoothstep(-.001,.0015,l)*smoothstep(.34,.20,b.y);c=mix(c,u,m);}}
    /* the summit: white heat; and the cracks */
    c=mix(c,vec3(1.,.42,.10),exp(-r/.020)*.9);c=mix(c,vec3(1.,.95,.70),exp(-r/.011)*.95);
    vec2 p=vec2(X,Y)+j*.002+(vec2(vn(vec2(X,Y)*48.),vn(vec2(X,Y)*48.+9.))-.5)*.010*smoothstep(0.,.03,d);float g=sg(p,vec2(.020,.302),vec2(.028,.334));g=min(g,sg(p,vec2(.028,.334),vec2(.020,.362)));g=min(g,sg(p,vec2(.020,.362),vec2(.033,.392)));g=min(g,sg(p,vec2(.033,.392),vec2(.062,.424))+.0002);g=min(g,sg(p,vec2(.062,.424),vec2(.084,.462))+.0005);
    g=min(g,sg(p,vec2(.033,.392),vec2(.010,.414))+.0004);g=min(g,sg(p,vec2(.010,.414),vec2(-.012,.436))+.0008);g=min(g,sg(p,vec2(.028,.334),vec2(.040,.346))+.0009);
    float cw2=.0014*smoothstep(.17,.0,d)+.0005;c=mix(c,vec3(1.,.40,.10),exp(-g/.0040)*.55);c=mix(c,vec3(1.,.93,.62),smoothstep(cw2+px,cw2-px*.3,g));
    c=mix(c,vec3(.58,.235,.265),smoothstep(.33,.47,d+.05*(n-.5))*.78);                                                                /* its foot melting into rose dusk */
    o=vec4(c,smoothstep(sky-px,sky+px,Y));
    float gl2=exp(-max(sky-Y,0.)/.003);}
  /* mist: flat rose-grey billows, crisp on top, dissolving below */
  {vec2 w=vec2(vn(vec2(X,Y)*26.),vn(vec2(X,Y)*26.+8.))-.5;vec2 p=vec2(X,Y)+w*.012;
   float m=ci(p,.012,.722,.030);m=un(m,ci(p,-.032,.728,.034),.006);m=un(m,ci(p,-.085,.742,.036),.008);m=un(m,ci(p,-.02,.765,.05),.02);m=un(m,ci(p,-.13,.775,.04),.015);
   o=over(o,vec4(mix(vec3(.72,.42,.42),vec3(.46,.24,.29),smoothstep(.70,.80,Y))+.07*exp(m/.012),smoothstep(px,-px-.003,m)*smoothstep(.83,.725,Y)*mix(.35,.80,smoothstep(-.15,-.02,X))));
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

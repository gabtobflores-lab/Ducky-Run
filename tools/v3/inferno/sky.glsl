/* 1.3 Inferno's live sky: a charcoal-violet night, banks of mauve cloud, and the eruption itself, alive: cream billows born at the crater, each
   swelling and turning from white-gold to peach to salmon as it rises and leans away on the wind, feeding the great salmon plume overhead with
   its torn, curling underside. Flat, painted shapes with crisp edges on the lit side. The mountain is the scenery layer in front (scene.glsl). */
uniform vec2 sp,ev;uniform float bk;
const float XS=.02,YS=.3;                                           /* the crater (X from the screen's middle, Y down the screen, in height units) */
float bl(vec2 p){return vn(p)*.62+vn(mat2(1.5,1.2,-1.2,1.5)*p+3.1)*.38;}
float sg(vec2 p,vec2 a,vec2 b,out float k){vec2 u=p-a,v=b-a;k=clamp(dot(u,v)/dot(v,v),0.,1.);return length(u-v*k);}
float un(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float ci(vec2 p,float x,float y,float r){return length((p-vec2(x,y))*vec2(1.,1.12))-r;}
float bankL(vec2 p){float d=ci(p,-.135,.385,.046);d=un(d,ci(p,-.2,.372,.05),.006);d=un(d,ci(p,-.075,.425,.036),.006);d=un(d,ci(p,-.26,.40,.06),.006);d=un(d,ci(p,-.17,.46,.09),.02);return un(d,ci(p,-.04,.47,.04),.01);}
float bankR(vec2 p){float d=ci(p,.205,.415,.042);d=un(d,ci(p,.155,.432,.024),.005);d=un(d,ci(p,.26,.40,.045),.006);return un(d,ci(p,.22,.49,.075),.02);}
float head(vec2 p){float b=.004*sin(t*.31),d=ci(p,.02,.02,.052+b);d=un(d,ci(p,-.035,.012,.030-b),.006);d=un(d,ci(p,-.02,.062,.036+b),.007);d=un(d,ci(p,.085,.045,.085+b),.012);d=un(d,ci(p,.15,.05,.085-b),.014);
  d=un(d,ci(p,.22,.035,.13),.02);d=un(d,ci(p,.12,.10,.075),.02);d=un(d,ci(p,.04,-.04,.075),.012);return un(d,ci(p,.035,.10,.034-b),.01);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float X=(uv.x-.5)*asp-cam.x*.0105*asp*.35,Y=uv.y;vec2 p=vec2(X,Y);float e=1.3/res.y;
  vec3 col=mix(vec3(.060,.066,.082),vec3(.165,.140,.205),smoothstep(0.,.5,Y));col=mix(col,vec3(.07,.06,.09),smoothstep(.75,1.,Y));
  vec2 q=p*6.+vec2(-t*.012,0.);float f=fbm3(q+fbm3(q*.8+3.)*1.4);                               /* broad dark smoke filling the night */
  col=mix(col,vec3(.265,.232,.300),smoothstep(.40,.60,f)*.80*smoothstep(.62,.3,Y)*smoothstep(-.02,.16,Y));{float f2=fbm3(q*1.7+f*2.+11.);col=mix(col,vec3(.33,.215,.265),smoothstep(.47,.62,f2)*.55*exp(-length((p-vec2(.10,.27))*vec2(.8,1.))/.13));col=mix(col,vec3(.085,.075,.095),smoothstep(.50,.62,fbm3(q*1.3+21.))*.6*smoothstep(.45,.2,Y));}col=mix(col,vec3(.10,.06,.075),smoothstep(.5,.3,f)*.5*smoothstep(.5,.2,Y));
  float te=length((p-vec2(XS+.06,.17))*vec2(1.,.9));col+=vec3(.30,.085,.075)*exp(-te*te/.016)*.75;                       /* lit from the fire */
  vec2 w=vec2(bl(p*13.+vec2(-t*.02,t*.03)),bl(p*13.+vec2(7.3,t*.025)))-.5;vec2 w2=vec2(vn(p*34.+vec2(0.,t*.05)),vn(p*34.+9.))-.5;
  /* the mauve banks behind the mountain: flat, quiet shapes, crisp round tops melting away below */
  if(Y>.28&&Y<.72)for(int i=0;i<2;i++){vec2 pw=p+w*.016+w2*.004+vec2(.004*sin(t*.05+float(i)*2.),0.);float d=i==0?bankL(pw):bankR(pw);if(d>.02)continue;
    float d2=i==0?bankL(pw+vec2(.03,-.034)):bankR(pw+vec2(-.02,-.034));float up=smoothstep(.34,.56,Y);
    vec3 cc=mix(vec3(.440,.405,.475),vec3(.300,.262,.335),up);cc=mix(cc,cc*.80+vec3(.02,.0,.02),smoothstep(-.004,.012,d2)*smoothstep(-.09,-.02,d)*0.+smoothstep(.0,.02,-d2)*.75);
    cc+=vec3(.085,.08,.075)*exp(d/.022)*smoothstep(.5,.36,Y)*(.4+.6*smoothstep(.02,-.02,w.x));cc=mix(cc,vec3(.62,.34,.36),exp(-length(p-vec2(XS,.42))/.075)*.5);
    col=mix(col,cc,smoothstep(e,-e-.0015,d)*smoothstep(.70,.50,Y)*.92);}
  /* the great plume overhead: one broad salmon mass, glowing where the burst feeds it, cooling to dusky rose downwind */
  if(Y<.27){vec2 pw=p+w*.020+w2*.005;float d=head(pw);
    float cut=.178-.050*smoothstep(.12,.25,X)+.008*sin(X*31.+t*.05)+w.y*.016;d=max(d,(Y-cut)*.8);
    if(X>.07&&Y>.05)for(int i=0;i<5;i++){float fi=float(i)+1.,h1=hs(vec2(fi,31.)),h2=hs(vec2(fi,47.)),bx=.098+.030*fi+.010*h1+.004*sin(t*.12+fi*2.),H=.030+.030*h2,h=(.190-.050*smoothstep(.12,.25,bx)-Y)/H;if(h>1.||h<-.8)continue;
      float hp=max(h,0.),cx=bx+.010*hp-(.018+.012*h1)*hp*hp;d=max(d,(.0010+.0125*pow(1.-hp,2.1)+w2.x*.0025)-abs(X-cx));}   /* its underside torn by the wind: dark cusps curling up into it */
    if(d<.012){
      float g=exp(-length((p-vec2(.095,.075))*vec2(.8,1.))/.085);vec3 cc=mix(vec3(.80,.315,.355),vec3(1.,.50,.36),clamp(g*1.7,0.,1.));cc=mix(cc,vec3(.60,.25,.345),smoothstep(.12,.25,X)*.8);
      float d2=head(pw+vec2(.022,.028)+w*.02),d3=head(pw*1.06+vec2(-.05,-.045));cc=mix(cc,cc*vec3(1.10,1.16,1.12)+.02,smoothstep(.0,.03,d2)*.8);cc=mix(cc,cc*vec3(.93,.84,.90),smoothstep(-.004,.004,d3)*.55);
      cc+=vec3(.05,.07,.06)*(fbm3(p*9.+vec2(-t*.03,t*.05))-.5)*2.;cc+=vec3(.12,.09,.06)*exp(d/.006)*smoothstep(.12,-.02,X);
      float soft=mix(.0018,.012,smoothstep(.02,.2,X)*step(Y,.10));col=mix(col,cc,smoothstep(e,-e-soft,d)*.97);}}
  /* the burst: billows born at the crater one after another, each swelling as it climbs; the youngest in front */
  if(X>-.16&&Y<.42&&Y>.02){vec2 pw=p+w*.030+w2*.011+(vec2(vn(p*62.+vec2(0.,t*.1)),vn(p*62.+4.))-.5)*.0060;float T=t*1.25,fi=floor(T),fr=T-fi;float D=9.,W=1e-4,L=0.,Ag=0.,cr=0.;
    for(int i=17;i>=0;i--){float a=(float(i)+fr)/18.,id=fi-float(i);float h=hs(vec2(id,3.)),h2=hs(vec2(id,8.)),h3=hs(vec2(id,15.)),big=step(.45,h3);
      float r=(.010+.060*pow(a,.70))*(big>.5?.85+.45*h:.45+.35*h)*smoothstep(1.,.80,a);vec2 c=vec2(XS+.010*a+.112*pow(a,1.7)+(h2-.55)*(.020+.135*a),YS-.004-.190*pow(a,.82)+(h3-.5)*.05*a);
      vec2 n=(pw-c)*vec2(1.,1.1);float dl=length(n)-r;float q=exp(-max(dl+r,0.)/r*1.6)*(1.+.8*(1.-a));L+=q*dot(n/r,vec2(-.74,-.42));Ag+=q*a;W+=q;
      cr=mix(cr,clamp(dot(n/r,vec2(-.74,-.5)),-1.,1.),smoothstep(.002,-.006,dl));D=un(D,dl,.006);}                                   /* fused into one mass, but each billow keeps a soft crescent of light */
    L/=W;Ag/=W;float hh=smoothstep(.30,.07,Y),lt=clamp(.66+.42*L+.30*cr+w.x*.55+w2.x*.18-.20*smoothstep(.02,.13,X)*hh,0.,1.);
    vec3 hi=mix(vec3(1.,.97,.80),vec3(1.,.93,.74),smoothstep(.0,.3,hh));hi=mix(hi,vec3(1.,.70,.52),smoothstep(.74,1.05,hh));
    vec3 lo=mix(vec3(1.,.80,.44),vec3(.955,.62,.49),smoothstep(.05,.45,hh));lo=mix(lo,vec3(.95,.45,.38),smoothstep(.6,1.,hh));
    vec3 cc=mix(lo,hi,smoothstep(.18,.72,lt));cc=mix(cc,vec3(1.,.90,.55),exp(-length((p-vec2(XS,YS-.012))*vec2(1.,.8))/.022)*.7);
    float so=mix(.0014,.008,smoothstep(.55,.95,hh));col=mix(col,cc,smoothstep(e,-e-so,D)*smoothstep(.045,.105,Y)*smoothstep(.93,.74,Ag));
    /* wisps drawn off to the left at the lip, thin and curling */
    for(int j=0;j<2;j++){float fj=float(j),m=9.,wd=0.,sgx=t*.30+fj*2.,cs=cos(.10*sgx);vec2 l=vec2(0.);for(int i=0;i<22;i++){float u=float(i)/21.,v=min(u/.55,1.),cu=max(u-.55,0.)/.45;
        vec2 c=j==0?vec2(XS-.004-.062*v,YS-.020-.024*v-.007*sin(v*3.6+.3*cs)):vec2(XS-.022-.082*v,YS+.020+.072*v+.006*sin(v*4.5+cs));float an=(j==0?-.35:.75)+cu*4.6,R=(j==0?.0125:.0105);vec2 a0=vec2(sin(j==0?-.35:.75),-cos(j==0?-.35:.75));c+=R*(1.-.45*cu)*(vec2(-sin(an),cos(an))*1.-vec2(-sin(j==0?-.35:.75),cos(j==0?-.35:.75)))*step(.0001,cu)*vec2(1.,-1.);
        if(i>0){float k,dq=sg(p+w2*.003,l,c,k);float uu=u-(1.-k)/21.,rr=(j==0?.019:.011)*pow(1.-uu,1.7)+.0010;dq-=rr;if(dq<m){m=dq;wd=uu;}}l=c;}
      vec3 cc=mix(vec3(1.,.92,.68),j==0?vec3(1.,.78,.55):vec3(.74,.62,.55),wd);col=mix(col,cc,smoothstep(e,-e-.002-.004*fj,m)*(j==0?1.:.62)*(1.-.45*wd));}}
  col+=vec3(1.,.50,.18)*exp(-length((p-vec2(XS,YS))*vec2(1.,1.4))/.028)*(.34+.06*sin(t*1.7)+.03*sin(t*4.3));
  col=mix(col,vec3(.62,.27,.20),exp(-max(-(X-XS)-(Y-YS)*.55-.05,0.)/.034)*smoothstep(.34,.50,Y)*smoothstep(.72,.52,Y)*step(X,XS)*.36);
  if(bk<.5){float d=X-XS,sk=YS+(d<0.?-d*1.35:d*1.35);                                            /* the mountain, plainly, until the scenery is ready */
    if(Y>sk){vec3 v=mix(vec3(1.,.55,.18),vec3(.85,.22,.08),smoothstep(sk,sk+.25,Y));v=mix(v,vec3(.35,.06,.08),smoothstep(-.02,.08,d-.03*(Y-YS)));v=mix(v,vec3(.05,.04,.06),smoothstep(.72,.86,Y));col=mix(col,v,smoothstep(sk,sk+.003,Y));}}
  gl_FragColor=vec4(col+dith(),1.);}

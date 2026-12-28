/* the room was only paper: it catches fire and burns away. C0 white heat, C1 flame, C2 embers */
void main(){vec2 p=uvO();float a=asp(),b=1e3;
  for(int i=0;i<5;i++){float n=float(i);vec2 j=h2(vec2(n*3.1+sd,n*7.7));vec2 c=vec2(a*(.08+.84*fract(j.x+n*.38)),n<.5?.90:n<1.5?.62:n<2.5?.18:n<3.5?.40:1.02);float st=n*.045;b=min(b,length((p-c)*vec2(1.,.9))+st*1.6);}
  float f1=fbm(p*5.5+sd),f2=fbm(p*17.+sd),fi=vn(vec2(p.x*7.+p.y*60.,p.y*9.))*.5+vn(vec2(p.x*90.,p.y*14.))*.5;
  float g=mix(q,q*q,.55)*1.42-.09,w=b+(f1-.5)*.38+(f2-.5)*.085+(fi-.5)*.022-g; /* over 0: not burnt yet */
  float ev=1.-S(-1.5/R.y,1.5/R.y,w);float fl=.7+.5*vn(p*9.+vec2(0.,T*3.5));
  float W=d<.5?w:-w,bg=S(0.,.10,q);float cur=exp(-max(W,0.)*30.);vec3 c=room(p+vec2(0.,-.012)*cur*bg);float ch=S(.075,.0,w+(f2-.5)*.06),br=S(.19,.02,w+(f1-.5)*.10);ch*=bg;br*=bg;cur*=bg;float chW=ch,brW=br;if(d>.5){ch=0.;br=S(.10,.0,W)*.7;}
  c=mix(c,c*vec3(.80,.58,.38),br);c=mix(c,vec3(.075,.045,.035)*(.6+.9*f2),ch);c*=1.-.25*S(.3,.0,max(W,0.))*cur;
  float gl=exp(-abs(w-.002)*230.)*fl*1.5,ve=S(.60,.78,f2+.22*vn(p*40.+T*.6))*S(.055,.0,w)*step(0.,w)*fl;vec3 hot=C1.rgb*exp(-abs(w)*64.)*.95*fl+C0.rgb*gl+C2.rgb*ve*1.1;
  float ha=sat(max(hot.r,max(hot.g,hot.b)));float wg=exp(-max(W,0.)*8.)*.30*fl*bg;c=mix(c,c*vec3(1.12,.80,.52)+vec3(.10,.03,0.),sat(wg*2.)*(1.-ch));
  vec4 k=pm(c,mix(1.-ev,ev,d));if(d>.5)k=ov(k,pm(vec3(.055,.03,.025),(chW*.95+(1.-chW)*brW*.5)*(1.-ev)));k=ov(pm(hot/max(ha,.02),ha*S(0.,.05,q)),k); 
  for(int i=0;i<2;i++){float n=float(i),sc=n<.5?13.:24.;vec2 v=p*sc+vec2(sin(T*1.6+p.y*7.+n*3.)*.5,T*(5.+n*4.)),i2=floor(v),j=h2(i2+n*9.);vec2 e=fract(v)-.5-(j-.5)*.6;float an=T*(2.+4.*j.x)+j.y*6.;e=mat2(cos(an),-sin(an),sin(an),cos(an))*e;float sz=.030+.075*j.x*j.x,l=length(e*vec2(.8+j.y,1.5))-sz*(.7+.8*vn(e*22.+j*9.));
    float on=step(.62,hs(i2+3.3))*(1.-S(0.,.035,l))*S(.12,.3,q)*(1.-S(d>.5?.50:.80,d>.5?.78:1.,q))*S(.35,-.05,w);float gw=step(.45,j.y);k=ov(pm(mix(vec3(.05,.035,.03),C1.rgb*1.1,gw*fl),on*.95),k);}
  put(k);}

/* 1.7 Inferno's live sky, made the way anime is made. Behind: a painted night, blue-grey banks of cloud in soft brushwork, no outlines. In front of it, the eruption
   as effects animation: a few great billows with scalloped edges, each in three flat tones with hard, claw-shaped lights, moving on twos (twelve drawings a
   second). Cream where it leaves the fire, coral, then plum. The glow is added last. Under the mountain runs the lava, seen through channels cut in it (scene.glsl) */
uniform vec2 sp,ev;uniform float bk;
const float XS=.025,YS=.255;                                           /* the crater: X from the screen's middle, Y down the screen, in heights */
float sca(float th,float sd){float n=6.+floor(hs(vec2(sd,41.))*3.),w=th+.42*sin(th*2.+sd*3.1)+.20*sin(th*3.+sd*5.7),f=abs(fract(w*n/6.2832)-.5)*2.,g=abs(fract(w*n*2./6.2832+.3)-.5)*2.;
  return .76+.18*sqrt(1.-.92*f*f)*(.75+.25*sin(th*2.+sd))+.045*sqrt(1.-.9*g*g);}   /* the outline of a billow, as it is drawn: round lobes of uneven size that meet in sharp nicks */
vec3 bil(vec2 m,float sd,vec2 L,float sp2,float aa,float lw){                /* one billow. x: its tone (0 deep, 1 body, 2 light); y: its ink; z: covered */
  float e=length(m);if(e>1.)return vec3(0.);float R=sca(atan(m.y,m.x)+sp2,sd),a=smoothstep(R,R-2.*aa,e);if(a<=0.)return vec3(0.);
  vec2 N=vec2(-L.y,L.x),q=m+L*.20+N*.08*sin(sd*4.),d=m-L*.42-N*.12*cos(sd*3.);
  float tn=1.+smoothstep(-aa,aa,length(q)-sca(atan(q.y,q.x)+sp2+1.3,sd+5.)*1.03)-smoothstep(-aa,aa,length(d)-sca(atan(d.y,d.x)+sp2+2.6,sd+9.)*1.12);
  for(int k=0;k<5;k++){float fk=float(k),h=hs(vec2(sd,fk+3.)),h2=hs(vec2(sd,fk+9.)),r=.17+.20*h2;vec2 c=L*(.52-.24*fk+.12*h2)+N*((mod(fk,2.)-.5)*.70+(h-.5)*.55),u=m-c;float eu=length(u);if(eu>r)continue;   /* curls folded inside it: only their lights are drawn */
    float Ru=sca(atan(u.y,u.x)+sp2,sd+fk+20.)*r;vec2 v=u+L*r*.36;tn+=smoothstep(Ru,Ru-2.*aa,eu)*smoothstep(-aa,aa,length(v)-r*.92);}
  return vec3(clamp(tn,0.,2.),smoothstep(R-lw-aa,R-lw+aa,e)*smoothstep(.35,-.35,dot(m/max(e,.001),L)),a);}
vec4 bank(vec2 m,float sd,vec2 L,float lo){                                  /* one head of a painted cloud: a crisp crown melting into its own shade */
  float e=length(m);if(e>1.)return vec4(0.);float R=sca(atan(m.y,m.x),sd),d=R-e;if(d<=0.)return vec4(0.);
  float up=dot(m/max(e,.001),L),br=.14*(fbm3(m*vec2(3.,7.)+sd*3.)-.5),ds=mix(R,.86,smoothstep(.0,.13,d))-e,l=smoothstep(.60,.0,ds+br+.30*(1.-up));
  return vec4(l,smoothstep(.0,.34,ds+br)*(1.-l),up,smoothstep(.0,lo,d)*smoothstep(-.95,-.05,-m.y+.25+br*2.));}
float br0(vec2 m,float s){return .34*(fbm3(m*vec2(3.2,4.6)+s*3.)-.5);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp-cam.x*.0105*asp*.35,uv.y);float X=p.x,Y=p.y,e=1.2/res.y,T=floor(t*12.)/12.;
  float su=.62+.25*sin(T*.9)*sin(T*.37+1.)+.13*sin(T*2.3);                                        /* the eruption surges and eases */
  /* the painted night */
  float bg=fbm3(vec2(p.x*2.6+p.y*.8,p.y*5.5-p.x)+fbm3(p*3.+4.)*1.2)+.08*(vn(vec2(p.x*22.+p.y*9.,p.y*80.))-.5),cr=length((p-vec2(XS,YS))*vec2(1.,.85));
  float hz=smoothstep(.10,.62,Y+.10*(bg-.5)),gl0=exp(-cr/.20);
  vec3 col=mix(vec3(.034,.030,.070),vec3(.300,.060,.075),hz*hz);col=mix(col,vec3(.800,.235,.095),smoothstep(.32,.60,Y+.07*(bg-.5))*.80);col=mix(col,vec3(.420,.095,.080),gl0*.80);   /* the sky burns from below: indigo overhead, crimson, then orange behind the mountain */
  {float st=fbm3(vec2(p.x*2.2-p.y*.6,p.y*15.+p.x*1.5)+fbm3(p*vec2(3.,8.))*1.1);col=mix(col,col*vec3(.42,.36,.48),smoothstep(.50,.535,st)*.85);col=mix(col,col*vec3(.55,.45,.60),smoothstep(.60,.625,st)*.8);}   /* long torn bands of smoke, dark against it, painted in flat washes */
  /* great banks of cloud either side of the mountain, far off and slow: cool grey-violet, their near sides warmed by the fire */
  if(Y>.14&&Y<.74)for(int i=0;i<22;i++){float fi=float(i),k=floor(fi*.5),h=hs(vec2(fi,2.)),h2=hs(vec2(fi,5.)),sd=mod(fi,2.)<.5?-1.:1.,q=k/10.;
      vec2 c=vec2(sd*(.300-.115*q+.05*(h-.5)),(sd<0.?.37:.33)+(sd<0.?.27:.31)*q+.03*(h2-.5));c.x+=.008*sin(t*.045+fi*.9);float r=(.062+.066*h2)*(1.+.35*q);vec2 m=(p-c)/r;if(dot(m,m)>1.)continue;
      vec4 b=bank(m,fi+3.,normalize(vec2(-sd*.30,-1.)),3.*e/r);if(b.w<=0.)continue;float w=exp(-max(length(c-vec2(XS,.34))-.17,0.)/.075)*smoothstep(.1,.8,-sd*m.x+.35);
      float hc=smoothstep(-.02,.02,dot(m,normalize(vec2(XS,.40)-c))-.30-.10*sin(m.x*9.+m.y*6.+fi)+br0(m,fi));          /* the side that faces the fire: a hard edge, as it is painted */
      vec3 c2=mix(vec3(.105,.048,.085),vec3(.058,.030,.066),smoothstep(-.5,.7,m.y));c2=mix(c2,vec3(.240,.072,.092),b.x*.75);c2=mix(c2,mix(vec3(.340,.085,.080),vec3(.860,.300,.130),w),hc*smoothstep(1.,.35,1.-w*.8)*.9);
      c2*=1.+.16*(vn(vec2(p.x*30.+p.y*16.,p.y*110.))-.5);col=mix(col,c2,b.w);}
  /* the eruption: billow over billow, the youngest in front */
  if(Y<YS+.06){float tt=T*.62,fr=fract(tt),n0=floor(tt);
    for(int i=17;i>=0;i--){float a=(float(i)+fr)/18.,id=n0-float(i),h=hs(vec2(id,3.)),h2=hs(vec2(id,8.)),h3=hs(vec2(id,15.)),s2=mod(id,2.)<.5?-1.:1.;
      float r=(.034+.158*pow(a,.86))*(.74+.52*h)*smoothstep(0.,.05,a);if(a>.94)r*=1.-smoothstep(.94,1.,a);
      vec2 c=vec2(XS+.022*a+.085*a*a+s2*(.010+.085*a+.120*a*a)*(.35+.9*h2),YS+.002-.335*pow(a,.80)+(h3-.5)*.05*a),m=(p-c)/r;if(dot(m,m)>1.)continue;
      vec2 L=normalize(normalize(vec2(XS-.03,YS+.05)-c)*vec2(1.,.75)+vec2(-.55+.3*(h-.5),-.10));vec3 f=bil(m,mod(id,97.)+.5,L,T*.10*s2,1.1*e/r,1.5*e/r);if(f.z<=0.)continue;
      float u=clamp(a+(h3-.5)*.07+.34*smoothstep(.190,.045,c.y),0.,1.);                                     /* the colour chart, by height */
      vec3 li=mix(mix(vec3(1.,.960,.720),vec3(1.,.640,.230),smoothstep(.04,.20,u)),mix(vec3(.900,.350,.150),vec3(.360,.120,.135),smoothstep(.42,.80,u)),smoothstep(.16,.42,u));
      vec3 bo=mix(mix(vec3(1.,.600,.160),vec3(.640,.150,.060),smoothstep(.04,.20,u)),mix(vec3(.265,.058,.062),vec3(.118,.040,.066),smoothstep(.42,.80,u)),smoothstep(.16,.38,u));
      vec3 de=mix(mix(vec3(.820,.250,.050),vec3(.270,.052,.045),smoothstep(.04,.20,u)),mix(vec3(.105,.026,.045),vec3(.058,.024,.050),smoothstep(.42,.80,u)),smoothstep(.16,.38,u));
      vec3 q=f.x<1.?mix(de,bo,f.x):mix(bo,li,f.x-1.);q=mix(q,de*.55,f.y*.8);{float an=atan(m.y,m.x),fw=length(m)+.13*abs(sin(an*3.5+id*2.))+.10*abs(sin(an*6.-id*3.))-.06*su,hot=smoothstep(.60,.30,u);          /* fire in the folds: flat, pointed shapes, with a little light round them */
        q+=vec3(.85,.20,.03)*smoothstep(.72,1.04,fw)*hot*.42*step(f.x,1.5);q=mix(q,vec3(1.,.500,.110),smoothstep(-1.5*e/r,1.5*e/r,fw-1.045)*hot*step(.12,a));q=mix(q,vec3(1.,.840,.360),smoothstep(-1.5*e/r,1.5*e/r,fw-1.105)*hot*step(.12,a));}
      col=mix(col,q,f.z);}
    /* the burst: a splash of white-hot rock out of the crater, drawn flat, with a yellow edge */
    {vec2 q=p-vec2(XS,YS+.004);float r=length(q),an=atan(q.x,-q.y);if(r<.12&&abs(an)<1.9){float k=floor(T*12./2.),sp3=pow(vn(vec2(an*5.+3.,k*.9)),2.2)+.45*pow(vn(vec2(an*13.,k*1.3+9.)),3.),R=(.020+.080*sp3*(.6+.6*su))*smoothstep(1.55,.45,abs(an));
      col=mix(col,vec3(1.,.760,.260),smoothstep(e,-e,r-R));col=mix(col,vec3(1.,.985,.860),smoothstep(e,-e,r-R*.80+.0015));}}
    /* gouts and drops of it, flung out in arcs: flat, liquid shapes */
    for(int i=0;i<16;i++){float fi2=float(i),ph=T*.60+fi2*.0625,a=fract(ph),id=floor(ph)*16.+fi2,h=hs(vec2(id,71.)),h2=hs(vec2(id,77.)),an=-1.57+(h-.5)*2.1,v=.12+.17*h2;vec2 c=vec2(XS,YS-.004)+vec2(cos(an),sin(an))*v*a+vec2(0.,.20*a*a);
      vec2 dr=normalize(vec2(cos(an),sin(an))*v+vec2(0.,.40*a)),q=p-c;float al=dot(q,dr),ac=dot(q,vec2(-dr.y,dr.x)),w=(.0036-.0022*a)*(.6+.8*h2),l=clamp(al,-.013*(1.-.5*a),0.),d=length(vec2(al-l,ac))-w*(1.+l/.016);
      col=mix(col,mix(vec3(1.,.965,.760),vec3(1.,.560,.170),smoothstep(.35,.60,a)),smoothstep(e,-e,d)*step(a,.92));}}
  /* the lava under the channels: flat shapes of cream, gold and orange sliding down */
  if(Y>YS-.004){float d=Y-YS,v=d*20.-T*(1.25-.6*smoothstep(0.,.4,d));vec2 q=vec2(X*70.+1.6*vn(vec2(d*24.,3.)),v);float f=fbm3(q+vec2(0.,vn(q*.7)*1.6)),ht=1.10-d*.75+.85*(f-.5)+.08*su;
    vec3 c=mix(vec3(.960,.330,.060),vec3(1.,.620,.160),smoothstep(.55,.58,ht));c=mix(c,vec3(1.,.860,.420),smoothstep(.74,.77,ht));c=mix(c,vec3(1.,.975,.820),smoothstep(.92,.95,ht));
    float ax=abs(X-XS);if(bk>.5)col=mix(col,c,smoothstep(X>XS?.016:.005,X>XS?.020:.009,d-min(X>XS?2.2*ax-.084:1.7*ax-.060,ax+.028)));   /* (only well inside the mountain: nowhere else is it uncovered) */
    else{float sk=YS+1.45*abs(X-XS)-.9*(X-XS)*(X-XS);vec3 b=mix(vec3(.30,.08,.06),vec3(.09,.035,.06),smoothstep(sk,sk+.20,Y));b=mix(b,vec3(.05,.045,.08),smoothstep(.60,.72,Y));col=mix(col,b,smoothstep(sk,sk+.003,Y));}}   /* (the mountain, plainly, until the scenery is ready) */
  /* the composite: light bleeding from the fire, and the top held down for the score */
  {vec2 g=p-vec2(XS,YS-.012);float r=length(g*vec2(1.,.8));col+=vec3(1.,.62,.28)*exp(-r*r/.0014)*(.22+.22*su)+vec3(1.,.34,.10)*exp(-r/.095)*(.20+.16*su);}
  col*=mix(vec3(.80,.78,.84),vec3(1.),smoothstep(.0,.20,Y));
  gl_FragColor=vec4(col+dith(),1.);}

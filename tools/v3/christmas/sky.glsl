/* 1.6 Christmas: the sky over a snowy alpine village on Christmas night. A deep, clear indigo overhead, luminous blue lower down where soft
   snow clouds gather, and a warm glow low over the valley, the village's lights caught in the falling snow. A full moon high on the right,
   the game's own photograph of it painted into the sky as the meteor night and Skybound paint it (veiled by the air, its light scattered
   into a broad aureole and a faint coloured corona where thin cloud passes over it); stars between the clouds, fewest near the moon and
   the glow. The clouds are the game's own soft billows (skyCloud), moonlit on top, warm underneath near the valley. The mountains, the
   village and the tree are the scenery layers (bk), rendered once; until they are ready, plain snowy hills stand in */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D tex;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);float y=uv.y;
  vec2 M=vec2((sp.x-cam.x*.006)*asp,sp.y),Pc=P+vec2(cam.x*.008*asp,0.);
  const float HZ=.60;
  vec3 c=mix(vec3(.022,.035,.10),vec3(.05,.085,.21),smoothstep(.0,.22,y));          /* deep indigo overhead */
  c=mix(c,vec3(.11,.17,.36),smoothstep(.18,.44,y));                                  /* luminous blue lower down */
  c=mix(c,vec3(.25,.27,.47),smoothstep(.40,.56,y));
  float vg=exp(-pow((uv.x-.46)*1.6,2.));                                              /* the valley's glow, strongest over the village */
  c=mix(c,vec3(.56,.42,.46),smoothstep(.50,.60,y)*(.55+.45*vg));
  c=mix(c,vec3(.86,.62,.46),smoothstep(.57,.64,y)*(.35+.55*vg));
  vec2 d=P-M;float r=length(d),Rm=.072*asp;float rq=r/Rm,mo=max(rq-1.,0.);vec2 mq=d/Rm;
  vec3 mN=vec3(1.,.95,.84),mF=vec3(.62,.70,.98);                                      /* moonlight: cream close in, scattered blue further out */
  vec3 glo=mF*exp(-mo*.22)*.13+mix(mF,mN,.5)*exp(-mo*1.1)*.16+mN*exp(-mo*4.5)*.22+mN*exp(-mo*16.)*.20;
  c+=glo*(1.-c);
  if(rq<4.5){float veil=smoothstep(.3,.72,fbm3(vec2(Pc.x*3.4+t*.004,Pc.y*8.)+7.))*smoothstep(4.5,1.5,rq);   /* thin high veil near it, and the coloured corona it makes */
    c+=(vec3(.68,.80,1.)*exp(-pow((rq-1.75)/.25,2.))+vec3(1.,.80,.62)*exp(-pow((rq-2.35)/.30,2.))+vec3(.75,.68,1.)*exp(-pow((rq-3.1)/.35,2.))*.6)*.05*veil;}
  if(rq<1.04){vec3 tc=texture2D(tex,mq*.5*.9875+.5).rgb;float e0=1.6/(res.y*Rm);float edge=1.-smoothstep(1.-e0*1.8,1.+e0*.4,rq);
    tc=.2+.8*tc;vec3 mc=(1.-exp(-tc*3.2))*vec3(1.,.97,.90);
    mc=mc*.9+c*.1+mN*.05;mc*=1.-.12*pow(rq,6.);
    c=mix(c,mc,edge);}
  float ml=exp(-mo*.8),mr=exp(-mo*.3);
  vec2 gg=uv*vec2(240.,520.);vec2 g=floor(gg);vec2 o=fract(gg)-.5-(vec2(h12(g+7.),h12(g+9.))-.5)*.6;   /* stars, gently twinkling, fading toward the glow and round the moon */
  float st=step(.986,h12(g))*smoothstep(.52,.08,y)*(.25+.75*pow(h12(g+3.),2.))*smoothstep(.32,.0,length(o))*smoothstep(.12,.3,r);
  float tw=.7+.3*sin(t*(1.+2.*h12(g+5.))+h12(g)*30.);
  vec3 sc=mix(vec3(.82,.88,1.),vec3(1.,.92,.80),step(.7,h12(g+11.)));
  float clr=1.;
  for(int i=0;i<3;i++){float fi=float(i);   /* soft snow clouds, the game's own billows: a few wisps high up, a broad bank lower down; moonlit on top, warm underneath near the valley */
    vec4 k=skyCloud(Pc*vec2(1.,fi<1.5?1.5:2.4)+vec2(fi*.37,fi*.11),fi<.5?1.1:fi<1.5?1.7:2.6,.25+fi*.15,fi*5.1+3.,fi<.5?.66:fi<1.5?.62:.46,.20);
    float band=fi<.5?smoothstep(.30,.42,y)*(1.-smoothstep(.54,.61,y)):fi<1.5?smoothstep(.16,.30,y)*(1.-smoothstep(.40,.50,y))*.8:smoothstep(.04,.14,y)*(1.-smoothstep(.22,.32,y))*.55;
    band*=mix(1.,.55,smoothstep(3.5,1.,rq));
    float hgt=smoothstep(.62,.15,y);
    vec3 dk=mix(vec3(.34,.30,.48),vec3(.13,.17,.36),hgt),lt=mix(vec3(.90,.76,.78),vec3(.60,.66,.92),hgt);
    vec3 cl=mix(dk,lt,k.x);
    cl+=mN*(.10+.40*(1.-k.y))*ml*(.35+.65*k.x)+vec3(.06,.07,.12)*mr*k.x;        /* silvered by the moon, the thin edges most */
    cl+=vec3(.50,.28,.14)*smoothstep(.42,.60,y)*(1.-k.x)*.4*(.5+.5*vg);          /* the village's warm light on their undersides */
    float a=k.y*band*(fi<.5?.78:fi<1.5?.62:.45);c=mix(c,cl,a);clr*=1.-a;}
  c+=sc*st*tw*clr;
  if(bk<.5){float k=clamp((y-HZ)/(1.-HZ),0.,1.);                                     /* stand-in: soft snowy hills until the scenery is ready */
    float hy=HZ+.05-.05*vn(vec2(P.x*4.,1.))-.02*vn(vec2(P.x*11.,4.));
    vec3 s=mix(vec3(.56,.60,.80),vec3(.30,.36,.60),smoothstep(.0,.6,k));s+=vec3(.35,.22,.12)*exp(-pow((uv.x-.46)*2.2,2.))*(1.-k)*.6;
    c=mix(c,s,smoothstep(hy-.003,hy+.003,y));}
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

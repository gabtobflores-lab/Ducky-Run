/* 1.2 Skybound's live sky: the blue hour just after sunset. A peach and rose afterglow low on the horizon deepens through violet into a
   luminous blue where the obstacles fly (navy only at the very top, so dark obstacles always read); the moon, the game's photograph of it, painted
   here IN the sky as the meteor night paints it: dimmed and warmed by the air in front of it, its edge softened, its light scattered into the sky
   round it (a broad aureole, a tighter bloom on its lit side, a faint corona where thin cloud veils it) and silvering the clouds that pass in front;
   stars appearing higher up; long wisps silvered by the moon above and rose where the afterglow reaches them. The islands, the city
   and the sea of cloud are the scenery layers (bk), rendered once; until they are ready, a plain moonlit sea of cloud stands in */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D tex;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),M=vec2((sp.x-cam.x*.009)*asp,sp.y),Pc=P+vec2(cam.x*.0105*asp,0.);float y=uv.y;   /* the moon shifts with the balls exactly as the far islands do (their parallax, .3 x .03), the clouds round it a touch more: nothing in the scene stands still */
 const float HZ=.655;
  vec3 c=mix(vec3(.07,.12,.29),vec3(.17,.30,.57),smoothstep(.0,.20,y));
  c=mix(c,vec3(.27,.42,.70),smoothstep(.16,.40,y));
  c=mix(c,vec3(.48,.50,.74),smoothstep(.38,.53,y));
  c=mix(c,vec3(.90,.66,.68),smoothstep(.50,.61,y));
  c=mix(c,vec3(1.,.80,.66),smoothstep(.59,HZ,y));
  vec2 d=P-M;float r=length(d),Rm=.1*asp;vec2 mq=d/Rm;float rq=r/Rm,mo=max(rq-1.,0.);
  vec2 ld=normalize(vec2(.9,.42));float qa=dot(mq,ld),qb=dot(mq,vec2(-ld.y,ld.x)); /* its lit side turned down toward the afterglow, where the sun has set */
  float term=-.42*sqrt(max(0.,1.-min(qb*qb,1.))),side=smoothstep(-.35,.55,qa-term);
  vec3 mN=vec3(1.,.93,.82),mF=vec3(.74,.72,.96); /* moonlight: cream close in, scattered lilac-blue further out */
  vec3 glo=mF*exp(-mo*.30)*.14+mix(mF,mN,.55)*exp(-mo*1.4)*.15*(.3+.7*side)+mN*exp(-mo*5.)*.26*side+mN*exp(-mo*18.)*.20*side;
  c+=glo*(1.-c);   /* screened into the sky: the air round the moon lit by it, brightest on its lit side */
  if(rq<4.){float veil=smoothstep(.35,.75,fbm3(vec2(P.x*3.2+t*.004,P.y*9.)+11.))*smoothstep(4.,1.6,rq);   /* thin high veil near it, and the faint corona it makes (only computed near it) */
  c+=(vec3(.70,.80,1.)*exp(-pow((rq-1.9)/.28,2.))+vec3(1.,.78,.62)*exp(-pow((rq-2.55)/.32,2.)))*.035*veil;}
  if(rq<1.04){vec3 tc=texture2D(tex,mq*.5*.9875+.5).rgb;float lt=smoothstep(-.2,.22,qa-term);float e0=1.6/(res.y*Rm);float edge=1.-smoothstep(1.-e0*1.8,1.+e0*.4,rq);
    tc=.16+.84*tc;vec3 mc=(1.-exp(-tc*3.0))*vec3(1.,.965,.89);   /* highlights eased, warmed by the air it shines through */
    mc=mc*.9+c*.12+mN*.04;                 /* the blue air in front of it veils it a little: it sits in the sky, not on it */
    mc*=1.-.10*pow(rq,6.);                       /* a whisper of limb softening */
    c=mix(c+mF*tc.g*.035*edge,mc,edge*lt);}       /* the dark side: sky, with a ghost of earthshine */
  float ml=exp(-mo*.9),mr=exp(-mo*.35);            /* how much the moon lights the cloud passing near it */
  vec2 gg=uv*vec2(230.,500.);vec2 g=floor(gg);vec2 o=fract(gg)-.5-(vec2(h12(g+7.),h12(g+9.))-.5)*.6; /* stars, higher up, gently twinkling */
  float st=step(.990,h12(g))*smoothstep(.34,.05,y)*(.25+.75*pow(h12(g+3.),2.))*smoothstep(.32,.0,length(o))*smoothstep(.07,.17,r);
  c+=vec3(.88,.92,1.)*st*(.75+.25*sin(t*(1.+2.*h12(g+5.))+h12(g)*30.));
  if(y>.20&&y<.58){vec2 q=vec2(P.x*2.0-P.y*.6+t*.003,P.y*15.);float n0=fbm(q+vec2(1.,0.)),n1=fbm(q+vec2(1.,-.6)); /* the wisps, drifting very slowly */
  float w1=smoothstep(.52,.78,n0)*smoothstep(.20,.30,y)*smoothstep(.58,.44,y)*smoothstep(.3,.6,fbm3(vec2(P.x*2.+t*.002,P.y*5.)+4.));
  vec3 wc=mix(vec3(.62,.70,.90),vec3(.98,.72,.70),smoothstep(.40,.56,y));wc+=vec3(.20,.22,.25)*clamp((n1-n0)*4.,0.,1.)*smoothstep(.5,.3,y);
  wc+=vec3(.30,.30,.30)*mr+mN*.35*ml;c=mix(c,wc,w1*(.45-.2*ml));}
  for(int i=0;i<2;i++){float fi=float(i);   /* the game's own soft clouds (as in the storm, meteor and spring skies) drifting behind the islands, moonlit, so the sky matches the sea of cloud below */
    float band=smoothstep(.2,.36,y)*(1.-smoothstep(.5+fi*.04,.62+fi*.03,y))*mix(1.,.5,smoothstep(5.,1.2,rq));   /* they pass in front of the moon too, thinned there */
    if(band<.001)continue;vec4 k=skyCloud(Pc,1.5+fi*.9,.35+fi*.3,fi*4.3+6.,.3+fi*.07,.17);
    vec3 cl=mix(mix(vec3(.30,.36,.62),vec3(.56,.5,.68),smoothstep(.35,.58,y)),mix(vec3(.86,.88,1.),vec3(1.,.84,.8),smoothstep(.4,.6,y)),k.x);
    cl+=mN*(.10+.30*(1.-k.y))*ml*(.4+.6*k.x);   /* silvered by it, the thin edges most: backlit cloud glows */
    c=mix(c,cl,k.y*band*(fi<.5?.45:.6));}
  for(int i=0;i<3;i++){float fi=float(i);   /* loose banks of cloud gathered round the moon, long and flat like the ones wrapping the islands: one low on its left, one trailing right, a thin one above; lit by it at their edges, so it hangs among clouds and not on a bare sky */
    vec2 o=fi<.5?vec2(-1.1,1.0):fi<1.5?vec2(2.3,.55):vec2(-.4,-1.35),e=fi<.5?vec2(3.4,.62):fi<1.5?vec2(3.0,.5):vec2(2.6,.36);
    vec2 b=(P-M-o*Rm)/(e*Rm);b.y+=.35*sin(b.x*1.7+fi*2.);float nb=exp(-dot(b,b));
    if(nb>.03){vec2 Q=vec2(Pc.x*.9,Pc.y*2.6)+vec2(fi*3.7,fi*1.9);vec4 k=skyCloud(Q,4.6+fi*.7,.5,21.3+fi*5.1,.53,.14);
      float dn=smoothstep(.10,.75,nb*(.45+.9*k.y))*k.y;                 /* the bank frays out with its own billows, never a soft oval */
      vec3 cl=mix(vec3(.34,.40,.66),vec3(.72,.76,.93),k.x);cl+=mN*(.05+.26*(1.-k.y))*ml*(.3+.7*k.x);
      c=mix(c,cl,dn*mix(.80,.30,smoothstep(1.06,.86,rq)*side));}}       /* thinned only over the lit face, so the moon shines through it */
  if(abs(P.y-M.y-Rm*.55)<Rm*2.3&&abs(P.x-M.x)<.85*asp){ float sy=M.y+Rm*.55+(P.x-M.x)*.09+.010*sin(P.x*5.+1.)+.012*(fbm3(vec2(P.x*3.-t*.006,5.))-.5),sw=Rm*(.10+.22*fbm3(vec2(P.x*5.-t*.008,2.)));   /* thin, broken streaks of cloud drifting across the moon's lower edge */
    float sn=fbm(vec2(P.x*9.-t*.012,(P.y-sy)*55.)),st=exp(-pow((P.y-sy)/sw,2.))*smoothstep(.42,.78,sn)*smoothstep(.75,.2,abs(P.x-M.x-.03)/asp);
    vec3 sc=mix(vec3(.46,.50,.76),vec3(.78,.78,.94),.5)+mN*.7*ml+vec3(.15)*mr;c=mix(c,sc,st*.38);}
  float un=smoothstep(.72,.78,y);if(bk<1.)un=mix(smoothstep(HZ-.004,HZ+.004,y+.006*sin(P.x*30.)+.01*(fbm3(vec2(P.x*12.,3.))-.5)),un,bk);   /* the banks of cloud arrive one after another: this stays underneath them, so the ground is never bare sky while one is still missing */
  if(un>0.){float k=clamp((y-HZ)/(1.-HZ),0.,1.); /* a plain moonlit sea of cloud until the scenery is ready */
    vec3 s=mix(vec3(.88,.70,.72),vec3(.50,.52,.76),smoothstep(.0,.3,k));s=mix(s,vec3(.42,.46,.71),smoothstep(.4,1.,k));
    s*=.96+.06*fbm(vec2(P.x*8./(.2+k),y*30./(.2+k)));c=mix(c,s,un);}
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

/* 1.2 Skybound's live sky: the blue hour just after sunset. A peach and rose afterglow low on the horizon deepens through violet into a
   luminous blue where the obstacles fly (navy only at the very top, so dark obstacles always read); the moon's soft glow (the moon itself, the
   game's photographic moon, is drawn by the overlay); stars appearing higher up; long wisps silvered by the moon above and rose where the afterglow reaches them. The islands, the city
   and the sea of cloud are the scenery layers (bk), rendered once; until they are ready, a plain moonlit sea of cloud stands in */
uniform vec2 sp,ev;uniform float bk;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),M=vec2(sp.x*asp,sp.y);float y=uv.y;const float HZ=.655;
  vec3 c=mix(vec3(.07,.12,.29),vec3(.17,.30,.57),smoothstep(.0,.20,y));
  c=mix(c,vec3(.27,.42,.70),smoothstep(.16,.40,y));
  c=mix(c,vec3(.48,.50,.74),smoothstep(.38,.53,y));
  c=mix(c,vec3(.90,.66,.68),smoothstep(.50,.61,y));
  c=mix(c,vec3(1.,.80,.66),smoothstep(.59,HZ,y));
  vec2 d=P-M;float r=length(d);
  float Rm=.1*asp,sb=clamp(r/(6.*Rm),0.,1.);c+=.45*(1.-sb*sb*(3.-2.*sb))*vec3(.745,.667,.941)*(1.-c); /* the moon's soft outer glow, as the meteor night draws it
     (a screen of the same soft blob, six moon radii wide); it is painted here so it stays behind the scenery. The moon itself is the overlay's */
  vec2 gg=uv*vec2(230.,500.);vec2 g=floor(gg);vec2 o=fract(gg)-.5-(vec2(h12(g+7.),h12(g+9.))-.5)*.6; /* stars, higher up, gently twinkling */
  float st=step(.990,h12(g))*smoothstep(.34,.05,y)*(.25+.75*pow(h12(g+3.),2.))*smoothstep(.32,.0,length(o))*smoothstep(.07,.17,r);
  c+=vec3(.88,.92,1.)*st*(.75+.25*sin(t*(1.+2.*h12(g+5.))+h12(g)*30.));
  vec2 q=vec2(P.x*2.0-P.y*.6+t*.003,P.y*15.);float n0=fbm(q+vec2(1.,0.)),n1=fbm(q+vec2(1.,-.6)); /* the wisps, drifting very slowly */
  float w1=smoothstep(.52,.78,n0)*smoothstep(.20,.30,y)*smoothstep(.58,.44,y)*smoothstep(.3,.6,fbm3(vec2(P.x*2.+t*.002,P.y*5.)+4.));
  vec3 wc=mix(vec3(.62,.70,.90),vec3(.98,.72,.70),smoothstep(.40,.56,y));wc+=vec3(.20,.22,.25)*clamp((n1-n0)*4.,0.,1.)*smoothstep(.5,.3,y);
  wc+=vec3(.25,.27,.30)*exp(-r*6.);c=mix(c,wc,w1*.45);
  for(int i=0;i<2;i++){float fi=float(i);vec4 k=skyCloud(P,1.5+fi*.9,.35+fi*.3,fi*4.3+6.,.3+fi*.07,.17);   /* the game's own soft clouds (as in the storm, meteor and spring skies) drifting behind the islands, moonlit, so the sky matches the sea of cloud below */
    float band=smoothstep(.2,.36,y)*(1.-smoothstep(.5+fi*.04,.62+fi*.03,y))*smoothstep(.05,.2,r);
    vec3 cl=mix(mix(vec3(.30,.36,.62),vec3(.56,.5,.68),smoothstep(.35,.58,y)),mix(vec3(.86,.88,1.),vec3(1.,.84,.8),smoothstep(.4,.6,y)),k.x)+vec3(.2,.2,.24)*exp(-r*5.)*k.x;
    c=mix(c,cl,k.y*band*(fi<.5?.45:.6));}
  if(bk<.5){float k=clamp((y-HZ)/(1.-HZ),0.,1.); /* a plain moonlit sea of cloud until the scenery is ready */
    vec3 s=mix(vec3(.88,.70,.72),vec3(.50,.52,.76),smoothstep(.0,.3,k));s=mix(s,vec3(.42,.46,.71),smoothstep(.4,1.,k));
    s*=.96+.06*fbm(vec2(P.x*8./(.2+k),y*30./(.2+k)));float yy=y+.006*sin(P.x*30.)+.01*(fbm3(vec2(P.x*12.,3.))-.5);
    c=mix(c,s,smoothstep(HZ-.004,HZ+.004,yy));}
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

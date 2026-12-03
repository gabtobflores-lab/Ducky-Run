/* 1.2 Skybound's live sky: the blue hour just after sunset. A peach and rose afterglow low on the horizon deepens through violet into a
   luminous blue where the obstacles fly (navy only at the very top, so dark obstacles always read); a large moon with a soft halo and a faint
   corona; stars appearing higher up; long wisps silvered by the moon above and rose where the afterglow reaches them. The islands, the city
   and the sea of cloud are the scenery layers (bk), rendered once; until they are ready, a plain moonlit sea of cloud stands in */
uniform vec2 sp,ev;uniform float bk;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),M=vec2(sp.x*asp,sp.y);float y=uv.y;const float HZ=.655;
  vec3 c=mix(vec3(.07,.12,.29),vec3(.17,.30,.57),smoothstep(.0,.20,y));
  c=mix(c,vec3(.27,.42,.70),smoothstep(.16,.40,y));
  c=mix(c,vec3(.48,.50,.74),smoothstep(.38,.53,y));
  c=mix(c,vec3(.90,.66,.68),smoothstep(.50,.61,y));
  c=mix(c,vec3(1.,.80,.66),smoothstep(.59,HZ,y));
  vec2 d=P-M;float r=length(d);
  c+=vec3(.62,.72,.95)*.16*exp(-r*5.)+vec3(.80,.86,1.)*.22*exp(-r*22.); /* the moon's soft halo */
  c+=vec3(.75,.80,1.)*exp(-pow((r-.105)/.018,2.))*.035;                    /* a faint lunar corona */
  vec2 gg=uv*vec2(230.,500.);vec2 g=floor(gg);vec2 o=fract(gg)-.5-(vec2(h12(g+7.),h12(g+9.))-.5)*.6; /* stars, higher up, gently twinkling */
  float st=step(.990,h12(g))*smoothstep(.34,.05,y)*(.25+.75*pow(h12(g+3.),2.))*smoothstep(.32,.0,length(o))*smoothstep(.06,.14,r);
  c+=vec3(.88,.92,1.)*st*(.75+.25*sin(t*(1.+2.*h12(g+5.))+h12(g)*30.));
  vec2 q=vec2(P.x*2.0-P.y*.6+t*.003,P.y*15.);float n0=fbm(q+vec2(1.,0.)),n1=fbm(q+vec2(1.,-.6)); /* the wisps, drifting very slowly */
  float w1=smoothstep(.52,.78,n0)*smoothstep(.20,.30,y)*smoothstep(.58,.44,y)*smoothstep(.3,.6,fbm3(vec2(P.x*2.+t*.002,P.y*5.)+4.));
  vec3 wc=mix(vec3(.62,.70,.90),vec3(.98,.72,.70),smoothstep(.40,.56,y));wc+=vec3(.20,.22,.25)*clamp((n1-n0)*4.,0.,1.)*smoothstep(.5,.3,y);
  wc+=vec3(.25,.27,.30)*exp(-r*6.);c=mix(c,wc,w1*.45);
  float disc=smoothstep(.034,.0315,r); /* the moon: a large pale disc with soft maria, slightly warm, limb-darkened */
  vec3 mc=vec3(1.,.98,.92)*(.93+.07*fbm(d*80.))-vec3(.09,.09,.06)*smoothstep(.52,.72,fbm(d*34.+3.))-vec3(.05)*smoothstep(.55,.75,fbm(d*60.+8.));
  mc*=1.-.18*smoothstep(.02,.034,r);c=mix(c,mc*1.08,disc);
  if(bk<.5){float k=clamp((y-HZ)/(1.-HZ),0.,1.); /* a plain moonlit sea of cloud until the scenery is ready */
    vec3 s=mix(vec3(.88,.70,.72),vec3(.50,.52,.76),smoothstep(.0,.3,k));s=mix(s,vec3(.42,.46,.71),smoothstep(.4,1.,k));
    s*=.96+.06*fbm(vec2(P.x*8./(.2+k),y*30./(.2+k)));float yy=y+.006*sin(P.x*30.)+.01*(fbm3(vec2(P.x*12.,3.))-.5);
    c=mix(c,s,smoothstep(HZ-.004,HZ+.004,yy));}
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

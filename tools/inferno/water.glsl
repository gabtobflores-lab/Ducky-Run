// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// rock silhouettes (static). outcrop: right-side spit rising above the waterline; front: foreground rocks bottom-right.
float wOutTop(float x,float c){return .848-.098*smoothstep(.63,.97,x)-.012*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))+(c-.5)*.05;}
float wOutBot(float x,float c){return .838+(c-.5)*.012;}
float wFrontTop(float x,float c){return 1.003-.035*smoothstep(.2,.5,x)-.058*smoothstep(.6,.86,x)+(c-.5)*.06;}
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // pure 2D painting: flat dark silhouette, a couple of flat facet tones, and a painted warm lit band along the top edge
  vec2 p=vec2(uv.x*asp,uv.y);
  vec2 q=vec2(p.x*9.+p.y*5.,p.y*16.-p.x*3.);                         // leaning slab shapes
  float f=vn(q)*.65+vn(q*2.3+7.1)*.35;
  float tone=smoothstep(.51,.53,f)+smoothstep(.65,.67,f);                                // 0,1,2 flat tones
  vec3 c=mix(vec3(.085,.06,.06),vec3(.15,.10,.095),min(tone,1.));
  c=mix(c,vec3(.26,.15,.11),smoothstep(1.3,1.7,tone)*(1.-smoothstep(.03,.12,e))); // warm facet only near the tops
  float bw=.002+.009*vn(vec2(p.x*40.,3.3))*vn(vec2(p.x*9.,1.7));     // band width varies like a loaded brush
  float band=smoothstep(bw+.0015,bw-.0015,e)*smoothstep(.4,.5,vn(vec2(p.x*22.,5.2))+.2);         // broken in places
  c=mix(c,vec3(.62,.32,.17),band*rim);
  c*=1.-smoothstep(.9,1.,uv.y)*.2;
  return c;
}
vec4 waterL(vec2 uv,float asp,float t){
  if(uv.y<.72)return vec4(0.);
  float px=1.6/852.;
  // --- silhouettes (cheap 3-octave profiles)
  float cA=fbm3(vec2(uv.x*15.,3.7)),cB=fbm3(vec2(uv.x*11.,8.3));
  cA=mix(cA,1.-abs(cA*2.-1.),.5)+(abs(vn(vec2(uv.x*34.,1.3))*2.-1.)-.5)*.22;   // sharp crags
  float oT=wOutTop(uv.x,cA),oB=wOutBot(uv.x,cB),fT=wFrontTop(uv.x,cB*.6+cA*.4);
  float inO=smoothstep(oT-px,oT+px,uv.y)*smoothstep(oB+px,oB-px,uv.y)*step(.6,uv.x);
  float inF=smoothstep(fT-px,fT+px,uv.y);
  if(inF>.99){float e=uv.y-fT;return vec4(wRock(uv,asp,e,.75),1.);}
  if(inO>.99){float e=uv.y-oT;return vec4(wRock(uv,asp,e,.9),1.);}
  float d=uv.y-WATER;
  if(d<0.){float a=max(inO,0.);return a>0.?vec4(wRock(uv,asp,uv.y-oT,.9),a):vec4(0.);}
  // --- water plane coordinates: perspective, features grow + spread toward the viewer
  float iz=1./(d+.09);
  float X=(uv.x-.5)*asp*2.2*iz, Q=3.4*iz;
  // large-scale calm/rough patches, slowly drifting
  float m=fbm3(vec2(X*.22+t*.02,Q*.35-t*.12));
  // anisotropic ripple field rolling toward the viewer, domain-warped by m so rows never repeat
  float r=fbm(vec2(X*.22+m*.8,Q*2.6+m*3.1+t*.7));
  float far=smoothstep(.0,.03,d);                        // detail fades right at the horizon
  float h=(r-.5)*mix(.6,1.3,smoothstep(.3,.75,m));
  // fine horizontal streaks: row coordinate with gentle perspective (~2px rows at the horizon, ~7px near the viewer),
  // rows warped by both noises so spacing/length never repeat; rolling toward the viewer
  float iz2=1./(d+.32);
  float R=90.*iz2+m*7.+r*5.+t*2.2, Xs=(uv.x-.5)*asp*9.*iz2+m*2.;
  float sN=vn(vec2(Xs,R))*.62+vn(vec2(Xs*2.3+4.1-t*.08,R*1.7+t*.6))*.38;
  float sL=smoothstep(.6,.72,sN)*far, sD=smoothstep(.4,.28,sN)*far;   // light / dark strokes
  float tw=vn(vec2(Xs*.6+t*.12,R*.8+t*1.7));             // slow twinkle for glints
  // --- reflection: one above() sample, mirrored and wobbled
  float ry=WATER-d*.55+h*(.003+d*.08)*far+(sN-.5)*.006*far;
  float rx=uv.x+(m-.5)*.01+h*.004;
  ry=min(ry,WATER-.002);
  vec3 refl=above(vec2(rx,ry));
  // rocks reflected in the water (outcrop + its dark mirror), broken by the strokes
  float oRef=smoothstep(oT,oT+.015,oB-(uv.y-oB)*1.6+h*.02+(sN-.5)*.02)*smoothstep(oB-.004,oB+.003,uv.y)*smoothstep(.62,.7,uv.x);
  // --- colour: glowing red-orange lake reflecting the sunset sky, cooling to plum-grey toward the viewer (smooth)
  float dn=d/(1.-WATER);
  vec3 base=mix(vec3(.62,.26,.16),vec3(.30,.21,.22),smoothstep(.05,1.,dn));
  float rl=dot(refl,vec3(.3,.5,.2));
  vec3 c=base*(.92+.2*rl)+refl*vec3(.06,.04,.03);
  c+=vec3(.14,.05,.0)*exp(-pow((uv.x-.32)/.15,2.))*(1.-smoothstep(.0,.13,d));    // sky glow beside the sun column
  c*=1.-.2*exp(-pow((uv.x-.5)/.07,2.))*(1.-smoothstep(.0,.12,d));                 // quieter gap between the glows
  float haze=mix(.35,1.,smoothstep(.0,.1,d));             // strokes fainter toward the horizon
  vec3 hiC=mix(vec3(.95,.5,.25),vec3(.62,.5,.55),smoothstep(.25,.9,dn));
  c=mix(c,max(c,hiC*.75),sL*.6*haze);                        // thin light strokes catching the sky
  c=mix(c,c*vec3(.45,.4,.56),sD*.8*haze);                     // thin plum strokes
  c=mix(c,vec3(.22,.14,.13)+refl*.05,oRef*.75);
  // --- sun column: bright, warm, continuous; edges ragged by the strokes; glints twinkle and slide
  float cw=.024+d*.06;
  float cx=SUN.x+(m-.5)*.02+h*.006+(sN-.5)*cw*.9/asp;
  float cq=(uv.x-cx)*asp/cw;float col=exp(-cq*cq*cq*cq);
  float colA=(1.-oRef)*(1.-.7*smoothstep(.12,.21,d));
  vec3 sunB=vec3(1.,.53,.15)*(1.08-sD*.3)+vec3(0.,.14,.08)*sL;
  c=mix(c,sunB,col*colA*.95);
  c+=vec3(1.,.75,.4)*col*colA*sL*smoothstep(.5,.9,tw)*.45;
  c+=vec3(.25,.1,.02)*exp(-cq*cq*.25)*colA*.5;          // warm halo around the column
  // --- lava glow reflected under the volcano: redder, broken by strokes
  float lw=.022+d*.07;
  float lx=.655+d*.3+(m-.5)*.04+h*.015+(sN-.5)*lw*.9/asp;
  float lq=(uv.x-lx)*asp/lw;float lav=exp(-lq*lq*lq*lq)*(1.-oRef*.9)*(1.-.7*smoothstep(.12,.22,d));
  c=mix(c,vec3(.9,.34,.11)*(1.-sD*.35)+vec3(.1,.08,.02)*sL,lav*.82);
  // waterline mist line
  c+=vec3(.3,.16,.13)*exp(-d*400.)*.35;
  c*=.95;
  // outcrop edge pixels blend over water
  float ea=max(inO,inF);
  if(ea>0.){float ee=inF>inO?uv.y-fT:uv.y-oT;c=mix(c,wRock(uv,asp,ee,.8),ea);}
  return vec4(c,1.);
}

// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// rock silhouettes (static). outcrop: right-side spit rising above the waterline; front: foreground rocks bottom-right.
float wOutTop(float x,float c){return .848-.098*smoothstep(.63,.97,x)-.012*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))+(c-.5)*.05;}
float wOutBot(float x,float c){return .838+(c-.5)*.012;}
float wFrontTop(float x,float c){return 1.003-.035*smoothstep(.2,.5,x)-.058*smoothstep(.6,.86,x)+(c-.5)*.06;}
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // craggy masses: broad planes (low freq) + fractured detail, lit faces toward the low sun, warm dark browns
  vec2 p=vec2(uv.x*asp,uv.y)*vec2(13.,9.);
  float n=fbm3(p),n2=fbm3(p+vec2(.12,.12));
  float f=vn(p*7.)*.6+vn(p*15.)*.4;                      // fractured detail
  float lit=smoothstep(-.01,.05,n-n2+(f-.5)*.05);        // planes facing the sun (up-left)
  float lv=n+(f-.5)*.25;                                 // tonal planes
  float top=1.-smoothstep(.0,.08,e+(n-.5)*.06);
  vec3 dk=vec3(.08,.055,.055),md=vec3(.22,.15,.14),wm=vec3(.62,.32,.2);
  vec3 c=mix(dk,md,clamp(.3+(lv-.5)*.6+top*.3+(f-.5)*.6,0.,1.));
  c=mix(c,wm*.6,lit*(.2+.45*top)*(.7+.6*f));
  c+=vec3(.6,.25,.1)*rim*lit;                            // warm catch-light on sunward edges
  c*=1.-smoothstep(.86,1.,uv.y)*.25;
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
  if(inF>.99){float e=uv.y-fT;return vec4(wRock(uv,asp,e,smoothstep(.012,0.,e)*smoothstep(.15,.8,uv.x)*.5),1.);}
  if(inO>.99){float e=uv.y-oT;return vec4(wRock(uv,asp,e,smoothstep(.01,0.,e)*.6),1.);}
  float d=uv.y-WATER;
  if(d<0.){float a=max(inO,0.);return a>0.?vec4(wRock(uv,asp,uv.y-oT,smoothstep(.01,0.,uv.y-oT)*.6),a):vec4(0.);}
  // --- water plane coordinates: perspective, features grow + spread toward the viewer
  float iz=1./(d+.09);
  float X=(uv.x-.5)*asp*2.2*iz, Q=3.4*iz;
  // large-scale calm/rough patches, slowly drifting
  float m=fbm3(vec2(X*.22+t*.02,Q*.35-t*.12));
  // anisotropic ripple field rolling toward the viewer, domain-warped by m so rows never repeat
  float r=fbm(vec2(X*.22+m*.8,Q*2.6+m*3.1+t*.7));
  float amp=mix(.55,1.4,smoothstep(.3,.75,m));          // large quiet areas vs rippled patches
  float far=smoothstep(.0,.04,d);                        // detail fades at the horizon (fine streaks only)
  float h=(r-.5)*amp;
  // thin irregular horizontal strokes: phase warped by both noises so spacing/length keep changing
  float tw=vn(vec2(X*2.2+t*.15,Q*6.+t*2.3));
  float sp=Q*(5.+2.*m)+r*9.+m*5.+tw*3.5+t*1.6;
  float stk=smoothstep(.65,.97,sin(sp))*smoothstep(.35,.7,r*.8+tw*.45+m*.3-.1)*far;
  // --- reflection: one above() sample, mirrored and wobbled
  float ry=WATER-d*.55+h*(.003+d*.09)*far;               // compressed mirror (low view angle), wobbled
  float rx=uv.x+(m-.5)*.01+h*.004;
  ry=min(ry,WATER-.002);
  vec3 refl=above(vec2(rx,ry));
  // rocks reflected in the water (outcrop + its dark mirror)
  float oRef=smoothstep(oT,oT+.015,oB-(uv.y-oB)*1.6+h*.03)*smoothstep(oB-.004,oB+.003,uv.y)*smoothstep(.62,.7,uv.x);
  // --- colour: glowing red-orange lake reflecting the sunset sky, cooling to plum-grey toward the viewer
  float dn=d/(1.-WATER);
  vec3 base=mix(vec3(.6,.25,.16),vec3(.27,.20,.22),smoothstep(.1,1.,dn));
  float rl=dot(refl,vec3(.3,.5,.2));
  vec3 c=base*(.9+.25*rl)+refl*vec3(.08,.05,.04);
  // broad horizon glow (sky reflection between sun and volcano)
  c+=vec3(.16,.05,.0)*exp(-pow((uv.x-.32)/.14,2.))*(1.-smoothstep(.0,.13,d));
  c*=1.-.25*exp(-pow((uv.x-.5)/.07,2.))*(1.-smoothstep(.0,.12,d));   // quieter gap between the two glows
  float trough=smoothstep(.0,-.35,h)*far;               // plum troughs
  float crest=smoothstep(.1,.45,h)*far;                 // crests catching the sky
  c=mix(c,c*vec3(.55,.5,.66),trough*.7);
  vec3 hiC=mix(vec3(.28,.1,.03),vec3(.16,.12,.14),smoothstep(.3,.9,dn));
  c+=hiC*(crest+stk);
  c=mix(c,vec3(.24,.15,.14)+refl*.06,oRef*.75);
  // --- sun glitter column: continuous body, meandering, widening, broken by ripples + twinkling glints
  float cx=SUN.x+(m-.5)*.025+h*.008+(tw-.5)*(.012+d*.12);   // ragged streaky edges
  float cq=(uv.x-cx)*asp/(.022+d*.065);float col=exp(-cq*cq*cq*cq);
  float brk=smoothstep(.35,.8,r*.6+tw*.45+(m-.5)*.3)*(.45+stk*1.2);
  float colA=(1.-oRef)*(1.-.75*smoothstep(.1,.2,d));
  vec3 sunB=mix(vec3(1.,.49,.12),vec3(1.,.58,.17),brk);
  c=mix(c,sunB*(1.12+.12*brk)*(1.-trough*.45)*(.85+.25*stk),col*colA*(.88+.12*brk));
  c+=vec3(1.,.8,.45)*col*colA*pow(brk,2.)*smoothstep(.55,.95,tw)*.6;
  // --- lava glow reflected under the volcano: redder, broader, broken
  float lx=.655+d*.3+(m-.5)*.05+h*.02+(tw-.5)*(.015+d*.12);
  float lq=(uv.x-lx)*asp/(.022+d*.08);float lav=exp(-lq*lq*lq*lq)*(1.-oRef*.9)*(1.-.7*smoothstep(.12,.22,d));
  float lbrk=smoothstep(.35,.85,r*.7+tw*.35+m*.3)*(.5+stk*.8);
  c=mix(c,mix(vec3(.82,.3,.1),vec3(1.,.42,.12),lbrk)*(1.-trough*.45)*(.85+.25*stk),lav*(.7+.3*lbrk));
  // waterline mist line
  c+=vec3(.3,.16,.13)*exp(-d*400.)*.4;
  c*=.94;
  // outcrop edge pixels blend over water
  float ea=max(inO,inF);
  if(ea>0.)c=mix(c,wRock(uv,asp,inF>inO?uv.y-fT:uv.y-oT,0.),ea);
  return vec4(c,1.);
}

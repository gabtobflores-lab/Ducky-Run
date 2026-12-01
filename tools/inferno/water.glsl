// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
// rock silhouettes (static). outcrop: right-side spit rising above the waterline; front: foreground rocks bottom-right.
float wOutTop(float x,float c){return .848-.098*smoothstep(.63,.97,x)-.012*smoothstep(.80,.86,x)*(1.-smoothstep(.9,.95,x))+(c-.5)*.05;}
float wOutBot(float x,float c){return .838+(c-.5)*.012;}
float wFrontTop(float x,float c){return 1.003-.035*smoothstep(.2,.5,x)-.072*smoothstep(.6,.82,x)+(c-.5)*.06;}
vec3 wRock(vec2 uv,float asp,float e,float rim){
  // simple masses: tops catch the low sun, faces fall into shadow; a few broad cracked planes, muted plum-greys
  vec2 p=vec2(uv.x*asp,uv.y)*vec2(13.,9.);
  float n=fbm3(p),n2=fbm3(p+vec2(.12,.12));
  float lit=smoothstep(.0,.06,n-n2);                     // planes facing the sun (up-left)
  float lv=floor(n*3.5+.5)/3.5;                          // broad tonal planes
  float top=1.-smoothstep(.0,.09,e+(n-.5)*.06);                     // upper surfaces lit, bases dark
  vec3 dk=vec3(.05,.037,.045),md=vec3(.14,.10,.105),wm=vec3(.42,.18,.12);
  vec3 c=mix(dk,md,clamp(lv*.8+top*.35-.2,0.,1.));
  c=mix(c,wm*.55,lit*(.15+.45*top));
  c+=vec3(.5,.2,.08)*rim*lit;                  // warm catch-light on sunward edges
  c*=1.-smoothstep(.86,1.,uv.y)*.3;
  return c;
}
vec4 waterL(vec2 uv,float asp,float t){
  if(uv.y<.72)return vec4(0.);
  float px=1.6/852.;
  // --- silhouettes (cheap 3-octave profiles)
  float cA=fbm3(vec2(uv.x*15.,3.7)),cB=fbm3(vec2(uv.x*11.,8.3));
  cA=mix(cA,1.-abs(cA*2.-1.),.5)+(abs(vn(vec2(uv.x*34.,1.3))*2.-1.)-.5)*.22;   // sharp crags
  float oT=wOutTop(uv.x,cA),oB=wOutBot(uv.x,cB),fT=wFrontTop(uv.x,cB*.6+cA*.4);
  float inO=smoothstep(oT-px,oT+px,uv.y)*smoothstep(oB+px,oB-px,uv.y);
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
  float r=fbm(vec2(X*.45+m*1.3,Q*2.1+m*3.1+t*.7));
  float amp=mix(.55,1.4,smoothstep(.3,.75,m));          // large quiet areas vs rippled patches
  float far=smoothstep(.0,.04,d);                        // detail fades at the horizon (fine streaks only)
  float h=(r-.5)*amp;
  // thin irregular horizontal strokes: phase warped by both noises so spacing/length keep changing
  float tw=vn(vec2(X*5.,Q*4.+t*2.3));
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
  vec3 base=mix(vec3(.54,.25,.20),vec3(.30,.22,.23),smoothstep(.1,1.,dn));
  float rl=dot(refl,vec3(.3,.5,.2));
  vec3 c=base*(.8+.45*rl)+refl*vec3(.12,.08,.07);
  // broad horizon glow (sky reflection between sun and volcano)
  c+=vec3(.26,.10,.03)*exp(-pow((uv.x-.45)/.28,2.))*(1.-smoothstep(.0,.13,d));
  float trough=smoothstep(.0,-.35,h)*far;               // plum troughs
  float crest=smoothstep(.1,.45,h)*far;                 // crests catching the sky
  c=mix(c,c*vec3(.62,.55,.66),trough*.6);
  c+=vec3(.2,.08,.04)*crest*(1.-dn*.5)+vec3(.22,.1,.05)*stk;
  c=mix(c,vec3(.17,.11,.11)+refl*.04,oRef*.85);
  // --- sun glitter column: continuous body, meandering, widening, broken by ripples + twinkling glints
  float cx=SUN.x+(m-.5)*.05+h*.015;
  float col=exp(-pow((uv.x-cx)*asp/(.026+d*.11),2.));
  float brk=smoothstep(.35,.8,r*.6+tw*.45+(m-.5)*.3)*(.45+stk*1.2);
  float colA=(1.-oRef)*(1.-.75*smoothstep(.1,.2,d));
  vec3 sunB=mix(vec3(.88,.46,.15),vec3(.98,.58,.2),brk);
  c=mix(c,sunB*(.75+.35*brk),col*colA*(.55+.45*smoothstep(.1,.6,brk+trough*-.3+.3)));
  c+=vec3(1.,.8,.45)*col*colA*pow(brk,2.)*smoothstep(.55,.95,tw)*.6;
  // --- lava glow reflected under the volcano: redder, broader, broken
  float lx=CRATER.x-.07+(m-.5)*.06+h*.02;
  float lav=exp(-pow((uv.x-lx)*asp/(.045+d*.12),2.))*(1.-oRef*.9)*(1.-.7*smoothstep(.12,.22,d));
  float lbrk=smoothstep(.35,.85,r*.7+tw*.35+m*.3)*(.5+stk*.8);
  c=mix(c,mix(vec3(.6,.22,.12),vec3(.85,.34,.13),lbrk),lav*(.4+.5*lbrk));
  // waterline mist line
  c+=vec3(.3,.16,.13)*exp(-d*400.)*.4;
  c*=.94;
  // outcrop edge pixels blend over water
  float ea=max(inO,inF);
  if(ea>0.)c=mix(c,wRock(uv,asp,inF>inO?uv.y-fT:uv.y-oT,0.),ea);
  return vec4(c,1.);
}

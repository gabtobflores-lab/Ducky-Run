/* 1.2 Ducks: a clear spring day on a calm lake. Wind's rich, clear blue overhead paling toward the horizon, the sun high on the right, the game's
   own soft white clouds drifting across; below the far shore the lake mirrors that same live sky (so its clouds drift in the water too), broken by
   slow ripples, deepening to blue-green toward us as the water stops reflecting, long soft streaks of light and shade, and a glitter path under the
   sun. The far shore is the scenery layer (bk); the ducks are the overlay's */
uniform vec2 sp,ev;uniform float bk;
const float HZ=.705;
vec3 skyC(vec2 uv,vec2 P,float asp){
  vec3 c=mix(vec3(.22,.41,.74),vec3(.34,.55,.86),smoothstep(0.,.35,uv.y));
  c=mix(c,vec3(.64,.79,.95),smoothstep(.33,HZ,uv.y));
  vec2 S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  c+=vec3(1.,.97,.88)*(exp(-r*4.5)*.28+exp(-r*16.)*.45)+vec3(1.)*exp(-r*80.)*.6;   // the sun's glow
  for(int i=0;i<2;i++){float fi=float(i);vec4 k=skyCloud(P,1.25+fi*.8,.45+fi*.4,fi*3.7+2.,.34+fi*.06,.15);   /* clouds as in the wind, the storm and the spring skies */
    float band=smoothstep(.0,.1,uv.y)*(1.-smoothstep(.5+fi*.03,.67,uv.y));
    vec3 cc=mix(vec3(.7,.79,.93),vec3(1.,.995,.98),k.x)+vec3(1.,.95,.85)*exp(-r*3.)*.2*k.x;
    c=mix(c,cc,k.y*band*(.55+fi*.2));}
  return c;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);vec3 c;
  if(uv.y<HZ)c=skyC(uv,P,asp);
  else{float d=uv.y-HZ,k=d/(1.-HZ);
    float rip=sin(P.x*38.+t*1.2+sin(uv.y*95.+t*.4)*1.6)*.0014*(.25+k*2.2)+(vn(vec2(P.x*11.,uv.y*130.-t*.7))-.5)*.0045*(.15+k);   // slow ripples break the mirror
    vec2 mu=vec2(uv.x+rip,HZ-d-.002+rip*.4);
    vec3 rf=skyC(mu,vec2(mu.x*asp,mu.y),asp)*vec3(.86,.93,1.);
    vec3 deep=mix(vec3(.25,.52,.66),vec3(.11,.33,.48),smoothstep(0.,1.,k));
    c=mix(deep,rf,mix(.88,.32,smoothstep(0.,.22,d)));             // a mirror at the far shore, clear deep water toward us
    float sc=220./(.2+k);
    c+=vec3(1.)*smoothstep(.72,.96,vn(vec2(P.x*3.+t*.05,uv.y*sc)))*.07*(1.-k*.5);   // long soft streaks of light
    c*=1.-smoothstep(.74,.98,vn(vec2(P.x*2.5-t*.04,uv.y*sc*.75)+7.))*.08;            // and of shade
    float sx=sp.x*asp,gl=pow(vn(vec2(P.x*95.,uv.y*620./(.3+k))+vec2(t*.9,0.)),16.)*exp(-pow((P.x-sx)/(.025+.12*d),2.))*exp(-d*5.);
    c+=vec3(1.,.97,.86)*gl*1.6;                                       // the glitter path under the sun
    c=mix(c,vec3(.82,.91,.99),exp(-d/.004)*.45);}                     // the bright seam where the water meets the far shore
  gl_FragColor=vec4(c+dith(),1.);}

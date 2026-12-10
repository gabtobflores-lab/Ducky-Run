/* 1.2 Ducks: a clear spring day on a calm lake. Wind's rich, clear blue overhead paling toward the horizon, the sun high on the right, the game's
   own soft white clouds drifting across; below the far shore the lake mirrors that same live sky (so its clouds drift in the water too), broken by
   slow ripples, deepening to blue-green toward us as the water stops reflecting, long soft streaks of light and shade, and a glitter path under the
   sun. The far shore is the scenery layer (bk); the ducks are the overlay's */
uniform vec2 sp,ev;uniform float bk;
const float HZ=.6;
vec3 skyC(vec2 uv,vec2 P,float asp){
  vec3 c=mix(vec3(.16,.38,.78),vec3(.3,.56,.9),smoothstep(0.,.35,uv.y));
  c=mix(c,vec3(.66,.82,.97),smoothstep(.3,HZ,uv.y));
  vec2 S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  c+=vec3(1.,.97,.88)*(exp(-r*4.5)*.28+exp(-r*16.)*.45)+vec3(1.)*exp(-r*80.)*.6;   // the sun's glow
  for(int i=0;i<2;i++){float fi=float(i);vec4 k=skyCloud(P,1.1+fi*.8,.45+fi*.4,fi*3.7+2.,.3+fi*.05,.13);   /* clouds as in the wind, the storm and the spring skies */
    float band=smoothstep(.0,.1,uv.y)*(1.-smoothstep(.42+fi*.03,.58,uv.y));
    vec3 cc=mix(vec3(.7,.79,.93),vec3(1.,.995,.98),k.x)+vec3(1.,.95,.85)*exp(-r*3.)*.2*k.x;
    c=mix(c,cc,k.y*band*(.55+fi*.2));}
  { vec2 q=vec2(P.x*3.2,(HZ-uv.y)*7.)+vec2(t*.004,0.);   /* tall spring cumulus rising behind the far hills: bright crowns lit from the sun's side, soft blue-grey bases, fading up into the blue */
    float h=.11+.07*fbm3(vec2(P.x*2.2+1.,3.))+.05*fbm3(vec2(P.x*6.,7.));float yy=(HZ-uv.y)/h;
    float body=fbm(q*vec2(1.,.8)+vec2(0.,t*.002))*.6+fbm(q*2.3+5.)*.4;float m=smoothstep(.42,.6,body+.55*(1.-yy)-.25)*smoothstep(1.25,.6,yy)*step(0.,yy);
    float lit=clamp(.5+(fbm(q*2.3+5.+vec2(-.06,.08))-fbm(q*2.3+5.))*6.,0.,1.)*.5+.5*smoothstep(.1,.9,yy);
    vec3 cu=mix(vec3(.72,.8,.92),vec3(1.,1.,.99),lit)+vec3(1.,.96,.88)*exp(-length(P-S)*2.5)*.15;
    c=mix(c,cu,m*.92); }
  return c;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);vec3 c;
  if(uv.y<HZ)c=skyC(uv,P,asp);
  else{float d=uv.y-HZ,k=d/(1.-HZ);float pz=.04/(d+.04);            /* the lake: perspective, so the swells are fine far off and broad close by */
    float w1=sin(P.x*7.*pz+uv.y*0.+t*.9+sin(uv.y*40.)*1.)*.5,w2=vn(vec2(P.x*16.*pz,(1./(d+.02))*.9-t*.35));   /* gentle swells travelling toward us, broken by small ripples */
    float sl=(w2-.5)*(.012+.05*k)+w1*.004*(.3+k);
    vec2 mu=vec2(uv.x+sl*.35,HZ-d-.002+sl);
    vec3 rf=skyC(mu,vec2(mu.x*asp,mu.y),asp);                       // the live sky mirrored, clouds drifting in it too
    float fres=mix(.92,.3,smoothstep(0.,.3,d));                     // a bright mirror toward the far shore, clear water toward us
    vec3 deep=mix(vec3(.2,.56,.66),vec3(.07,.36,.47),smoothstep(0.,1.,k));
    c=mix(deep,rf*vec3(.9,.96,1.),fres);
    c+=vec3(.9,1.,1.)*smoothstep(.62,.95,w2)*.06*(.4+k);             // the lit faces of the ripples
    c*=1.-smoothstep(.55,.05,w2)*.06*(.4+k);                        // and their shaded backs
    { vec2 cq=vec2(P.x*9.,uv.y*30./(.3+k))+vec2(t*.15,-t*.1);float cs=0.;for(int i=0;i<2;i++){vec2 wq=vec2(vn(cq+float(i)*5.3+t*.2),vn(cq*1.3-float(i)*2.1-t*.17));cs+=pow(1.-abs(vn(cq+wq*2.)*2.-1.),8.);cq*=1.8;}   /* soft dappled light playing through the shallows near us */
      c+=vec3(.75,.95,.95)*cs*.05*smoothstep(.2,.9,k); }
    float sx=sp.x*asp,gl=pow(vn(vec2(P.x*95.,uv.y*620./(.3+k))+vec2(t*.9,0.)),16.)*exp(-pow((P.x-sx)/(.025+.12*d),2.))*exp(-d*5.);
    c+=vec3(1.,.97,.86)*gl*1.6;                                      // the glitter path under the sun
    c=mix(c,vec3(.84,.92,.99),exp(-d/.004)*.45);}                     // the bright seam where the water meets the far shore
  gl_FragColor=vec4(c+dith(),1.);}

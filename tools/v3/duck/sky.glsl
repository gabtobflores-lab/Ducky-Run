/* 1.2 Ducks: a clear spring day on a calm lake. Wind's rich, clear blue overhead paling toward the horizon, the sun high on the right, the game's
   own soft white clouds drifting across; below the far shore the lake mirrors that same live sky (so its clouds drift in the water too), broken by
   slow ripples, deepening to blue-green toward us as the water stops reflecting, long soft streaks of light and shade, and a glitter path under the
   sun. The far shore is the scenery layer (bk); the ducks are the overlay's */
uniform vec2 sp,ev;uniform float bk;
const float HZ=.6;
vec3 skyC(vec2 uv,vec2 P,float asp){
  vec3 c=mix(vec3(.30,.6,.89),vec3(.44,.71,.93),smoothstep(0.,.3,uv.y));   /* the icon's clear spring sky: a rich, even blue, paling to a soft white-blue at the horizon */
  c=mix(c,vec3(.66,.84,.96),smoothstep(.28,.5,uv.y));c=mix(c,vec3(.88,.95,.99),smoothstep(.5,HZ,uv.y));
  vec2 S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  c+=vec3(1.,.97,.88)*(exp(-r*6.)*.1+exp(-r*20.)*.25)+vec3(1.)*exp(-r*80.)*.5;   // the sun's glow, small: the sky stays a clean flat blue
  for(int i=0;i<0;i++){float fi=float(i);vec4 k=skyCloud(P,1.1+fi*.8,.45+fi*.4,fi*3.7+2.,.3+fi*.05,.13);   /* clouds as in the wind, the storm and the spring skies */
    float band=smoothstep(.0,.1,uv.y)*(1.-smoothstep(.42+fi*.03,.58,uv.y));
    vec3 cc=mix(vec3(.7,.79,.93),vec3(1.,.995,.98),k.x)+vec3(1.,.95,.85)*exp(-r*3.)*.2*k.x;
    c=mix(c,cc,k.y*band*(.55+fi*.2));}
  /* anime cumulus, as the ducks are drawn: clean round billows with crisp edges and flat tones (white crowns lit from the sun's side, a cool blue-grey body,
     a deeper shade beneath), tall towers rising behind the hills and a few small puffs higher up, drifting very slowly */
  for(int k=0;k<5;k++){float fk=float(k);vec4 C=k==0?vec4(.12,.555,.16,.13):k==1?vec4(.5,.565,.2,.1):k==2?vec4(.86,.55,.15,.14):k==3?vec4(.3,.24,.06,.035):vec4(.74,.17,.05,.03);   // x (of the width), base, half width, height
    float cx=(C.x+t*.0012*(1.+fk*.3))*asp,bx=mod(P.x-cx+asp*.6,asp*1.2)-asp*.6;if(abs(bx)>C.z*asp*1.9)continue;
    float dm=9.,dw=9.;vec2 nb=vec2(0.);
    for(int j=0;j<9;j++){float fj=float(j);float g=fj/8.,ox=(g-.5)*1.7*C.z*asp,env=1.-pow(abs(g-.5)*2.,1.4)*.65,r=C.w*(.45+.35*hs(vec2(fj,fk+3.)))*env;
      vec2 c0=vec2(ox,C.y-r*.7-C.w*.55*env*hs(vec2(fj,fk+5.)));vec2 q=vec2(bx,uv.y)-c0;float d=length(q)-r;if(d<dm){dm=d;nb=q/r;}dw=min(dw,length(q-vec2(-.07*r,-.24*r))-.84*r);}   /* each billow's lit crown: the same ball, smaller and raised (as the icon paints it) */
    float m=smoothstep(.0015,-.0015,dm)*(1.-smoothstep(C.y-.004,C.y+.006,uv.y));if(m<=0.)continue;
    float lit=dot(normalize(vec3(nb,sqrt(max(0.,1.-dot(nb,nb))))),normalize(vec3(.55,-.75,.4)));float vg=smoothstep(C.y,C.y-C.w*.9,uv.y);
    vec3 cc=mix(vec3(.77,.84,.93),vec3(1.),smoothstep(.0012,-.0012,dw)*smoothstep(C.y-.006,C.y-.03,uv.y));   // two flat tones, as the icon's clouds: white crowns over one soft blue shade, a clean curved edge between
    cc=mix(cc,vec3(.75,.85,.96),smoothstep(.0,-.15,P.y-HZ+.02)*0.+.06);
    c=mix(c,cc,m);}
  return c;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);vec3 c;
  if(uv.y<HZ)c=skyC(uv,P,asp);
  else{float d=uv.y-HZ,k=d/(1.-HZ),iz=1./(d+.012),ff=smoothstep(.0,.12,k);   /* the lake, laid out in perspective on its own plane: G runs across it and away from us */
    vec2 G=vec2((P.x-.5*asp)*iz*.9,iz*.55);
    float sw=vn(G*vec2(.5,.8)+vec2(t*.04,t*.3))*.62+vn(G*vec2(1.3,2.1)+vec2(-t*.07,t*.5))*.38;   // the swell: long, low waves rolling in, broken by smaller ones
    float sl=(sw-.5)*(.004+.03*k);
    vec2 mu=vec2(uv.x+sl*.3,HZ-d-.0015+sl*.6);
    vec3 rf=skyC(mu,vec2(mu.x*asp,mu.y),asp);                       // the live sky mirrored, clouds drifting in it too
    vec3 deep=mix(mix(vec3(.5,.75,.9),vec3(.31,.61,.82),smoothstep(0.,.25,k)),vec3(.14,.37,.59),smoothstep(.25,1.,k));   // the icon's lake: light blue far off, deepening to a strong blue toward us
    float aa=.012+.03*(1.-ff);
    c=mix(deep,deep*vec3(.86,.9,.95),smoothstep(.37,.37-aa,sw)*.75*ff);              // painted as flat cel tones: the shaded backs of the swells one step deeper,
    c=mix(c,mix(deep,vec3(.78,.92,1.),.2),smoothstep(.63,.63+aa,sw)*.8*ff);          // their lit faces one step lighter
    float fres=.62*(1.-smoothstep(0.,.17,d));                        // near the far shore the water is a mirror; the swells break it into flat bands as it comes toward us
    c=mix(c,rf*vec3(.9,.96,1.),fres*mix(.5,1.,smoothstep(.44,.47,sw+.25*(1.-smoothstep(0.,.05,d)))));
    { float row=floor(uv.y*260./(.25+k));float fy=fract(uv.y*260./(.25+k));float h=hs(vec2(row,3.)),L=(.04+.14*hs(vec2(row,5.)))*(1.3-k),x0=fract(h+t*.004*(1.+hs(vec2(row,7.))))*asp*1.3-.15;   /* flat white streaks of light lying on the water, as the icon draws them */
      float sx=(P.x-x0)/L;c=mix(c,vec3(1.),smoothstep(.0,.05,sx)*smoothstep(1.,.95,sx)*smoothstep(.5,.2,abs(fy-.5))*step(.55,hs(vec2(row,9.)))*(.25+.35*(1.-k))); }
    { vec2 cq=vec2(P.x*9.,uv.y*30./(.3+k))+vec2(t*.15,-t*.1);float cs=0.;for(int i=0;i<2;i++){vec2 wq=vec2(vn(cq+float(i)*5.3+t*.2),vn(cq*1.3-float(i)*2.1-t*.17));cs+=pow(1.-abs(vn(cq+wq*2.)*2.-1.),8.);cq*=1.8;}   /* soft dappled light playing through the shallows near us */
      c+=vec3(.75,.95,.95)*cs*.045*smoothstep(.2,.9,k); }
    float sx=sp.x*asp,col=exp(-pow((P.x-sx)/(.03+.16*d),2.));
    float gl=pow(vn(vec2(P.x*95.,uv.y*620./(.3+k))+vec2(t*.9,0.)),16.)*col*exp(-d*4.);
    c+=vec3(1.,.97,.86)*gl*1.4;                                      // the glitter path under the sun
    { vec2 cg=G*vec2(11.,16.),id=floor(cg);float h1=hs(id),h2=hs(id+7.3),h3=hs(id+3.1);   /* sparkles: crisp four-point glints winking on the wavelets, thick in the sun's path, a few scattered over the rest */
      float dens=.05+.6*col*exp(-d*2.5);
      if(h1<dens){vec2 cz=(id+.25+.5*vec2(h2,h3))/vec2(11.,16.);float izc=cz.y/.55,cx=cz.x/(.9*izc)+.5*asp,cd=1./izc-.012;
        vec2 q=(vec2(P.x,d)-vec2(cx,cd))/(.0016+.0055*k);float tw=pow(max(0.,sin(t*(1.6+2.4*h2)+h3*40.)),10.);
        float st=exp(-dot(q,q)*5.)+exp(-abs(q.y)*9.-abs(q.x)*1.7)+.6*exp(-abs(q.x)*9.-abs(q.y)*2.2);
        c=mix(c,vec3(1.,.99,.94),clamp(st*tw,0.,1.)*(.55+.45*col)); } }
    c=mix(c,vec3(.84,.92,.99),exp(-d/.004)*.45);}                     // the bright seam where the water meets the far shore
  gl_FragColor=vec4(c+dith(),1.);}

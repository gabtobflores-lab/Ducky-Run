/* 1.2 Ducks: a clear spring day on a calm lake, painted as an anime background. A rich, clear blue overhead paling toward the horizon, the sun high on the
   right; cel cumulus in three depths (tall towers behind the hills, a smaller row in front of them, thin streaks low on the horizon) drifting slowly; below
   the far shore the lake mirrors that same live sky, broken by the swell, its blue laid in flat bands from pale far off to deep near us, cat's-paws of
   breeze darkening patches as they cross, flat streaks of light, and drifting glints in the sun's path. The far shore is the scenery layer (bk); the ducks,
   their wakes and the shore's reflection are the overlay's */
uniform vec2 sp,ev;uniform float bk,ak;uniform sampler2D art;   /* art: the clouds, painted once (clouds.py); ak: how far they are there */
const float HZ=.6;
/* one of the painted cumulus: where it is now (of the width), its level base, half its width, its place in the atlas. They drift, each at its own pace, and
   come round again. (Always looked up, even far from it: the phone picks the right size of the picture from its neighbours.) */
vec3 puff(vec3 c,vec2 P,float asp,float fk,vec3 w,vec4 b,float far){float wd=w.z*mix(asp,.46,.5),s=b.z/(2.*wd),bx=mod(P.x-(w.x+t*.0011*(1.+fk*.25))*asp+asp*.6,asp*1.2)-asp*.6;
  vec2 a=vec2(bx*s+b.z*.5,(P.y-w.y)*s+b.w*.93),k=step(vec2(0.),a)*step(a,b.zw);vec4 m=texture2D(art,(b.xy+clamp(a,vec2(2.),b.zw-2.))/1024.);
  return mix(c,mix(m.rgb,vec3(.8,.89,.98),far),m.a*k.x*k.y*ak);}
vec3 skyC(vec2 uv,vec2 P,float asp){
  vec3 c=mix(vec3(.22,.5,.86),vec3(.36,.64,.93),smoothstep(0.,.3,uv.y));   /* a deep, clean anime blue overhead, paling to a soft white-blue at the horizon */
  c=mix(c,vec3(.62,.82,.97),smoothstep(.26,.5,uv.y));c=mix(c,vec3(.88,.95,.99),smoothstep(.5,HZ,uv.y));
  vec2 S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  c=mix(c,vec3(1.,.985,.93),min(1.,exp(-r*6.)*.13+exp(-r*18.)*.34+exp(-r*60.)*.8));   // the sun's glow, small: the sky stays a clean flat blue
  float px=1.4/res.y;
  { float y0=.575;for(int i=0;i<3;i++){float fi=float(i),yc=y0-fi*.0075-.002*fi*fi,x=P.x+t*.0006*(1.+fi*.5);   /* far streaks low on the horizon, edges level with it */
      float th=.0028*(1.-fi*.18)*smoothstep(.25,.6,vn(vec2(x*(3.+fi),fi*7.)))*(.6+.4*vn(vec2(x*11.,fi)));float dy=uv.y-yc;
      float m=smoothstep(th+px,th-px,abs(dy+th*.3)-th*.0);if(m>0.)c=mix(c,mix(vec3(.84,.9,.98),vec3(.98,.98,1.),smoothstep(th*.4,-th,dy)),m*.85);} }
  /* two small high puffs; three tall towers behind the hills, a lower row in front of them (the two never meet: only one of them is looked up) */
  if(uv.y<.262){c=puff(c,P,asp,6.,vec3(.30,.25,.085),vec4(512.,592.,256.,176.),.03);c=puff(c,P,asp,7.,vec3(.69,.19,.066),vec4(768.,592.,256.,176.),.03);}
  else{c=puff(c,P,asp,0.,vec3(.08,.575,.31),vec4(0.,0.,512.,448.),0.);c=puff(c,P,asp,1.,vec3(.53,.565,.25),vec4(512.,0.,512.,336.),0.);c=puff(c,P,asp,2.,vec3(.90,.575,.32),vec4(0.,448.,512.,448.),0.);
    c=puff(c,P,asp,3.,vec3(.34,.548,.14),vec4(512.,768.,512.,208.),.1);c=puff(c,P,asp,4.,vec3(.70,.552,.13),vec4(512.,336.,512.,256.),.1);}
  return c;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);vec3 c;
  if(uv.y<HZ)c=skyC(uv,P,asp);
  else{float d=uv.y-HZ,k=d/(1.-HZ),iz=1./(d+.012),ff=smoothstep(.0,.12,k);   /* the lake, laid out in perspective on its own plane: G runs across it and away from us */
    vec2 G=vec2((P.x-.5*asp)*iz*.9,iz*.55);
    float sw=vn(G*vec2(.5,.8)+vec2(t*.04,t*.3))*.62+vn(G*vec2(1.3,2.1)+vec2(-t*.07,t*.5))*.38;   // the swell: long, low waves rolling in, broken by smaller ones
    float sl=(sw-.5)*(.004+.03*k);
    float cp=smoothstep(.5,.64,vn(G*vec2(.16,.3)+vec2(-t*.09,t*.03))*.75+vn(G*vec2(.5,.9)+vec2(-t*.16,0.))*.25)*smoothstep(.0,.06,d);   /* cat's-paws: patches where a breath of breeze ruffles the water, drifting across */
    float kb=k+(.006*sin(P.x*26.+t*.5)+.004*sin(P.x*67.-t*.8))*(.4+k);   /* the lake's blue in flat bands, pale far off to deep near us, their edges wavering gently */
    float e=.004+.01*k;
    vec3 deep=mix(vec3(.56,.79,.93),vec3(.41,.69,.88),smoothstep(.1-e,.1+e,kb));deep=mix(deep,vec3(.29,.58,.82),smoothstep(.3-e,.3+e,kb));
    deep=mix(deep,vec3(.2,.47,.73),smoothstep(.55-e,.55+e,kb));deep=mix(deep,vec3(.15,.39,.65),smoothstep(.82-e,.82+e,kb));
    float aa=.012+.03*(1.-ff);
    c=mix(deep,deep*vec3(.88,.92,.96),smoothstep(.37,.37-aa,sw)*.55*ff);             // painted as flat cel tones: the shaded backs of the swells one step deeper,
    c=mix(c,mix(deep,vec3(.78,.92,1.),.18),smoothstep(.63,.63+aa,sw)*.6*ff);          // their lit faces one step lighter
    float fres=.62*(1.-smoothstep(0.,.17,d))*(1.-.75*cp);                           // near the far shore the water is a mirror (less so where the breeze ruffles it); the swells break it into flat bands
    if(fres>.001){vec2 mu=vec2(uv.x+sl*.3+.0015*sin(uv.y*900.-t*1.3)*smoothstep(.0,.03,d),HZ-d-.0015+sl*.6);   // the live sky mirrored, clouds drifting in it too, wobbling a little
      vec3 rf=skyC(mu,vec2(mu.x*asp,mu.y),asp);c=mix(c,rf*vec3(.9,.96,1.),fres*mix(.5,1.,smoothstep(.44,.47,sw+.25*(1.-smoothstep(0.,.05,d)))));}
    c=mix(c,c*vec3(.84,.9,.96)+vec3(.0,.01,.02),cp*.6);                               // the ruffled patch a shade deeper,
    { vec2 rq=vec2(G.x*7.,G.y*22.)+vec2(-t*.5,0.);float rr=step(.78,vn(rq))*step(.5,vn(rq*vec2(.3,1.)+3.));c=mix(c,vec3(.82,.93,1.),rr*cp*.35*(.3+.7*k)); }   // shimmering with fine ripples
    { float row=floor(uv.y*260./(.25+k));float fy=fract(uv.y*260./(.25+k));float h=hs(vec2(row,3.)),L=(.04+.14*hs(vec2(row,5.)))*(1.3-k),x0=fract(h+t*.004*(1.+hs(vec2(row,7.))))*asp*1.3-.15;   /* flat white streaks of light lying on the water */
      float sx=(P.x-x0)/L;c=mix(c,vec3(1.),smoothstep(.0,.05,sx)*smoothstep(1.,.95,sx)*smoothstep(.5,.2,abs(fy-.5))*step(.55,hs(vec2(row,9.)))*(.22+.3*(1.-k))*(1.-.6*cp)); }
    { vec2 cq=vec2(P.x*9.,uv.y*30./(.3+k))+vec2(t*.15,-t*.1);float cs=0.;for(int i=0;i<2;i++){vec2 wq=vec2(vn(cq+float(i)*5.3+t*.2),vn(cq*1.3-float(i)*2.1-t*.17));cs+=pow(1.-abs(vn(cq+wq*2.)*2.-1.),8.);cq*=1.8;}   /* soft dappled light playing through the shallows near us */
      c+=vec3(.75,.95,.95)*cs*.03*smoothstep(.3,.95,k); }
    float sx=sp.x*asp,col=exp(-pow((P.x-sx)/(.03+.16*d),2.));
    float gl=pow(vn(vec2(P.x*95.+t*.4,uv.y*620./(.3+k))+vec2(t*.9,0.)),16.)*col*exp(-d*4.);
    c+=vec3(1.,.97,.86)*gl*1.4;                                      // the glitter path under the sun
    { vec2 cg=G*vec2(11.,16.)+vec2(t*.12,0.),id=floor(cg);float h1=hs(id),h2=hs(id+7.3),h3=hs(id+3.1);   /* sparkles: crisp four-point glints winking on the wavelets as they drift, thick in the sun's path, a few scattered over the rest */
      float dens=.05+.6*col*exp(-d*2.5);
      if(h1<dens){vec2 cz=(id+.25+.5*vec2(h2,h3)-vec2(t*.12,0.))/vec2(11.,16.);float izc=cz.y/.55,cx=cz.x/(.9*izc)+.5*asp,cd=1./izc-.012;
        vec2 q=(vec2(P.x,d)-vec2(cx,cd))/(.0016+.0055*k);float tw=pow(max(0.,sin(t*(1.6+2.4*h2)+h3*40.)),10.);
        float st=exp(-dot(q,q)*5.)+exp(-abs(q.y)*9.-abs(q.x)*1.7)+.6*exp(-abs(q.x)*9.-abs(q.y)*2.2);
        c=mix(c,vec3(1.,.99,.94),clamp(st*tw,0.,1.)*(.55+.45*col)); } }
    c=mix(c,vec3(.84,.92,.99),exp(-d/.004)*.45);}                     // the bright seam where the water meets the far shore
  gl_FragColor=vec4(c+dith(),1.);}

/* 1.2 Ducks: a clear spring day on a calm lake, painted as an anime background. A rich, clear blue overhead paling toward the horizon, the sun high on the
   right; cel cumulus in three depths (tall towers behind the hills, a smaller row in front of them, thin streaks low on the horizon) drifting slowly; below
   the far shore the lake mirrors that same live sky, broken by the swell, its blue laid in flat bands from pale far off to deep near us, cat's-paws of
   breeze darkening patches as they cross, flat streaks of light, and drifting glints in the sun's path. The far shore is the scenery layer (bk); the ducks,
   their wakes and the shore's reflection are the overlay's */
uniform vec2 sp,ev;uniform float bk;
const float HZ=.6;
/* one cumulus, as the Clip Studio lecture and Shinkai paint it: round lobes heaped on a dome (small ones along the outline, larger ones inside, the body
   behind), blended smoothly into one cauliflower form with a flat, level base. Lit in two flat tones with a clean hard edge between them: a point is in
   the light when a step toward the sun takes it out of the cloud, so the light lies in a band along the sunward outline and the shade's edge follows
   every lobe in crisp arcs; a warm white in the light, one light
   lavender-blue in shade, attached under the lumps that cast it, a pale bounce of sky light along the shaded outline, a slightly deeper base. rgb, alpha */
vec4 cumulus(vec2 q,float W,float Hh,float sd,float px,float far){
  float R=mix(Hh,W,.4);if(abs(q.x)>W*.9+R*.3||q.y>.004||q.y<-Hh*1.35-R*.25)return vec4(0.);
  float K=1./(R*.03),sw=0.,sl=0.,cr=0.;vec2 Ld=vec2(.5,-.86);
  for(int j=0;j<25;j++){float fj=float(j),h1=hs(vec2(fj,sd)),h2=hs(vec2(fj,sd+5.));vec2 c0;float r;
    if(j<16){float th=3.1416*(fj+.3+.4*h2)/16.,sn=sin(th);r=R*(.11+.09*h1)*(.7+.3*sn);c0=vec2(-cos(th)*W*.84,-sn*Hh*(1.05+.15*h1));}        /* small lobes round the outline */
    else if(j<22){float th=3.1416*(fj-16.+.5+.3*h2)/6.,sn=sin(th);r=R*(.23+.1*h1);c0=vec2(-cos(th)*W*.52,-sn*Hh*.68-Hh*.06);}           /* larger ones inside */
    else{float g=fj-23.;r=R*(.4-.06*abs(g));c0=vec2(g*W*.5,-r*.5);}                                                                        /* the body */
    vec2 dq=q-c0;sw+=exp(-(length(dq)-r)*K);if(j<16&&c0.x<W*.25&&h2>.3)cr=max(cr,smoothstep(px,-px,length(dq)-r)*smoothstep(-px,px,length(dq-Ld*r*.24)-r*.9)*smoothstep(-Hh*1.25,-Hh*.6,c0.y));   /* the shaded underside of some lumps on the shadow side: a thin crescent under each */
    vec2 dl2=dq+Ld*R*(1.35-.65*smoothstep(-Hh,0.,q.y));sl+=exp(-(length(dl2)-r)*K*.7);}
  { vec2 eq=(q-vec2(0.,-Hh*.4))/vec2(W*.68,Hh*.6);float de=(length(eq)-1.)*min(W*.68,Hh*.6);sw+=exp(-de*K);vec2 el=(q+Ld*R*.6-vec2(0.,-Hh*.3))/vec2(W*.5,Hh*.38);sl+=exp(-(length(el)-1.)*min(W*.5,Hh*.38)*K*.7); }   /* its core, filled */
  float d=max(-log(max(sw,1e-30))/K,q.y),dl=-log(max(sl,1e-30))/(K*.7);
  float a=smoothstep(px,-px,d)*smoothstep(.0,-.003-Hh*.03,q.y);                     /* hard top, a softer bottom */
  if(a<=0.)return vec4(0.);
  float lit=smoothstep(-px,px,dl)*(1.-cr);                                                  /* the sunlit caps: one clean, lumpy edge */
  vec3 c=mix(mix(vec3(.88,.9,.98),vec3(.8,.83,.95),smoothstep(-Hh*.9,-Hh*.1,q.y)),mix(vec3(1.,.997,.99),vec3(1.,.965,.89),smoothstep(-Hh*.75,-Hh*1.25,q.y)*.55),lit);   // mostly bright white, warm cream on the sunlit tops; the shade a light lavender-blue
  c=mix(c,vec3(.93,.95,1.),smoothstep(-px*6.,-px*1.5,d)*(1.-lit)*.5);               /* sky light along the shaded outline */
  c=mix(c,vec3(.74,.77,.91),smoothstep(-Hh*.15,0.,q.y)*(1.-lit)*.5);                 /* its base a shade deeper */
  c=mix(c,vec3(.8,.89,.98),far);
  return vec4(c,a);}
vec3 skyC(vec2 uv,vec2 P,float asp){
  vec3 c=mix(vec3(.22,.5,.86),vec3(.36,.64,.93),smoothstep(0.,.3,uv.y));   /* a deep, clean anime blue overhead, paling to a soft white-blue at the horizon */
  c=mix(c,vec3(.62,.82,.97),smoothstep(.26,.5,uv.y));c=mix(c,vec3(.88,.95,.99),smoothstep(.5,HZ,uv.y));
  vec2 S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  c+=vec3(1.,.97,.88)*(exp(-r*6.)*.1+exp(-r*20.)*.25)+vec3(1.)*exp(-r*80.)*.5;   // the sun's glow, small: the sky stays a clean flat blue
  float px=1.4/res.y;
  { float y0=.575;for(int i=0;i<3;i++){float fi=float(i),yc=y0-fi*.0075-.002*fi*fi,x=P.x+t*.0006*(1.+fi*.5);   /* far streaks low on the horizon, edges level with it */
      float th=.0028*(1.-fi*.18)*smoothstep(.25,.6,vn(vec2(x*(3.+fi),fi*7.)))*(.6+.4*vn(vec2(x*11.,fi)));float dy=uv.y-yc;
      float m=smoothstep(th+px,th-px,abs(dy+th*.3)-th*.0);if(m>0.)c=mix(c,mix(vec3(.84,.9,.98),vec3(.98,.98,1.),smoothstep(th*.4,-th,dy)),m*.85);} }
  for(int k=0;k<8;k++){float fk=float(k);   // x (of the width), base, half width, height: three tall towers behind the hills, a lower row, two small high puffs
    vec4 Cl=k==0?vec4(.1,.56,.17,.125):k==1?vec4(.52,.565,.19,.09):k==2?vec4(.9,.555,.16,.135):k==3?vec4(.32,.535,.07,.04):k==4?vec4(.7,.54,.06,.035):k==5?vec4(-.1,.53,.08,.05):k==6?vec4(.3,.25,.055,.03):vec4(.7,.18,.045,.025);
    float far=k<3?.0:k<6?.1:.04;
    float cx=(Cl.x+t*.0011*(1.+fk*.25))*asp,bx=mod(P.x-cx+asp*.6,asp*1.2)-asp*.6;
    vec4 cc=cumulus(vec2(bx,uv.y-Cl.y),Cl.z*asp,Cl.w,fk*3.7+1.,px,far);
    c=mix(c,cc.rgb,cc.a);}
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

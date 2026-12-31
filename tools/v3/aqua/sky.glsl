/* 1.9 Aqua: a warm, clear sea seen from under water, in the bright, glassy look of the 2000s. Above, the surface: straight up the sky shows through it
   (light bends on its way in, so the whole sky fits into one round window), further out it mirrors the water below. Sunbeams, a bed of sea grass with
   coral, and one great bubble that carries a little green island with a turning wind turbine.
   art: the picture atlas (the sea bed and how far away it is, the island, tools/v3/aqua/bake); til: the water tile (tile.js) */
uniform vec2 sp,ev;uniform float bk,ar;uniform sampler2D art,til,rys;uniform vec4 bub,trb; /* bub: the great bubble (x, y, radius, tilt); trb: the turbine's angle, sway, -, - */
#define PXB (1.1/(res.y*bub.z))
const vec4 RF=vec4(0.,0.,1.,.50078),DA=vec4(.4,.50543,.2,.10),IS=vec4(0.,.50389,.37647,.49612); /* where the bed, its distance and the island lie in the atlas (x, y, width, height) */
const vec2 SU=vec2(-.104,.388); /* the sun on the screen */
const float HS=2.2;const vec3 SO=vec3(-.190,.640,.744),LI=vec3(.1425,-.8182,-.5581);   /* the surface above the eye; the sun over the water, and the way its light runs under it */
vec3 ray(vec2 p){vec3 d=normalize(vec3(p,.62));return vec3(d.x,d.y*.9063+d.z*.4226,-d.y*.4226+d.z*.9063);}
vec3 sky(vec3 d){float y=max(d.y,.02);vec3 c=mix(vec3(.44,.80,1.),vec3(.07,.44,.93),pow(y,.60));vec2 q=d.xz/(y+.22)*.34+vec2(.30,.12)+t*.0014;
  float n=texture2D(til,q).a+.30*(texture2D(til,q*3.1+.3).a-.5),m=texture2D(til,q+SO.xz*.045).a,a=smoothstep(.52,.68,n);
  c=mix(c,mix(vec3(.74,.86,.97),vec3(1.05),clamp(.62+(n-m)*3.2,0.,1.)),a);float s=max(dot(d,SO),0.);return c+vec3(1.,.96,.84)*(pow(s,1800.)*26.+pow(s,220.)*.9+pow(s,18.)*.10);}
vec3 body(vec3 d){vec3 c=mix(vec3(.010,.360,.720),vec3(.060,.640,.930),smoothstep(-.05,.62,d.y));c=mix(c,vec3(.030,.520,.700),smoothstep(.10,-.28,d.y));float s=max(-dot(d,LI),0.);return c+vec3(.20,.36,.30)*pow(s,5.)+vec3(.35,.42,.36)*pow(s,26.);} /* the open water: brightest toward the sun */
vec3 net(vec2 p){vec2 a=p*.150+vec2(t*.011,-t*.008),b=mat2(.81,-.59,.59,.81)*p*.122+vec2(-t*.009,t*.012)+.37;float e=.004;vec3 A=vec3(texture2D(til,a-e).b,texture2D(til,a).b,texture2D(til,a+e).b),B=vec3(texture2D(til,b-e).b,texture2D(til,b).b,texture2D(til,b+e).b);A=min(A*A,B*B)*5.;return A+A*A*.30;} /* two nets of light drifting through each other; its edges break into colour */
float beams(vec2 p){vec2 v=p-SU;float r=length(v),q=v.x/(abs(v.x)+abs(v.y));q=v.y>0.?sign(v.x)*2.-q:q;return texture2D(rys,vec2(q*.25+.5,.5)).r*smoothstep(.02,.30,r)*exp(-r*1.45);} /* sunbeams: they run side by side through the water, so on the screen they spread from the sun */
vec3 sea(vec3 d){vec3 c=body(d);float hz=smoothstep(.012,.10,d.y);
  if(d.y>.012){float s=HS/d.y;vec2 q=d.xz*s;vec2 g=(texture2D(til,q*.110+vec2(t*.012,-t*.008)).rg-.498)*.80+(texture2D(til,mat2(.8,.6,-.6,.8)*q*.29+vec2(-t*.018,t*.024)).rg-.498)*.66+(texture2D(til,mat2(.6,-.8,.8,.6)*q*.71+vec2(t*.041,t*.034)).rg-.498)*.44;g*=exp(-s*.045);
    vec3 n=normalize(vec3(-g.x,1.,-g.y));float ci=dot(d,n),k=1.-1.777*(1.-ci*ci);vec3 r=reflect(d,n),up=body(r)*.82+vec3(.10,.24,.20)*smoothstep(-.2,-.9,r.y),o=up;
    {float ct=sqrt(max(k,0.)),rs=(1.333*ci-ct)/(1.333*ci+ct),rp=(ci-1.333*ct)/(ci+1.333*ct),F=.5*(rs*rs+rp*rp);o=mix(sky(normalize(1.333*d+(ct-1.333*ci)*n))*1.15,up,F);}
    vec3 tr=exp(-s*vec3(.085,.022,.014)),w=mix(c,o,exp(-max(s-2.2,0.)*.115))*mix(vec3(1.),tr,.9)+c*(1.-tr)*.55;c=mix(c,w,hz);}return c;}
vec3 film(vec3 c){c=max(c,0.);c=c/(1.+max(c-.75,0.)*.55);float l=dot(c,vec3(.2126,.7152,.0722));c=clamp(mix(vec3(l),c,1.12),0.,1.);return mix(c,c*c*(3.-2.*c),.18);}
/* the sea bed: painted once, but the light on it moves, the grass sways, and its near parts slide past its far ones */
vec4 reef(vec2 p,vec3 d,out float far){far=14.;vec2 v=vec2(p.x+.5,(p.y+.5)/.38);if(v.y>.985||v.x<.002||v.x>.998)return vec4(0.);v.y=max(v.y,.003);
  float n0=texture2D(art,vec2(DA.x+v.x*DA.z,DA.y+(1.-v.y)*DA.w)).r;v.x+=cam.x*.010*(n0-.25);v+=vec2(.0011,.0014)*sin(t*vec2(1.1,.9)+v.x*vec2(38.,61.)+v.y*vec2(21.,9.))*smoothstep(.05,.5,n0);v=clamp(v,vec2(.002,.003),vec2(.998,.997));
  vec4 o=texture2D(art,vec2(RF.x+v.x*RF.z,RF.y+(1.-v.y)*RF.w));if(o.a<.004)return vec4(0.);
  float s=1./(.04+.21*texture2D(art,vec2(DA.x+v.x*DA.z,DA.y+(1.-v.y)*DA.w)).r);far=s;vec3 P=d*s;vec3 w=net(P.xz+LI.xz/LI.y*(HS-P.y))*exp(-s*.050);
  float lu=dot(o.rgb,vec3(.3,.6,.1));o.rgb*=mix(vec3(.74,.82,.88),(vec3(.64,.69,.72)+vec3(.70,.66,.54)*w)*mix(vec3(1.),vec3(.80,.75,.71)*(.82+.40*w),smoothstep(.55,.80,lu)),smoothstep(.05,.50,lu));return o;}
float blade(vec2 q,float a){vec2 u=vec2(cos(a),sin(a));float x=dot(q,u),y=q.x*u.y-q.y*u.x;const float L=.255;float k=clamp(x/L,0.,1.),w=mix(.0165,.0040,k)*smoothstep(-.02,.045,x);return smoothstep(PXB,-PXB,abs(y-.004*k)-w)*step(0.,x)*step(x,L);}
vec3 orb(vec3 c,vec2 q,float r2){float r=sqrt(r2),z=sqrt(max(1.-r2,0.));c=c*(1.-.10*r2)+vec3(.020,.050,.060);
  vec2 k=q*(.985+.03*r2);float ca=cos(bub.w),sa=sin(bub.w);k=vec2(ca*k.x+sa*k.y,-sa*k.x+ca*k.y);vec2 u=vec2(k.x*.5+.5,.5-k.y*.5);
  vec4 o=texture2D(art,vec2(IS.x+u.x*IS.z,IS.y+u.y*IS.w));vec3 dn=texture2D(til,q*.16+vec2(t*.010,-t*.012)).bbb;o.rgb*=.90+.55*dn*dn;c=c*(1.-o.a)+o.rgb;
  vec2 h=k-vec2(.2348,.5605);float a=trb.x,bl=max(max(blade(h,a),blade(h,a+2.0944)),blade(h,a+4.18879));c=mix(c,vec3(.95,.98,1.)*(.86+.14*h.y/.25),bl);c=mix(c,vec3(.92,.94,.98),smoothstep(.0205+PXB,.0205-PXB,length(h)));
  float f=pow(1.-z,2.6),up=smoothstep(-.35,1.,dot(q,vec2(-.447,.894))),dw=smoothstep(.35,1.,dot(q,vec2(.447,-.894)));   /* the glass: its rim, a breath of colour, the bright window of the surface mirrored in it */
  c+=vec3(.62,.90,1.)*f*(.22+.95*up+.55*dw)*.85;vec3 ir=.5+.5*cos(6.2832*(vec3(0.,.33,.67)+r2*1.7+.35*atan(q.y,q.x)+t*.03));c+=(ir-.35)*smoothstep(.62,.98,r)*.20*(.4+.6*up);
  vec2 w=q-vec2(-.40,.55);w=mat2(.80,.60,-.60,.80)*w;w.y+=.012*sin(w.x*9.+t*1.3);c+=vec3(1.)*smoothstep(1.,.55,length(w*vec2(2.35,4.6)))*(.55+.45*smoothstep(-.12,.16,w.y))*.62;
  vec2 g=q-vec2(.50,-.62);g=mat2(.78,.62,-.62,.78)*g;c+=vec3(.75,.95,1.)*smoothstep(1.,.1,length(g*vec2(2.8,7.)))*.34;c+=vec3(.8,.96,1.)*smoothstep(.955,.985,r)*(.20+.75*up+.45*dw);return c;}
vec3 ghost(vec2 p,vec2 S,float k,float r,vec3 c){float d=length(p-S*(1.-k))/r;return c*smoothstep(1.,.86,d)*(.35+.65*d*d);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp,.5-uv.y);p*=min(1.,.98/asp);p.x+=cam.x*.004;
  vec2 q=(p-bub.xy)/bub.z,pr=p;float r2=dot(q,q);if(r2<1.)pr=bub.xy+q*bub.z*(1.-.55*r2*r2*r2*smoothstep(1.,.90,r2));   /* seen through the bubble, the water behind it bends toward its rim */
  float far;vec4 o=reef(p,ray(p),far);vec3 c=vec3(0.);float b=beams(p);if(o.a<.996){c=film(sea(ray(pr)));c+=(1.-c)*vec3(.62,.93,1.)*b*.62;
    if(r2<1.){float e=PXB*1.4;c=mix(c,orb(c,q,r2),smoothstep(1.,1.-e*2.,sqrt(r2)));}}
  c=c*(1.-o.a)+o.rgb;c+=(1.-c)*vec3(.62,.93,1.)*b*.42*o.a;   /* the hills stand in front of it: it comes up from the valley behind them */
  vec2 S=SU;c+=ghost(p,S,.55,.020,vec3(.6,1.,.5)*.16)+ghost(p,S,.86,.046,vec3(.4,.9,1.)*.085)+ghost(p,S,1.28,.026,vec3(1.,.8,.5)*.12)+ghost(p,S,1.62,.085,vec3(.5,1.,.8)*.055);   /* the sun in the lens */
  gl_FragColor=vec4(clamp(c+dith(),0.,1.),1.);}

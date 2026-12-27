/* 1.9 Doomsday: a drowned avenue at sunset, long after the end. The street was modelled and lit once (tools/v3/doomsday/bake); what makes it a place is worked
   out live: smoke that rolls and climbs, fires that flicker behind the windows, haze drifting between the houses, sunbeams, and water that mirrors it all.
   art: the street above the water, the leaning tower, and what stands in front of it. prt: sky, distance, the fires' light, the reflections, the beams.
   dst: sixteen moments of a cloud of dust. til: Aqua's tile (slopes in red and green, soft noise in alpha). All light is kept as its square root */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D art,prt,til,dst;
uniform vec4 qk,tow,du,dsk; /* dsk: how far the day has gone (0: the sun over the water, 1: only the fires are left), how far the sun has sunk, how much the fires have grown. qk: how hard the ground shakes, the haze it raises, the fires' draught, how near the wall of dust has come (m). tow: the tower's turn, how far it has sunk, the turn of its broken top, 1 while it is there. du: the cloud's moment, half its width, its foot, its cover */
const vec4 SK=vec4(0.00320,0.00286,0.64000,0.44571),DP=vec4(0.64960,0.00286,0.32000,0.32500),FI=vec4(0.00320,0.45714,0.50000,0.50714),MI=vec4(0.50880,0.45714,0.50000,0.22857),MM=vec4(0.50880,0.81429,0.24960,0.11429),MF=vec4(0.50880,0.69143,0.24960,0.11429),SH=vec4(0.76480,0.69143,0.24000,0.27429);
const vec4 TW=vec4(0.75966,0.00141,0.23732,0.48803),TB=vec4(0.30240,0.22937,0.31440,0.43312),FM=vec4(0.75966,0.68873,0.23551,0.30986),FB=vec4(0.30400,0.12500,0.62400,0.55000);
const float HZ=-.10,FO=.75,PW=.78125,KC=.36,KF=1.6,CW=0.75483;const vec2 SU=vec2(.02226,-.04756),TP=vec2(-.110,-.139),AX=vec2(.4384,.8988);
vec3 pt(vec4 r,vec2 v){vec3 c=texture2D(prt,r.xy+clamp(v,vec2(.002),vec2(.998))*r.zw).rgb;return c*c;}
float nz(vec2 p){return texture2D(til,p).a;}
vec3 smoke(vec2 p){vec2 v=vec2(p.x/PW+.5,(.509375-p.y)/.609375);   /* the smoke: two copies drift the way it blows and take turns, so it climbs and boils without end */
  float up=smoothstep(.95,.25,v.y);vec2 f=vec2(.034+.020*up,-.052*(.35+.65*up))+(texture2D(til,v*vec2(1.6,1.2)+vec2(-t*.004,t*.006)).rg-.498)*.085*up;
  float a=fract(t*.055),b=fract(t*.055+.5);vec3 A=pt(SK,v-f*(a-.5)),B=pt(SK,v-f*(b-.5));return mix(A,B,abs(2.*a-1.))*1.6*mix(vec3(1.),mix(vec3(.66,.25,.22),vec3(.30,.20,.30),smoothstep(.0,.42,p.y)),dsk.x);}   /* the last light goes from gold to crimson, and night comes down from above */
vec3 sun(vec2 p){p.y+=dsk.y;float r=length(p-SU)/.0205,v=.55+.75*nz(vec2(p.x*1.4-t*.006,p.y*5.));   /* seen through smoke: whole, but dim enough to look at, redder toward the ground */
  return mix(vec3(1.,.46,.17),vec3(1.,.80,.50),smoothstep(-1.1,.8,(p.y-SU.y)/.0205))*smoothstep(1.05,.93,r)*2.5*v*(1.-.45*dsk.x)+mix(vec3(1.,.60,.28),vec3(1.,.30,.10),dsk.x)*(exp(-r*r*.10)*.42+exp(-r*.34)*.34+exp(-r*.10)*.10)*(1.-.62*dsk.x);}
vec3 haze(vec2 p){float c=dot(normalize(vec3(p.x,FO,p.y-HZ)),vec3(.0783,.9923,.0958));c=clamp(c,0.,1.);float c4=c*c*c*c,c16=c4*c4*c4*c4;return (vec3(.085,.080,.092)+vec3(.42,.175,.075)*c4*.80+vec3(1.,.50,.20)*c16*.80)*mix(vec3(1.),vec3(.50,.235,.19),dsk.x);}
float flick(vec2 v){vec2 k=v*vec2(23.,17.);return (.74+.16*sin(t*7.3+k.x*2.1+sin(t*2.7+k.y))+.12*sin(t*12.7+k.y*2.7+k.x)+.07*sin(t*23.+k.x*5.))*(1.+qk.z)*(1.+dsk.z);}
vec4 brick(vec2 q){q+=TP;vec2 u=(vec2(q.x/PW+.5,.5-q.y)-TB.xy)/TB.zw;if(u.x<0.||u.y<0.||u.x>1.||u.y>1.)return vec4(0.);vec4 o=texture2D(art,TW.xy+u*TW.zw);o.rgb*=o.rgb*KC;return o;}
vec2 turn(vec2 q,float a){float c=cos(a),s=sin(a);return vec2(c*q.x-s*q.y,s*q.x+c*q.y);}
float torn(vec2 q){float s=dot(q,vec2(AX.y,-AX.x))*62.;return .034*(hs(vec2(floor(s),3.))-.5)+.016*(hs(vec2(floor(s*2.7),7.))-.5);}   /* broken bay by bay */
vec4 tower(vec2 p){if(tow.w<.5)return vec4(0.);vec2 q=turn(p+vec2(0.,tow.y)-TP,tow.x);if(tow.z<=0.)return brick(q);   /* it leans, sinks into its own dust, and its top breaks away */
  const float LB=.235;vec2 u=turn(q-AX*LB,tow.z)+AX*LB;float j=torn(q);if(dot(u,AX)+torn(u)>LB){vec4 o=brick(u);if(o.a>.5)return o;}return dot(q,AX)+j<LB?brick(q):vec4(0.);}
float front(vec2 v){v=(v-FB.xy)/FB.zw;return v.x<0.||v.y<0.||v.x>1.||v.y>1.?1.:texture2D(art,FM.xy+v*FM.zw).r;}
vec4 cell(float k,vec2 u){return texture2D(dst,(vec2(mod(k,4.),floor(k*.25))+vec2(clamp(u.x,.004,.996),1.-clamp(u.y,.01,.99)))*.25);}
vec4 cloud(vec2 p){if(du.w<.004)return vec4(0.);vec2 u=vec2((p.x-TP.x-.045)/(2.*du.y)+.5,(p.y-du.z)/(.8*du.y));if(u.x<0.||u.x>1.||u.y>1.||u.y<0.)return vec4(0.);float k=floor(du.x);vec4 a=mix(cell(k,u),cell(min(k+1.,15.),u),du.x-k);
  a.rg*=a.rg;{float q=1.-(1.-a.a)*(1.-a.a);q=mix(q,1.-(1.-q)*(1.-q),.6);a.rg*=q/max(a.a,.02);a.a=q;}   /* thick enough to hide what falls into it */
  return vec4(vec3(1.,.52,.23)*a.r*.80+vec3(.165,.112,.086)*a.g,a.a)*du.w*mix(vec4(1.),vec4(.72,.50,.50,1.),dsk.x)*smoothstep(0.,.10,u.y-.05*nz(vec2(p.x*1.4,t*.03)));}
vec3 film(vec3 c){c=max(c,0.);float k=exp(-7.*dot(c,vec3(.2126,.7152,.0722)));c=c*(1.-k)+c*vec3(.69,.81,1.)*k;c*=1.12;return pow(clamp(c*(2.51*c+.03)/(c*(2.43*c+.59)+.14),0.,1.),vec3(.4545));}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp,.5-uv.y);p*=min(1.,.772/asp);p.x+=cam.x*.003;
  vec2 v=vec2(p.x/PW+.5,.5-p.y);float dp=texture2D(prt,DP.xy+clamp(vec2(v.x,v.y/.8875),.002,.998)*DP.zw).r;v.x=clamp(v.x+cam.x*.012*(dp-.2),.001,.999);   /* near walls slide past far ones */
  vec4 o=vec4(0.);if(v.y<.8875)o=texture2D(art,vec2(v.x*CW,v.y/.8875));vec3 dl=mix(vec3(1.),vec3(.42,.27,.32),dsk.x);o.rgb*=o.rgb*KC;o.rgb*=mix(vec3(1.),vec3(.78,.47,.27),smoothstep(.05,.20,dot(o.rgb,vec3(.33))))*dl;vec3 hc=haze(p),c=vec3(0.);
  float mist=.45+.80*nz(vec2(p.x*.9-t*.010,p.y*1.5+t*.004)),di=1e4,wall=qk.w;vec3 wc=hc;if(wall<171.)wc*=(.80+.75*(nz(vec2(p.x*.55-t*.012,p.y*.8-t*.016))+.6*nz(vec2(p.x*1.7+t*.014,p.y*2.1-t*.030))-.55));   /* wc: the dust that comes up the street, lit from behind */
  float th=max(9.+(p.y-HZ)/FO*172.,0.),tf=1.-exp(-172./680.*(.35+.65*exp(-th/38.))*mist-qk.y*.5*exp(-th/26.));
  if(o.a<.996){if(p.y>HZ){c=smoke(p)+sun(p);}
    else{float y=max(HZ-p.y,.0006);di=9.*FO/y;vec2 q=vec2(p.x/FO*di,di);float nr=1./(1.+di/38.);
      vec2 g=(texture2D(til,q*.030+vec2(t*.010,t*.014)).rg-.498)*.8+(texture2D(til,mat2(.8,.6,-.6,.8)*q*.083+vec2(-t*.016,t*.024)).rg-.498)*.55+(texture2D(til,q*.31+vec2(t*.05,-t*.04)).rg-.498)*qk.x*2.4;   /* slow water; an aftershock makes it shiver */
      g*=vec2(.020,.050)*nr;vec2 m=vec2(v.x+g.x,(v.y-.6)/.4+g.y*2.5),pm=vec2(p.x+g.x*.8,2.*HZ-p.y+g.y);
      vec4 r=texture2D(prt,MI.xy+clamp(m,.004,.996)*MI.zw);r.rgb*=r.rgb*KC*mix(vec3(1.),vec3(.78,.47,.27),smoothstep(.22,.45,dot(r.rgb,vec3(.33))))*dl;float fr=pt(MF,m).r*KF;vec3 hm=haze(pm);float fg=1.-exp(-di*2.2/900.*mist);vec2 ps=vec2(pm.x,max(pm.y,HZ+.002));
      vec3 re=r.rgb*(1.-fg)+hm*fg*r.a;if(r.a<.98){re+=(smoke(ps)+sun(ps))*(1.-r.a);vec4 tw=tower(vec2(pm.x,pm.y-.0785));if(tw.a>0.){tw.rgb*=dl;tw*=1.-pt(MM,m).r;re=re*(1.-tw.a)+tw.rgb*(1.-tf)+hm*tf*tw.a;}}if(fr>.004)re+=vec3(1.,.40,.10)*fr*2.4*flick(vec2(v.x,1.2-v.y));
      if(du.w>.004){vec4 cl=cloud(vec2(pm.x,2.*du.z-p.y+g.y));re=re*(1.-cl.a)+cl.rgb;}
      float co=y/sqrt(y*y+FO*FO+p.x*p.x),F=min(1.,(.10+.90*pow(1.-co,5.))*1.25);c=re*F+vec3(.008,.011,.015);fg=1.-exp(-di/700.*mist-qk.y*.6*smoothstep(15.,120.,di));c=mix(c,hc,fg);}}
  float z=60.*(1./max(dp,.02)-1.),h=max(9.+(p.y-HZ)/FO*z,0.),fg=1.-exp(-z/680.*(.35+.65*exp(-h/38.))*mist-qk.y*.9*exp(-h/26.)*smoothstep(15.,120.,z)),zz=mix(di,z,o.a);
  c=c*(1.-o.a)+o.rgb*(1.-fg)+hc*fg*o.a;float fi=pt(FI,vec2(v.x,v.y/.8875)).r*KF;if(fi>.004){float lk=nz(vec2(v.x*3.6+.25*sin(v.y*60.+t*3.),v.y*1.5+t*.30))*.62+nz(vec2(v.x*7.9+3.,v.y*3.4+t*.62))*.38;   /* flames climb through the burning rooms */
  lk=smoothstep(.40,.64,lk+.10*sin(v.x*90.+t*7.)*.3);fi*=mix(1.,.42+1.25*lk,smoothstep(.10,.55,fi));c+=mix(vec3(1.,.25,.045),vec3(1.,.46,.13),smoothstep(.2,1.1,fi))*fi*1.75*flick(v)*(1.-fg*.6)*smoothstep(0.,.02,.8875-v.y);}
  if(p.y>-.139&&tow.w>.5){vec4 tw=tower(p);if(tw.a>0.){tw.rgb*=dl;tw*=1.-front(v);c=c*(1.-tw.a)+tw.rgb*(1.-tf)+hc*tf*tw.a;zz=mix(zz,172.,tw.a);}}
  float cv=0.;if(du.w>.004){vec4 cl=cloud(p);float bn=nz(vec2(p.x*1.5+t*.018,p.y*1.5-t*.050))*.62+nz(vec2(p.x*3.7-t*.030,p.y*3.4-t*.085))*.38;bn=smoothstep(.28,.72,bn);zz*=1.+du.w*(bn*1.05-.18);   /* its front is not a flat sheet: it billows round the corners and swallows the houses piece by piece */
    cl*=smoothstep(wall-112.,wall-34.,zz);cl.rgb=mix(cl.rgb*vec3(.90,.85,.81),hc*cl.a,.34);c=c*(1.-cl.a)+cl.rgb;cv=cl.a;float od=smoothstep(wall-10.,wall+130.,zz)*(1.-smoothstep(.30,.62,p.y+.25*nz(vec2(p.x*.8,t*.02)))*.55);c=mix(c,wc,(1.-exp(-2.6*od))*smoothstep(170.,110.,wall));
    if(p.y<HZ){float ro=wall*(.66+.34*nz(vec2(p.x*.9+t*.02,t*.05)));c=mix(c,mix(wc*.72+.02,wc,smoothstep(ro*1.1,ro*2.,di)),smoothstep(ro*.72,ro*1.25,di)*(1.-o.a)*smoothstep(150.,70.,wall));}}   /* its foot runs ahead over the water */
  vec2 k=p-SU,an=k/max(length(k),.001)*1.5;float b=pt(SH,v).r;if(b>.01)c+=vec3(1.,.50,.20)*b*(1.-.72*cv)*(.30+.95*nz(an+vec2(t*.008,.3+t*.005))*nz(an*2.3+vec2(-t*.011,.7)))*(.26+.22*qk.y)*(1.-.85*dsk.x);
  c*=mix(vec3(.60,.77,1.03),vec3(1.),1.-.75*smoothstep(.10,.46,p.y)-.55*smoothstep(-.20,-.44,p.y));   /* cool overhead and at our feet, warm where the sun is */
  gl_FragColor=vec4(clamp(film(c)+dith(),0.,1.),1.);}

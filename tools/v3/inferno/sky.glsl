/* 1.2 Inferno's live sky: the game's own aurora (the volumetric curtains of the Aurora event, unchanged: the same layers, colours, fine rays
   and ribbons of light), cut to the scenery: only its main display is traced, filling the sky above and behind the volcano and fading out
   toward the horizon, where the cone and the sea of cloud stand in front and the air turns blue-hour blue so the cone's skyline reads.
   And the eruption's ash column: a heavy, dark, turbulent column billowing out of the crater, lit deep red and orange by the fire below,
   twisting as it climbs and curling up and to the right on the wind. bk: 1 while the scenery layers are drawn (the sky then leaves its own
   plain cone out). cam.x: the parallax, so the column stays on the crater as the cone layer shifts. */
uniform vec2 sp,ev;uniform float bk;
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,s,-s,c);}
float tri(float x){return clamp(abs(fract(x)-.5),.01,.49);}
vec2 tri2(vec2 p){return vec2(tri(p.x)+tri(p.y),tri(p.y+tri(p.x)));}
float tnoise(vec2 p){float z=1.8,z2=2.5,rz=0.;p*=rot(p.x*.06);vec2 bp=p;
  for(int i=0;i<5;i++){vec2 dg=tri2(bp*1.85)*.75;dg*=rot(t*.15);p-=dg/z2;bp*=1.3;z2*=.45;z*=.42;p*=1.21+(rz-1.)*.02;rz+=tri(p.x+tri(p.y))*z;p*=-mat2(.95534,.29552,-.29552,.95534);}
  return clamp(1./pow(rz*29.,1.64),0.,.68);}
vec3 pal(float i){vec3 a=vec3(.2,1.,.6),b=vec3(.2,.75,1.),c=vec3(.35,.4,1.),d=vec3(.7,.35,1.);i=clamp(i*1.3,0.,1.);return i<.33?mix(a,b,i*3.):i<.66?mix(b,c,(i-.33)*3.):mix(c,d,(i-.66)*3.);} /* green at the hem, cyan, blue, violet higher up */
vec3 sheetsA(vec2 q,float hd,float sd){vec3 ro=vec3(sd*1.7+t*.028,0.,-6.7+t*.012),rd=normalize(vec3(q*vec2(1.1,.5),1.3));rd.yz*=rot(.16);rd.xz*=rot(hd); /* looking up into the sky */
  vec3 acc=vec3(0.),avg=vec3(0.);
  if(rd.y>0.){for(int i=0;i<34;i++){float fi=float(i)*1.18,of=.014*fract(52.9829189*fract(dot(gl_FragCoord.xy+sd*17.,vec2(.06711056,.00583715))))*smoothstep(0.,15.,fi);
      float pt=((.8+pow(fi,1.4)*.0022)-ro.y)/(rd.y*2.+.4)-of;vec3 bp=ro+pt*rd;float n=tnoise(bp.zx);
      vec3 c2=pal(fi/40.)*n;avg=mix(avg,c2,.5);acc+=avg*exp2(-fi*.065-2.5)*smoothstep(0.,5.,fi)*1.2;}
    acc*=smoothstep(0.,.2,rd.y);}
  return acc;}
const float Y0=.445,HS=.16;                                       /* the cone's summit and height on screen, as the scenery has them */
vec4 overP(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
vec3 lobeC(vec2 q,float d,float e,float id,float s,float fire,float fl){   // one billow's flat painted light
  float under=clamp(q.y*.8+.42,0.,1.),top=clamp(-q.y*.8+.1,0.,1.);   /* undersides face the crater, tops face the sky */
  vec3 col=mix(vec3(.032,.014,.017),vec3(.065,.026,.028),hs(vec2(id,4.)));   // heavy dark ash, each billow a slightly different shade
  col+=vec3(.07,.085,.12)*top*top*(.25+.75*smoothstep(.04,.2,s));   // tops caught faintly by the cold aurora light
  float wl=exp(-s/.2);
  col=mix(col,vec3(.82,.07,.025)*(.6+.4*fl),pow(under,1.6)*(.3+.7*wl)*(.5+.5*fire));   // lit deep red from below, fading with height
  col+=vec3(1.,.24,.06)*smoothstep(.7,.97,d/e)*pow(under,1.3)*(.15+.5*wl+.6*fire)*fl;   // a bright rim on each underside
  col+=vec3(1.,.45,.14)*fire*fire*under*.6*fl;                    // orange just over the crater
  col=mix(col,col*.6+vec3(.06,.07,.09)*(.5+.5*top),smoothstep(.12,.28,s)*(1.-.6*under));   // high up the ash turns slate grey in the blue light
  return col;}
vec4 pathK(float f){                                               /* the column as drawn: x, height, billow size, spread across, at f along it */
  vec4 k0=vec4(0.,.012,.024,.034),k1=vec4(-.01,.07,.022,.009),k2=vec4(.012,.128,.027,.015),k3=vec4(.03,.186,.037,.03),k4=vec4(.09,.236,.046,.05),k5=vec4(.19,.262,.026,.022);
  float g=f*5.;vec4 a=g<1.?k0:g<2.?k1:g<3.?k2:g<4.?k3:k4,b=g<1.?k1:g<2.?k2:g<3.?k3:g<4.?k4:k5;
  return mix(a,b,smoothstep(0.,1.,fract(min(g,4.999))));}
vec4 plume(vec2 P,float asp){                                     // the eruption column, drawn as in the photograph and painted like the sea of cloud:
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.008);                      /* glowing off the crater, a twisting neck, a head swelling and bending away to the right, thinning downwind */
  vec2 D=P-C;if(D.y>.04||D.y<-.36||D.x<-.09||D.x>.3)return vec4(0.);
  vec4 o=vec4(0.);
  for(int i=31;i>=0;i--){float k=float(i),f=pow(k/31.,.85);                // drawn from the top down, so the lower billows stand in front
    vec4 pk=pathK(f);float rm=pk.z*1.4;if(abs(-D.y-pk.y)>rm*2.5+.01||abs(D.x-pk.x)>pk.w+rm*1.9+.02)continue;   /* too far from this billow's place to be touched by it */
    float h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.)),h3=hs(vec2(k,6.));
    float r=pk.z*(.72+.56*h1)*(1.+.06*sin(t*.4+k*1.7));           // each billow its own size, breathing slowly
    vec2 c=vec2(pk.x+(h2-.5)*2.*pk.w+.014*sin(f*8.-t*.3)*smoothstep(.05,.3,f),-(pk.y+(h3-mix(.5,.25,smoothstep(.45,.7,f)))*(.5+1.1*smoothstep(.45,.7,f)*(1.-smoothstep(.8,.95,f)))*r));   // the head billows heaped upward, its underside one line   // spread across the column; the neck twisting
    c+=r*vec2(.14*sin(t*.23+k*2.1),.1*cos(t*.19+k*3.3));           // churning gently in place
    float s=pk.y,st=smoothstep(.22,.29,s),tr=smoothstep(.8,1.,f);
    vec2 q=(D-c)/r;q.x*=1.-.4*tr;q.y*=1.+.25*tr;float d=length(q);if(d>1.5)continue;   // the trail drawn out along the wind
    float tp=smoothstep(.2,-.6,q.y);
    float e=1.+(.12+.16*tp)*(vn(q*2.2+k*7.3+vec2(0.,t*.05))-.5)+(.05+.06*tp)*(vn(q*5.5+k*3.1)-.5);
    float soft=mix(.04,.4,smoothstep(.18,.29,s))+.25*tr;                    // crisp low down, softer and torn at the far end
    float m=smoothstep(e,e-soft,d);
    o.rgb=mix(o.rgb,o.rgb*.45,smoothstep(e+.3,e,d)*(1.-m)*o.a*(1.-.6*st));   // the crevice: a billow in front darkens the one behind along its edge
    if(m<=.002)continue;
    float fire=exp(-s/.06),fl=.86+.09*sin(t*2.3+k)+.06*sin(t*5.3+1.);
    vec3 col=lobeC(q,d,e,k,s,fire,fl);
    vec2 qs=vec2((hs(vec2(k,5.))-.5)*.9,-.38);float rs=.5+.2*hs(vec2(k,8.));   /* a smaller billow bulging from its top */
    vec2 q2=(q-qs)/rs;float d2=length(q2),e2=1.+.2*(vn(q2*2.4+k*5.1)-.5);
    if(d2<e2+.35&&st<.95){float m2=smoothstep(e2,e2-.08-soft*.5,d2);
      col=mix(col,col*.55,smoothstep(e2+.3,e2,d2)*(1.-m2)*step(0.,q2.y)*(1.-st));
      col=mix(col,lobeC(q2,d2,e2,k+.5,s,fire,fl),m2*(1.-st*.8));}
    o=overP(o,vec4(col,m*(1.-.35*st-.3*tr)*.97));}
  o.rgb+=vec3(1.,.6,.25)*exp(-pow(D.x/.04,2.))*exp(-max(-D.y,0.)/.025)*.45*o.a;   // the crater's glow in the foot of the column
  return o;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float cut=1.-smoothstep(.46,.64,y);                              /* the aurora fades out toward the horizon, behind the cone and the cloud */
  vec3 acc=vec3(0.);
  if(cut>.001){vec2 q=vec2((x-.5)*asp,(1.-y)-.32);   /* the display lowered a little, so its curtains stand behind the summit */              /* the ray march is skipped entirely below, where the scenery covers the sky */
    float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3);
    acc=sheetsA(q+vec2(.04*sin(t*.11),hw),.18+.1*sin(t*.06)+.03*sin(t*.17),0.)*cut;}
  vec3 sky=mix(vec3(.004,.008,.03),vec3(.02,.03,.09),smoothstep(0.,1.,1.-y));
  sky+=vec3(.09,.2,.4)*smoothstep(.28,.6,y)+vec3(.05,.1,.16)*smoothstep(.5,.66,y);   /* blue hour toward the horizon, so the cone's skyline reads */
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2;
  { float fx=x*asp*130.+sin(y*3.1+t*.28)*1.6+7.*vn(vec2(x*asp*2.6,y*1.7+t*.04));
    float fil=.6*vn(vec2(fx,y*2.2-t*.16))+.4*vn(vec2(fx*2.3+3.,y*3.1-t*.22));float pat=smoothstep(.3,.75,vn(vec2(x*asp*4.+t*.02,y*1.4-t*.03)+3.));
    acc*=mix(1.,mix(.86,1.17,smoothstep(.25,.8,fil)),smoothstep(.015,.11,L)*(.35+.65*pat)); }
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.;
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(x*asp*2.2+t*.015,y*1.3-t*.01)+7.));
    float xr=x*asp*38.+sin(y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(xr,y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(xr*.35,y*.7+t*.05)));
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*1.05; }
  col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5;
  { float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=(starfield(P,1.)*1.3+starfield(vec2(x*asp*1.7+3.1,y*1.7),.8)*.55)*dk*(1.-smoothstep(.3,.5,y)); }
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);
  col+=vec3(.55,.12,.05)*exp(-length((P-C)*vec2(1.,1.5))/.07)*.3;  /* the fire's glow in the air round the crater */
  col=1.-exp(-col*1.25);col*=auroraCalm(UV().y);
  if(bk<.5){float v=(x-.5)*asp/HS;float h=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float sk=Y0+(1.-h)*HS;   /* a plain cone and cloud until the painted ones are ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}}
  vec4 pc=plume(P,asp);col=mix(col,pc.rgb,pc.a);
  gl_FragColor=vec4(col+dith(),1.);}

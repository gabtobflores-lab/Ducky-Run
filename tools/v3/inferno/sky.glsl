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
const float Y0=.43,HS=.2;                                       /* the cone's summit and height on screen, as the scenery has them */
vec4 overP(vec4 b,vec4 f){float A=f.a+b.a*(1.-f.a);return A>1e-5?vec4((f.rgb*f.a+b.rgb*b.a*(1.-f.a))/A,A):vec4(0.);}
vec3 lobeC(vec2 q,float d,float e,float id,float s,float fire,float fl){   // one billow's flat painted light
  float under=clamp(q.y*.8+.42,0.,1.),top=clamp(-q.y*.8+.1,0.,1.);   /* undersides face the crater, tops face the sky */
  vec3 col=mix(vec3(.032,.014,.017),vec3(.065,.026,.028),hs(vec2(id,4.)));   // heavy dark ash, warm-tinted, each billow a slightly different shade
  col+=vec3(.07,.085,.12)*top*top*(.25+.75*smoothstep(.05,.25,s));   // tops caught faintly by the cold aurora light
  col=mix(col,vec3(.82,.07,.025)*(.6+.4*fl),pow(under,1.6)*(.5+.5*fire));   // lit deep red from below, all the way up
  col+=vec3(1.,.24,.06)*smoothstep(.7,.97,d/e)*pow(under,1.3)*(.35+.9*fire)*fl;   // a bright rim on each underside, as the bank tops' rim light
  col+=vec3(1.,.45,.14)*fire*fire*under*.5*fl;                    // orange just over the vent
  return col;}
vec4 plume(vec2 P,float asp){                                     // the ash column, painted like the sea of cloud: a cluster of round billows
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.012);                      /* the vent, just behind the crater's lip (the cone layer hides the column's foot) */
  float s0=C.y-P.y;if(s0<-.03||s0>.43||P.x<C.x-.13||P.x>C.x+.38)return vec4(0.);
  const float N=24.;float ph=t*.022*N,fp=fract(ph),bp=floor(ph);  /* billows leave the vent one after another and climb; a fixed order, the higher ones behind */
  float sa=clamp(s0,0.,.41),ax=C.x+.12*sa+.62*sa*sa+(.004+.05*sa)*sin(sa*11.-t*.45)+(.002+.022*sa)*sin(sa*25.-t*.8+1.7);
  float R=.07+.5*sa;if(abs(P.x-ax)>R+.03)return vec4(0.);   /* off the column at this height: nothing to draw */
  vec4 o=vec4(0.);
  for(int i=23;i>=0;i--){float k=float(i),f=(k+fp)/N;
    float s=.41*f;                                                 // the billow's height above the vent
    if(abs(s-s0)>.06+.27*s)continue;                               /* only the billows near this height can reach it */
    float id=k-bp;
    float lean=.12*s+.62*s*s;                                      // carried downwind as it climbs: up and to the right
    float tw=(.004+.05*s)*sin(s*11.-t*.45)+(.002+.022*s)*sin(s*25.-t*.8+1.7);   // the column twisting and turning as it rises
    float r=(.02+.13*s)*(.65+.7*hs(vec2(id,1.)));                  // swelling as it climbs, each a different size
    float wid=(.03+.2*s)*smoothstep(0.,.04,s);
    vec2 c=C+vec2(lean+tw+(hs(vec2(id,2.))-.5)*wid,-s+(hs(vec2(id,6.))-.5)*.4*r);   // billows bunched across the column, so it reads as a cluster
    vec2 q=(P-c)/r;float d=length(q);if(d>1.5)continue;
    float tp=smoothstep(.2,-.6,q.y);                               // the outline lumpier over the top: cauliflower billows
    float e=1.+(.12+.16*tp)*(vn(q*2.2+id*7.3)-.5)+(.05+.06*tp)*(vn(q*5.5+id*3.1)-.5);
    float soft=mix(.04,.32,smoothstep(.12,.41,s));                  // crisp low down, softer and torn higher up
    float m=smoothstep(e,e-soft,d);
    float fade=smoothstep(0.,.05,f)*(1.-smoothstep(.6,1.,f));       // thinning out at the top of the column
    o.rgb=mix(o.rgb,o.rgb*.4,smoothstep(e+.3,e,d)*(1.-m)*o.a);     // the crevice: a billow in front darkens the one behind along its edge
    if(m*fade<=.002)continue;
    float fire=exp(-s/.16),fl=.86+.09*sin(t*2.3+k)+.06*sin(t*5.3+1.);   // the fire below, flickering
    vec3 col=lobeC(q,d,e,id,s,fire,fl);
    vec2 qs=vec2((hs(vec2(id,5.))-.5)*.9,-.38);float rs=.5+.2*hs(vec2(id,8.));   /* a smaller billow bulging from its top, with its own crevice and lit underside */
    vec2 q2=(q-qs)/rs;float d2=length(q2),e2=1.+.2*(vn(q2*2.4+id*5.1)-.5);
    if(d2<e2+.35){float m2=smoothstep(e2,e2-.08,d2);
      col=mix(col,col*.5,smoothstep(e2+.3,e2,d2)*(1.-m2)*step(0.,q2.y));   // its crevice, under it only
      col=mix(col,lobeC(q2,d2,e2,id+.5,s,fire,fl),m2);}
    o=overP(o,vec4(col,m*fade*.97));}
  float sv=max(s0,0.);
  o.rgb+=vec3(1.,.7,.32)*exp(-pow((P.x-C.x)/.012,2.))*exp(-sv/.018)*.55*o.a;   // the hot gas leaving the crater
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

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
float sat1(float x){return clamp(x,0.,1.);}
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}
float footCore(vec2 D){                                          /* the column's foot boiling up out of the crater and over its near rim: the part seen in front of the cone (scene.glsl opens the cone to it) */
  float d=length((D-vec2(-.012,-.014))*vec2(.7,1.))-.011;d=smin(d,length(D-vec2(.016,-.015))-.011,.007);
  d=smin(d,length(D-vec2(-.036,-.019))-.007,.006);d=smin(d,length(D-vec2(.038,-.021))-.007,.006);return d;}
vec3 colPath(float f){                                             /* the column's path by f (0 at the crater, 1 at the far end of the head): x, height, billow radius */
  float s=.3*f;float x=.04*s+.95*s*s;float r=.03+.13*s+.25*s*s;
  if(f>.74){float g=(f-.74)/.26;x+=.17*g;s+=.012*sin(g*3.14);r*=1.-.3*g*g;}   // the head spreading away downwind in rounded heaps
  return vec3(x,s,r);}
vec3 bil(float k,out float r){float f=fract(k/26.+t*.0028);vec3 c=colPath(f);float h1=hs(vec2(k,1.)),h2=hs(vec2(k,2.));
  r=c.z*(.55+.5*h1)*smoothstep(0.,.06,f)*(1.-smoothstep(.9,1.,f)*.6);return vec3(c.x+(h2-.5)*1.2*c.z,-c.y-(hs(vec2(k,3.))-.5)*.6*c.z,f);}
float plumeD(vec2 D){float d=1.;                                  /* the column's outline: billows joined in one soft mass, a cauliflower edge */
  for(int i=0;i<26;i++){float r;vec3 b=bil(float(i),r);d=smin(d,length(D-b.xy)-r,.012+.0075*b.z);}
  d=smin(d,footCore(D)-.008,.008);                                 // a broad boiling heap at its foot, over the crater
  vec2 cq=D*52.+vec2(0.,t*.05);float cb=1.-abs(vn(cq)*2.-1.),cb2=1.-abs(vn(cq*2.3+5.)*2.-1.);
  float ns=smoothstep(.02,.06,-D.y);                               // (the foot's edge set by the heap itself, so it always covers the opening in the cone)
  return d-(.007*(cb-.5)+.0035*(cb2-.5)+.006*(vn(D*20.-vec2(0.,t*.02))-.5))*ns;}
vec4 plume(vec2 P,float asp){                                     /* the eruption column: the game's own painted clouds (as the firefly dusk and golden hour skies draw them) filling a cauliflower
                                                                     outline that rises from the crater and bends away downwind; lit from below by the fire, orange-red at the foot and on every underside, cooling into dark ash */
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.024);   /* its foot set down inside the crater, hidden behind the rim, so the column rises out of the volcano itself */
  vec2 D=P-C;if(D.y>.035||D.y<-.37||D.x<-.14||D.x>.46)return vec4(0.);
  float d=plumeD(D);if(d>.01)return vec4(0.);
  float s=max(-D.y,0.);
  float e=.006;vec2 n=normalize(vec2(plumeD(D+vec2(e,0.))-d,plumeD(D+vec2(0.,e))-d)+1e-6);   // which way the mass faces here
  float rim=exp(min(d,0.)/(.025+.05*s));                           // near its outline
  float down=clamp(n.y*.8+.3,0.,1.);                               // the outline facing down, to the fire
  vec4 k=skyCloud(vec2(D.x,-D.y)+vec2(-t*.003,-t*.016),6.5,.75,2.7,.62,.2);   // billowing, rolling upward and downwind   /* painted billows, turned so they are lit from below */
  float fl=.86+.09*sin(t*1.1)+.06*sin(t*2.6+1.),fire=exp(-s/.16)*fl,warm=exp(-s/.45);
  float lit=k.x*k.x*(.55+.45*k.y);
  vec3 ash=mix(vec3(.2,.13,.12),vec3(.25,.23,.3),smoothstep(.05,.24,s));   /* smoke, not soot: a luminous grey-violet that catches the light round it */
  vec3 col=ash*(.35+1.15*lit);   // billows told apart: dark creases, lighter heads, sculpted                                        // billows told apart: dark creases, lighter heads
  col+=vec3(1.,.36,.1)*(lit*(fire*1.15+warm*.32)+rim*down*(fire*.7+warm*.25));   /* lit orange-red from below, the glow reaching far up the column */   // lit orange-red from below
  col+=vec3(1.,.62,.26)*lit*lit*fire*fire*.55;                      // white-hot right over the vent
  col+=vec3(.34,.26,.5)*(pow(1.-k.x,2.)*.8+rim*(1.-down)*.7)*smoothstep(.06,.26,s)*.55;   /* the upper billows rimmed in the night sky's violet (a cool that sits with the fire's orange without muddying it) */   // the upper billows' tops in the aurora's cool light, so the head keeps its form
  col=mix(col,vec3(1.,.42,.12)*(.55+.45*lit)*fl,exp(-s/.06)*.45);     // the lower column always aglow, whatever the billows do
  col=mix(col,vec3(1.,.5,.15)*fl,exp(-s/.022)*.35);                  // the foot glowing off the crater
  { float per=9.5,u=t/per,cy=floor(u),ph=fract(u)*per;             /* volcanic lightning: now and then a branching bolt cracks inside the column and lights it from within */
    if(ph<.42&&hs(vec2(cy,7.))>.25){float fls=(ph<.07?1.:ph<.12?.25:ph<.2?.8:exp(-(ph-.2)*14.));
      vec2 b0=vec2(.04+.1*hs(vec2(cy,1.)),-.12-.08*hs(vec2(cy,2.)));vec2 q=D-b0;float yy=-q.y;   // the bolt runs up and across from a point in the column
      float L=.06+.06*hs(vec2(cy,3.));float tt=clamp(yy/L,0.,1.);
      float bx=(vn(vec2(yy*28.,cy*7.))-.5)*.03+(vn(vec2(yy*75.,cy*3.))-.5)*.012+(vn(vec2(yy*210.,cy*5.))-.5)*.004+tt*(hs(vec2(cy,4.))-.5)*.06;   // jagged at every scale
      float dl=abs(q.x-bx);float inb=step(0.,yy)*step(yy,L);float br=-1.;
      { float y2=yy-L*.45;float bx2=bx+y2*(hs(vec2(cy,5.))>.5?.9:-.9)+(vn(vec2(y2*90.,cy))-.5)*.01;if(y2>0.&&y2<L*.35)br=abs(q.x-bx2); }   // a branch
      float fade=inb*smoothstep(0.,.01,yy)*(1.-smoothstep(L*.75,L,yy));float bolt=exp(-dl*dl/.0000016)*fade+(br>=0.?exp(-br*br/.000001)*.7*(1.-smoothstep(L*.2,L*.35,yy-L*.45)):0.);
      float halo=exp(-dl*dl/.00006)*fade*.4;
      col+=vec3(.85,.88,1.)*bolt*fls*1.5+vec3(.6,.6,1.)*halo*fls;
      col+=vec3(.6,.55,.9)*exp(-length(q-vec2(0.,-L*.5))/.09)*fls*.9*(.35+.65*lit);} }   // the column lit violet-white round it
  float a=smoothstep(.006+.01*s,-.004,d)*smoothstep(-.012,.006,-D.y+.022)*(1.-.3*smoothstep(.22,.32,s));
  return vec4(col,a);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float cut=1.-smoothstep(.46,.64,y);                              /* the aurora fades out toward the horizon, behind the cone and the cloud */
  vec3 acc=vec3(0.);
  if(cut>.001){vec2 q=vec2((x-.5)*asp,(1.-y)-.32);   /* the display lowered a little, so its curtains stand behind the summit */              /* the ray march is skipped entirely below, where the scenery covers the sky */
    float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3);
    acc=sheetsA(q+vec2(.02*sin(t*.11),hw),.3+.035*sin(t*.06)+.012*sin(t*.17),0.)*cut;   /* held steadily across the upper sky, behind the volcano */
    if(y<.42)acc+=sheetsA(q+vec2(-.42+.02*sin(t*.09),.05+hw*.6),.85+.03*sin(t*.05),3.)*smoothstep(.42,.2,y)*.32;}   /* and a fainter second display across the upper right, so the sky above is never empty */
  vec3 sky=mix(vec3(.04,.045,.125),vec3(.13,.1,.27),smoothstep(0.,1.,1.-y));   /* a luminous violet night (the scene glows, as the benchmarks do), deepest high up */   /* a deep violet night, never black */
  sky+=vec3(.09,.2,.4)*smoothstep(.28,.6,y)+vec3(.05,.1,.16)*smoothstep(.5,.66,y);   /* blue hour toward the horizon, so the cone's skyline reads */
  sky+=vec3(.26,.15,.3)*smoothstep(.36,.6,y)*(1.-smoothstep(.62,.7,y));   /* a soft rose-violet glow low behind the volcano, in the sea of cloud's own colours: the cone stands against light, a clean dark silhouette, as Fuji does */
  acc*=1.32;   /* a fuller display: the scene's own source of light and colour in the night sky */
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2;
  { float fx=x*asp*130.+sin(y*3.1+t*.28)*1.6+7.*vn(vec2(x*asp*2.6,y*1.7+t*.04));
    float fil=.6*vn(vec2(fx,y*2.2-t*.16))+.4*vn(vec2(fx*2.3+3.,y*3.1-t*.22));float pat=smoothstep(.3,.75,vn(vec2(x*asp*4.+t*.02,y*1.4-t*.03)+3.));
    acc*=mix(1.,mix(.93,1.08,smoothstep(.25,.8,fil)),smoothstep(.015,.11,L)*(.35+.65*pat)); }   // fine rays, kept soft
  { float La=dot(acc,vec3(.33));vec3 hem=vec3(.55,1.15,.85),crown=vec3(.95,.55,1.05);acc=mix(acc,La*mix(hem,crown,smoothstep(.42,.12,y))*1.15,.55); }   /* graded to the scene: green-teal at the hem (against the fire's orange), rose-violet higher up (with the sea of cloud and the red glow) */
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.;
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(x*asp*2.2+t*.015,y*1.3-t*.01)+7.));
    float xr=x*asp*38.+sin(y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(xr,y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(xr*.35,y*.7+t*.05)));
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*.4; }
  col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5;
  { float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=(starfield(P,1.)*1.3+starfield(vec2(x*asp*1.7+3.1,y*1.7),.8)*.55)*dk*(1.-smoothstep(.3,.5,y)); }
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);
  col+=vec3(.55,.12,.05)*exp(-length((P-C)*vec2(1.,1.5))/.07)*.3;  /* the fire's glow in the air round the crater */
  { vec2 g=(P-C-vec2(.06,-.12))*vec2(1.,.8);col+=vec3(.48,.12,.06)*exp(-length(g)/.3)*.6+vec3(.32,.07,.1)*exp(-length(g)/.6)*.32; }   /* and the whole sky round the eruption glowing red, as in the night photographs */
  col=1.-exp(-col*1.25);col*=auroraCalm(UV().y);
  if(bk<.5){float v=(x-.5)*asp/HS;v*=1.+.85*exp(-v*v*2.2);float h=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float sk=Y0+(1.-h)*HS;   /* a plain cone and cloud until the painted ones are ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}}
  vec4 pc=plume(P,asp);col=mix(col,pc.rgb,pc.a);
  gl_FragColor=vec4(col+dith(),1.);}

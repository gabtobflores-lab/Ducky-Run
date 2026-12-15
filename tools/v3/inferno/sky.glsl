/* 1.2 Inferno's live sky: a night eruption as it is photographed (Etna's 2021 paroxysms, Fuego, Sakurajima), under a vivid aurora.
   The aurora: the game's own volumetric curtains (the Aurora event's layers), graded emerald at the hem to magenta at the crown, clashing
   with the fire's orange, over a deep indigo night. The eruption: an incandescent lava fountain standing in the crater, and above it a
   ray-marched column of ash: a bounded volume of turbulent 3D noise rising along a bent axis, absorbing by Beer-Lambert, lit from below by
   the fountain (with a few shadow samples toward it, so the lobes shadow one another) and dimly from above by the night sky; its edges
   catch the aurora behind them.
   bk: 1 while the scenery layers are drawn (the sky then leaves its own plain cone out). cam.x: the parallax, so the column stays on the
   crater as the cone layer shifts. */
uniform vec2 sp,ev;uniform float bk;
const float Y0=.445,HS=.16;                                       /* the cone's summit and height on screen, as the scenery has them */
float sat1(float x){return clamp(x,0.,1.);}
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

/* ---- the ash column ---- */
vec4 h4v(vec4 n){n=fract(n*.1031);n*=n+33.33;n*=n+n;return fract(n);}            /* four hashes at once, no sin() (stays even on phone GPUs) */
float vn3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);float n=i.x+i.y*57.+i.z*113.;   /* 3D value noise: two vec4 hashes, seven mixes */
  vec4 a=h4v(n+vec4(0.,1.,57.,58.)),b=h4v(n+vec4(113.,114.,170.,171.));vec4 m=mix(a,b,f.z);vec2 m2=mix(m.xz,m.yw,f.x);return mix(m2.x,m2.y,f.y);}
vec3 axisP(float f){                                               /* the column's axis by f (0 at the vent, 1 far downwind): x, height, radius (screen units) */
  /* a convective column rising near-vertically and widening in proportion to its height, swaying slowly; near the top it turns over
     (never tighter than its own width) into a broad, flattened umbrella drifting away downwind; heights and sway breathe over time */
  float Hb=.15+.01*sin(t*.043+1.),Rb=.155+.008*sin(t*.07),sw=.03*sin(t*.061+.7)+.012*sin(t*.13+2.);
  float R=.018+.5*Hb;
  if(f<.34){float g=f/.34;float h=-.05+(Hb+.05)*g;return vec3(.006*g+sw*g*g+.006*g*sin(g*6.-t*.09),h,.018+.5*max(h,0.));}   // (starting below the vent, hidden in the crater)
  float x0=.006+sw+.006*sin(6.-t*.09);
  if(f<.6){float th=(f-.34)/.26*1.5708;return vec3(x0+Rb*(1.-cos(th)),Hb+Rb*sin(th),R+.04*(th/1.5708));}
  float g=(f-.6)/.4;return vec3(x0+Rb+.52*g,Hb+Rb-.01*g,R+.05+.09*g);}
float PS,PR,PH;vec2 PT,PN;                                         /* the pixel's place along the column: S (in radii along the axis), radius, height; tangent and normal */
float KF=1.,NF=1.5,FINE=0.;                                         /* the umbrella flattened (thinner up and down than across the view), and its billows finer; how far the fine billows push the surface out */
const mat3 M3=mat3(0.,.8,.6,-.8,.36,-.48,-.6,-.48,.64);          /* each octave turned, so the lattice never shows */
float densA(vec3 w,out float lo){                                  /* the ash's density at w = (across, along in radii, depth) given in the column's own frame */
  float r=length(vec2(w.x*KF,w.z));float base=1.-r-1.5*max(r-1.,0.);   // steeper outside, so the march can be bounded
  vec3 q=vec3(w.x*NF,w.y*NF-t*.13,w.z*NF);                        // the noise rides up the column with the ash
  float n1=vn3(q);lo=base+(n1-.5)*1.1;
  if(lo<-.66||lo>.66)return lo>.66?1.:0.;                          // far inside or far outside: the fine octaves cannot change it
  vec3 q2=q*2.07+vec3(3.1,-t*.06,1.7);float n2=vn3(q2);
  vec3 q3=M3*q2*2.11+vec3(1.3,-t*.09,5.2);float n3=vn3(q3);
  vec3 q4=M3*q3*2.03+vec3(7.7,-t*.12,2.9);float n4=vn3(q4);
  /* billowed octaves: rounded heads split by sharp creases, heads on heads, as a convecting ash column boils (cauliflower at every scale) */
  float d=lo+(abs(n2*2.-1.)-.36)*.5+(n2-.5)*.22+(abs(n3*2.-1.)-.36)*.34+(abs(n4*2.-1.)-.36)*.2;
  if(abs(d)<.1){vec3 q5=M3*q4*2.09+vec3(4.4,-t*.16,8.1);d+=(abs(vn3(q5)*2.-1.)-.36)*.13;}   // the finest octave, only where it can move the edge
  FINE=d-lo;
  return sat1(d*14.);}
float dCo(vec3 w){float r=length(vec2(w.x*KF,w.z));return sat1((1.-r-1.5*max(r-1.,0.)+(vn3(vec3(w.x*NF,w.y*NF-t*.13,w.z*NF))-.5)*1.1)*3.2);}   /* the coarse density, for the shadow samples */
float dC2(vec3 w){float r=length(vec2(w.x*KF,w.z));vec3 q=vec3(w.x*NF,w.y*NF-t*.13,w.z*NF);float n2=vn3(q*2.07+vec3(3.1,-t*.06,1.7));return sat1((1.-r-1.5*max(r-1.,0.)+(vn3(q)-.5)*1.1+(abs(n2*2.-1.)-.36)*.5+(n2-.5)*.22)*5.);}   /* two octaves, for the sky's shading: lobes, not blotches */
vec4 plume(vec2 P,float asp,vec3 bg){                               /* returns light scattered toward the eye (rgb) and transmittance (a) */
  vec2 V=vec2((.5-cam.x*.0105)*asp,Y0+.013);vec2 D=P-V;
  if(D.y>.012||D.y<-.66||D.x<-.24||D.x>.8)return vec4(0.,0.,0.,1.);
  float bd=1e3;vec2 a0=vec2(0.);float S0=0.,R0=axisP(0.).z;PH=0.;PT=vec2(0.,-1.);PN=vec2(1.,0.);
  float sw=0.,sS=0.,sN=0.,sR=0.,sF=0.,mn=1e3;                            // the column's frame, blended softly between neighbouring segments (no crease at the bends)
  for(int k=1;k<=12;k++){vec3 A=axisP(float(k)/12.);vec2 a1=vec2(A.x,-A.y),ab=a1-a0;float u=clamp(dot(D-a0,ab)/dot(ab,ab),0.,1.);vec2 c=a0+ab*u;float dd=length(D-c);
    float sl=length(ab)/(.5*(R0+A.z));float Rk=mix(R0,A.z,u);vec2 tk=ab/length(ab),nk=vec2(-tk.y,tk.x);float dk=dd/Rk;
    float wk=exp(-dd/.012);sw+=wk;sS+=wk*(S0+sl*u+dot(D-c,tk)/Rk);sN+=wk*dot(D-c,nk)/Rk;sR+=wk*Rk;sF+=wk*(float(k)-1.+u)/12.;
    if(dk<mn){mn=dk;bd=dd;PT=tk;PN=nk;PH=-c.y;}
    S0+=sl;a0=a1;R0=A.z;}
  if(mn>1.85)return vec4(0.,0.,0.,1.);
  PS=sS/sw;PR=sR/sw;if(-D.y<.2)PR=min(PR,.018+.5*max(-D.y,0.));float bn=sN/sw*PR;   /* (low in the column its width follows its height exactly) */ float U=smoothstep(.36,.62,sF/sw);   // U: 0 in the column, 1 in the umbrella
  { float sa=(PS-t*.087);                                            /* the outline breathing at the largest scale: bulging and narrowing, wandering side to side, carried up with the ash */
    PR*=1.+.34*(vn(vec2(sa*.42,1.7))-.5);bn-=PR*.3*(vn(vec2(sa*.28,5.3))-.5);KF=1.+.6*U; }
  bd=abs(bn);
  float Rm=PR*1.45;if(bd>Rm)return vec4(0.,0.,0.,1.);
  float ch=sqrt(Rm*Rm-bd*bd);float dz=2.*ch/26.;
  float z=-ch+dz*h12(gl_FragCoord.xy);                               // a fixed per-pixel jitter of the first step: no banding, no shimmer
  vec3 Lacc=vec3(0.),Lp=vec3(0.);float T=1.,nl=0.;bool fine=false;
  vec3 F=vec3(0.,-.022,-.035);                                       /* the fountain's heart, the column's light: in front of the column's foot, as it stands */
  const float SIG=230.;
  for(int i=0;i<32;i++){if(z>ch)break;
    vec3 w=vec3(bn/PR,PS,z/PR);float lo;float de=densA(w,lo)*smoothstep(-.004,-.02,D.y);   // (nothing below the vent)
    if(de>.004&&!fine){fine=true;z-=dz*.7;dz*=.4;continue;}            // the ash found: step back and go on in fine steps, so its surface is placed exactly
    if(de>.004&&nl>=4.){float a=1.-exp(-SIG*de*dz);Lacc+=T*Lp*a;T*=1.-a;Lp*=.85;if(T<.015)break;}   // deep inside: the light found near the surface, dimming (no new shadow samples)
    else if(de>.004){nl+=T<.6?1.:.5;
      vec3 pw=vec3(D,z);float hgt=max(-pw.y,0.);F.y=-.012-min(hgt*.45,.03);vec3 tf=F-pw;float df=length(tf);vec3 ld=tf/df;   /* the nearest part of the fountain */
      /* shadow toward the fire: three steps, the coarse octave only */
      float Ef=0.;
      float Td=0.,cav=smoothstep(-.32,.12,FINE);                     /* cav: 0 deep in a crevice between billows, 1 on a billow's head */
      if(df<.42){float od=0.,sl=0.;                                   /* (beyond this the fire's light is spent: no shadow samples up there) */
        for(int j=0;j<3;j++){float st=j==0?.005:j==1?.011:.024;sl+=st;vec3 o=ld*min(sl,df);od+=dCo(w+vec3(dot(o.xy,PN),dot(o.xy,PT),o.z)/PR)*st;}
        float to=SIG*od*mix(.45,1.,smoothstep(.01,.12,hgt));Td=exp(-to);float Tf=Td+.22*exp(-to*.2)+.05*exp(-to*.04);   /* with a little multiple scattering: the dense ash glows through, softly */
        Ef=(1./(1.+pow(df/.075,2.))+.12*exp(-hgt/.16))*Tf*smoothstep(.42,.3,df);Td*=Ef;}   /* the fountain's and the lava's light, climbing the lower column and fading with height */
      vec3 fireC=mix(vec3(1.,.36,.08),vec3(.85,.12,.03),smoothstep(.015,.14,df));
      vec2 sb=vec2(0.,.012);float Ebel=(.16*exp(-hgt/.08)+.03*exp(-length(pw.xy)/.3))*exp(-SIG*.012*dCo(w+vec3(dot(sb,PN),dot(sb,PT),0.)/PR));   /* (and, dim red, the drifting plume's underside) */   /* the lava flows round the foot light the lower column from beneath */
      vec2 su=vec2(-.005,-.011);float eo=SIG*.014*dC2(w+vec3(dot(su,PN),dot(su,PT),-.004)/PR);float Es=exp(-eo)+.45*exp(-eo*.25)+.3*exp(-eo*.05);   /* the night sky's dim light, from up and a little left */
      vec3 alb=vec3(.42,.37,.33);
      vec3 aurC=mix(vec3(.2,.95,.6),vec3(.95,.3,.9),smoothstep(.3,.12,P.y));   /* the aurora's light: emerald lower, magenta higher */
      vec3 Lin=alb*(fireC*Ef*3.4+vec3(.9,.25,.07)*Ebel+vec3(.15,.14,.16)*Es*(.35+.65*smoothstep(.05,.3,hgt))+vec3(.1,.035,.02)*exp(-hgt/.12));
      Lin*=.3+.7*cav;                                                 // dark crevices between the billows
      Lin+=alb*fireC*Td*3.2*cav*cav*exp(-hgt/.13);                                  // bright rims on the heads facing the fire
      Lin+=alb*aurC*exp(-eo)*.16*cav*cav*smoothstep(.12,.26,hgt);          // and, higher up, a faint cool aurora rim on the heads facing the sky
      Lin+=vec3(1.,.3,.06)*.8*exp(-hgt/.015)*exp(-abs(pw.x)/.015)+vec3(.9,.2,.05)*.5*exp(-hgt/.045)*de;   /* the gas thrust over the vent, and incandescent clasts carried up in the ash, glowing from within */
      float a=1.-exp(-SIG*de*dz);Lacc+=T*Lin*a;T*=1.-a;Lp=Lin;
      if(T<.015)break;}
    z+=dz;}
  /* the aurora behind, scattered forward through the thin edges */
  Lacc+=bg*(1.-T)*T*.35;
  float ft=smoothstep(.0,.075,P.y);T=mix(1.,T,ft);Lacc*=ft;          // whatever of the umbrella reaches the top of the screen fades softly there
  return vec4(Lacc,T);}
vec4 fallout(vec2 P,float asp){                                     /* fine ash falling out of the drifting plume: thin curtains hanging under it, slanting with the wind, thinning as they fall */
  vec2 V=vec2((.5-cam.x*.0105)*asp,Y0+.013);vec2 D=P-V;if(D.x<.03||D.x>.8||D.y<-.5||D.y>-.05)return vec4(0.);
  vec2 a0=vec2(0.);float R0=axisP(0.).z,yb=1.,Rb=0.;
  for(int k=1;k<=12;k++){vec3 A=axisP(float(k)/12.);vec2 a1=vec2(A.x,-A.y);if(D.x>=a0.x&&D.x<a1.x){float u=(D.x-a0.x)/(a1.x-a0.x);yb=mix(a0.y,a1.y,u);Rb=mix(R0,A.z,u);}a0=a1;R0=A.z;}
  if(yb>.5)return vec4(0.);
  float under=D.y-(yb+Rb*.5);if(under<-.02)return vec4(0.);        // below the plume's underside
  float drift=smoothstep(.04,.2,D.x);                                // only where the plume has bent downwind
  float sx=D.x+under*.55;                                            // falling while the wind carries it: slanting curtains
  float cur=vn(vec2(sx*38.,under*3.-t*.05))*.65+vn(vec2(sx*95.+3.,under*6.-t*.09))*.35;
  float a=smoothstep(.3,.85,cur)*exp(-max(under,0.)/.1)*smoothstep(-.02,.02,under)*drift*.75*smoothstep(-.05,-.14,D.y);   // thinning out before it reaches the cone
  return vec4(vec3(.05,.04,.04)+vec3(.12,.035,.015)*exp(-(-D.y)/.18),a);}
vec3 fountain(vec2 P,float asp){                                    /* the lava fountain: a jet of incandescent clots out of the crater, white-gold in its core, orange, then red where they cool at its ragged, spreading top */
  vec2 V=vec2((.5-cam.x*.0105)*asp,Y0+.013);vec2 D=P-V;float h=-D.y;if(h<0.||h>.13||abs(D.x)>.08)return vec3(0.);
  float Hf=.085*(.86+.08*sin(t*1.3)+.05*sin(t*3.1+1.)+.04*sin(t*7.3));
  float wd=.0035+h*.2+h*h*2.2;                                       // narrow at the vent, fanning out toward the top
  float ang=(D.x-.004*sin(h*40.-t*2.))/wd;
  float lh=log(h+.003);
  float st=vn(vec2(ang*5.,lh*4.-t*2.6))*.5+vn(vec2(ang*13.+3.,lh*8.-t*4.5))*.32+vn(vec2(ang*31.+7.,lh*14.-t*7.))*.18;   // streaks of clots racing up
  float prof=exp(-ang*ang*1.3);
  float top=Hf*(.7+.5*vn(vec2(ang*2.5+t*.5,t*.8)));
  float hf=smoothstep(top,top*.45,h)*smoothstep(0.,.005,h);
  float I=prof*hf*(.25+1.5*st*st)*(1.+2.2*exp(-h/.012))*(1.-.45*smoothstep(.2*Hf,Hf,h));
  vec3 c=mix(vec3(.45,.04,.01),vec3(1.,.3,.04),smoothstep(.05,.35,I));c=mix(c,vec3(1.,.66,.22),smoothstep(.35,.8,I));c=mix(c,vec3(1.,.95,.8),smoothstep(.85,1.6,I));
  return c*I*1.5;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float x=uv.x,y=uv.y;vec2 P=vec2(x*asp,y);
  float cut=1.-smoothstep(.46,.64,y);                              /* the aurora fades out toward the horizon, behind the cone and the cloud */
  vec3 acc=vec3(0.);
  if(cut>.001){vec2 q=vec2((x-.5)*asp,(1.-y)-.32);
    float hw=.045*sin(q.x*13.+t*.22)+.022*sin(q.x*29.-t*.17+1.3)+.01*sin(q.x*61.+t*.3);
    acc=sheetsA(q+vec2(.02*sin(t*.11),hw),.3+.035*sin(t*.06)+.012*sin(t*.17),0.)*cut;
    if(y<.42)acc+=sheetsA(q+vec2(-.42+.02*sin(t*.09),.05+hw*.6),.85+.03*sin(t*.05),3.)*smoothstep(.42,.2,y)*.32;}
  vec3 sky=mix(vec3(.012,.012,.05),vec3(.07,.04,.16),smoothstep(0.,1.,1.-y));   /* a deep night, so the aurora and the fire burn against it */   /* a luminous violet night (the scene glows, as the benchmarks do), deepest high up */   /* a deep violet night, never black */
  sky+=vec3(.09,.2,.4)*smoothstep(.28,.6,y)+vec3(.05,.1,.16)*smoothstep(.5,.66,y);   /* blue hour toward the horizon, so the cone's skyline reads */
  sky+=vec3(.2,.1,.24)*smoothstep(.38,.6,y)*(1.-smoothstep(.62,.7,y));   /* a soft rose-violet glow low behind the volcano, in the sea of cloud's own colours: the cone stands against light, a clean dark silhouette, as Fuji does */
  acc*=2.7;
  float L=dot(acc,vec3(.33));acc*=smoothstep(.018,.075,L)*.8+.2;
  { float La=dot(acc,vec3(.33));vec3 hem=vec3(.25,1.35,.6),crown=vec3(1.2,.35,1.05);acc=mix(acc,La*mix(hem,crown,smoothstep(.4,.1,y))*1.25,.8); }   /* vivid: emerald at the hem, magenta at the crown, clashing with the fire's orange */   /* graded to the scene: green-teal at the hem (against the fire's orange), rose-violet higher up (with the sea of cloud and the red glow) */
  vec3 col=sky*(.75+.25*smoothstep(.01,.08,L))+acc*acc*7.5+acc*.75+pow(acc,vec3(3.))*18.;
  { float hi=smoothstep(.06,.22,L),spot=smoothstep(.36,.7,vn(vec2(x*asp*2.2+t*.015,y*1.3-t*.01)+7.));
    float xr=x*asp*38.+sin(y*4.+t*.35)*1.2;float rib=pow(smoothstep(.45,.95,vn(vec2(xr,y*1.8-t*.1))),1.5)*(.55+.45*vn(vec2(xr*.35,y*.7+t*.05)));
    col+=(acc*2.4+vec3(.24,.42,.47))*rib*hi*spot*.06; }
  col+=vec3(.05,.12,.35)*smoothstep(.05,.6,dot(acc,vec3(.33)))*.5;
  { float dk=1.-smoothstep(.02,.3,dot(acc,vec3(.4)));col+=(starfield(P,1.)*1.3+starfield(vec2(x*asp*1.7+3.1,y*1.7),.8)*.55)*dk*(1.-smoothstep(.3,.5,y)); }
  vec2 C=vec2((.5-cam.x*.0105)*asp,Y0+.01);float fl=.9+.06*sin(t*1.1)+.04*sin(t*2.6+1.);
  { vec2 g2=(P-C-vec2(.04,-.08))*vec2(1.,.8);col+=vec3(.42,.11,.12)*.2/(1.+pow(length(g2)/.16,2.))*fl; }   /* a wide low red glow in the air round the column */
  col=1.-exp(-col*1.25);col*=auroraCalm(UV().y);col=max(mix(vec3(dot(col,vec3(.3,.59,.11))),col,1.22),0.);   // richer colour throughout
  if(bk<.5){float v=(x-.5)*asp/HS;v*=1.+.85*exp(-v*v*2.2);float h=v<-.36?.99-(-.36-v)*.47:v>.4?.98-(v-.4)*.66:.96;float sk=Y0+(1.-h)*HS;   /* a plain cone and cloud until the painted ones are ready */
    if(y>sk){col=mix(vec3(.02,.026,.055),vec3(.24,.36,.55),smoothstep(.56,.64,y));col+=vec3(1.,.4,.1)*exp(-pow((x-.5)*asp/.03,2.)-pow((y-Y0-.008)/.006,2.))*.4;}}
  vec4 fo2=fallout(P,asp);col=mix(col,fo2.rgb,fo2.a);
  vec4 pc=plume(P,asp,col);
  col=col*pc.a+(1.-exp(-pc.rgb*1.4));                                /* the column over the sky: the sky dimmed by what the ash lets through, plus the light it scatters */
  vec3 fo=fountain(P,asp);col=1.-(1.-col)*exp(-fo*1.6);              /* the fountain in front of the column's foot */
  { vec2 g=(P-C)*vec2(1.,1.25);float r=length(g);col+=vec3(1.,.36,.1)*(.14/(1.+pow(r/.016,2.))+.05/(1.+pow(r/.07,2.)))*fl; }   /* its light in the air: a tight hot halo and a wider one */
  gl_FragColor=vec4(col+dith(),1.);}

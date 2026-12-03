/* Autumn: layered ranges in golden haze. A low sun at the left behind receding ranges; the far summit carries a soft rose alpenglow and the first snow;
   the middle ranges are forested spurs with crisp tree-line skylines (small crowns and spruce tips against the fog behind), their sunward flanks glowing in
   coherent stands of aspen gold, beech orange and crimson maple, spruce dark in the shaded gullies, fog lying only at each foot; a calm luminous valley mist
   where the balls play; a near ridge of backlit maple and beech crowns on slender trunks, rims translucent, mist glowing between them.
   variant 0: the ranges and spurs; variant 1: the valley mist; variant 2: the near ridge (each shifts by its own parallax). sunp.xy: the sun (screen fractions).
   The art was developed as a standalone key-art comp (h2) and ported unchanged: same noise, same coordinates (P = uv.x * aspect, uv.y) */
float sunG(vec2 uv){return exp(-length(vec2((uv.x-sunp.x)*asp,uv.y-sunp.y))*3.);}
vec3 hazeAt(vec2 uv){float g=sunG(uv);return mix(vec3(.78,.71,.82),vec3(1.,.85,.65),g);}
vec3 fogAt(vec2 uv){float g=sunG(uv);return mix(vec3(.80,.78,.88),vec3(1.,.90,.74),g);}
float prof(float x,float J){float sd=J*7.31+2.;float f=7.-J*.6;
  return .6*pow(vn(vec2(x*f,sd)),1.6)+.25*vn(vec2(x*f*2.3,sd+3.))+.1*vn(vec2(x*f*5.3,sd+7.))+.04*vn(vec2(x*f*13.,sd+9.));}
float profL(float x,float J){float sd=J*7.31+2.;float f=7.-J*.6;return .6*pow(vn(vec2(x*f,sd)),1.6)+.25*vn(vec2(x*f*2.3,sd+3.));}
float peakY(float ux){float dx=(ux-.655)*asp; // the far summit: a steep sunward face, a gentler east ridge with a shoulder
  float y=.402+(dx<0.?-dx*1.35:dx*.82)-.013*exp(-pow((dx-.055)/.016,2.))+.004*(ridge(vec2(ux*60.,1.),3)-.5);return y;}
vec4 ranges(vec2 uv,vec2 P){
  vec3 c=vec3(0.);float a=0.;float x=P.x;
  float base[5];base[0]=.555;base[1]=.60;base[2]=.64;base[3]=.678;base[4]=.712;
  float amp[5];amp[0]=.15;amp[1]=.10;amp[2]=.08;amp[3]=.065;amp[4]=.05;
  float fade[5];fade[0]=.80;fade[1]=.68;fade[2]=.52;fade[3]=.40;fade[4]=.30;
  for(int k=0;k<5;k++){float J=float(k);
    float t0=base[k]-amp[k]*prof(x,J);float pw=0.;
    if(k==0){float py=peakY(uv.x);pw=smoothstep(-.004,.012,t0-py);t0=min(t0,py);}
    float t=t0;
    if(k>=2){ // a crisp tree line: small crowns, and spruce tips where spruce stands
      float sm=smoothstep(.5,.62,vn(vec2(x*9.,J+31.)));
      t-=(.0032+.0024*(J-2.))*canopy(x+J*.21,150.-J*26.,J+3.)*(1.-.5*sm);
      t-=(.0055+.0035*(J-2.))*sm*conifer(x+J*.13,230.-J*40.,J+7.);}
    if(uv.y>t){float dd=uv.y-t;vec3 hz=hazeAt(uv);vec3 lc;
      if(k<2){lc=mix(vec3(.36,.25,.38),hz,fade[k]);
        if(pw>0.){float dx=(uv.x-.655)*asp;float sunward=smoothstep(.004,-.004,dx);float near=exp(-(uv.y-t0)/.05);
          float snow=smoothstep(.56,.68,fbm3(vec2(uv.x*55.,uv.y*48.))+.30*exp(-(uv.y-t0)/.015))*exp(-(uv.y-t0)/.035);
          vec3 rock=mix(vec3(.52,.44,.56),vec3(.86,.58,.60),sunward);vec3 sn=mix(vec3(.82,.82,.92),vec3(1.,.84,.82),sunward);
          vec3 pc=mix(rock,sn,snow*.7);pc+=vec3(1.,.62,.55)*sunward*exp(-dd/.006)*.35;   // the rose alpenglow on the face that meets the sun
          lc=mix(lc,mix(pc,hz,.52),near*pw);}}
      else{
        float dy=uv.y-t0;float wx=x+.10*fbm3(vec2(x*3.,dy*6.+J))-dy*.30;float f=17.-J*2.;
        float g=vn(vec2(wx*f,J*3.1))*.7+.3*vn(vec2(wx*f*2.2,J*5.3));
        float gx=vn(vec2((wx+.004)*f,J*3.1))*.7+.3*vn(vec2((wx+.004)*f*2.2,J*5.3))-g;
        float pl=(profL(x-.006,J)-profL(x+.006,J))*.67;
        float lit=clamp(.55-gx*1.6-pl*11.+.10*(g-.5),0.,1.);
        float stand=fbm3(vec2(wx*6.,dy*8.)+J*5.);
        vec3 aspen=vec3(.98,.74,.28),maple=vec3(.86,.25,.13),beech=vec3(.93,.50,.17),spruce=vec3(.16,.21,.18);
        vec3 leaf=mix(maple,beech,smoothstep(.43,.465,stand));leaf=mix(leaf,aspen,smoothstep(.56,.595,stand)); // coherent stands, soft but definite edges
        float gully=smoothstep(.45,.15,lit)*smoothstep(.45,.55,vn(vec2(wx*f*.5,J+9.)));leaf=mix(leaf,spruce,gully*.8);
        vec2 cq=vec2(x,uv.y*1.25)*(150.-J*22.);vec2 cw2=cq+vec2(fbm3(cq*.3),fbm3(cq*.3+5.))*1.4;vec2 ci=floor(cw2),cf=fract(cw2)-.5-(vec2(hs(ci),hs(ci+3.))-.5)*.6;
        float crown=smoothstep(.55,.1,length(cf))*(.4+.6*hs(ci+8.));float clit=clamp(.5-dot(cf,vec2(.7,.7))*1.6,0.,1.);
        float tex=mix(.55,clit,crown*.8)*1.1+.2*(fbm3(cq*.5)-.5);
        vec3 shade=leaf*vec3(.50,.42,.52)+vec3(.05,.05,.10);
        lc=mix(shade,leaf*(1.0+.08*lit),smoothstep(.1,.9,lit))*(.88+.22*tex*(.4+.6*lit));
        lc*=1.-.25*exp(-dd/.006)*(1.-exp(-dd/.0015));                      // the trees' own shade just under the tree line
        lc+=vec3(1.,.70,.40)*exp(-dd/.0025)*(.30+.35*sunG(uv));            // the tree line catches the sun
        lc=mix(lc,hz,fade[k]);}
      float m=smoothstep(t0+(k>=2?.022+.008*J:.008),t0+(k>=2?.075+.012*J:.06+.012*J),uv.y);lc=mix(lc,mix(fogAt(uv),hz,.4),m*(.66+.06*J)); // fog lies only at each foot
      c=lc;a=1.;}
  }
  return vec4(c,a);}
vec4 mistBand(vec2 uv,vec2 P){ // the valley mist where the balls play: luminous, calm, gently layered
  float mb=smoothstep(.70,.765,uv.y)*smoothstep(1.,.88,uv.y);float ms=fbm(vec2(P.x*3.-1.,uv.y*13.));
  return vec4(mix(fogAt(uv),vec3(1.,.93,.86),.32),mb*(.62+.28*ms));}
vec4 crown(vec2 uv,vec2 P,vec2 C,float R,float sd,vec3 leaf,inout float gap){ // one backlit crown: an asymmetric mass of lobes whose edge breaks into leaf clusters
  vec2 q=P-C;float d=9.;float ang=atan(q.y,q.x);
  for(int l=0;l<4;l++){float L=float(l);vec2 o=vec2(hs(vec2(sd,L))-.5,(hs(vec2(sd,L+5.))-.62)*.75)*R*1.05;float rl=R*(.52+.32*hs(vec2(sd,L+9.)));
    d=min(d,length((q-o)*vec2(1.,1.1))-rl);}
  float ac=(ang+3.1416)/6.2832*17.;float aid=floor(ac),af=fract(ac)*2.-1.;float bump=sqrt(max(0.,1.-af*af))*(.55+.45*hs(vec2(aid,sd)));
  d+=R*(.06*(vn(vec2(ang*5.+sd,sd))-.5)-.09*bump+.05+.025*(vn(vec2(ang*41.,sd+2.))-.5));       // leaf clusters along the edge
  float cov=smoothstep(px*1.5,-px*1.5,d);if(cov<=0.)return vec4(0.);
  vec2 Ld=normalize(vec2(-.62,-.78));float in2=clamp(-d/(R*.5),0.,1.);vec2 nq=normalize(q+vec2(0.,R*.15));float face=clamp(dot(nq,Ld)*.8+.3,0.,1.);
  // the clumps of leaves inside: overlapping round masses, the nearer (lower) one in front, each lit on its sunward rim and darker beneath
  vec2 g=q/R*2.1+sd;vec2 gi=floor(g);float best=-9.;vec2 bq=vec2(0.);float bd=1.;vec2 bid=gi;
  for(int j=-1;j<=1;j++)for(int i=-1;i<=1;i++){vec2 cc=gi+vec2(i,j);vec2 o=vec2(hs(cc+sd),hs(cc+sd+3.))*.7+.15;vec2 lq=g-cc-o;float rr=.62+.25*hs(cc+sd+6.);
    float an2=atan(lq.y,lq.x);float dl=length(lq)/(rr*(1.+.1*(vn(vec2(an2*5.,cc.x+cc.y*7.))-.5)));if(dl<1.&&cc.y+o.y>best){best=cc.y+o.y;bq=lq/rr;bd=dl;bid=cc;}}
  float crest=smoothstep(.55,.95,bd)*clamp(dot(normalize(bq+1e-4),Ld)*1.2,0.,1.);float under=smoothstep(.2,.9,bd)*clamp(dot(normalize(bq+1e-4),-Ld),0.,1.);
  gap=(best<-8.?1.:0.)*smoothstep(.15,.5,in2);
  vec3 inner=leaf*mix(.36,.19,smoothstep(-.4,.6,dot(q/R,-Ld)))+vec3(.035,.005,.01);vec3 glow=min(leaf*1.3+vec3(.16,.08,.0),vec3(1.));
  vec3 c=inner*(1.-.3*under);c=mix(c,glow*.7,crest*.42*(.3+.7*face)*(1.-in2*.45));
  float rim=exp(-max(-d,0.)/(R*.10))*face+.35*exp(-max(-d,0.)/(R*.30))*face;c=mix(c,glow,clamp(rim,0.,1.));c*=1.-.5*gap;
  return vec4(c,cov);}
vec4 nearRidge(vec2 uv,vec2 P){ // backlit crowns on slender trunks along a gently rising slope (higher on the left), mist glowing between them
  vec3 c=vec3(0.);float a=0.;float x=P.x;float ux=uv.x;
  // the ground slope at the very bottom: deep warm shade, a rim of light along its crest
  float gt=.915+.045*ux+.006*(vn(vec2(x*20.,4.))-.5)-.008*canopy(x,60.,12.);
  if(uv.y>gt){float dd=uv.y-gt;vec3 gcol=mix(vec3(.30,.12,.09),vec3(.18,.08,.07),smoothstep(0.,.06,dd));gcol+=vec3(1.,.55,.25)*exp(-dd/.004)*.35;gcol=mix(gcol,hazeAt(uv)*.7,.15*exp(-dd/.03));
    c=gcol;a=smoothstep(0.,px*2.,dd);}
  vec3 crim=vec3(.80,.17,.11),oran=vec3(.93,.42,.13),gold=vec3(.96,.60,.20),green=vec3(.30,.42,.17);
  // crowns back to front: each one centre (across as screen fraction, height), radius, seed, colour; trunks stand under some of them
  for(int i=0;i<9;i++){float I=float(i);
    float cxu=i==0?-.02:i==1?.20:i==2?.43:i==3?.66:i==4?.90:i==5?.08:i==6?.32:i==7?.58:1.02;
    float row=i<5?0.:1.;float base=.858+.042*cxu;
    float R=(row<.5?.046:.060)*(.78+.45*hs(vec2(I,2.)))*(1.22-.36*cxu)*(1.-.18*smoothstep(.3,0.,abs(cxu-.5))*(1.-row));       // bigger on the higher, left side
    float cy=base+(row<.5?.0:.05)+R*.3;
    vec3 leaf=i==2||i==7?gold:i==3?green:i==1||i==6||i==8?oran:crim;
    if(i==3)leaf=mix(green,gold,.18);
    leaf=mix(leaf,hazeAt(uv),row<.5?.22:.10);
    vec2 C=vec2(cxu*asp,cy);
    // a slender trunk under this crown, with a branch reaching up into it
    if(i==0||i==2||i==4||i==6){float tx=C.x+.004*(hs(vec2(I,6.))-.5)+(uv.y-cy)*(.05*(hs(vec2(I,7.))-.5));float w=.0034+.0014*row;
      float tr=smoothstep(w+px,w-px,abs(x-tx))*step(cy,uv.y);
      float bx=tx+(cy+R*.4-uv.y)*.55*(hs(vec2(I,8.))>.5?1.:-1.);float br=smoothstep(.0018+px,.0018-px,abs(x-bx))*step(cy-R*.2,uv.y)*step(uv.y,cy+R*.45);
      float tm=max(tr,br);vec3 tcol=mix(vec3(.11,.05,.05),hazeAt(uv)*.5,row<.5?.18:.06);c=mix(c,tcol,tm);a=max(a,tm);}
    float gap=0.;vec4 cr=crown(uv,P,C,R,I*3.7+1.,leaf,gap);
    vec3 cc=mix(cr.rgb,hazeAt(uv)*.8,row<.5?.16:.05);c=mix(c,cc,cr.a);a=max(a,cr.a);}
  return vec4(c,a);}
vec4 scene(vec2 uv,vec2 P){
  if(variant<.5) return ranges(uv,P);
  if(variant<1.5) return mistBand(uv,P);
  return nearRidge(uv,P);}

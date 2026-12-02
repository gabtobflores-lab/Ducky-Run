// Skybound, baked offline as a near-photoreal 3D scene (tools/bake/bake.js): enormous floating islands with eroded, stratified rock
// undersides, grass and forest on top, stone cities (towers, domes, walls, an arched bridge) at true scale, waterfalls pouring off the
// rims into mist, a volumetric cumulus sea below and towering cumulus on the horizon, warm afternoon sun from the right, cloud-bounce
// light on the undersides, shafts of light and island shadows in the haze, aerial perspective, ACES tonemap.
// Units: 1 = 10 m. Camera at the origin looking +z, a little down. variant 0 = colour, 1 = mask RGB (R water, G mist, B cloud), 2 = mask A in R.
const float ASP=1800./2600.;
const float CB=-250.,CT=-50.;                              // the cloud sea's base and nominal top
vec3 L=normalize(vec3(.80,.30,.52));                       // the sun: late afternoon, off frame to the right and a little ahead                       // the sun: afternoon, off frame to the right and a little ahead
float h3(vec3 p){p=fract(p*.1031);p+=dot(p,p.zyx+31.32);return fract((p.x+p.y)*p.z);}
float h2(vec2 p){vec3 p3=fract(vec3(p.xyx)*.1031);p3+=dot(p3,p3.yzx+33.33);return fract((p3.x+p3.y)*p3.z);}
float n3(vec3 p){vec3 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
  return mix(mix(mix(h3(i),h3(i+vec3(1,0,0)),f.x),mix(h3(i+vec3(0,1,0)),h3(i+vec3(1,1,0)),f.x),f.y),
             mix(mix(h3(i+vec3(0,0,1)),h3(i+vec3(1,0,1)),f.x),mix(h3(i+vec3(0,1,1)),h3(i+vec3(1,1,1)),f.x),f.y),f.z);}
float n2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h2(i),h2(i+vec2(1,0)),f.x),mix(h2(i+vec2(0,1)),h2(i+vec2(1,1)),f.x),f.y);}
float fbm3(vec3 p,int o){float f=0.,a=.5;for(int k=0;k<6;k++){if(k>=o)break;f+=a*n3(p);p=p*2.03+vec3(1.3,7.1,3.7);a*=.5;}return f;}
float fbm2(vec2 p,int o){float f=0.,a=.5;for(int k=0;k<6;k++){if(k>=o)break;f+=a*n2(p);p=p*2.03+vec2(1.7,9.2);a*=.5;}return f;}
float smax(float a,float b,float k){float h=clamp(.5+.5*(a-b)/k,0.,1.);return mix(b,a,h)+k*h*(1.-h);}
float smin(float a,float b,float k){float h=clamp(.5+.5*(b-a)/k,0.,1.);return mix(b,a,h)-k*h*(1.-h);}

// ---- the islands: centre (x, top height, z), (radius, depth, seed, how much town), kind (type, stretch, turn, tilt of the underside) ----
// types: 0 classic chunk, 1 broad flat mesa, 2 long ridge, 3 a cluster of rock spires
const int NI=14;
void isl(int i,out vec3 c,out vec4 m,out vec4 k){k=vec4(0.,1.,0.,.25);
  if(i==0){c=vec3(-50.,-34.,124.);m=vec4(46.,62.,1.3,.85);k=vec4(0.,1.,0.,.3);}          // hero: near left, a terraced town in its forest
  else if(i==1){c=vec3(84.,50.,345.);m=vec4(56.,48.,2.7,.5);k=vec4(1.,1.,0.,.35);}        // right, above the eye: a broad mesa, a waterfall off its rim
  else if(i==2){c=vec3(-60.,70.,1300.);m=vec4(85.,60.,4.1,.3);k=vec4(1.,1.,0.,.2);}       // far centre: a flat mass, soft in the haze
  else if(i==3){c=vec3(215.,-28.,1180.);m=vec4(60.,80.,5.9,.4);k=vec4(2.,2.4,.5,.3);}     // far right: a long ridge
  else if(i==4){c=vec3(-330.,64.,1560.);m=vec4(115.,140.,7.3,.4);k=vec4(0.,1.,0.,.45);}   // far left, high
  else if(i==5){c=vec3(120.,-8.,2650.);m=vec4(180.,150.,8.8,.5);k=vec4(1.,1.,0.,.3);}     // the great far mesa
  else if(i==6){c=vec3(-104.,150.,470.);m=vec4(30.,52.,10.2,.3);k=vec4(2.,2.,.35,.45);}    // high above on the left: seen from below, its underside swept aside
  else if(i==7){c=vec3(150.,-34.,420.);m=vec4(24.,34.,11.6,0.);k=vec4(3.,1.,0.,.2);}      // right: a cluster of rock spires
  else if(i==8){c=vec3(-330.,22.,1050.);m=vec4(40.,52.,13.1,.4);k=vec4(0.,1.,0.,.35);}    // left: the viaduct's far end
  else if(i==9){c=vec3(300.,38.,760.);m=vec4(36.,50.,14.7,.3);k=vec4(2.,2.,-.6,.4);}      // mid right, high: a ridge
  else if(i==10){c=vec3(-240.,28.,820.);m=vec4(62.,72.,16.3,1.);k=vec4(1.,1.,0.,.3);}     // mid left: the citadel
  else if(i==11){c=vec3(-470.,10.,2150.);m=vec4(70.,110.,17.9,0.);k=vec4(3.,1.,0.,.3);}   // far left: tall spires
  else if(i==12){c=vec3(-1150.,760.,3900.);m=vec4(430.,620.,19.3,.2);k=vec4(0.,1.,0.,.45);} // colossal, far left: scale
  else {c=vec3(1500.,1150.,5200.);m=vec4(560.,700.,21.7,0.);k=vec4(0.,1.,0.,.35);}         // colossal, far right, behind the clouds
}
int OCT=4;                    // detail of the rock, lowered with distance
float gMat=0.;                // material of the last hit: 0 rock 1 grass 2 tree 3 wall 4 roof 5 dome 6 spire 7 terrace riser
float gId=0.;
float gLim=1e9;               // a step limit for grid cells (kept apart from the distance, so it can never fake a hit)
float gTer=0.;                // terraces on this island's outer slopes
// the top surface of an island (local coords): gentle hills, sloping down at the rim; on the hero, stepped into terraces
float topH(vec2 q,float R,float sd){float r=length(q)/R;float h=4.*(fbm2(q*.03+sd,4)-.5)-3.5*r*r*r*r+1.;
  if(gTer>.5){float st=1.15,f=fract(h/st);float hs=(floor(h/st)+smoothstep(.82,1.,f))*st;h=mix(h,hs,smoothstep(.42,.55,r));}
  return h;}
float islandD(vec3 p,vec3 c,vec4 m,vec4 k,out float mat){
  vec3 q=p-c;float R=m.x,D=m.y,sd=m.z;mat=0.;float E=k.y;
  float bb=length(q*vec3(1.,1.15,1.)+vec3(0.,D*.42,0.))-max(R*1.75*E,D*.75)-(k.x>2.5?40.:8.);if(bb>6.)return bb;
  gTer=sd<1.5?1.:0.;
  vec2 qr=vec2(cos(k.z)*q.x+sin(k.z)*q.z,-sin(k.z)*q.x+cos(k.z)*q.z);              // ridge frame
  vec2 qe=vec2(qr.x/E,qr.y);
  float s0=clamp(-q.y/D,0.,1.);
  vec2 tilt=vec2(cos(sd*5.),sin(sd*5.))*k.w*R*s0*s0;                               // the underside swept to one side
  vec2 qs=qe-tilt;
  float r=length(qs),an=atan(qs.y,qs.x);
  float lob=n2(vec2(an*2.2+sd,sd))-.5+.35*(n2(vec2(an*7.+sd*2.,sd))-.5);
  float Dl=D*(.6+.6*n2(vec2(an*1.9+sd*3.,1.7))+.25*(n2(vec2(an*5.+sd,4.))-.5));
  float s=clamp(-q.y/Dl,0.,1.);
  float prof;
  if(k.x>.5&&k.x<1.5)prof=R*(1.+.3*lob)*pow(max(1.-pow(s,2.6),0.),.55);          // mesa: sheer walls, a blunt broken base
  else prof=R*(1.+.35*lob)*pow(1.-s,.68+.32*fract(sd*.37))*(1.+.14*(1.-s)*(1.-s))*(1.+.07*sin(s*6.+sd));
  float fs=clamp(55./R,.1,1.);vec3 qf=q*fs;                                          // big islands carry proportionally big crags
  float fl=fbm3(vec3(qf.x*.05,qf.y*.012,qf.z*.05)+sd,OCT);                         // vertical fluting: rain-carved columns
  float ch=fbm3(qf*.11+sd*1.7,OCT>2?2:1);                                          // chunky blocks
  float strata=smoothstep(.35,.6,fract((qf.y+.18*qf.x-.1*qf.z)*.075+fl*.9));
  float big=n3(qf*.022+sd*2.3);prof*=(.72+.56*big*mix(.4,1.,s));
  prof*=.78+.42*fl+.1*ch-.035*strata*(1.-s);
  float dSide=(r-prof)*.45*min(1.,1./E+.25);
  float ht=topH(qe,R,sd);
  if(k.x>1.5&&k.x<2.5)ht+=7.*(1.-smoothstep(0.,1.,length(qe)/R));                 // a ridge rises along its spine
  float dTop=q.y-ht;
  float d=smax(dSide,dTop,1.4);
  d=max(d,-(q.y+Dl+2.));
  if(dTop>-1.6&&r<prof-1.)mat=1.;
  // rock spires: pinnacles standing up out of the mass
  if(k.x>2.5){for(int j=0;j<5;j++){float fj=float(j);vec2 o=vec2(cos(fj*1.9+sd),sin(fj*1.9+sd))*R*(.15+.5*fract(fj*.37+sd));
      float Hs=R*(1.1+1.4*fract(fj*.61+sd*.3)),rs=R*(.16+.12*fract(fj*.73+sd));float y=q.y-ht;
      float yy=clamp(y/Hs,0.,1.);float rad=rs*pow(1.-yy,.7)*(.8+.4*fl)+.4;
      float dsp=max((length(q.xz-o)-rad)*.5,max(-y-Dl*.5,y-Hs*(.92+.08*ch)));
      if(dsp<d){d=dsp;mat=(y>Hs*(.9+.08*ch)-1.2)?1.:0.;}}}
  // trees: forest patches and scattered trees on the grass (5-10 m crowns), and gardens between the houses
  if(R<150.&&q.y>ht-2.&&q.y<ht+4.){float ts=2.2;vec2 cell=floor(q.xz/ts);vec2 o=vec2(h2(cell+sd),h2(cell+sd+3.1));vec2 ctr=(cell+.15+.7*o)*ts;
    float rr=length(ctr)/R,city=m.w>.05?1.-smoothstep(.5*m.w,.6*m.w+.04,rr):0.;
    float fo=n2(ctr*.045+sd*2.)+.25*n2(ctr*.2+sd);
    float terr=gTer*smoothstep(.45,.55,rr)*(1.-step(.82,fo));                      // the terraces are farmed, not wooded
    float keep=(fo>.55-.08*(1.-city)?1.:0.)+(h2(cell+sd+9.)>.86?1.:0.);keep*=step(length(ctr),prof-2.5)*(1.-city*.55)*step(.12,h2(cell+sd+5.5))*(1.-terr);
    if(keep>.5){float tr=.4+.65*h2(cell+sd+7.)*h2(cell+sd+8.3)+.2*fo;float th=topH(ctr,R,sd);
      vec3 tq=vec3(q.x-ctr.x,q.y-th-tr*1.05,q.z-ctr.y);float dt=length(tq/vec3(1.,1.15+.4*h2(cell+sd+2.2),1.))*.8-tr+(n3(q*1.7+sd)-.5)*.45*tr;
      if(dt<d){d=dt;mat=2.;}}
    gLim=min(gLim,ts*.5-max(abs(q.x-(cell.x+.5)*ts),abs(q.z-(cell.y+.5)*ts))+.5);}
  // the town: houses thinning out into the woods, a few towers and domed halls; on the citadel a ring wall and many towers
  if(R<150.&&m.w>.05&&r<R*.7&&q.y<ht+24.&&q.y>ht-2.){
    float cs=2.8;vec2 cell=floor(q.xz/cs);vec2 lc=q.xz-(cell+.5)*cs;vec2 cc=(cell+.5)*cs;float rr=length(cc)/R;
    float hh=h2(cell+sd*1.9),hk=h2(cell+sd+4.4),base=topH(cc,R,sd);
    float street=step(.12,abs(fract(cc.x/(cs*4.)+.0)-.5))*step(.12,abs(fract(cc.y/(cs*5.))-.5));
    float thin=.1+.65*smoothstep(.2*m.w,.55*m.w,rr)+.25*n2(cc*.08+sd);                // dense at the heart, scattered at the edge
    float cit=step(.95,m.w);
    if(rr<.55*m.w+.02&&hh>thin&&street>.5){
      float hgt=.9+1.4*hk+1.8*(1.-rr/(.55*m.w+.02))+2.*cit;
      vec2 bs=vec2(.6+.45*h2(cell+sd+1.),.6+.45*h2(cell+sd+2.));
      vec3 bq=vec3(lc.x,q.y-base,lc.y);
      float db;float mt=3.;
      if(hh>.95-.08*cit){ // a slender round tower with a cone roof
        float tr=.45+.2*cit,th=hgt*1.5+3.+3.*cit;float dc=max(length(bq.xz)-tr,abs(bq.y-th*.5)-th*.5);
        float rh=bq.y-th;float dr=max(length(bq.xz)-(tr*1.4)*(1.-clamp(rh/2.4,0.,1.)),max(-rh,rh-2.4))*.7;
        db=dc;if(dr<db){db=dr;mt=4.;}
      }else if(hh>.89-.06*cit){ // a domed hall
        float dd=max(length(bq.xz)-.95,abs(bq.y-.9)-.9);float ds=length(bq-vec3(0.,1.8,0.))-.95;
        db=dd;if(ds<db){db=ds;mt=5.;}
      }else{ // a house or hall with a hipped roof
        float dw=max(max(abs(bq.x)-bs.x,abs(bq.z)-bs.y),abs(bq.y-hgt*.5)-hgt*.5);
        float rh=bq.y-hgt;float dr=max(max(abs(bq.x)-bs.x*1.1+rh*.95,abs(bq.z)-bs.y*1.1+rh*.95),max(-rh,rh-1.1));
        db=dw;if(dr<db){db=dr;mt=4.;}
      }
      if(db<d){d=db;mat=mt;gId=hk;}
    }
    // the keep: a round tower with a spire, and a dome beside it (taller on the citadel)
    {vec3 kq=vec3(q.x,q.y-topH(vec2(0.),R,sd),q.z);float kh=5.+3.*m.w+7.*cit;
      float dk=max(length(kq.xz)-1.4-.6*cit,abs(kq.y-kh*.5)-kh*.5);
      float sh=kq.y-kh;float dsp=max(length(kq.xz)-(1.7+.6*cit)*(1.-clamp(sh/5.5,0.,1.)),max(-sh,sh-5.5))*.6;
      vec3 dq=kq-vec3(3.6,0.,1.5);float dd=max(length(dq.xz)-2.4,abs(dq.y-1.8)-1.8),ds=length(dq-vec3(0.,3.6,0.))-2.4;
      if(dk<d){d=dk;mat=3.;}if(dsp<d){d=dsp;mat=6.;}if(dd<d){d=dd;mat=3.;}if(ds<d){d=ds;mat=5.;}}
    if(cit>.5){float wr=R*.58+2.;float wb=topH(normalize(q.xz+1e-4)*wr,R,sd);float dw=max(abs(r-wr)-.35,abs(q.y-wb-1.)-2.2);
      float ta=6.28318/22.;float a2=mod(an+ta*.5,ta)-ta*.5;vec2 tp=vec2(cos(a2),sin(a2))*r-vec2(wr,0.);float dt=max(length(tp)-1.,abs(q.y-wb-1.8)-3.4);
      if(dw<d){d=dw;mat=3.;}if(dt<d){d=dt;mat=3.;}}
    float bnd=cs*.5-max(abs(lc.x),abs(lc.y));gLim=min(gLim,bnd+.3);
  }
  // terrace risers: drystone walls where the stepped slope drops
  if(gTer>.5&&mat==1.){float hh2=4.*(fbm2(q.xz*.03+sd,4)-.5)-3.5*pow(length(q.xz)/R,4.)+1.;float f=fract(hh2/1.15);
    if(f>.8&&length(q.xz)/R>.45)mat=7.;}
  return d;
}
// the long arched viaduct between the citadel and its neighbour (left of the centre lane)
const vec3 BR0=vec3(-259.,26.9,866.),BR1=vec3(-318.,20.8,1020.);
float bridgeD(vec3 p){vec3 ab=BR1-BR0;float l=length(ab.xz);vec2 dir=ab.xz/l;vec3 q=p-BR0;
  float u=dot(q.xz,dir),v=dot(q.xz,vec2(-dir.y,dir.x));
  float bnd=max(abs(v)-4.,max(-u-4.,u-l-4.));if(bnd>3.)return bnd;
  float s=clamp(u/l,0.,1.);
  float yc=mix(0.,ab.y,s)+5.*sin(3.14159*s);                                       // a long, gentle arch
  float y=q.y-yc;
  float deck=max(max(abs(v)-1.3,abs(y+.4)-.5),max(-u,u-l));
  float rail=max(max(abs(abs(v)-1.2)-.15,abs(y+.1)-.45),max(-u,u-l));
  float span=l/9.;float uu=mod(u,span)-span*.5;                                    // arches under the deck
  float wall=max(max(abs(v)-.9,y+.3),max(-u,u-l));wall=max(wall,-(length(vec2(uu,(y+5.)*1.3))-span*.4));wall=max(wall,-y-7.);
  return min(min(deck,rail),wall);}
float map(vec3 p){float d=1e9,best=0.;gMat=0.;gLim=1e9;
  for(int i=0;i<NI;i++){vec3 c;vec4 m,k;isl(i,c,m,k);float mt;float di=islandD(p,c,m,k,mt);if(di<d){d=di;best=mt;}}
  float db=bridgeD(p);if(db<d){d=db;best=3.;}
  gMat=best;return d;}
vec3 nrm(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*map(p+k.xyy*e)+k.yyx*map(p+k.yyx*e)+k.yxy*map(p+k.yxy*e)+k.xxx*map(p+k.xxx*e));}
float softSh(vec3 p,float k){float r=1.,t=.6;for(int i=0;i<56;i++){float h=map(p+L*t);r=min(r,k*h/t);if(r<.01)break;t+=clamp(h*.8,.4,25.);if(t>700.)break;}return clamp(r,0.,1.);}
float ao(vec3 p,vec3 n){float o=0.,w=1.;for(int i=1;i<6;i++){float h=float(i)*1.4;o+=w*(h-map(p+n*h));w*=.6;}return clamp(1.-o*.12,0.,1.);}

// ---- island shadows in the air and on the clouds (each island as a soft cone of shadow) ----
float islShadow(vec3 p){float v=1.;for(int i=0;i<NI;i++){vec3 c;vec4 m,k;isl(i,c,m,k);vec3 o=c-vec3(0.,m.y*.32,0.);vec3 w=o-p;float tt=dot(w,L);if(tt<0.)continue;
  float dl=length(w-L*tt);v*=mix(1.,smoothstep(m.x*.45,m.x*.95,dl),.92);}return v;}

// ---- the sky ----
vec3 skyC(vec3 rd){float y=max(rd.y,0.),mu=dot(rd,L);
  vec3 zen=vec3(.07,.20,.52),mid=vec3(.22,.43,.78),hor=vec3(.74,.83,.93);
  vec3 c=mix(hor,mid,smoothstep(0.,.22,y));c=mix(c,zen,smoothstep(.15,.9,y));        // deep blue overhead, pale at the horizon
  c=mix(c,vec3(1.,.87,.68),.42*pow(max(mu,0.),3.)*(1.-y));                           // warm near the sun
  c+=vec3(1.,.80,.55)*(.20*pow(max(mu,0.),10.)+.55*pow(max(mu,0.),90.));
  if(rd.y<0.)c=mix(hor*.95,c,exp(rd.y*8.));
  return c;}
vec3 cirrus(vec3 rd,vec3 c){if(rd.y<.02)return c;vec2 P=rd.xz/rd.y*900.;float n=fbm2(P*vec2(.0012,.004)+vec2(.3,1.1),5);float n2v=fbm2(P*vec2(.003,.012)+5.,4);
  float a=smoothstep(.55,.85,n)*(.6+.4*n2v)*smoothstep(.02,.18,rd.y)*.55;float mu=dot(rd,L);
  return mix(c,vec3(1.,.96,.9)*(1.05+.6*pow(max(mu,0.),6.)),a);}

// ---- the clouds ----
float towerD(vec3 p,vec3 c,float Rt,float top){vec3 q=p-c;float h=(p.y-CB)/(top-CB);if(h<0.||h>1.05)return 0.;
  float r=length(q.xz);float rad=Rt*(1.-.55*h*h)*(1.+.25*(n2(vec2(atan(q.z,q.x)*3.,h*4.))-.5));if(r>rad*1.35)return 0.;
  return clamp((rad-r)/rad*2.2+(fbm3(p*.012,3)-.55)*2.2,0.,1.)*smoothstep(1.03,.85,h);}
float seaTop(vec2 xz){vec2 w=vec2(fbm2(xz*.0019,2),fbm2(xz*.0019+7.,2))*160.;vec2 q=xz+w;
  float b=fbm2(q*.0042,4);                                                          // the big billows, 1-3 km across
  float dome=1.-abs(fract(q.x*.0016+.5*sin(q.y*.0013))-.5)*0.;                      // (kept simple)
  return CB+55.+125.*smoothstep(.3,.85,b)+28.*(n2(q*.013)-.5);}
float cloudD(vec3 p,int o){float d=0.;
  if(p.y<-18.&&p.y>CB-5.){float H=seaTop(p.xz);float h=H-p.y;
    if(h>-40.){float e=(fbm3(p*vec3(.026,.032,.026),o>3?3:2)-.5)*42.+(o>4?(n3(p*.11)-.5)*12.:0.);    // cauliflower erosion of the surface
      d=clamp((h+e)/7.,0.,1.)*smoothstep(CB,CB+45.,p.y);}}
  // towering cumulus on the horizon
  d=max(d,towerD(p,vec3(-760.,0.,1750.),240.,300.));
  d=max(d,towerD(p,vec3(720.,0.,1550.),180.,220.));
  d=max(d,towerD(p,vec3(1100.,0.,3200.),380.,420.));
  d=max(d,towerD(p,vec3(-260.,0.,3600.),420.,250.));
  return d;}

vec3 fogCol(vec3 rd){vec3 c=skyC(vec3(rd.x,max(rd.y,0.)*.7,rd.z));return mix(c,mix(vec3(.72,.82,.94),vec3(1.,.88,.72),.55*pow(max(dot(rd,L),0.),2.)),.3);}
float fogA(float t){return 1.-exp(-t*.00031);}

void main(){
  vec3 accC=vec3(0.),accM=vec3(0.);int n=int(SS);
  for(int j=0;j<3;j++)for(int i=0;i<3;i++){if(i>=n||j>=n)continue;
    vec2 o=(vec2(float(i),float(j))+.5)/SS+(vec2(h2(gl_FragCoord.xy+float(i*7+j)),h2(gl_FragCoord.xy*1.3+float(i+j*5)))-.5)/SS*.6;
    vec2 fc=gl_FragCoord.xy-.5+o;vec2 uv=fc/res;                                      // uv: (0,0) bottom left
    float fy=.86;                                                                      // tan(half vertical fov) ~ 45 deg
    vec3 rd=normalize(vec3((uv.x-.5)*2.*fy*ASP,(uv.y-.5)*2.*fy,1.));
    float pit=-.06;rd=vec3(rd.x,rd.y*cos(pit)+rd.z*sin(pit),-rd.y*sin(pit)+rd.z*cos(pit));
    vec3 ro=vec3(0.,0.,0.);
    // --- solid geometry ---
    float t=2.,tHit=-1.,mat=0.;float nst=0.;vec3 dbgN=vec3(0.);
    for(int k=0;k<420;k++){nst+=1.;vec3 p=ro+rd*t;OCT=t<400.?5:t<1200.?4:t<2500.?3:2;float d=map(p);if(d<min(.0012*t+.01,2.5)){tHit=t;mat=gMat;break;}t+=min(d*.7,max(gLim,.04));if(t>9000.)break;}
    // --- waterfalls (analytic curtains facing the camera) ---
    float wA=0.;vec3 wC=vec3(0.);float mist=0.;float tW=1e9;
    for(int w=0;w<4;w++){vec3 W;float wid,len;
      if(w==0){W=vec3(-18.6,-38.6,84.5);wid=1.6;len=70.;}
      else if(w==1){W=vec3(62.,46.,292.);wid=2.2;len=120.;}
      else if(w==2){W=vec3(-213.,24.5,766.);wid=2.4;len=80.;}
      else{W=vec3(-297.,60.,1455.);wid=3.5;len=140.;}
      vec3 nw=normalize(vec3(W.x,0.,W.z));float dn=dot(rd,nw);if(dn<=0.)continue;float tw=dot(W,nw)/dn;if(tw<0.)continue;
      if(tHit>0.&&tw>tHit)continue;
      vec3 H=rd*tw;vec3 tg=normalize(vec3(-nw.z,0.,nw.x));float u=dot(H-W,tg),v=W.y-H.y;
      if(v<-.5||v>len)continue;float sp=v/len;
      float hw=wid*(1.+1.8*sp)+.4*sin(v*.08+float(w));
      float ue=u+.8*sin(v*.03+float(w)*2.)*sp+(fbm2(vec2(v*.08,float(w)*3.),3)-.5)*hw*.6;float edge=smoothstep(hw,hw*.35,abs(ue));
      float streak=fbm2(vec2(u*1.6,v*.06-u*.1)+float(w)*9.,4);
      float a=edge*smoothstep(-.5,.6,v)*(1.-smoothstep(.4,1.,sp))*clamp(.25+1.1*streak*streak,0.,1.)*.9;
      float spray=smoothstep(.35,1.,sp)*smoothstep(hw*2.2,0.,abs(u))*(.5+.5*fbm2(vec2(u*.4,v*.05)+3.,3));
      a=clamp(a,0.,1.);
      vec3 lit=vec3(1.,.95,.86)*1.6*(.6+.4*streak),shd=vec3(.55,.66,.80)*1.1;
      float side=clamp(dot(tg,L)*.5+.6,0.,1.);
      vec3 col=mix(shd,lit,side*(1.-.5*sp))*(1.-.3*sp);
      float fa=fogA(tw);col=mix(col,fogCol(rd),fa);
      if(tw<tW){tW=tw;}
      wC=mix(wC,col,a*(1.-wA));wA=wA+a*(1.-wA);mist=max(mist,spray);}
    // --- surface shading ---
    vec3 sc;float glint=0.;
    if(tHit>0.){vec3 p=ro+rd*tHit;float e=max(.02,tHit*.0012);OCT=tHit<400.?5:tHit<1200.?4:tHit<2500.?3:2;vec3 nn=nrm(p,e);map(p);mat=gMat;
      float sh=softSh(p+nn*.08*max(1.,tHit*.01),10.)*islShadow(p+L*30.);
      float oc=ao(p,nn);
      if(variant>10.5){dbgN=vec3(nn*.5+.5)*vec3(1.,1.,0.)+vec3(0.,0.,sh);}
      vec3 alb;float spec=0.;
      // which island: for rock colour variation
      if(mat<.5){float gfs=tHit>2500.?.15:1.;vec3 pp=p*gfs;float fl=fbm3(vec3(pp.x*.05,pp.y*.012,pp.z*.05),4),bands=fract((pp.y+.18*pp.x-.1*pp.z)*.075+fl*.9+.3*n2(pp.xz*.01));
        alb=mix(vec3(.50,.40,.31),vec3(.66,.56,.44),smoothstep(.2,.8,fbm3(pp*.08,3)));
        alb=mix(alb,vec3(.36,.27,.21),smoothstep(.5,.62,bands)*.7);                   // iron-stained bands
        alb=mix(alb,vec3(.70,.65,.57),smoothstep(.85,.95,bands)*.6);                  // pale limestone beds
        alb*=.82+.3*n2(vec2(atan(p.z,p.x)*60.*gfs,pp.y*.03));                              // rain streaks
        alb=mix(alb,vec3(.20,.26,.14),smoothstep(.62,.8,nn.y)*.8);                    // moss on ledges
        // hanging roots just under the rim
        float rim=0.;for(int i=0;i<NI;i++){vec3 c;vec4 m,k;isl(i,c,m,k);float dy=p.y-(c.y-1.);float rr=length(p.xz-c.xz);if(rr<m.x*1.6)rim=max(rim,smoothstep(-16.,-1.,dy)*smoothstep(1.,-1.,dy));}
        float roots=smoothstep(.55,.85,n2(vec2(atan(p.z-150.,p.x+60.)*240.,0.)+vec2(0.,p.y*.02)))*rim;
        alb=mix(alb,vec3(.13,.11,.08),roots*.8);
        alb=mix(alb,vec3(.18,.25,.10),rim*.35);
      }else if(mat<1.5){alb=mix(vec3(.07,.09,.04),vec3(.15,.17,.08),fbm2(p.xz*.12,4));alb*=.8+.4*n2(p.xz*.9);alb=mix(alb,vec3(.22,.25,.11),smoothstep(.55,.75,fbm2(p.xz*.03+2.,3))*.4);alb=mix(alb,vec3(.42,.38,.24),smoothstep(.65,.8,fbm2(p.xz*.05+4.,3))*.5);
        if(p.z<220.&&p.x<0.&&length(p.xz-vec2(-50.,124.))>46.*.45){float fld=step(.5,fract(dot(p.xz,vec2(.7,.7))*.9+fbm2(p.xz*.05,2)));alb=mix(alb,mix(vec3(.24,.27,.10),vec3(.46,.40,.20),fld),.7);}}
      else if(mat>6.5){alb=vec3(.52,.47,.39)*(.8+.3*n2(p.xz*2.));}
      else if(mat<2.5){float lf=fbm3(p*.9,3);alb=mix(vec3(.05,.10,.04),vec3(.16,.24,.08),lf);alb=mix(alb,vec3(.20,.20,.07),smoothstep(.6,.8,fbm3(p*.12,2))*.4);nn=normalize(nn+(vec3(fbm3(p*1.3,2),fbm3(p*1.3+5.,2),fbm3(p*1.3+9.,2))-.5)*.9);}
      else if(mat<3.5){alb=vec3(.60,.56,.50)*(.85+.25*n2(p.xz*.5+p.y));
        alb*=1.-.12*step(.6,fract(p.y*1.3))*(1.-step(.5,nn.y));}
      else if(mat<4.5){alb=gId<.5?vec3(.21,.24,.28):mix(vec3(.50,.28,.19),vec3(.42,.31,.25),gId);alb*=.85+.25*step(.5,fract(p.y*3.));spec=.25;}
      else if(mat<5.5){alb=vec3(.30,.50,.46);spec=.5;}
      else if(mat<6.5){alb=vec3(.40,.42,.44);spec=.3;}
      else {alb=vec3(.5,.45,.38);}
      vec3 sunC=vec3(1.,.80,.56)*4.3;
      vec3 skyA=vec3(.36,.52,.86)*.72;
      vec3 bnc=vec3(.95,.92,.88)*.85;                                                // light thrown up by the cloud sea
      float dif=max(dot(nn,L),0.);
      vec3 lin=sunC*dif*sh+skyA*(.55+.45*nn.y)*oc+bnc*clamp(-nn.y*.8+.2,0.,1.)*oc*smoothstep(80.,-200.,p.y-CT)
              +sunC*.10*clamp(dot(nn,normalize(vec3(-L.x,0.,-L.z))),0.,1.)*oc;     // a faint bounce from the lit side
      sc=alb*lin;
      vec3 hv=normalize(L-rd);float sp=pow(max(dot(nn,hv),0.),mat>5.5?60.:30.)*spec*sh;sc+=sunC*sp*.5;glint=sp*step(4.5,mat);
      // aerial perspective with the island shadows carving the haze
      float fa=fogA(tHit)*mix(1.,exp(-max(p.y,0.)/1300.),.8);sc=mix(sc,fogCol(rd)*(.8+.2*islShadow(ro+rd*tHit*.5)),fa);   // thinner air aloft
    }else{sc=cirrus(rd,skyC(rd));}
    // --- clouds, in front of whatever was hit ---
    float tEnd=tHit>0.?tHit:9000.;vec3 cc=vec3(0.);float T=1.;
    {float ta=1e9,tb=0.;
      if(rd.y<-1e-4){ta=(-18.-ro.y)/rd.y;tb=(CB-5.-ro.y)/rd.y;}                     // the sea slab
      for(int k=0;k<4;k++){vec3 tc;float tr;                                         // the towers' bounding cylinders
        if(k==0){tc=vec3(-760.,0.,1750.);tr=240.;}else if(k==1){tc=vec3(720.,0.,1550.);tr=180.;}else if(k==2){tc=vec3(1100.,0.,3200.);tr=380.;}else{tc=vec3(-260.,0.,3600.);tr=420.;}
        vec2 oc=ro.xz-tc.xz,dd=rd.xz;float A=dot(dd,dd),B=dot(oc,dd),C=dot(oc,oc)-tr*tr*1.9;float D=B*B-A*C;
        if(D>0.){float sq=sqrt(D);ta=min(ta,max((-B-sq)/A,0.));tb=max(tb,(-B+sq)/A);}}
      tb=min(tb,min(tEnd,9000.));
      float jit=h2(gl_FragCoord.xy*1.731+o*97.13);float tt=ta+max(1.6,ta*.006)*jit;float mu=dot(rd,L);float hg1=(1.-.36)/pow(1.+.36-1.2*mu,1.5),hg2=(1.-.09)/pow(1.+.09+.6*mu,1.5);float ph=(.7*hg1+.3*hg2)*.25/3.14159*4.+.08;
      for(int k=0;k<300;k++){if(tt>tb||T<.015||variant>8.5)break;float dt=max(1.6,tt*.006);vec3 p=ro+rd*tt;
        int oc=tt<500.?5:tt<2000.?4:3;float d=cloudD(p,oc);
        if(d>.003){float ls=0.,st=4.;for(int j=0;j<6;j++){ls+=cloudD(p+L*st,3)*st;st*=1.7;}
          float lt=exp(-ls*.055),ms=max(lt,.4*exp(-ls*.012));float powder=1.-exp(-d*5.);
          float hy=clamp((p.y-CB)/(CT-CB+120.),0.,1.);
          float ish=islShadow(p);
          vec3 S=vec3(1.,.88,.70)*4.4*ms*ph*mix(.5,1.,powder)*ish+vec3(.42,.56,.86)*(.32+.68*hy)*(.5+.5*lt)*.78+vec3(.9,.86,.8)*.04*(1.-hy);
          S=mix(S,fogCol(rd),fogA(tt));
          float ext=d*.42*dt;float a=1.-exp(-ext);cc+=T*S*a;T*=1.-a;}
        else{tt+=dt*1.7;continue;}
        tt+=dt;}}
    float cA=1.-T;
    if(variant>10.5){accM+=dbgN;continue;}
    if(variant>9.5){accM+=vec3(tHit>0.?1.:0.,nst/420.,0.);continue;}
    // composite: clouds over (waterfall over surface) — the waterfalls sit nearer than the cloud sea they fall into
    vec3 base=mix(sc,wC,wA);
    vec3 col=cc+T*base;
    // spray / mist at the waterfalls' feet
    col=mix(col,vec3(.92,.94,.96)*1.2,mist*.55);
    // haze shafts: light in the air, broken by the islands' shadows
    {float sh=0.;for(int k=0;k<20;k++){float tk=(float(k)+h2(gl_FragCoord.xy*.7+float(k)))*min(tEnd,3000.)/20.;sh+=islShadow(ro+rd*tk);}sh/=20.;
      float mu=max(dot(rd,L),0.);col+=vec3(1.,.85,.62)*(.04+.22*pow(mu,6.))*(sh-.55)*fogA(min(tEnd,3000.))*1.4;}
    // tone and grade
    col*=1.05;
    col=1.-exp(-col*1.6);                                                              // gentle filmic shoulder
    col=clamp(col,0.,1.);col=mix(col,col*col*(3.-2.*col),.18);       // a soft toe, a whisper of contrast
    float lum=dot(col,vec3(.299,.587,.114));col=mix(vec3(lum),col,1.06);
    col=mix(col,col*vec3(1.02,1.,.97),.6);
    accC+=col;
    accM+=vec3(wA*(1.-cA),max(mist,0.)*(1.-cA*.5),cA*(1.-wA)*1.);
    if(variant>1.5)accM.x+=0.;
    accM.x+=0.;
    if(variant>1.5){accM=accM-vec3(wA*(1.-cA),max(mist,0.)*(1.-cA*.5),cA*(1.-wA))+vec3(clamp(glint*3.+wA*smoothstep(.6,1.,dot(wC,vec3(.33))),0.,1.)*(1.-cA),0.,0.);}
  }
  float N=SS*SS;accC/=N;accM/=N;
  vec3 outc=variant<.5?accC+(h2(gl_FragCoord.xy*1.7)-.5)/255.:accM;
  gl_FragColor=vec4(outc,1.);
}

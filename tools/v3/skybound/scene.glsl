/* 1.2 Skybound, built the way the ice halo is: one great floating island hangs in a clear midday sky above a sea of cloud. Its underside is
   a mountain upside down, sculpted like the halo's peaks: layered sandstone in warm sunlight on the right, cool blue shade on the left,
   lit from below by the bright cloud, roots and moss hanging under the turf. A meadow and a grove on top, a slim white tower, a waterfall
   pouring off its edge into the clouds. Smaller islands float far off in the haze, and a range of cloud lies along the horizon.
   variant 0: the horizon, the far islands and the great island; 1: the far rows of the sea of cloud; 2: the near rows (both baked wide to drift) */
const float HZ=.79;
vec3 hazeC(float y){return mix(vec3(.72,.83,.97),vec3(.87,.93,1.),smoothstep(.3,.85,y));}
float bump(float u){float v=max(0.,1.-u*u);return v*(1.5-.5*v);}
float bankH(float x,float fi,float dep){float s1=mix(.05,.16,dep),s2=s1*.38;float big=0.,sm=0.;
  for(int k=-2;k<=2;k++){float id=floor(x/s1)+float(k);float cx=(id+.5+(hs(vec2(id,fi))-.5)*.5)*s1,r=s1*(.75+.5*hs(vec2(id,fi+3.)));big+=exp(14.*bump((x-cx)/r)*(.6+.4*hs(vec2(id,fi+5.))));}
  for(int k=-2;k<=2;k++){float id=floor(x/s2)+float(k);float cx=(id+.5+(hs(vec2(id,fi+7.))-.5)*.6)*s2,r=s2*(.7+.5*hs(vec2(id,fi+9.)));sm+=exp(16.*bump((x-cx)/r)*(.5+.5*hs(vec2(id,fi+2.))));}
  float s3=s2*.42,tn=0.;for(int k=-2;k<=2;k++){float id=floor(x/s3)+float(k);float cx=(id+.5+(hs(vec2(id,fi+13.))-.5)*.6)*s3,r=s3*(.7+.5*hs(vec2(id,fi+15.)));tn+=exp(18.*bump((x-cx)/r)*(.4+.6*hs(vec2(id,fi+17.))));}
  float B=log(big)/14.,Sm=log(sm)/16.,Tn=log(tn)/18.;return B*.72+.3*Sm*(.4+.6*B)+.1*Tn*(.3+.7*B);}
float pkH(float x,float fi){float pk=0.;for(int j=0;j<2;j++){float fj=float(j),f=2.6+fj*1.1+fi*.9,o2=fj*.43+fi*.71;float cc=fract(x*f+o2)*2.-1.;float pres=step(.15,hs(vec2(floor(x*f+o2),fj+fi*5.)));pk=max(pk,pow(max(0.,1.-abs(cc)),1.5)*(.6+.4*hs(vec2(floor(x*f+o2),fj+fi*9.)))*pres);}
  return pk*.42+(.62*ridge(vec2(x*5.,fi*3.),7)*pow(pk,.4)+.1*ridge(vec2(x*19.,fi),5)*pow(pk,.7))*smoothstep(0.,.35,pk);}
float rfb(vec2 p){float v=0.,a=.5;mat2 m=mat2(.8,-.6,.6,.8);for(int k=0;k<5;k++){v+=a*vn(p);p=m*p*2.1+vec2(1.7,9.2);a*=.5;}return v/.97;}
/* the sea of cloud, one row of billows: the halo's technique, lit from the sun on the right */
vec4 seaRow(vec2 uv,vec2 P,float fi,float dep,float base,float A,float hzk){
  if(uv.y<base-A*1.3-.01)return vec4(0.); /* above the tallest billow: nothing to do */
  float s1=mix(.05,.16,dep),x=P.x+fi*.37;float hh=bankH(x,fi,dep);float fl=fbm(vec2(x/(s1*.18),uv.y/(A*.5)+fi*7.))-.5;float top=base-A*hh;float soft=A*mix(.18,.1,dep);
  float m=smoothstep(top-soft*.4,top+soft,uv.y+fl*soft*1.6);if(m<=0.)return vec4(0.);float dd=uv.y-top;
  float e=s1*.22,bsl=(bankH(x+e,fi,dep)-bankH(x-e,fi,dep))/(2.*e)*s1;float facing=clamp(.5-.6*bsl,0.,1.);
  float ll=exp(-dd/(A*.7+.004))*(.5+.5*facing);float tex=fbm(vec2(x,uv.y)/(s1*.3)*vec2(1.,1.5)+fi*3.);ll=clamp(ll+(tex-.5)*.6*exp(-dd/(A*1.8+.01)),0.,1.);
  float t2=base-A*.2-A*.55*bankH(x*1.07+.37,fi+.5,dep),d2=uv.y-t2;if(d2>0.){float f2=exp(-d2/(A*.6+.003));ll=mix(ll*.8,max(ll,.55+.4*facing),f2*.75);}
  vec3 col=mix(mix(vec3(.62,.71,.92),vec3(.53,.63,.88),dep),vec3(1.,.99,.97),ll);col+=vec3(1.)*exp(-max(dd,0.)/(A*.12+.002))*(.15+.3*facing);
  col=mix(col,hazeC(uv.y),hzk*(.6+.4*exp(-dd*30.)));
  col+=vec3(1.,.97,.9)*exp(-max(dd,0.)/(A*.25+.002))*.12*smoothstep(.3,1.,facing)*dep; /* the sunlit crowns of the near billows, warm white */
  return vec4(col,m);}
/* towering cumulus far off at the sides: a narrow billowing tower with rounded cauliflower crowns, brightest on the upper right where the
   sun strikes, a flat blue base, soft translucent edges melting into the haze. Shaded from three octaves only: it is far away and soft */
float cuD(vec2 P,vec2 B,float W,float Hh,float fi){vec2 q=vec2((P.x-B.x)/W,(B.y-P.y)/Hh);
  float w=mix(1.,.62,q.y),xs=(q.x-.12*sin(q.y*2.5+fi))/w;float env=1.-xs*xs-1.6*pow(max(q.y-.7,0.)/.3,2.);
  vec2 p=vec2(P.x/W,P.y/Hh*2.4)*1.9+fi;float n=fbm3(p+.6*vn(p*.5+4.)); /* big round billows */
  return (env*.9+(n-.5)*1.2)*smoothstep(-.01,.05,q.y);}
vec4 cumulus(vec2 uv,vec2 P,vec2 B,float W,float Hh,float fi){if(abs(P.x-B.x)>W*1.45||uv.y>B.y+.005||uv.y<B.y-Hh*1.2)return vec4(0.);
  float d=cuD(P,B,W,Hh,fi);if(d<=0.)return vec4(0.);float m=smoothstep(0.,.16,d);
  vec2 Ld=vec2(.75,-.66);float d2=cuD(P+Ld*W*.12,B,W,Hh,fi);float qy=(B.y-uv.y)/Hh;
  float l=clamp((d-d2)*2.6+.3+.45*qy,0.,1.); /* lit where the cloud rounds away toward the sun, the crowns most of all */
  vec3 c=mix(vec3(.58,.67,.86),vec3(1.,.985,.95),smoothstep(.15,.85,l));c=mix(c,vec3(.52,.61,.82),smoothstep(.3,0.,qy)*.6); /* a flat blue base */
  c=mix(c,hazeC(uv.y),.4+.3*smoothstep(.45,0.,qy));return vec4(c,m*.9);}
/* an island, in units of its half-width: the turf's edge, and how far its rock hangs below it */
float rimY(float u,float sd){float e=max(0.,1.-u*u);return -.05*sqrt(e)-.03*(rfb(vec2(u*5.,sd))-.5);}
float under(float u,float sd){float e=max(0.,1.-u*u);float k=pkH(u*.36+sd*.31+.37,1.);float main=pow(max(0.,1.-(sqrt((u+.06)*(u+.06)+.012)-.11)/.72),1.5);return (.08+pow(e,.8)*(.24+.62*k)*.95+.62*main*(.75+.25*k))*smoothstep(1.,.8,abs(u));} /* one great hanging spire, lesser crags round it */
vec4 island(vec2 P,vec2 C,float s,float sd,float hz,float det,vec2 S){
  vec2 q=(P-C)/s;float u=q.x,v=q.y;vec4 o=vec4(0.);if(abs(u)>1.1||v<-1.||v>(det>.4?2.3:1.75))return o;float pxs=px/s;
  vec3 hzc=hazeC(P.y);float rt=rimY(u,sd),bY=rt+under(u,sd),cyl=smoothstep(-.85,.95,u);
  if(v>rt-pxs&&v<bY+pxs*1.2){ float m=step(abs(u),1.)*smoothstep(rt-pxs,rt+pxs,v)*smoothstep(bY+pxs*1.2,bY-pxs*1.2,v); /* the rock, an upside-down mountain */
    if(m>0.){float dd=v-rt,fr=clamp(dd/max(bY-rt,.01),0.,1.);
      float xs=u+dd*.5*(ridge(vec2(u*6.+sd,v*4.),4)-.5);float ee=.14,sl=(under(u+ee,sd)-under(u-ee,sd))/(2.*ee); /* fall lines running down to the tips, as on the halo's peaks */
      float xf=u*4.+1.1*rfb(vec2(u*1.6,v*2.2)+sd)+.15*v;float fl=sin(xf*6.2832)*(.5+.5*rfb(vec2(u*3.,v*3.)+sd+4.)); /* rounded buttresses of rock, each lit on its sunward side */
      float fac=smoothstep(-.8,.8,-sl);float fct=det>.4?ridge(vec2(xs*9.+sd,v*3.),3)-.5:0.;float l=smoothstep(.05,.95,cyl*.85+.1*fl+.2*fac+.25*fct-.1); /* turned toward the sun on the right, each buttress catching it on its sunward face */
      float bp=v*5.+.9*rfb(vec2(u*1.7,sd+2.))+.35*u;float bi=floor(bp),bf=fract(bp); /* strata of sandstone, each band its own tone */
      vec3 rk=mix(vec3(.64,.52,.42),vec3(.84,.7,.54),hs(vec2(bi,sd)));rk=mix(rk,vec3(.66,.62,.6),.3*hs(vec2(bi,sd+1.)));rk*=.88+.2*rfb(vec2(u*14.,v*24.)+sd);
      float gul=det>.4?smoothstep(.6,.85,ridge(vec2(xs*20.+sd,dd*5.),4))*smoothstep(.0,.15,dd):0.;
      vec3 lit=rk*vec3(1.2,1.04,.84),shd=mix(vec3(.27,.32,.5),rk*.4+vec3(.04,.08,.18),.35);vec3 c=mix(shd,lit,l);
      c*=1.-.22*gul;c*=.72+.28*smoothstep(.0,.2,bf);c+=lit*.2*smoothstep(.8,1.,bf)*(.3+.7*l); /* a shadow under each ledge, its lip catching the light */
      c*=1.-.42*exp(-dd/.09); /* in the shade of the overhanging turf */
      c+=vec3(.2,.26,.36)*smoothstep(.5,1.,fr)*(1.-.6*l)*.5; /* light thrown up from the bright sea of cloud below */
      c+=vec3(1.,.96,.88)*exp(-(bY-v)/.025)*.28*l; /* the sunlit silhouette */
      if(det>.4){float moss=smoothstep(.55,.78,rfb(vec2(u*8.,v*11.)+sd+9.))*exp(-dd/.3);c=mix(c,mix(vec3(.18,.3,.16),vec3(.42,.58,.25),l),moss*.65);
      float aa=.04,lp=rfb(vec2(u*11.,v*6.)+sd+bi*.7),led=smoothstep(.64-aa,.64+aa,lp+.15*(1.-fr))*smoothstep(.72,.8,bf+.22*(rfb(vec2(u*40.,v*20.)+bi)-.5)-.12*smoothstep(.6,.9,lp)); /* grass and ferns caught on the ledges, crisp against the rock, like the halo's snow */
      c=mix(c,mix(vec3(.16,.3,.14),vec3(.5,.7,.28),smoothstep(.0,1.,l*.9+.1)),led*.9*(1.-hz));}
      if(det>.3){float rx=u*48.+sd;float rid=floor(rx),rf=fract(rx)-.5;float rl=.06+.32*pow(hs(vec2(rid,sd+4.)),2.); /* roots hanging under the turf */
        float root=smoothstep(.2,.06,abs(rf+.15*sin(dd*30.+rid)))*step(dd,rl)*step(.5,hs(vec2(rid,sd+6.)))*(1.-dd/rl);c=mix(c,mix(vec3(.13,.17,.1),vec3(.34,.38,.22),l),root*.75);}
      c=mix(c,hzc,hz+(1.-hz)*.1*fr);o=over(o,vec4(c,m));} }
  { float gth=(.06+.05*rfb(vec2(u*7.,sd+5.)))*(.7+.6*vn(vec2(u*40.+sd,1.)));float ue=1.02; /* the turf along the top, draped over the edge */
    float m=smoothstep(ue,ue-.03,abs(u))*smoothstep(rt-pxs,rt+pxs,v)*smoothstep(rt+gth+pxs,rt+gth-pxs,v);
    if(m>0.){float g=rfb(vec2(u*30.,v*40.)+sd);vec3 c=mix(vec3(.2,.37,.13),vec3(.55,.74,.3),clamp(.25+.55*cyl+.35*(g-.5),0.,1.));c*=1.-.3*smoothstep(.0,1.,(v-rt)/gth);
      c+=vec3(1.,.97,.85)*exp(-(v-rt)/.012)*.18*cyl;c=mix(c,hzc,hz);o=over(o,vec4(c,m));} }
  if(det>.2&&v<rt+.02&&v>rt-(det>.7?.45:.3)){ /* the trees: separate crowns, each lit along its sunward rim and shaded beneath, a few dark conifers among them for rhythm */
    vec2 Ld=vec2(.8,-.6);float cwd=det>.7?.06:.11;float ci=floor(u/cwd);
    for(int k=-2;k<=2;k++){float id=ci+float(k);float h1=hs(vec2(id,sd+21.)),h2=hs(vec2(id,sd+23.)),h3=hs(vec2(id,sd+25.));
      float cx=(id+.5+(h1-.5)*.6)*cwd;float grove=smoothstep(.4,.58,rfb(vec2(cx*1.8,sd+11.)))*smoothstep(.92,.72,abs(cx));
      if(grove<.25||h2>.25+.75*grove)continue;
      float h4=hs(vec2(id,sd+27.));float con=step(.76,h3),r=cwd*(.6+.85*h4)*mix(1.,.5,con),hgt=r*mix(2.1+.5*h2,3.6+1.4*h4,con),gy=rimY(cx,sd)+.012+.012*h1;vec2 d=vec2(u-cx,v-gy);
      if(abs(d.x)>r*1.5||d.y<-hgt*1.12||d.y>.012)continue;
      vec3 c;float m;
      if(con>.5){float yy=-d.y/hgt;float hw=r*(1.-yy)*(.88+.3*(vn(vec2(yy*26.,id))-.5));m=smoothstep(hw+pxs,hw-pxs,abs(d.x))*step(0.,yy)*step(yy,1.); /* a spruce: a dark spire, its boughs catching the light on the right */
        float side=clamp(.5+.7*d.x/max(hw,1e-3),0.,1.),tier=fract(yy*9.+h1);c=mix(vec3(.05,.13,.12),vec3(.2,.34,.22),side*(.55+.45*smoothstep(.7,.2,tier)));}
      else{vec2 c0=vec2(r*.12*(h1-.5),-hgt+r),c1=vec2(-r*(.4+.25*h2),-hgt+r*(1.35+.3*h3)),c2=vec2(r*(.45+.2*h4),-hgt+r*(1.3+.3*h1)); /* a broadleaf crown: a main dome with two lower lobes */
        float d0=length(d-c0)/r,d1=length(d-c1)/(r*.7),d2=length(d-c2)/(r*.66);vec2 nn=(d-c0)/r;float dm=d0;if(d1<dm){dm=d1;nn=(d-c1)/(r*.7);}if(d2<dm){dm=d2;nn=(d-c2)/(r*.66);}
        float lump=.2*(fbm3(d/r*3.5+id*3.)-.5)+.1*(vn(d/r*11.+id)-.5);m=smoothstep(1.+pxs/r,1.-pxs/r,dm-lump);
        float nl=length(nn),lit=dot(nn,Ld)*.75+.3*sqrt(max(0.,1.-nl*nl));float cl=vn(d/r*7.+id*5.);
        float tn=clamp(.42+.6*lit+.25*(cl-.5),0.,1.);c=mix(mix(vec3(.06,.15,.09),vec3(.2,.37,.15),smoothstep(.1,.5,tn)),vec3(.5,.68,.27),smoothstep(.5,.9,tn));
        c*=1.-.35*smoothstep(.2,.8,nn.y); /* the soft shadow beneath the crown */
        c+=vec3(.6,.62,.3)*smoothstep(.72,.98,nl)*max(dot(nn/max(nl,1e-3),Ld),0.)*.45; /* the sunlit rim */
        float tk=smoothstep(r*.09+pxs,r*.09-pxs,abs(d.x))*step(-hgt+r*1.8,d.y);if(tk>m){c=vec3(.2,.15,.11)*(.8+.4*step(0.,d.x));m=tk;}}
      o=over(o,vec4(mix(c,hzc,hz),m));} }
  if(det>.7&&u>.05&&u<.65&&v<rt+.03){ /* the tower and its hall: pale limestone laid in courses, the shaded side cool, a few windows lit warm within, a slim pennant */
    for(int i=0;i<3;i++){float cx=i==0?.34:i==1?.2:.47,tw=i==0?.045:i==1?.11:.03,th=i==0?.62:i==1?.2:.36,rh=i==1?.1:i==0?.26:.16;
      float g0=rimY(cx,sd)+.02,lu=(u-cx)/tw,hu=g0-v;
      if(abs(lu)<1.&&hu>0.&&hu<th){float sh=i==1?clamp(.68+.22*lu,0.,1.):smoothstep(-.9,.8,lu)*.85+.15*sqrt(max(0.,1.-lu*lu));
        vec3 st=mix(vec3(.46,.52,.68),vec3(.97,.93,.84),sh);
        float crs=hu/.022,cr=floor(crs),cf=fract(crs),bx=fract((u-cx)/.05+cr*.5); /* courses of stone, the joints showing in the light */
        st*=.93+.09*hs(vec2(cr,floor((u-cx)/.05+cr*.5)+float(i)*7.));st*=1.-(.13*smoothstep(.16,.0,cf)+.08*smoothstep(.06,.0,bx))*(.3+.7*sh);
        st*=1.-.16*smoothstep(.05,.0,hu); /* the plinth */st*=1.-.22*exp(-(th-hu)/.02); /* under the eaves */
        float win=0.,wid=0.;if(i!=1){float wn=hu/th*3.2,wy=fract(wn);wid=floor(wn);win=smoothstep(.3,.22,abs(lu))*smoothstep(.3,.4,wy)*smoothstep(.75,.65,wy)*step(.65,wn);}
        else{float wx=fract(lu*2.5+.5);wid=floor(lu*2.5+.5);win=smoothstep(.3,.24,abs(wx-.5))*smoothstep(.4,.5,hu/th)*smoothstep(.8,.7,hu/th);
          float door=smoothstep(.13,.11,abs(lu-.1))*step(hu,.11-(lu-.1)*(lu-.1)*1.4);win=max(win,door);} /* the hall's windows and its arched door */
        vec3 wc=hs(vec2(wid,float(i)+3.))>.62?vec3(.95,.72,.38):vec3(.17,.19,.28);st=mix(st,wc,win*.88);o=over(o,vec4(mix(st,hzc,hz),1.));}
      float rb=g0-th,rw=tw*(i==1?1.12:1.3),f2=(v-(rb-rh))/rh,ru=(u-cx)/(rw*max(f2,.001));
      if(v<rb+.004&&v>rb-rh&&abs(ru)<1.){vec3 rc=mix(vec3(.22,.3,.44),vec3(.5,.6,.74),smoothstep(-.8,.9,ru));rc*=.86+.14*smoothstep(.0,.35,fract(f2*9.)); /* slate in rows */
        float ea=smoothstep(1.,.85,abs(ru))*smoothstep(-pxs,pxs,v-(rb-rh));o=over(o,vec4(mix(rc,hzc,hz),ea));}
      if(i==0){float tp=rb-rh,pole=smoothstep(.006+pxs,.006-pxs,abs(u-cx))*step(tp-.09,v)*step(v,tp);vec3 pc=vec3(.3,.3,.34); /* a slim pennant on the spire */
        float fx=u-cx,fy=v-(tp-.08+.012*fx/.14+.008*sin(fx*45.)),fh=.014*(1.-fx/.15);float fm=step(0.,fx)*step(fx,.15)*smoothstep(fh+pxs,fh-pxs,abs(fy));
        if(fm>0.){pc=mix(vec3(.45,.13,.12),vec3(.75,.27,.2),.5+.5*sin(fx*45.+1.2));pole=max(pole,fm);}if(pole>0.)o=over(o,vec4(mix(pc,hzc,hz),pole));}} }
  if(det>.4&&u<-.2&&u>-1.){ float uw=-.6+.05*det-.0,v0=rimY(uw,sd)+.03,fall=v-v0; /* a waterfall pouring off the edge, thinning into spray as it falls toward the clouds */
    if(fall>0.){float xc=uw-.05*fall*fall*.4,w=(.025+.05*fall)*(1.+.3*(1.-det)),ac=(u-xc)/w;
      if(abs(ac)<1.6){float st=vn(vec2(ac*3.+sd,fall*2.2))*.5+vn(vec2(ac*9.,fall*5.))*.3+vn(vec2(ac*20.,fall*11.))*.2;
        float body=smoothstep(1.,.45,abs(ac))*(.45+.55*smoothstep(.3,.7,st))*smoothstep(2.,1.,fall)*smoothstep(.0,.04,fall);
        float spray=exp(-ac*ac*.8)*smoothstep(.8,1.6,fall)*smoothstep(2.2,1.6,fall)*.45*smoothstep(.35,.7,vn(vec2(ac*4.,fall*6.)));
        vec3 c=mix(vec3(.74,.83,.95),vec3(1.,1.,.99),clamp(.45+.4*ac+.4*(st-.5),0.,1.));o=over(o,vec4(mix(c,hzc,hz),clamp(body+spray,0.,.95)));}} }
  return o;}
vec4 scene(vec2 uv,vec2 P){vec2 S=vec2(sunp.x*asp,sunp.y);vec4 o=vec4(0.);
  if(variant<.5){
    o=over(o,cumulus(uv,P,vec2(.02*asp,.74),.062,.36,31.)); /* towering cumulus far off at the sides */
    o=over(o,cumulus(uv,P,vec2(1.0*asp,.74),.055,.33,37.));
    o=over(o,island(P,vec2(.8*asp,.33),.02,7.,.64,0.,S)); /* a tiny far island in the gap beside it */
    if(uv.y<.84)for(int i=0;i<3;i++){float fi=float(i),dep=fi*.12;o=over(o,seaRow(uv,P,fi+20.,dep,.725+fi*.02,mix(.05,.065,fi*.5),.9-fi*.08));} /* a range of cloud along the far horizon, pale with distance */
    o=over(o,island(P,vec2(.1*asp,.355),.05,3.,.48,.3,S)); /* far islands, pale in the haze */
    o=over(o,island(P,vec2(.92*asp,.44),.075,5.,.36,.5,S));
    o=over(o,island(P,vec2(.47*asp,.465),.165,1.,.05,1.,S)); /* the great island */
    return o;}
  for(int i=0;i<7;i++){float fi=float(i);if(variant<1.5&&i>3||variant>1.5&&i<4)continue;float dep=fi/6.; /* the sea of cloud, far rows to near, billows growing larger as they come close */
    float base=HZ+.016+pow(dep,1.3)*.24+.006*sin(P.x*(2.6-dep)+fi*1.7);o=over(o,seaRow(uv,P,fi,dep,base,mix(.02,.1,dep),mix(.5,.0,dep)));}
  return o;}

// FLOATING ISLANDS + ARCHITECTURE. Pure 2D painter's illusion: flat cel tones (lit / half / shadow),
// rim bands, overlapping silhouettes and atmospheric perspective. No normals, no relief, no raymarch.
float cSat(float x){return clamp(x,0.,1.);}
vec3 cHaze(vec2 p,float asp){vec2 s=vec2(SUN.x*asp,SUN.y);float g=exp(-length(p-s)*4.5);
  return mix(mix(vec3(.70,.79,.93),vec3(.80,.85,.94),cSat(p.y*1.4)),vec3(1.,.90,.76),g*.8);}

// ---- one building of a castle; q.x right, q.y UP from the base; L=+1 when sun is to the right
vec4 cBuild(vec2 q,float bx,float w,float h,float ty,float sd,float L,float ps,float t,float det){
  float dx=q.x-bx,ax=abs(dx);
  float rt=h;vec4 o=vec4(0.);
  // roof / crown
  float roof=0.,spH=0.;
  if(ty<1.){ // cone roof with flared eave
    float ew=w*1.18,rh=w*2.9;float yy=q.y-h;
    roof=cSat((ew*(1.-yy/rh)-ax)/ps)*step(-.012,yy)*cSat((rh-yy)/ps);rt=h+rh;spH=.22;
  }else if(ty<2.){ // dome on drum + lantern
    float r=w*.95;float dd=length(vec2(dx,(q.y-h)*1.08));
    roof=cSat((r-dd)/ps)*step(h-.01,q.y);
    float lan=cSat((w*.22-ax)/ps)*step(h,q.y)*cSat((h+r*1.45-q.y)/ps);
    roof=max(roof,lan);rt=h+r*1.45;spH=.14;
  }else{ // crenellated top + small turret cone
    float cr=step(.5,fract(dx/.05+.25))*step(q.y,h+.035)*step(h-.01,q.y)*step(ax,w);
    float tw=w*.45,th=w*2.2;float yy=q.y-h;
    float tc=cSat((tw*(1.-yy/th)-ax)/ps)*step(0.,yy);
    roof=max(cr,tc);rt=h+th;spH=.12;
  }
  float sy=q.y-rt;float spire=cSat((.010*(1.-sy/spH)-ax)/ps)*step(-.01,sy)*step(sy,spH);
  float tier=h*.40;float wb=q.y<tier?w*1.22:w;
  float ledge=step(abs(q.y-tier-.012),.014)*cSat((w*1.32-ax)/ps);
  float body=max(cSat((wb-ax)/ps)*cSat((h-q.y)/ps)*step(-.2,q.y),ledge);
  float flag=0.;
  if(w>.13){vec2 fq=vec2(q.x-bx,q.y-rt-spH*.78);float fl=fq.x*-L;
    float wave=.012*sin(fl*60.-t*5.)*cSat(fl/.03);
    flag=step(0.,fl)*step(fl,.16)*step(abs(fq.y-wave+fl*.08),.032*(1.-fl/.18));}
  float m=max(max(max(body,roof),spire),flag);
  if(m<.002)return o;
  bool lit=dx*L>-w*.05;
  if(flag>.5&&body<.5&&roof<.5)return vec4(mix(vec3(.86,.30,.28),vec3(1.,.55,.42),step(.5,fract((q.x-bx)*14.-t*2.))*.0+.3),1.);
  vec3 c;
  if(body>.5&&q.y<h){
    float tone=hs(vec2(sd,3.3));
    vec3 cl=mix(vec3(.98,.92,.82),vec3(.95,.88,.80),tone),cs=mix(vec3(.58,.58,.74),vec3(.62,.58,.72),tone);
    c=lit?cl:cs;
    if(!lit)c=mix(c,vec3(.74,.62,.64),cSat(1.-q.y/h)*.35);                 // warm bounce low on shadow face
    if(lit&&ax>wb-.014)c=vec3(1.,.96,.86)+.04;                             // sun rim strip
    if(q.y>h-.04)c*=.80;                                                   // eave shadow
    if(abs(dx*L+w*.05)<.006)c*=.9;                                        // corner line
    if(ledge>.5){c=lit?vec3(.90,.84,.76):vec3(.48,.48,.64);if(q.y>tier+.018)c=lit?vec3(1.,.95,.84):vec3(.66,.64,.78);}
    else if(q.y<tier&&q.y>tier-.03)c*=.82;                                // shadow under ledge
    if(det>.5&&ledge<.5){ // windows: narrow arched slots, sparse, some warmly lit
      float nc=w>.11?2.:1.;float cxw=nc>1.5?sign(dx)*w*.42:0.;
      float fy=fract((q.y-tier)/.20);vec2 id=vec2(cxw,floor((q.y-tier)/.20));
      float fx=(dx-cxw)/.015;
      float win=step(abs(fx),1.)*step(.22,fy)*step(fy,.80)*step(length(vec2(fx,max(fy-.66,0.)*7.)),1.);
      win*=step(tier+.04,q.y)*step(q.y,h-.10);
      if(q.y<tier){float f2=fract(q.y/.17);float fx2=(dx-sign(dx)*wb*.5)/.014;
        win=step(abs(fx2),1.)*step(.3,f2)*step(f2,.72)*step(.05,q.y);id=vec2(sign(dx),floor(q.y/.17)+9.);}
      // round rose window under the eave of the big keep
      float rr=length(vec2(dx,q.y-h+.13));if(w>.13&&rr<.04){win=step(rr,.03);id=vec2(77.);if(win<.5)c=lit?vec3(.80,.72,.64):vec3(.46,.44,.60);}
      if(win>.5){float hh=hs(id+sd*7.1);
        float tw=.8+.2*sin(t*(.7+1.6*hh)+hh*50.);tw*=step(.05,fract(t*.04+hh*7.))*.35+.65;
        c=hh>.45?vec3(1.,.62,.28)*tw:(lit?vec3(.48,.52,.66):vec3(.30,.32,.47));}
    }
  }else if(spire>.5&&roof<.5){c=lit?vec3(1.,.86,.52):vec3(.62,.50,.42);}
  else{ // roof: slate teal, cel split
    c=lit?vec3(.42,.64,.70):vec3(.20,.29,.43);
    if(ty<1.)c*=1.-.10*step(.72,fract((q.y-h)/.055));                      // shingle courses
    if(lit&&ty<1.&&ax>w*.9*(1.-(q.y-h)/(w*2.9))-.012)c=vec3(.80,.86,.80);  // rim on cone edge
    if(ty>=1.&&ty<2.&&lit&&length(vec2(dx,(q.y-h)*1.08))>w*.95-.02&&q.y>h+.005)c=vec3(.82,.88,.82);
  }
  return vec4(c,m);
}

// ---- a castle on an island top; q in castle units (x right, y up)
vec4 cCastle(vec2 q,float sd,float L,float ps,float t,float det){
  vec4 o=vec4(0.);
  if(abs(q.x)>1.2||q.y>2.5||q.y<-.3)return o;
  // rear row of towers, painted paler (atmospheric depth inside the castle itself)
  for(int i=0;i<3;i++){
    float fi=float(i);float h1=hs(vec2(fi,sd+5.1));
    float bx=(fi-1.)*.42+(h1-.5)*.1;float h=(fi==1.?1.55:1.05)*(.85+.3*h1);
    vec4 b=cBuild(q-vec2(0.,.15),bx,.075+.03*h1,h,fi==1.?0.:mod(fi+floor(h1*2.),3.),sd+fi+20.,L,ps,t,0.);
    b.rgb=mix(b.rgb,vec3(.78,.83,.93),.42);o=over(o,b);
  }
  // main hall mass behind the towers (unifies the silhouette)
  {float ax=abs(q.x);float hb=cSat((.62-ax)/ps)*cSat((.52-q.y)/ps)*step(-.3,q.y);
   float rf=step(.5,q.y)*cSat((.27*(1.-ax/.68)-(q.y-.5))/ps);
   float m=max(hb,rf);
   if(m>.01){vec3 c;
     if(rf>.5&&q.y>.515){c=q.x*L>0.?vec3(.40,.60,.67):vec3(.21,.30,.44);if(q.x*L>0.&&abs(q.x)<.012)c=vec3(.8,.85,.8);}
     else{c=q.x*L<-.38?vec3(.62,.60,.75):vec3(.90,.84,.78);if(q.y>.47)c*=.8;
       vec2 g=vec2(q.x/.1+.5,q.y/.22);vec2 f=fract(g);
       if(step(abs(f.x-.5),.14)*step(.3,f.y)*step(length(vec2(f.x-.5,max(f.y-.6,0.))),.14)*step(f.y,.78)*step(.05,q.y)*step(q.y,.44)>.5){
         float hh=hs(floor(g)+sd);c=hh>.55?vec3(1.,.63,.30)*(.85+.15*sin(t*.9+hh*40.)):vec3(.34,.35,.50);}}
     o=over(o,vec4(c,m));}}
  for(int i=0;i<7;i++){
    float fi=float(i);float sg=mod(fi,2.)<.5?1.:-1.;float k=floor((fi+1.)/2.);
    float h1=hs(vec2(fi,sd)),h2=hs(vec2(fi,sd+1.3)),h3=hs(vec2(fi,sd+2.7));
    float bx=sg*k*.27+(h1-.5)*.07;
    float h=(1.30-.30*k)*(.78+.42*h2);float w=(i==0?.15:.07+.05*h3);
    float ty=i==0?0.:floor(h3*2.99);
    if(i==1)ty=1.;
    o=over(o,cBuild(q,bx,w,h,ty,sd+fi,L,ps,t,det));
  }
  // front terrace wall with arcade
  float wh=.24;float ax=abs(q.x);
  float wall=cSat((.98-ax)/ps)*cSat((wh-q.y)/ps)*step(-.3,q.y);
  float cren=step(.5,fract(q.x/.045))*step(wh,q.y)*step(q.y,wh+.03)*step(ax,.98);
  float wm=max(wall,cren);
  if(wm>.01){
    vec3 c=vec3(.88,.82,.76);
    if(q.x*L<-.45)c=vec3(.66,.64,.76);
    if(q.y>wh-.03&&q.y<wh)c*=.8;
    float f=fract(q.x/.11+.5),cx=f-.5;vec2 aid=vec2(floor(q.x/.11+.5),sd);
    float arch=step(abs(cx),.3)*step(.02,q.y)*step(length(vec2(cx*1.,max(q.y/.11-1.05,0.)*.9)),.3)*step(q.y,.17);
    if(arch>.5){float hh=hs(aid);c=hh>.62?vec3(1.,.66,.34)*(.85+.15*sin(t*1.3+hh*30.)):vec3(.36,.36,.50);}
    o=over(o,vec4(c,wm));
  }
  // cypress trees in front of the wall
  for(int j=0;j<4;j++){
    float fj=float(j);float hh=hs(vec2(fj,sd+11.));
    float tx=-.85+fj*.55+(hh-.5)*.18;float th=.20+.14*hh;
    vec2 d=vec2((q.x-tx)/.05,(q.y+.02)/th);
    float e=length(vec2(d.x,(d.y-.5)*2.));
    float tm=cSat((1.-e)*.05/ps*2.);
    if(tm>.01){vec3 c=(q.x-tx)*L>-.01?vec3(.38,.55,.30):vec3(.13,.27,.25);o=over(o,vec4(c,tm));}
  }
  return o;
}

// ---- a domed sky-temple (a second architecture style): podium, colonnade, drum + gold dome, two slim minarets
vec4 cTemple(vec2 q,float sd,float L,float ps,float t){
  vec4 o=vec4(0.);
  if(abs(q.x)>1.15||q.y>1.9||q.y<-.3)return o;
  float ax=abs(q.x);bool lit=q.x*L>-.02;
  // minarets
  for(int i=0;i<2;i++){float sx=i==0?-.98:.98;float dx=q.x-sx,a2=abs(dx);
    float sh=cSat((.065-a2)/ps)*cSat((1.25-q.y)/ps)*step(-.3,q.y);
    float bal=cSat((.10-a2)/ps)*step(abs(q.y-.95),.025);
    float dm=cSat((.085-length(vec2(dx,(q.y-1.25)*1.1)))/ps)*step(1.25,q.y);
    float fn=cSat((.012-a2)/ps)*step(1.3,q.y)*step(q.y,1.48);
    float m=max(max(sh,bal),max(dm,fn));
    if(m>.01){bool l2=dx*L>-.01;vec3 c=l2?vec3(.97,.91,.82):vec3(.60,.59,.75);
      if(l2&&a2>.045&&sh>.5)c=vec3(1.,.95,.84);
      if(bal>.5)c*=.85;
      if(dm>.5&&q.y>1.25)c=l2?vec3(1.,.82,.46):vec3(.62,.47,.42);
      if(fn>.5&&dm<.5)c=vec3(1.,.86,.52);
      if(sh>.5&&abs(q.y-.62)<.06&&a2<.025)c=vec3(1.,.64,.30)*(.85+.15*sin(t*1.1+sx));
      o=over(o,vec4(c,m));}}
  // dome on drum + lantern + finial
  float dd=length(vec2(q.x,(q.y-.74)*1.02));
  float dome=cSat((.42-dd)/ps)*step(.74,q.y);
  float drum=cSat((.40-ax)/ps)*step(.50,q.y)*cSat((.75-q.y)/ps);
  float lan=cSat((.07-ax)/ps)*step(1.1,q.y)*cSat((1.26-q.y)/ps);
  float fin=cSat((.012-ax)/ps)*step(1.2,q.y)*step(q.y,1.42);
  float m=max(max(dome,drum),max(lan,fin));
  if(m>.01){vec3 c;
    if(dome>.5&&q.y>.745){c=lit?vec3(1.,.80,.44):vec3(.60,.44,.42);
      float rib=abs(fract(q.x/.12+.5)-.5);c*=1.-.10*step(.42,rib);
      if(lit&&dd>.38)c=vec3(1.,.93,.70);
      if(!lit&&dd>.39)c=mix(c,vec3(.70,.62,.74),.5);}
    else if(lan>.5||fin>.5){c=lit?vec3(1.,.88,.58):vec3(.62,.50,.44);}
    else{c=lit?vec3(.95,.89,.80):vec3(.58,.57,.73);if(q.y>.70)c*=.82;
      float f=fract(q.x/.10+.5);if(step(abs(f-.5),.16)*step(.54,q.y)*step(q.y,.68)>.5)c=hs(vec2(floor(q.x/.1+.5),sd))>.5?vec3(1.,.64,.30):vec3(.34,.34,.50);}
    o=over(o,vec4(c,m));}
  // colonnade + entablature + podium steps
  float ent=cSat((.80-ax)/ps)*step(.40,q.y)*cSat((.50-q.y)/ps);
  float col=cSat((.74-ax)/ps)*step(.10,q.y)*step(q.y,.40);
  float pod=cSat((.95-ax+max(0.,.10-q.y)*1.5)/ps)*step(-.3,q.y)*step(q.y,.10);
  float m2=max(max(ent,col),pod);
  if(m2>.01){vec3 c;
    if(ent>.5&&q.y>=.40){c=lit||ax<.2?vec3(.98,.92,.82):vec3(.62,.60,.76);if(q.y<.425)c*=.78;if(q.y>.48)c=lit?vec3(1.,.96,.86):vec3(.70,.68,.80);}
    else if(col>.5&&q.y>.10){float f=fract(q.x/.12+.5)-.5;float cl=step(abs(f),.17);
      c=cl>.5?(f*L>0.?vec3(1.,.95,.86):vec3(.80,.74,.74)):vec3(.40,.40,.56);
      if(cl<.5&&hs(vec2(floor(q.x/.12+.5),sd+3.))>.6)c=mix(c,vec3(1.,.66,.36),.55);
      if(q.x*L<-.5)c*=.78;}
    else{c=lit?vec3(.92,.86,.78):vec3(.56,.55,.70);if(fract(q.y/.033)>.8)c*=.85;}
    o=over(o,vec4(c,m2));}
  return o;
}

// ---- distant floating spire-tower with a long hanging root of rock (reads as civilization in the haze)
vec4 cTower(vec2 p,vec2 c,float s,float hz,float sd,float asp,float t){
  vec2 q=vec2(p.x-c.x,c.y-p.y)/s;
  if(abs(q.x)>1.25||q.y>6.4||q.y<-2.4)return vec4(0.);
  float ps=.0013/s;float ax=abs(q.x);float L=sign(SUN.x*asp-c.x);
  float h1=hs(vec2(sd,1.)),h2=hs(vec2(sd,2.));
  // rock: disc + hanging spikes
  float top=-.03*vn(vec2(q.x*4.,sd));
  float yy=-q.y;
  float sp=1.0*pow(max(1.-yy/(1.6+h1*.5),0.),1.7);
  float s2=.30*pow(max(1.-yy/(.9+h2*.4),0.),1.5);
  float rock=max(cSat((sp-ax)/ps),max(cSat((s2-abs(q.x-.55))/ps),cSat((s2*.8-abs(q.x+.5))/ps)));
  rock*=cSat((top-q.y)/ps+.5)*step(ax,1.12);
  // stepped tower + side turrets + spire
  float tw=cSat((.52-ax)/ps)*cSat((1.7-q.y)/ps)
          +cSat((.36-ax)/ps)*cSat((3.2+h1*.5-q.y)/ps)*step(1.6,q.y)
          +cSat((.22-ax)/ps)*cSat((4.1+h1*.6-q.y)/ps)*step(3.,q.y);
  float ht=4.1+h1*.6;float sy=q.y-ht;
  tw+=cSat((.22*(1.-sy/(1.3+h2*.5))-ax)/ps)*step(0.,sy);
  tw+=step(abs(q.y-1.7),.05)*cSat((.60-ax)/ps)+step(abs(q.y-3.2-h1*.5),.05)*cSat((.42-ax)/ps);
  float tx=abs(ax-.70);float tr=cSat((.12-tx)/ps)*cSat((2.0-q.y)/ps)+cSat((.13*(1.-(q.y-2.)/.6)-tx)/ps)*step(2.,q.y);
  tw=cSat(max(tw,tr))*step(top-.02,q.y);
  float m=max(rock,tw);
  if(m<.01)return vec4(0.);
  bool lit=q.x*L>-.04;
  vec3 col;
  if(tw>.5){col=lit?vec3(.96,.89,.80):vec3(.60,.60,.76);
    if(lit&&abs(ax-.50)<.05&&q.y<1.1)col=vec3(1.,.94,.82);
    if(fract(q.y/.8)<.05)col*=.86;
    if(s>.012&&step(abs(fract(q.x/.16+.5)-.5),.12)*step(.4,fract(q.y/.32))*step(fract(q.y/.32),.75)*step(ax,.40)>.5){
      float hh=hs(vec2(floor(q.x/.16),floor(q.y/.32))+sd);if(hh>.55)col=vec3(1.,.66,.34)*(.85+.15*sin(t*1.2+hh*30.));}}
  else{col=lit?vec3(.86,.70,.58):vec3(.42,.38,.52);float yn=cSat(-q.y/2.6);col=mix(col,vec3(.50,.46,.62),yn*.6);
    if(q.y>-.12)col=lit?vec3(.50,.66,.38):vec3(.20,.36,.34);}
  return vec4(mix(col,cHaze(p,asp),hz),m);
}

// ---- a great far floating city (skyline of spires, domes and halls on a long disc, spikes hanging below)
vec4 cSkyline(vec2 p,vec2 c,float W,float hz,float asp,float t){
  if(p.x<c.x-W*1.02||p.x>c.x+W*1.02||p.y<c.y-W*.95||p.y>c.y+W*1.25)return vec4(0.);
  float u=(p.x-c.x)/W,au=abs(u);float A=max(1.-u*u,0.);float ps=.0012;
  // underside: shallow belly + hanging spikes
  float cw=.022;float id=floor(u/cw);float fu=fract(u/cw)-.5;float hh=hs(vec2(id,7.));
  float bot=c.y+W*(.22*sqrt(A)+.55*pow(A,2.5)*(.5+.5*vn(vec2(u*4.,3.))))+W*.45*pow(hh,5.)*A*max(1.-abs(fu)*2.2,0.);
  float ytop=c.y+W*.012*(vn(vec2(u*9.,5.))-.5);
  float env=pow(max(1.-au*au,0.),.5);float L=sign(SUN.x*asp-c.x);
  float Hd=ytop-p.y; // height above the deck (P units, up)
  // two rows of buildings: a taller paler back row, then a front row of halls and towers; each cell has a type
  float sk=0.,lit=0.,row=0.,win=0.;
  for(int r=0;r<2;r++){
    float fr=float(r);float bc=fr<.5?.075:.055;float off=fr<.5?.37:0.;
    float bid=floor(u/bc+off);float bu=fract(u/bc+off)-.5;float b1=hs(vec2(bid,1.+fr*9.)),b2=hs(vec2(bid,2.+fr*9.));
    float bw=bc*W*(.34+.12*b1);float bx=bu*bc*W;float ab=abs(bx);
    float hgt=W*(fr<.5?(.10+.26*b1):(.04+.12*b1))*pow(env,1.2);
    float rf;float body=cSat((bw-ab)/ps)*step(0.,Hd+.001)*cSat((hgt-Hd)/ps);
    if(b2<.40)rf=cSat((bw*1.15*(1.-(Hd-hgt)/(bw*3.6))-ab)/ps)*step(hgt-.001,Hd);       // cone spire
    else if(b2<.65)rf=cSat((bw-length(vec2(bx,Hd-hgt)))/ps)*step(hgt,Hd);                 // dome
    else rf=cSat((bw*1.05*(1.-(Hd-hgt)/(bw*.9))-ab)/ps)*step(hgt-.001,Hd);              // gable
    float fin=cSat((bw*.12-ab)/ps)*step(hgt,Hd)*step(Hd,hgt+bw*(b2<.40?4.6:1.9));
    float m=max(max(body,rf),fin);
    if(m>.01){sk=max(sk,m);row=fr;lit=bx*L>-bw*.1?1.:0.;
      win=body*step(.55,hs(vec2(bid,floor(Hd/.0042)+fr*3.)))*step(abs(ab-bw*.45),bw*.18)*step(.45,fract(Hd/.0042))*step(.004,Hd)*step(Hd,hgt-.004);
      if(rf>body)win=-1.;}
  }
  // the great central dome and its spire, rising over everything
  float dx=p.x-c.x;float dc=length(vec2(dx,(Hd-W*.24)*1.05));
  float dm=max(cSat((W*.12-dc)/ps)*step(W*.24,Hd),cSat((W*.12-abs(dx))/ps)*step(0.,Hd)*step(Hd,W*.24));
  float spv=cSat((W*.012*(1.-(Hd-W*.36)/(W*.26))-abs(dx))/ps)*step(W*.30,Hd);
  float cdm=max(dm,spv);
  sk=max(sk,cdm);
  sk*=step(au,.97)*step(-.002,Hd);
  float rock=cSat((p.y-ytop)/ps+.5)*cSat((bot-p.y)/ps+.5)*step(au,1.);
  float m=max(sk,rock);if(m<.01)return vec4(0.);
  vec3 col;
  if(sk>.5&&Hd>-.0005){
    if(cdm>.5){col=dx*L>0.?vec3(.99,.88,.70):vec3(.62,.58,.72);if(Hd>W*.24&&dx*L>0.)col=vec3(1.,.82,.52);if(Hd>W*.24&&dx*L<=0.)col=vec3(.66,.54,.58);
      if(Hd<W*.24&&step(abs(fract(dx/(W*.04)+.5)-.5),.18)*step(W*.06,Hd)*step(Hd,W*.20)>.5)col=dx*L>0.?vec3(.72,.66,.74):vec3(.44,.44,.60);}
    else{col=lit>.5?vec3(.97,.90,.80):vec3(.58,.59,.76);
      if(win<-.5)col=lit>.5?vec3(.55,.72,.78):vec3(.32,.40,.56);                    // roofs: slate teal
      if(win>.5)col=vec3(1.,.66,.34)*(.8+.2*sin(t*.9+p.x*400.));
      if(row<.5)col=mix(col,cHaze(p,asp),.30);}}                                    // back row sits farther in the haze
  else{col=mix(vec3(.82,.70,.62),vec3(.52,.48,.64),cSat((p.y-ytop)/(W*.25)));if(u*L>.35)col=mix(col,vec3(1.,.84,.62),.35);
    if(p.y-ytop<W*.03)col=mix(vec3(.58,.70,.44),vec3(.94,.90,.70),step(p.y-ytop,W*.008));}
  return vec4(mix(col,cHaze(p,asp),hz),m);
}

// ---- small sky-ship: balloon envelope, fin, gondola with lit windows, spinning prop. dir = travel direction
vec4 cShip(vec2 p,vec2 c,float s,float dir,float hz,float asp,float t){
  vec2 q=(p-c)/s;q.x*=dir;
  if(abs(q.x)>1.35||q.y<-.55||q.y>1.05)return vec4(0.);
  float ps=.0013/s;
  float e=length(vec2(q.x/(q.x>0.?1.:1.08),q.y/.36));
  float env=cSat((1.-e)/(ps*2.2));
  float fin=cSat(((.30-abs(q.y+.0))*1.-(-q.x-.82)*1.2)/ps)*step(q.x,-.78)*step(-1.22,q.x)*cSat((.40-abs(q.y))/ps);
  float gq=q.y-.62;float gw=.40-max(gq,0.)*1.4;
  float gon=cSat((gw-abs(q.x+.05))/ps)*cSat((.10-abs(gq))/ps);
  float rig=step(abs(abs(q.x+.05)-.22-(.45-q.y)*.15),.018)*step(.30,q.y)*step(q.y,.53);
  float pr=cSat((.16-length(vec2((q.x+.5)/.25,(gq)/1.)))/ps)*step(q.x,-.42);
  pr=0.;float prop=step(abs(q.x+.52),.025)*step(abs(gq),.14+.04*sin(t*40.));
  float m=max(max(env,fin),max(max(gon,rig*.8),prop*.7));if(m<.01)return vec4(0.);
  float L=sign(SUN.x*asp-c.x)*dir;
  vec3 col;
  if(env>.5){bool lit=q.y-q.x*L*.18<-.04;col=lit?vec3(.99,.94,.86):vec3(.62,.62,.78);
    if(lit&&e>.86&&q.x*L>-.2)col=vec3(1.,.90,.70);
    if(abs(fract(q.x/.5)-.5)>.47)col*=.86;
    if(abs(q.y-.02)<.07)col=mix(col,lit?vec3(.92,.42,.36):vec3(.52,.30,.40),.85);}
  else if(fin>.5)col=vec3(.86,.40,.36)*(q.y<0.?1.:.7);
  else if(gon>.5){col=gq<-.02?vec3(.80,.58,.40):vec3(.42,.30,.32);
    if(abs(gq+.01)<.035&&step(.5,fract(q.x/.10))>.5)col=vec3(1.,.70,.38);}
  else col=vec3(.40,.38,.48);
  return vec4(mix(col,cHaze(p,asp),hz),m);
}

float cBot(float u,float ty,float D,float sd){float A=max(1.-u*u,0.);
  return ty+D*(.26*sqrt(A)+.74*pow(A,3.)*(.55+.6*vn(vec2(u*2.3,sd))))
           +D*.30*pow(vn(vec2(u*9.,sd+2.)),3.)*A+D*.05*vn(vec2(u*38.,sd+4.))*A;}
// ---- floating island. a=(cx,ty,W) b=(D,S,seed); hz = haze 0..1; det = detail level
vec4 cIsland(vec2 p,vec3 a,vec3 b,float hz,float t,float det,float asp,float wf){
  float cx=a.x,ty=a.y,W=a.z,D=b.x,S=b.y,sd=b.z;
  float ps=.0014;
  float L=sign(SUN.x*asp-cx);
  vec4 o=vec4(0.);
  if(p.x<cx-W*1.05||p.x>cx+W*1.05||p.y<ty-S*2.6||p.y>ty+D*2.)return o;
  float u=(p.x-cx)/W,au=abs(u);
  // architecture
  if(p.y<ty+.01&&S>0.){
    vec2 cq=vec2((p.x-cx)/S,(ty+.006-p.y)/S);
    o=sd>99.?cTemple(cq,sd,L,ps/S,t):cCastle(cq,sd,L,ps/S,t,det);
  }
  // small round trees on the rim (one blossom tree), in front of the architecture
  if(det>.5&&p.y<ty+.01&&p.y>ty-W*.30){
    for(int j=0;j<4;j++){float fj=float(j);float th=hs(vec2(fj,sd+31.));
      float tu=(j<2?-1.:1.)*(.70+.22*fract(fj*.5+th*.6));
      float r=W*(.045+.03*th);float tbx=cx+tu*W;float tby=ty+W*.22*smoothstep(.78,1.02,abs(tu))-r*.9;
      vec2 d=p-vec2(tbx,tby);
      float cm=0.;vec2 off;
      for(int k=0;k<3;k++){float fk=float(k);off=vec2((fk-1.)*r*.62,fk==1.?-r*.42:0.);
        cm=max(cm,cSat((r*(fk==1.?.82:.66)-length(d-off))/ps));}
      float trunk=cSat((r*.10-abs(d.x))/ps)*step(0.,d.y)*step(d.y,r*1.);
      float tm=max(cm,trunk);
      if(tm>.01){bool bl=th>.78;float side=(d.x*L+(-d.y)*.6)/r;
        vec3 tc=bl?(side>-.05?vec3(1.,.80,.84):vec3(.74,.50,.62)):(side>-.05?vec3(.58,.74,.38):vec3(.18,.38,.32));
        if(cm>.5&&side>.45)tc=bl?vec3(1.,.92,.90):vec3(.84,.92,.56);
        if(cm<.5)tc=vec3(.32,.24,.28);
        o=over(o,vec4(tc,tm));}}
  }
  // rock body
  float A=max(1.-u*u,0.);
  float ytop=ty+W*.22*smoothstep(.78,1.02,au)+W*.012*(vn(vec2(u*7.,sd+9.))-.5);
  float bot=cBot(u,ty,D,sd);float sl=abs(cBot(u+.01,ty,D,sd)-bot)/(.01*W);
  float bh=W*.07*pow(vn(vec2(u*11.,sd+6.)),2.)*step(au,.9)*A;              // bushes on the rim
  float ytg=ytop-bh;
  float rm=cSat((p.y-ytg)/ps+.5)*cSat((bot-p.y)/(ps*sqrt(1.+sl*sl))+.5);
  // grass cap + hanging greenery
  float gl=W*.03*(.6+.8*vn(vec2(u*9.,sd+5.)));
  float vl=pow(vn(vec2(u*75.,sd+7.)),6.)*D*.55*A+pow(vn(vec2(u*17.,sd+8.)),3.)*D*.14*A+pow(vn(vec2(u*140.,sd+2.)),9.)*D*.35*A;
  if(rm>.002){
    float yn=cSat((p.y-ty)/D);float s=u*L;
    float n1=vn(vec2(u*5.,yn*1.3)+sd*3.1);
    float col=floor(u*7.+(vn(vec2(yn*2.2,sd))-.5)*1.4);float fo=(hs(vec2(col,sd))-.5)*.38;
    float v=s*.8-yn*.95+fo+(n1-.5)*.3+.16;
    vec3 cL=mix(vec3(.92,.76,.58),vec3(.84,.64,.52),yn),cM=mix(vec3(.62,.50,.52),vec3(.50,.42,.50),yn),cS=vec3(.30,.28,.42);
    vec3 c=mix(cS,mix(cM,cL,smoothstep(.10,.13,v)),smoothstep(-.26,-.23,v));
    if(det>.5)c*=.93+.14*fbm3(vec2(u*5.,p.y*26.)+sd);
    // sedimentary strata: gently tilted bands of slightly different stone, with a fine dark seam at each base
    float sy=yn*6.5+u*L*.5+(vn(vec2(u*2.5,sd+13.))-.5)*.9;float fb=fract(sy);
    c*=.95+.08*hs(vec2(floor(sy),sd));
    if(v>.12)c=mix(c,vec3(1.,.88,.70),.18*smoothstep(.0,.06,fb)*(1.-smoothstep(.06,.14,fb)));
    float n2=vn(vec2(u*30.,yn*2.)+sd*5.7);
    c*=1.-.22*smoothstep(.70,.76,n2);                                         // thin vertical crevices
    if(v>.12)c=mix(c,vec3(1.,.86,.66),.35*step(.86,fract(u*7.+(vn(vec2(yn*2.2,sd))-.5)*1.4)));  // lit facet edges
    float e=(bot-p.y)/D;
    if(v>-.1&&e<.05&&s>.0)c=mix(c,vec3(1.,.78,.50),.88);                    // sun rim on the underside
    else if(e<.03)c=mix(c,vec3(.60,.64,.82),.55);                             // cool cloud-sea bounce
    if(au>.8&&s>.0&&p.y-ytop<W*.07*smoothstep(.8,1.,au)+.004)c=mix(c,vec3(1.,.82,.56),.75); // lit shoulder
    // greenery
    float gy=ytop+gl,gv=gy+vl;
    if(p.y<gv){
      float gn=vn(vec2(u*6.,sd+3.));bool gli=s+(gn-.5)*.6>-.15;
      vec3 gc=gli?vec3(.54,.69,.35):vec3(.16,.32,.31);
      if(p.y<ytop){gc=gli?vec3(.47,.64,.34):vec3(.15,.30,.30);if(gli&&p.y-ytg<.003)gc=vec3(.80,.88,.52);}
      else if(p.y>gy)gc=mix(gc,vec3(.14,.27,.28),.5);
      else if(gli&&p.y-ytop<.003)gc=vec3(.86,.90,.56);
      c=mix(c,gc,cSat((gv-p.y)/ps));
    }
    // subtle mist on the deep underside
    c=mix(c,cHaze(p,asp),.28*smoothstep(.35,1.,yn));
    o=over(o,vec4(c,rm));
  }
  // waterfalls spilling off the top
  for(int k=0;k<2;k++){
    if(float(k)>=wf)break;
    float uw=(k==0?.66:-.12)+(hs(vec2(sd,float(k)))-.5)*.1;uw*=L;
    float Aw=max(1.-uw*uw,0.);
    float x0=cx+uw*W,yt=ty+W*.012;float yy=p.y-yt;
    float len=D*1.25;
    if(yy>0.&&yy<len){
      float ww=W*(.040+.055*yy/len);float dxw=p.x-x0-W*.01*sin(yy*40.);
      float m=cSat((ww-abs(dxw))/(ps+ww*.45));
      if(m>.01){
        float st=vn(vec2(dxw/ww*3.,yy*30.-t*3.));float st2=vn(vec2(dxw/ww*7.,yy*60.-t*5.));
        float fade=1.-smoothstep(len*.45,len,yy);
        float al=m*fade*(.7+.3*st)*(.85+.15*st2);
        vec3 wc=mix(vec3(.80,.88,.96),vec3(1.,.97,.90),step(0.,dxw*L))*(.92+.12*st2);
        if(abs(dxw)>ww*.7)al*=.6;
        o=over(o,vec4(wc,al));
      }
    }
    // mist puff at the fall's end
    vec2 mp=(p-vec2(x0,yt+len*.72))/vec2(W*.2,D*.3);float md=dot(mp,mp);
    if(md<1.){float mm=(1.-md)*(.35+.3*vn(mp*3.+vec2(0.,-t*.6)));o=over(o,vec4(vec3(.95,.96,.99),mm*.6));}
    if(det>.5&&k==0){vec2 rp=(p-vec2(x0,yt+len*.80))/vec2(W*.30,W*.30);float rr=length(rp);
      if(rr>.70&&rr<1.&&rp.y<0.){float hr=(rr-.70)/.30;vec3 rb=clamp(abs(fract(hr*.85+vec3(0.,.66,.33))*6.-3.)-1.,0.,1.);
        float ra=sin(hr*3.14159)*smoothstep(0.,-.6,rp.y)*.15*(.75+.25*sin(t*.4+sd));o=over(o,vec4(mix(rb,vec3(1.),.35),ra));}}
  }
  o.rgb=mix(o.rgb,cHaze(p,asp),hz);
  return o;
}

// ---- thin stone bridge from a to b (P space), arched up by ar
vec4 cBridge(vec2 p,vec2 a,vec2 b,float ar,float th,float hz,float asp){
  if(p.x<min(a.x,b.x)||p.x>max(a.x,b.x))return vec4(0.);
  float f=(p.x-a.x)/(b.x-a.x);
  float yd=mix(a.y,b.y,f)-ar*sin(3.14159*f);
  float n=floor(abs(b.x-a.x)/(th*5.))+1.;
  float sc=abs(sin(3.14159*f*n));
  float yb=yd+th+th*1.6*(1.-sqrt(sc));
  float ps=.0012;
  float m=cSat((p.y-(yd-th*.55))/ps+.5)*cSat((yb-p.y)/ps+.5);
  if(m<.01)return vec4(0.);
  vec3 c=vec3(.84,.78,.74);
  if(p.y<yd-th*.2)c=vec3(.98,.90,.76);              // lit parapet top
  else if(p.y>yd+th*.6)c=vec3(.52,.50,.64);         // arch underside in shadow
  if(p.y<yd&&p.y>yd-th*.2)c*=.8;
  vec4 o=vec4(c,m);o.rgb=mix(o.rgb,cHaze(p,asp),hz);return o;
}

vec4 cityL(vec2 uv,float asp,float t){
  vec2 p=vec2(uv.x*asp,uv.y);
  float X=asp; // screen width in P units
  vec4 o=vec4(0.);
  float b1=sin(t*.31)*.004,b2=sin(t*.23+2.)*.0035,b3=sin(t*.19+4.)*.002,b4=sin(t*.27+1.)*.0025,b5=sin(t*.17+3.)*.003;
  if(uv.y>.70)return o; // everything sits above the cloud sea
  // the great far city, deep in the haze behind everything
  o=over(o,cSkyline(p,vec2(X*.48,.528+b3*.6),X*.21,.68,asp,t));
  // far spire-towers scattered through the depth (hazier = farther)
  o=over(o,cTower(p,vec2(X*.83,.505+b5),.0085,.80,3.,asp,t));
  o=over(o,cTower(p,vec2(X*.66,.455-b3),.0065,.84,5.,asp,t));
  o=over(o,cTower(p,vec2(X*.13,.500+b4),.0078,.82,9.,asp,t));
  o=over(o,cTower(p,vec2(X*.30,.395+b5*.5),.0055,.86,13.,asp,t));
  o=over(o,cTower(p,vec2(X*.555,.300-b4*.5),.0048,.88,21.,asp,t));
  // a very far sky-ship crossing slowly
  {float f=fract(t/420.+.15);o=over(o,cShip(p,vec2(X*(1.08-1.2*f),.472+.002*sin(t*.5)),.0065,-1.,.74,asp,t)*smoothstep(0.,.03,f)*smoothstep(1.,.97,f));}
  // far haze islands near the horizon + the long aqueduct joining them
  o=over(o,cIsland(p,vec3(X*.46,.585+b3,.040),vec3(.05,.022,3.),.74,t,0.,asp,0.));
  o=over(o,cIsland(p,vec3(X*.72,.615-b3,.028),vec3(.035,.016,7.),.78,t,0.,asp,0.));
  o=over(o,cIsland(p,vec3(X*.20,.630+b4*.5,.032),vec3(.04,.014,5.),.80,t,0.,asp,0.));
  o=over(o,cBridge(p,vec2(X*.46+.033,.586+b3),vec2(X*.72-.02,.612-b3),.012,.0016,.78,asp));
  o=over(o,cBridge(p,vec2(X*.20+.028,.630+b4*.5),vec2(X*.46-.036,.586+b3),.004,.0020,.78,asp));
  // nearer towers
  o=over(o,cTower(p,vec2(X*.74,.395+b2*.6),.0075,.66,17.,asp,t));
  o=over(o,cTower(p,vec2(X*.40,.215+b5),.0072,.80,27.,asp,t));
  // mid-far castle island at the top
  o=over(o,cIsland(p,vec3(X*.50,.115+b4,.055),vec3(.075,.040,11.),.46,t,1.,asp,1.));
  // a sky-ship drifting across the upper sky, mid distance
  {float f=fract(t/300.+.55);o=over(o,cShip(p,vec2(X*(-.12+1.24*f),.255+.004*sin(t*.4)),.0115,1.,.48,asp,t)*smoothstep(0.,.03,f)*smoothstep(1.,.97,f));}
  // domed sky-temple island, right of the lane
  o=over(o,cIsland(p,vec3(X*.87,.285+b5,.058),vec3(.075,.044,101.),.32,t,1.,asp,1.));
  // right hero (mid depth, low right)
  o=over(o,cIsland(p,vec3(X*.95,.575+b2,.105),vec3(.16,.085,17.),.12,t,1.,asp,1.));
  vec3 sa=vec3(X*.70,.640+b4,.017);
  o=over(o,cIsland(p,sa,vec3(.040,.0,23.),.20,t,1.,asp,0.));
  o=over(o,cBridge(p,vec2(sa.x+.012,sa.y+.001),vec2(X*.95-.088,.586+b2),.007,.0034,.14,asp));
  // left hero (nearest)
  o=over(o,cIsland(p,vec3(X*.12,.39+b1,.125),vec3(.27,.125,41.),0.,t,1.,asp,2.));
  // a near sky-ship on the left, slowly cruising out of frame and back
  {float f=fract(t/260.+.05);o=over(o,cShip(p,vec2(X*(.30-.42*f),.565+.005*sin(t*.35)),.020,-1.,.06,asp,t)*smoothstep(0.,.04,f)*smoothstep(1.,.96,f));}
  // a few small birds gliding on the breeze (left side, well away from the play lane)
  if(uv.x<.42&&uv.y>.05&&uv.y<.30){
    for(int i=0;i<4;i++){float fi=float(i);float h=hs(vec2(fi,4.2));
      vec2 bp=vec2(mod(.02+fi*.045+t*(.006+.002*h),.30)-.04,.11+.035*fi+.012*sin(t*.5+fi*2.));
      vec2 d=(p-vec2(bp.x,bp.y))/.006;float fl=sin(t*(6.+2.*h)+fi*3.);
      float ax=abs(d.x);float wy=d.y+ax*(.25+.55*fl)-.35*ax*ax;
      float bm=step(ax,1.)*smoothstep(.34,.12,abs(wy)+ax*.12);
      o=over(o,vec4(vec3(.25,.27,.38),bm*.85));}
  }
  return o;
}

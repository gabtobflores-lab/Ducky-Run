/* a meteor comes down across the room and tears it open along its path. A: xy where it enters (x from the middle), zw where it goes; C0 white heat, C1 fire, C2 embers */
void main(){vec2 p=uvO();float a=asp();vec2 s0=vec2(a*.5+A.x,A.y),s1=vec2(a*.5+A.z,A.w),D=s1-s0;float Ln=length(D);D/=Ln;vec2 N=vec2(-D.y,D.x),e=p-s0;float u=dot(e,D),v=dot(e,N);
  float hd=S(0.,.42,q)*.35+min(q/.42,1.)*.65,hs_=hd*Ln*1.12-.06; /* where the stone is */
  float qh=u/(Ln*1.12),ta0=q-.42*sat(qh+.05); /* how long ago it passed here */
  float torn=(fbm(vec2(u*6.,sd))-.5)*.10+(vn(vec2(u*24.,sd+3.))-.5)*.030+(vn(vec2(u*70.,sd+8.))-.5)*.010;float o=max(0.,ta0);
  float wd=.010+pow(o,1.55)*3.1,w=abs(v)-wd*(1.+torn*2.2)-torn*S(0.,.10,o)*.7;float beh=step(u,hs_);
  if(beh<.5)w=max(length(p-(s0+D*hs_))-.008,0.)+.004;
  float op=1.-S(-1.5/R.y,1.5/R.y,w);op*=beh;float W=max(d<.5?w:(beh>.5?-w:9.),0.),V=max(d<.5?9.:w,0.); /* W: how deep in the room, V: in the leaving world */float hot=exp(-o*5.5);
  float curl=S(0.,.05,o)*exp(-W*26.);vec2 off=N*sign(v)*curl*.030;vec3 c=room(p-off);
  float sh=1.-.34*curl;c*=sh;
  float n=vn(vec2(u*38.,abs(v)*30.-T*2.));float ch=exp(-W*mix(60.,34.,n))*S(0.,.03,o);c=mix(c,vec3(.13,.07,.05),ch*.88*(.35+.65*hot));
  vec2 h=p-(s0+D*hs_);float al=dot(h,D),ac=dot(h,N),r=length(h);
  float tl=al<0.?exp(-abs(ac)/(.006+.030*sat(-al*1.6)))*exp(al*3.2):0.;tl*=.6+.8*vn(vec2(al*30.+T*30.,ac*60.));
  float dead=(1.-S(.40,.52,q))*S(0.,.07,q);float hdg=(exp(-r*r*2600.)*2.2+exp(-r*20.)*.95+exp(-r*5.)*.34)*dead;
  vec3 gl=C1.rgb*tl*1.6*dead+C0.rgb*hdg+C1.rgb*exp(-r*7.)*.5*dead;
  float em=exp(-abs(w)*mix(420.,120.,hot))*(.55+.75*n)*(.25+.75*hot)*S(-.02,.02,o);vec3 ec=mix(C2.rgb,mix(C1.rgb,C0.rgb,hot*hot),sat(hot*1.2+n*.3-.1));
  float lit=exp(-W*7.)*hot*.55*beh;c=mix(c,c*vec3(1.05,.72,.5)+vec3(.16,.06,.0),sat(lit+hdg*.4));
  float ro=mix(1.-op,op,d);vec4 k=pm(c,ro);float cv_=S(0.,.03,o)*beh*exp(-V*mix(60.,30.,n))*.9;k=ov(k,pm(vec3(.05,.03,.03),cv_*step(.5,d)*(1.-op)));k=ov(pm(ec,sat(em)),k);float ga=sat(max(gl.r,max(gl.g,gl.b)));k=ov(pm(gl/max(ga,.02),ga),k);put(k);}

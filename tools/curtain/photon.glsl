/* all the light of the room is drawn together into one ribbon, brighter the thinner it gets, and the ribbon runs out into a single point: there the Proton starts. A: xy where it goes (x from the middle); C0 the light, C1 its cool edge, C2 its warm one */
void main(){vec2 p=uvO();float a=asp(),f1=S(0.,.56,q),k1=S(.02,.40,q)*(1.-S(.44,.66,q));
  float wv=(.075*sin(p.x*7.5+1.1-T*2.2)+.03*sin(p.x*15.-T*3.4))*k1,yc=mix(.5,A.y,S(0.,.58,q))+wv;
  float h=mix(.78,.0011,pow(f1,.40))*(1.+.42*k1*sin(p.x*5.2+2.3+T*1.4)),dy=p.y-yc,y=dy/max(h,.0005); /* -1..1 across the ribbon */
  float e=1.5/R.y,ins=1.-S(h-e,h+e,abs(dy));vec2 s=vec2(p.x+wv*.3,mix(p.y,sat(.5+y*.5),S(0.,.16,q)));vec3 c=room(s);float br=S(.10,.52,f1);
  float thr=vn(vec2(p.x*2.6-T*1.5+sd,(y*.5+.5)*44.))*.6+vn(vec2(p.x*5.-T*2.6,(y*.5+.5)*120.))*.4; /* the light, lying in threads along it */
  float bul=sqrt(max(0.,1.-y*y));c*=mix(1.,.74+.30*bul,S(.04,.3,f1)*(1.-br));c=mix(c,mix(C1.rgb*.80,vec3(1.),S(.22,.72,thr*.95+bul*.10)),br*.92);
  float rm=exp(-(h-abs(dy))*130.)*S(.0,.10,f1);c+=vec3(.9,.95,1.)*rm*.45;c+=(dy>0.?C2.rgb:C1.rgb)*exp(-(h-abs(dy))*46.)*.16*S(.05,.3,f1);
  float xo=a*.5+A.x*S(.48,.90,q),x0=mix(a*.64,.0,pow(S(.48,.90,q),.8)),dx=abs(p.x-xo)-x0,lin=1.-S(-.02-.16*S(.48,.7,q),.004,dx);
  float ey=max(abs(dy)-h*.98,0.),pw=S(.03,.45,f1);float g=(exp(-ey/.0022)*1.15*S(.6,1.,f1)+exp(-ey/.014)*.50+exp(-ey/.07)*.26+exp(-ey/.24)*.07)*pw*lin*(1.-S(.90,1.,q));
  vec3 gc=mix(C1.rgb,C0.rgb,sat(g*1.1));gc=mix(gc,C2.rgb,.42*S(.002,.012,dy-h)*exp(-ey/.03));
  vec2 v=p-vec2(xo,yc);float pt=(exp(-dot(v,v)*9000.)*1.6+exp(-length(v)*34.)*.7+exp(-abs(v.y)*420.)*exp(-abs(v.x)*7.)*.6)*S(.72,.88,q)*(1.-S(.90,1.,q));
  vec4 k=pm(c,ins*(1.-S(.50,.58,q)));k=ov(pm(gc,sat(g)),k);k=ov(pm(C0.rgb,sat(pt)),k);put(k);}

/* all the light of the room is drawn together into one ribbon, whiter the thinner it gets; the ribbon curls up, and where it comes to rest it is the photon's own trail. pt: the ribbon, 40 points on their way from a wave to that trail (x, y, half its width, how much it bends); A: xy where the photon is now (x from the middle); B: the wave's height, how far it swings, half its width; C0 the light, C1 its cool edge, C2 its warm one */
uniform vec4 pt[40];
void main(){vec2 p=uvO();float a=asp();vec2 hd=vec2(a*.5+A.x,A.y);float e=1.5/R.y;
  float wv=(.075*sin(p.x*7.5+1.1-T*2.2)+.03*sin(p.x*15.-T*3.4))*B.y,h=B.z*(1.+.42*B.y*sin(p.x*5.2+2.3+T*1.4)),dy=p.y-B.x-wv,y=dy/h,ed=abs(dy)-h,al=p.x/a; /* while it is wide: a wave across the whole room */
  float w=S(.30,.42,q);if(w>0.){float bd=9.,by=0.,bh=1.,bu=0.,bk=0.;for(int i=0;i<39;i++){vec4 m=pt[i],n=pt[i+1];vec2 b=n.xy-m.xy,v=p-m.xy;float t=sat(dot(v,b)/max(dot(b,b),1e-8)),r=mix(m.z,n.z,t),l=length(v-b*t),g=l-r;if(g<bd){bd=g;bh=r;by=(b.x*v.y-b.y*v.x>0.?1.:-1.)*l;bu=(float(i)+t)/39.;bk=.5*mix(m.w,n.w,t)*dot(b,b)*t*(1.-t);}}by+=bk;bd=abs(by)-bh; /* then a line that can turn */
    ed=mix(ed,bd,w);y=mix(y,by/max(bh,.0008),w);h=mix(h,bh,w);al=mix(al,bu,w);}
  float ins=1.-S(-e,e,ed),x=clamp(y,-1.,1.);vec2 s=vec2(p.x+wv*.3,mix(p.y,sat(.5+x*.5),S(0.,.20,q)));vec3 c=room(s);float thin=1.-S(.03,.34,h),br=S(.10,.46,q)*mix(.6,1.,thin);
  float thr=vn(vec2(al*1.5-T*1.1+sd,(x*.5+.5)*40.))*.6+vn(vec2(al*3.-T*2.,(x*.5+.5)*110.))*.4; /* the light, lying in threads along it */
  float bul=sqrt(max(0.,1.-x*x));c*=mix(1.,.74+.30*bul,S(.05,.26,q)*(1.-br));c=mix(c,mix(C1.rgb*.80,vec3(1.),S(.22,.72,thr*.95+bul*.10)),br*.94);
  float de=max(-ed,0.),on=S(.02,.14,q);c+=vec3(.9,.95,1.)*exp(-de*130.)*on*.45;c+=(y>0.?C2.rgb:C1.rgb)*exp(-de*46.)*.16*S(.10,.3,q);
  float cool=S(.76,.97,q),ey=max(ed,0.),pw=S(.06,.40,q);float g=(exp(-ey/.0022)*.9*thin+exp(-ey/.014)*.46+exp(-ey/.07)*.24*(1.-.5*cool)+exp(-ey/.24)*.07)*pw*(1.-S(.70,.95,q));
  vec3 gc=mix(C1.rgb,C0.rgb,sat(g*1.1));gc=mix(gc,C2.rgb,.42*S(.002,.012,ed*(y>0.?1.:0.))*exp(-ey/.03));
  vec2 v=p-hd;float l=length(v),z=S(.60,.86,q)*(1.-S(.88,1.,q)),bt=(exp(-l*l*7000.)*1.5+exp(-l*34.)*.6+exp(-abs(v.y)*420.)*exp(-abs(v.x)*7.)*.5)*z; /* the light gathers at its head */
  float cv=1.-S(.66,.94,q); /* the dark round it clears once the ribbon lies where the trail is: from white hot it cools into its own strands */
  vec4 k=ov(pm(c,ins*(1.-cool)),vec4(0.,0.,0.,cv));k=ov(pm(gc,sat(g)*(1.-ins)),k);k=ov(pm(C0.rgb,sat(bt)),k);put(k);}

/* we leave the ground. The room tips away below us, its far edge comes down the picture and bends: it is the edge of the Earth, with the thin blue air along it and the event's own sky hanging above. Night falls over it from below until it is the dark Earth of the event. Leaving, that edge comes up from below with the day on it, the air above it turns from black to blue, and we are back on the ground. A: the edge's highest place (x over the width, y), how much it curves */
void main(){vec2 p=uvO();float a=asp(),x=p.x-(.5+A.x)*a,yl=A.y+A.z*x*x,u=p.y-yl,e=1.2/R.y,un=max(u,0.),up=max(-u,0.);
  float k=d<.5?S(0.,.42,q):1.-S(.50,.96,q); /* how far the ground is tipped */
  float z=1./(un+.16);vec2 g=vec2(.5*a+(p.x-.5*a)*mix(1.,.62*z+.38,k*.7),mix(p.y,p.y+.10*z-.10,k));vec3 c=room(g);float lm=dot(c,vec3(.3,.5,.2));c=mix(vec3(lm),c,1.+.9*k);
  float z2=1./(un+.035);vec2 w=vec2(x*z2*.55+sd,z2*.34-T*.18);float cl=fbm(w*vec2(1.,1.25)),far_=exp(-un/.055);c=mix(c,vec3(1.),S(.42,.80,cl)*.75*k*(1.-far_));c*=1.-vec3(.10,.07,.04)*k*S(.55,.25,cl)*(1.-far_); /* a deck of cloud, lying flat, far below */
  c=mix(c,vec3(.80,.90,1.),(.80*exp(-un/.045)+.30*exp(-un/.20))*k);
  float ex=1.-.30*S(.10,.60,abs(x)/max(a,.3)); /* the edge is brightest at its highest place */
  if(d<.5){float n=sat((q-.26)/.56)*2.1-1.15*exp(-un/.22),n1=S(0.,.55,n),n2=S(.35,1.05,n);c=mix(c,vec3(.13,.27,.56)*(.55+.75*lm)*(.8+.4*cl),n1);c=mix(c,vec3(.004,.010,.026),n2);
    float t=S(.03,.16,q),o=1.-S(.74,.96,q),L=exp(-abs(u)/.0028)*1.1*ex;c+=vec3(.86,.95,1.)*L*t*o;float in_=1.-S(-e,e,-u);in_*=1.-S(.70,.97,q);
    vec3 A1=vec3(.80,.93,1.)*exp(-up/.0042)*1.1*ex+vec3(.24,.55,1.)*exp(-up/.017)*.85*ex+vec3(.10,.28,.80)*exp(-up/.055)*.42;A1*=t*o*S(-e,e,-u);float m=max(A1.r,max(A1.g,A1.b));put(ov(pm(c,in_),pm(A1/max(m,1e-3),sat(1.-exp(-m*1.4)))));}
  else{float t=S(0.,.10,q),w_=S(.15,.72,q),in_=S(-e,e,u);c+=vec3(.95,.98,1.)*exp(-un/.004)*k*t*.8;
    vec3 A1=vec3(.90,.97,1.)*exp(-up/.0045)*1.2*ex+vec3(.36,.66,1.)*exp(-up/(.018+.05*w_))*1.*ex+vec3(.16,.42,.92)*exp(-up/(.05+.34*w_))*(.45+1.1*w_);A1*=t;float m=max(A1.r,max(A1.g,A1.b));put(ov(pm(c,in_),pm(A1/max(m,1e-3),sat(1.-exp(-m*1.4)))));}}

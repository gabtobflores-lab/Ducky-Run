/* Dreamlit. Arriving: the line down the middle of the room lights up, and the room turns out to be two tall doors: they swing open, light pours through, and the evening lies behind them. Leaving: the event's own door comes toward us, full of day, until we are through it.
   A: x, y the middle of that door (x from the middle of the screen, y from the top), how large it has grown, how far it has come to the middle of the picture; B: how far everything stands apart on a wide screen */
const vec3 DR=vec3(1.626,-1.,20.);const vec2 DC=vec2(.663,-.749),DS=vec2(2.137,3.14); /* the door, as tools/v3/dream/sky.glsl has it */
float bx(vec2 p,vec2 b){vec2 e=abs(p)-b;return length(max(e,0.))+min(max(e.x,e.y),0.);}
float ez(float x){x=sat(x);return x*x*x*(x*(6.*x-15.)+10.);}
void main(){vec2 p=uvO();float a=asp(),ha=a*.5,px=1./R.y;
  if(d<.5){float ln=S(0.,.17,q),th=1.72*ez((q-.13)/.80),s=sin(th),co=cos(th),D=1.15,Z=1.+1.5*pow(sat((q-.46)/.54),2.);
    vec2 m=(p-vec2(ha,.5))/Z;float ax=abs(m.x),dn=co*D+ax*s,u=dn>.001?D*(ha-ax)/dn:-1.,k=(D+u*s)/D,v=m.y*k+.5,e=1.2*px*k/Z;
    float in_=S(-e,e,u)*S(-e,e,ha-u+(1.-S(.12,.15,q))*9.*e)*S(-e,e,v)*S(-e,e,1.-v)*step(0.,u);
    if(q<.13)in_=1.;float gw=ha*(1.-co)*D/(D+ha*s); /* half the way the doors stand open, in the picture */
    vec3 c=room(vec2(m.x<0.?u:a-u,v));float ie=ha-u,rn=S(.0,1.,ln*1.7-abs(v-.5)*1.4); /* the light runs along the line from the middle, up and down */
    c=mix(c,c*vec3(.70,.69,.86),s*(.30+.55*u/ha)*S(0.,.4,th)); /* turned away from us, they stand against the light */
    float fr=min(min(u,ie),min(v,1.-v)),l1=exp(-pow((fr-.032)/.0016,2.)),l2=exp(-pow((fr-.044)/.0011,2.)),sh=exp(-pow((fr-.0350)/.0022,2.));c=mix(c,vec3(.62,.58,.82),sh*.34*rn);c=mix(c,vec3(1.),(l1*.95+l2*.7)*rn); /* a double frame, like the door on the water */
    float sp=(.30+.70*S(0.,.35,th))*rn;c+=(1.-c)*vec3(1.,.945,.99)*(exp(-ie*150.)*1.05+exp(-ie*22.)*.62+exp(-ie*6.)*.34*S(0.,.5,th))*sp;
    float sf=.65+.35*vn(vec2(atan(m.x,abs(m.y)+.35)*16.+sd,T*.5)),fl=(1.-S(.30,.80,q))*S(.10,.20,q)*sf,g=max(ax-gw,0.);
    vec3 lc=mix(vec3(1.,.985,1.),vec3(.93,.87,.99),S(.0,.20,ax));vec4 o=pm(lc,sat(fl*(1.45-.62*S(0.,.5,abs(m.y)-gw)))); /* the light behind them, so bright at first that nothing can be seen through it */
    o=ov(pm(clamp(c,0.,1.),in_),o);o=ov(pm(vec3(1.,.96,.995),sat((exp(-g*26.)*.55+exp(-g*8.)*.26)*S(.10,.26,q)*(1.-S(.46,.86,q))*sf)),o);
    vec2 w=vec2(m.x*16.,m.y*16.+T*.55),wi=floor(w),f=fract(w)-.5-(h2(wi+sd)-.5)*.6;float h=hs(wi+9.),tw=pow(.5+.5*sin(T*(3.+4.*h)+h*60.),3.); /* what glitters in it */
    o=ov(pm(vec3(1.),step(.74,h)*exp(-dot(f,f)*mix(900.,200.,h2(wi).x))*tw*exp(-g*9.)*S(.14,.3,q)*(1.-S(.74,.98,q))),o);put(o);}
  else{float z=A.z;vec2 c0=vec2(ha+A.x,A.y),c1=mix(c0,vec2(ha,.5),A.w),r=c0+(p-c1)/z;vec2 y=vec2(r.x-ha-B.x,.655-r.y); /* where this lies in the event's own picture */
    float dd=DC.x-y.x*DC.y,uu=(y.x*DR.z-DR.x)/dd,zz=max(DR.z+uu*DC.y,.5);vec2 g=vec2(uu-DS.x*.5,y.y*zz-DR.y-DS.y*.5),K=vec2(0.,1.),f=g+K;float w=px/z*zz,ou=bx(f,DS*.5+K),in_=bx(f,DS*.5-vec2(.235,.185)+K),fo=S(-w,w,g.y+DS.y*.5);
    float n=.5+.5*vn(vec2(atan(y.x-.1225,y.y)*7.+sd,T*.35)),day=S(.30,.80,q);vec3 rm=mix(vec3(1.,.985,.99),room(p),day);
    float open=S(w,-w,in_)*mix(fo,1.,S(.35,.6,q)),lit=S(0.,.30,q); /* through it: first only light, then the room it belongs to */
    float ln=(S(.030+w*1.5,0.,abs(ou))*.95+S(.024+w*1.5,0.,abs(in_))*.9)*mix(fo,1.,S(.35,.6,q)),gl=(exp(-max(in_,0.)*mix(5.,1.05,S(.1,.8,q)))*(.34+.62*S(.15,.75,q))+exp(-max(in_,0.)*14.)*.3)*(.70+.30*n)*mix(S(-1.2,.1,g.y+DS.y*.5),1.,S(.2,.6,q));
    vec4 o=pm(mix(vec3(1.,.95,.985),vec3(1.,.985,.975),day),sat(gl)*lit);o=ov(pm(vec3(1.,.99,1.),sat(ln)*lit),o);put(ov(pm(rm,open*S(0.,.10,q)),o));}}

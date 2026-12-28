/* evening comes down over the room, stars first, until it is night; then the aurora lights up, ray after ray, from the horizon to the top of the sky. Leaving, it is dawn: rose, then gold, then day, rising from below. C0 the rays' green, C1 their violet, C2 the night */
vec3 ngt(float y){return mix(C2.rgb*.45,C2.rgb,S(0.,1.,y));}
void main(){vec2 p=uvO();float a=asp(),y=p.y;vec3 rm=room(p);
  if(d<.5){float n=fb3(p*vec2(1.6,1.1)+sd),k=S(0.,1.,sat(q/.40)*1.62-y*.52-(n-.5)*.18);
    vec3 du=mix(vec3(.36,.40,.72),vec3(.98,.70,.66),S(.10,1.,y+(n-.5)*.12)),c=mix(rm,mix(rm*du,du,.35),S(0.,.52,k));c=mix(c,ngt(y),S(.34,1.,k));
    vec2 g=p*vec2(30.),gi=floor(g),gf=fract(g)-.5-(h2(gi)-.5)*.7;float h=hs(gi+3.);c+=vec3(.86,.92,1.)*step(.72,h)*exp(-dot(gf,gf)*mix(900.,260.,hs(gi+8.)))*S(.70,1.,k)*(.55+.45*sin(T*3.+h*50.))*S(1.02,.45,y);
    float u=p.x+.10*(y-.5)+.03*sin(y*5.+T),rn=.55*vn(vec2(u*7.+sd,T*.35))+.45*vn(vec2(u*24.-sd,T*.55)),hq=S(0.,1.,sat((q-.36)/.60)),di=y<.74?(.74-y)/.74:(y-.74)/.30,x=hq*1.95-di*(.92+.25*(1.-rn))-(1.-rn)*.42;
    float m=S(0.,.52,x),ed=exp(-pow((x-.16)/.17,2.))*(.25+.95*rn*rn)*S(.36,.46,q)*(1.-S(.86,1.,q));vec3 gc=mix(C0.rgb,C1.rgb,S(.62,.10,y));put(ov(pm(gc,sat(ed*.50)),pm(c,1.-m)));}
  else{float n=fb3(p*vec2(1.5,1.)+sd),k=q*1.62-(1.-y)*.56-(n-.5)*.10,al=S(0.,.50,k);vec3 dw=mix(vec3(.55,.42,.70),vec3(.97,.62,.56),S(.05,.36,k));dw=mix(dw,vec3(1.,.86,.68),S(.28,.62,k));vec3 c=mix(dw,rm,S(.42,1.,k));put(pm(c,al));}}

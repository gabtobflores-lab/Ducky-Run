/* the room is a world of its own: we leave it, it curls up into a ball, pink on one side and teal on the other, smaller and smaller, and falls into the place of the event's star; there it lights up, and as the eye gets used to the light it is that star. Leaving, the light in the middle of what is left becomes the ball again, and it grows until we stand in the room. A: where the star is (x from the middle), how large. C0 white hot, C1 the colour of its glare, C2 the light on the ball's edge */
vec4 ball(vec2 v,float r,float ra,float M,float k,float on){ /* the room on a ball: k how round it is, M how much of the room is on it */
  vec2 o=v/ra;float l=min(length(o),1.),mu=sqrt(max(1.-l*l,0.)),as=l>.001?asin(min(l,.9995))/l:1.;vec3 c=room(vec2(asp()*.5+A.x,A.y)+v*mix(1.,M/ra*as*.80,k));
  float g=dot(c,vec3(.3,.5,.2));c=max(mix(vec3(g),c,1.+2.1*k),0.);c*=mix(1.,.60+.46*mu,k);
  float fr=pow(1.-mu,2.6);c+=C2.rgb*fr*.75*k*on;c+=vec3(1.)*exp(-dot(o-vec2(-.30,-.42),o-vec2(-.30,-.42))*11.)*.17*k*k;return vec4(c,l);}
vec3 lit(float L){vec3 c=1.-exp(-L*C1.rgb);return mix(c,vec3(1.,.985,.95),S(.7,4.6,L));} /* light that is too much for the eye: white in the middle, then gold, then ember, as far as it reaches */
float glare(float ox,vec2 v,float ra,float I){float x=ox/(.035+.10*ra);return I*(.50*exp(-x*1.3)+.46/(1.+x*x*.7)+.05/(1.+x*.35)+.10*exp(-abs(v.y)/.005)*exp(-ox/.22));}
vec4 all_(vec3 c,float in_,vec4 h,float L){L*=1.-.55*in_;vec3 g=lit(L);float m=max(g.r,max(g.g,g.b));vec4 k=ov(pm(c,in_),h);vec3 on=1.-(1.-k.rgb)*(1.-g);return vec4(on,k.a+(1.-k.a)*m);} /* (light is added to what is there, it never covers it) */
void main(){vec2 p=uvO();float a=asp();vec2 s=vec2(a*.5+A.x,A.y),v=p-s;float r=length(v),far=length(vec2(a*.5+abs(A.x),max(A.y,1.-A.y)))+.05,px=1.1/R.y;
  if(d<.5){float f=sat(q/.52),e=mix(f*f*(3.-2.*f),f,.18),sm=A.z*1.01,ra=far*exp(log(sm/far)*e);
    float k=S(.02,.40,f),ht=S(.38,.56,q);vec4 b=ball(v,r,ra,far,k,S(0.,.10,q));vec3 c=mix(b.rgb,mix(C0.rgb,vec3(1.,.80,.46),pow(b.a,4.)*.9),S(0.,1.,ht*2.2-b.a*1.15));
    float in_=(1.-S(-px,px,r-ra))*(1.-S(.52,.80,q)),I=2.1*S(.38,.54,q)*pow(1.-S(.52,.96,q),1.8);
    float ox=max(r-ra,0.),nr=S(.0,.10,q)*(1.-S(.54,.74,q));vec4 h=pm(mix(C2.rgb,vec3(1.),exp(-ox/.012)),sat(exp(-ox/.006)*.55+exp(-ox/(.03+.10*ra))*.34)*nr*S(-3.*px,-px,r-ra));
    put(all_(c,in_,h,glare(ox,v,ra,I)));}
  else{float f=sat((q-.10)/.82),e=mix(f*f*(3.-2.*f),1.-(1.-f)*(1.-f),.25),ra=.012*exp(log((far+.03)/.012)*e);float k=1.-S(.55,.97,q),ht=1.-S(.16,.46,q);
    vec4 b=ball(v,r,ra,far,k,1.);vec3 c=mix(b.rgb,mix(C0.rgb,vec3(1.,.80,.46),pow(b.a,4.)*.9),S(0.,1.,ht*2.-(1.-b.a)*.6));float in_=(1.-S(-px,px,r-ra))*S(.08,.16,q);
    float ox=max(r-ra,0.),nr=S(.08,.2,q);vec4 h=pm(mix(C2.rgb,vec3(1.),exp(-ox/.012)),sat(exp(-ox/.006)*.6+exp(-ox/(.03+.12*ra))*.40)*nr*S(-3.*px,-px,r-ra));
    float I=2.3*S(.0,.20,q)*(1.-S(.20,.62,q));put(all_(c,in_,h,glare(ox,v,ra,I)));}}

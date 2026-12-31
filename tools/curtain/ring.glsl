/* the low winter sun breaks through, and its halo runs outwards from it over the whole room: a wave of cold light with the ring's own colours on its front and ice glinting in it; behind it the air is clear. A: where the event's sun is (x from the middle), how large its own ring is */
void main(){vec2 p=uvO();float a=asp();vec2 s=vec2(a*.5+A.x,A.y),v=p-s;float r=length(v),far=length(vec2(a*.5+abs(A.x),1.-A.y)),an=atan(v.y,v.x);
  float e=S(0.,1.,sat((q-.10)/.86)),w=mix(d<.5?-.10:-.47,far+.52,mix(e,sat((q-.10)/.86),.35)),n=fb3(vec2(v.x*2.6+sd,v.y*2.6-T*.25)),x=r+(n-.5)*.030-w; /* below 0: the wave has passed */
  vec3 rm=room(p),ice=vec3(.955,.980,1.);float den=.55+.65*vn(vec2(cos(an),sin(an))*2.3+sd+T*.12),up=S(.02,.16,q)*(1.-S(.90,1.,q));
  float inn=1.-S(-.46,-.02,x),veil=d<.5?1.-inn:1.-S(-.02,.42,x),al=veil;vec3 c;
  if(d<.5){float cool=S(0.,.30,q);c=mix(rm,mix(rm,vec3(.80,.89,.985),.80),cool*S(1.1,.0,x));c=mix(c,ice,sat(S(.34,-.02,x)*S(.06,.20,q)));}
  else{c=mix(rm,ice,sat(S(-.55,-.05,x))*(1.-S(.80,1.,q)));}
  float wd=.013+.012*S(0.,.6,w),k=x/wd;vec3 L=vec3(1.,.60,.50)*exp(-pow(k+1.25,2.)*1.1)*.42+vec3(1.,.86,.62)*exp(-pow(k+.25,2.)*1.2)*.55+vec3(1.)*exp(-pow(k-.8,2.)*.8)*.95+vec3(.66,.82,1.)*exp(-pow(k-2.4,2.)*.35)*.50+vec3(.95,.98,1.)*exp(-abs(x)/.060)*.34; /* red within, gold, white, blue without */
  float dg=exp(-pow(v.y/(.040+.02*w),2.));L*=den*(1.+1.5*dg);
  vec2 g=p*vec2(74.,74.)+vec2(0.,-T*1.6),gi=floor(g),gf=fract(g)-.5-(h2(gi)-.5)*.6;float h=hs(gi+sd),tw=pow(max(0.,sin(T*(3.+5.*h)+h*40.)),6.),gl=step(.83,h)*tw*(exp(-dot(gf,gf)*70.)+.5*exp(-abs(gf.x)*34.)*exp(-gf.y*gf.y*900.)+.5*exp(-abs(gf.y)*34.)*exp(-gf.x*gf.x*900.))*exp(-pow(x/.20,2.));
  float g0=exp(-r/(.035+.16*S(0.,.3,q)))*S(0.,.14,q)*(1.-S(.26,.60,q));vec3 add=(L*.80+vec3(1.,.98,.95)*(gl*1.3+g0*1.2))*up;float m=max(add.r,max(add.g,add.b));
  put(ov(pm(add/max(m,1e-3),sat(1.-exp(-m*1.5))),pm(c,al)));}

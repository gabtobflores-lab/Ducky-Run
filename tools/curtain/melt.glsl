/* it gets so hot that the room melts: thick and glossy it runs down off the sky; and at the end it is poured back over it. C0 the light on it, C1 its warm edge */
float run(float x){float w=x+.012*sin(x*31.+T);return (vn(vec2(w*7.+sd*3.,1.))-.5)*.40+(vn(vec2(w*15.+sd,5.))-.5)*.24;}
void main(){vec2 p=uvO();float a=asp(),f=mix(q,q*q*(3.-2.*q),.35),Y=mix(-.50,1.50,f),am=S(0.,.30,q),go=1.-S(.80,.99,q)*step(.5,d);
  float e=.0035,E=Y+run(p.x)*am,E1=Y+run(p.x-e)*am,E2=Y+run(p.x+e)*am,sl=clamp((E2-E1)/(2.*e),-9.,9.);
  float t=(d<.5?p.y-E:E-p.y)/sqrt(1.+sl*sl*.55); /* how far inside the liquid, across its edge */
  float px=1.4/R.y,un=S(-px,px,t);float lip=.034,u=sat(t/lip),h=sqrt(max(0.,1.-(1.-u)*(1.-u)));float dh=(1.-u)/max(h,.18);
  vec2 g=normalize(vec2(-sl,1.)*(d<.5?1.:-1.));float flow=(vn(vec2(p.x*30.,p.y*2.4-T*1.1))-.5)*.22+(vn(vec2(p.x*64.,p.y*3.-T*1.6))-.5)*.10;
  vec3 n=normalize(vec3(-g*dh*.80*step(.001,1.-u)+vec2(flow*exp(-t*3.),0.),.62));
  vec2 o=n.xy*.045+vec2(flow*.05,(d<.5?-1.:1.)*.06*exp(-t*5.));vec3 c=room(p+o*exp(-t*2.)*go*min(am*8.,1.));
  float wm=exp(-max(t,0.)*4.2)*am*go;c=mix(c,mix(c,C1.rgb,.62),wm);float li=sat(dot(n,normalize(vec3(-.45,-.75,.60))));c*=mix(1.,.70+.40*li,exp(-t*9.));
  vec3 hv=normalize(vec3(-.30,-.55,.95));float sp=pow(sat(dot(n,hv)),70.)*1.1+pow(sat(dot(n,hv)),16.)*.16;c+=C0.rgb*sp*exp(-t*14.);c+=C1.rgb*vec3(.30,.10,.0)*pow(1.-u,3.);
  float sh=exp(-max(-t,0.)*30.)*.30*(1.-un);vec4 k=ov(pm(c,un),pm(vec3(.30,.13,.05),sh*.7*am*(1.-S(.94,1.,q))));put(k);}

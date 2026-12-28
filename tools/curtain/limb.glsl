/* you rise out of the air: the edge of the Earth goes down past you with all its blue, and above it there is only space. A: x where the sun comes over the edge; C0 the brightest line, C1 the blue, C2 the last of the air */
void main(){vec2 p=uvO();float a=asp(),x=p.x-a*.5,qq=d<.5?q:1.-q,f=S(0.,1.,qq)*.55+qq*.45,ra=1.75;
  float top=mix(-.14,1.55,f),y=length(vec2(x-.04,p.y-(top+ra)))-ra; /* over 0: above the ground, how high */
  float th=.020+.05*f,h=y/th;
  float cl=fbm(vec2(x*5.+sd,(-y)*22./(1.+f*2.)+T*.05)),cl2=fbm(vec2(x*13.-sd,(-y)*60.));
  vec3 day=room(p);float inn=sat(-y/.55);vec3 sea=mix(vec3(.62,.80,.97),vec3(.16,.40,.78),S(0.,.55,-y));sea=mix(sea,vec3(1.),S(.46,.72,cl*.75+cl2*.25)*.85*S(0.,.05,-y));
  float bl=S(0.,.42,f)*(1.-S(.02,.9,-y/(.10+.95*f)));vec3 g=mix(day,sea,sat(bl*1.35));g=mix(g,C0.rgb,exp(y/(.018+.03*f))*.95);
  float s=exp(-max(h,0.)*.9),b=exp(-max(h,0.)*.42),o=exp(-max(h,0.)*.17);
  vec3 air=C0.rgb*s*1.1+C1.rgb*b*.95+C2.rgb*o*.5;float aa=sat(s*1.0+b*.72+o*.40)*step(0.,y)*(1.-S(.78,1.,qq));
  float sx=(x-A.x)/.5,su=exp(-sx*sx*9.)*exp(-abs(y)/.02)*S(.12,.4,f),fl=exp(-length(vec2(x-A.x,y*1.3))*9.)*S(.12,.4,f)*(1.-S(.86,1.,f));
  vec4 c=y<0.?pm(g,1.):pm(air/max(aa,.02),aa);
  float day2=(1.-S(.0,.30,f))*step(0.,y);c=ov(c,pm(mix(room(p),C1.rgb,sat(f*3.)),day2)); /* at first the sky above is still as bright as the room */
  c=ov(pm(vec3(1.,.97,.92),sat(su*1.2+fl*.9)),c);put(c);}

/* 2.1 Dreamlit: a pale, hazy evening over still water, all of it soft light. A door of light stands on the water a little way out; its light runs toward us over the ripples.
   The flowers, the butterfly, its ribbon and everything that glitters are drawn over this (life.glsl, pass.glsl). bnk: soft clouds, their three lights above, how solid they are below (bake/bank.py); til: Aqua's tile of moving water.
   dw: how far the evening has come (0..1), the door's light, how far it stands open, the light in the haze; lo: the two big flowers (x, distance, how bright); bp: the balls (x of each, their height, how much of their light the water takes); fl: how far everything stands apart on a wide screen */
uniform float bk;uniform sampler2D bnk,til;uniform vec4 dw,lo1,lo2,bp;uniform vec2 fl;
const float HZ=.655;                         /* where the water ends, from the top */
const vec3 DR=vec3(1.626,-1.,20.);           /* the door: where its far post stands on the water (x, y, distance), in heights of the eye over the water */
const vec2 DC=vec2(.663,-.749),DS=vec2(2.137,3.14); /* the way it faces; how wide and how high */
#define S smoothstep
float box(vec2 p,vec2 b){vec2 q=abs(p)-b;return length(max(q,0.))+min(max(q.x,q.y),0.);}
vec3 wash(float y){vec3 c=mix(vec3(.452,.492,.705),vec3(.530,.550,.765),S(-.02,.26,y));c=mix(c,vec3(.572,.588,.785),S(.22,.46,y));c=mix(c,vec3(.655,.645,.835),S(.44,.60,y));return mix(c,vec3(.735,.705,.875),S(.57,.655,y));}
/* the door, seen along the ray (x, up, 1) from a height e over our own eye (-2: from its picture in the water): x: its edges of light, y: the light inside it, z: how wide its glow reaches */
vec3 door(vec2 r,float w,float e){float d=DC.x-r.x*DC.y,u=(r.x*DR.z-DR.x)/d,z=max(DR.z+u*DC.y,.5);vec2 q=vec2(u-DS.x*.5,r.y*z+e-DR.y-DS.y*.5);
  vec2 B=DS*.5,I=B-vec2(.235,.185);vec2 f=q+vec2(0.,1.),K=vec2(0.,1.);float a=box(f,B+K),b=box(f,I+K),o=box(f,B+K-vec2(.085,.065)),x=w*z,open=S(-x,x,q.y+B.y); /* its foot is in the water: no line there */
  float ln=S(.030+x,.0,abs(a))*.95+S(.024+x,.0,abs(b))*.80+S(.016+x,.0,abs(o))*.22,gl=exp(-abs(a)*9.)*.30+exp(-abs(b)*12.)*.20,body=S(x,-x,a)*S(-x,x,b)*.36;
  return vec3((ln+body)*open+gl*S(-.35,.10,q.y+B.y),S(x,-x,b)*open,exp(-max(a,0.)*2.1));}
/* what lies behind it: a brighter evening, and the light that comes out of it */
vec3 beyond(vec2 r,vec3 c){vec2 q=vec2(r.x-fl.x-.1195,r.y+.004);float s=length(q),fo=exp(-max(r.y+.052,0.)*13.);vec3 o=mix(vec3(.585,.610,.860),vec3(.800,.745,.935),S(.09,-.05,r.y));o+=(1.-o)*vec3(1.,.93,.97)*(exp(-s*62.)*.75+exp(-s*20.)*.42+fo*.86);
  return mix(mix(c,o,.80),vec3(1.,.985,.995),clamp(dw.z*1.05-s*1.2*(1.-dw.z),0.,1.));}
vec3 air(vec2 p,float lod){float y=p.y;vec3 c=wash(y);
  if(lod<.5){vec2 g=vec2(p.x+.112+fl.y*.5,y-.205);
    float n=fbm(vec2(p.x*3.1+3.7+t*.006,y*4.6-p.x*1.9)),m=fbm(vec2(p.x*7.+n*1.3-t*.010,y*9.+p.x*3.+7.)),ri=g.x*(.95-2.2*g.x)-g.y+(n-.5)*.17+(m-.5)*.05,wi=exp(-dot(g,g)*22.); /* thin veils of cloud, lit pink from behind near the top */
    c=mix(c,vec3(.765,.685,.880),clamp(S(.34,.78,n)*.55+S(.42,.80,m)*.28,0.,1.)*(.22+.78*wi)*S(.60,.22,y)*dw.w);
    c+=(1.-c)*vec3(1.,.80,.94)*(wi*.26*(.5+n)+exp(-abs(ri)*(24.-10.*m))*exp(-dot(g,g)*95.)*.50*S(.25,.75,m+.12)+exp(-length(g*vec2(1.,1.15))*34.)*.55)*dw.w;
    float v=(y-.520)/.140;if(v>0.&&v<1.){float k=S(.0,.35,v);vec2 q=vec2(fract(p.x*.95+.18+t*.0006),clamp(v,.004,.994)*.5);vec3 l=texture2D(bnk,q).rgb/vec3(1.6,1.25,1.);float a=texture2D(bnk,q+vec2(0.,.5)).r*k; /* low clouds, all but lost in the haze */
      c=mix(c,mix(vec3(.620,.610,.825),vec3(.865,.785,.925),clamp(l.x*.85+l.y*.35,0.,1.)),a*.46*(.35+.65*S(.02,.24,abs(p.x-.02)))*(1.-.70*S(.55,1.,v)));}
    vec2 st=p*62.,i=floor(st);float h=hs(i);if(h>.982){vec2 f=fract(st)-.5-(vec2(hs(i+3.),hs(i+9.))-.5)*.6;c+=vec3(1.,.96,1.)*exp(-dot(f,f)*(110.-50.*hs(i+5.)))*(.12+.60*pow(.5+.5*sin(t*(.6+h*7.)+h*90.),3.))*S(.62,.40,y)*S(.04,.2,y)*.8;}}
  c=mix(c,vec3(.800,.750,.905),exp(-abs(y-HZ)*20.)*.55);
  vec2 dp=vec2(p.x-fl.x-.1225,y-.632);float dl=length(dp*vec2(1.,.62)),ba=length((p-vec2(fl.x+.1225,.706))*vec2(.55,2.));
  c+=(1.-c)*vec3(1.,.86,.96)*(exp(-dl*17.)*.34+exp(-dl*5.)*.17+exp(-ba*19.)*.30)*dw.y;return c;}
/* haze over everything: thickest where the water ends, drifting in slow banks, and bright round every light */
vec3 haze(vec3 c,vec2 p){float n=fbm(vec2(p.x*2.1+t*.018,p.y*3.4-t*.006)),m=fbm(vec2(p.x*4.3-t*.026+5.,p.y*7.5+n*1.6)),b=exp(-pow((p.y-HZ+.012)*8.2,2.)),lo=S(.70,1.,p.y);
  float k=(.17+.66*b*(.50+.75*m)+.26*S(.30,.75,n)+.18*lo*m)*(.55+.45*dw.x);vec3 v=mix(vec3(.700,.690,.875),vec3(.865,.815,.940),clamp(b*.75+(n-.4)*.8,0.,1.));
  vec2 d=p-vec2(fl.x+.1225,.635);v+=(1.-v)*vec3(1.,.92,.98)*exp(-length(d*vec2(1.,.8))*6.5)*.62*dw.y;return mix(c,v,clamp(k,0.,.82));}
vec3 lit(vec2 r,vec3 c,float w){vec3 d=door(vec2(r.x-fl.x,r.y),w,0.);c=mix(c,beyond(r,c),d.y*dw.y);return c+(1.-c)*vec3(1.,.955,.99)*min(d.x,1.)*dw.y*(.93+.07*sin(t*1.3));}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 p=vec2((uv.x-.5)*asp,uv.y);p.x+=cam.x*.004;float px=.75/res.y,h=p.y-HZ;vec3 c;
  if(h<=0.)c=lit(vec2(p.x,-h),haze(air(p,0.),p),px);
  else{float z=1./max(h,.0012),far=exp(-z*.022);vec2 w=vec2(p.x*z,z);
    vec2 g=(texture2D(til,w*vec2(.075,.060)+vec2(t*.0060,-t*.0090)).rg-.498)*.55+(texture2D(til,w*vec2(.15,.21)+vec2(-t*.010,t*.016)).rg-.498)*.52+(texture2D(til,w*vec2(.34,.55)+vec2(t*.016,t*.030)).rg-.498)*.34; /* long, low ripples that lie across the view */
    for(int i=0;i<2;i++){vec4 L=i==0?lo1:lo2;vec2 e=w-L.xy;float r=length(e);g+=e/max(r,.2)*sin(r*10.-t*1.7+float(i)*2.)*.050*exp(-r*1.05)*S(.2,.7,r)*L.z;}
    g*=.130*(.40+.60*far);float ry=abs(h+2.2*g.y),rx=p.x+(h+.02)*g.x*2.6;
    c=air(vec2(rx,HZ-ry*.80),1.);c=mix(c,vec3(.612,.612,.835),.34+.46*S(.03,.24,h)); /* the water: the haze again, paler and pinker toward us */
    c+=vec3(.155,.125,.115)*clamp(g.y*21.,-.62,.85)*(.40+.45*S(.0,.10,h));
    vec3 d=door(vec2(p.x-fl.x+(h+.02)*g.x*1.1,abs(h+1.1*g.y)),px*3.+.0016+h*.016,-2.);float cx=(p.x-fl.x-.1225)/(.046+h*.10),co=exp(-cx*cx*1.1)*S(.030,.075,h),sm=co*exp(-max(h-.05,0.)*5.2); /* the door's light on the ripples, all the way to us */
    c+=(1.-c)*vec3(1.,.945,.985)*clamp(d.x*.70+d.y*.50,0.,.9)*dw.y*S(.0,.052,h)*(1.-2.2*max(h-.05,0.))*(.55+.45*S(-.004,.010,g.y));
    c+=(1.-c)*vec3(1.,.90,.965)*dw.y*sm*(.16+1.05*S(-.0010,.0085,g.y+.0042*(vn(vec2(w.x*1.4,w.y*3.1-t*.35))-.5)));
    float cr=S(.0062,.0215,g.y+.0030*sin(w.x*2.3+t));c+=(1.-c)*vec3(1.,.93,.985)*cr*(.26+.10*S(.1,.3,h)); /* the crests catch the light */
    float ba=exp(-pow((h-.0530)*(250.-900.*abs(p.x-fl.x-.1225)),2.))*exp(-pow((p.x-fl.x-.1225)/.092,2.));c+=(1.-c)*vec3(1.,.96,.99)*(ba*.95+exp(-length(vec2((p.x-fl.x-.1225)*.55,h-.053))*34.)*.78)*dw.y; /* where it stands on the water */
    for(int i=0;i<2;i++){vec4 L=i==0?lo1:lo2;vec2 e=vec2(p.x-L.x/L.y,(h-1./L.y)*1.7);float r=length(e)*L.y;c+=(1.-c)*vec3(1.,.86,.95)*(exp(-r*2.6)*.62+exp(-r*.9)*.17)*L.z*clamp(.80+9.*g.y,.3,1.6);} /* the flowers' light on it */
    for(int i=0;i<2;i++){float bx=i==0?bp.x:bp.y,e=(rx-bx)/.020,f=h-bp.z;c+=(i==0?vec3(.42,.02,.10):vec3(-.06,.24,.36))*exp(-e*e*.5)*exp(-max(f,0.)*17.)*S(-.012,.020,f)*bp.w*(.50+20.*max(g.y,-.02));}
    c=mix(c,vec3(.800,.750,.905),exp(-h*38.)*.55);c=mix(c,haze(c,p),.42+.58*exp(-h*13.));float fy=h*(300.-260.*h),fa=S(.0,.014,h),s1=vn(vec2(p.x*(30.-34.*h)+t*.10,fy+t*.55)),s2=vn(vec2(p.x*(17.-18.*h)-t*.13+7.,fy*.61-t*.35)),fr=s1*.55+s2*.45; /* fine ripples, long and thin, that catch the light */
    float cw=exp(-pow(abs((p.x-fl.x-.1225)/(.052+.06*h)),3.))*exp(-pow(h*4.1,1.7));c*=mix(vec3(1.),vec3(.895,.910,.970),S(.03,.13,h)*(1.-.55*cw)); /* deeper and bluer toward us: what glows stands out against it */
    c+=(1.-c)*vec3(1.,.935,.975)*(S(.50,.74,fr)*fa*(.98*cw+.10)+cw*fa*.20)*dw.y;c=mix(c,c*vec3(.905,.900,.955),S(.46,.24,fr)*fa*(.55*cw+.42)*S(.42,.10,h));
    if(h<.075)c=lit(vec2(p.x,-h),c,px);}
  c+=(1.-c)*dw.y*dw.z*dw.z*exp(-length((p-vec2(fl.x+.1225,.625))*vec2(1.,.8))*2.6)*vec3(.80,.74,.79);
  vec2 q=(uv-vec2(.5,.56))*vec2(.95,1.);c*=mix(vec3(.90,.915,.965),vec3(1.),S(.86,.30,length(q)));c=mix(c*vec3(.86,.89,.98),c,.35+.65*dw.x);
  gl_FragColor=vec4(clamp(c+dith(),0.,1.),1.);}

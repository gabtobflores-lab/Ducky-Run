/* Golden Hour, above the clouds: the sun goes down behind a sea of cloud, from deep gold through sunset to the first stars. The clouds were computed once as a real volume with the light
   marched through it (tools/clouds/sea.py): the picture keeps how much light of a high sun (r), of a sun at the horizon (g) and of the open sky (b) reaches each point, and how solid it is there (a).
   The colours are given here, live, from the shade to the lit edge, so the light really changes; each depth of cloud glides at its own pace */
uniform vec2 sp,ev;uniform float bk,ak;uniform sampler2D art;
const float HZ=.68;
/*@atlas*/const vec2 AT=vec2(1462.,1689.);const vec4 B0=vec4(0.,1218.,654.,471.),B1=vec4(0.,0.,1462.,501.),B2=vec4(0.,505.,1290.,465.),B3=vec4(0.,974.,1032.,240.),TP=vec4(0.0000,0.5500,0.6900,0.8000),SC=vec4(760.0,1700.0,1500.0,1200.0);

vec3 k3(vec3 a,vec3 b,vec3 c,float p){return p<.5?mix(a,b,smoothstep(0.,1.,p*2.)):mix(b,c,smoothstep(0.,1.,p*2.-1.));}
/* one depth of the clouds: b where it lies in the picture, y0 where it begins (of the height), s its points for the height of the screen */
vec4 lay(vec2 q,vec4 b,float y0,float s){vec2 a=vec2((q.x+.43)*s,(q.y-y0)*s);float k=step(0.,a.y)*step(a.y,b.w+40.);return texture2D(art,(b.xy+clamp(a,vec2(1.),b.zw-1.))/AT)*vec4(1.,1.,1.,k);}
vec3 A0,A1,A2,A3;
vec3 ramp(float l){return mix(mix(mix(A0,A1,smoothstep(0.,.38,l)),A2,smoothstep(.26,.70,l)),A3,smoothstep(.62,1.,l));}
void main(){vec2 uv=UV();float asp=res.x/res.y,p=ev.y,u=uv.x*asp-asp*.5,v=uv.y;vec2 P=vec2(u,v);
  A0=k3(vec3(.463,.431,.659),vec3(.290,.227,.478),vec3(.102,.110,.282),p);A1=k3(vec3(.769,.588,.667),vec3(.588,.322,.502),vec3(.204,.180,.408),p); /* the clouds: shade, half-light, light, the brightest edges */
  A2=k3(vec3(1.,.769,.502),vec3(.965,.502,.345),vec3(.478,.290,.486),p);A3=k3(vec3(1.,.941,.784),vec3(1.,.847,.588),vec3(.941,.549,.486),p);
  vec3 s0=k3(vec3(.200,.400,.760),vec3(.190,.190,.520),vec3(.045,.070,.250),p),s1=k3(vec3(.588,.659,.839),vec3(.612,.361,.588),vec3(.227,.188,.455),p),s2=k3(vec3(1.,.808,.549),vec3(1.,.588,.337),vec3(.808,.408,.431),p),hz=k3(vec3(1.,.871,.667),vec3(1.,.698,.431),vec3(.769,.424,.471),p);
  float gl=k3(vec3(1.),vec3(.9),vec3(.55),p).x,mx=smoothstep(.08,.5,p),room=min(.2,.425-asp*.5),dr=ev.y-.5; /* room: how far the picture reaches past the edges of this screen */
  vec2 S=vec2(.055+.02*cam.x*.4,mix(.560,.765,smoothstep(0.,.86,p)*.72+p*.28));float r=length(P-S),e=clamp((HZ-v)/HZ,0.,1.);
  vec3 c=mix(s2,s1,smoothstep(0.,.42,e));c=mix(c,s0,smoothstep(.30,1.,e));
  float up=1.-smoothstep(.70,.735,S.y); /* the sun is still over the clouds */
  c=mix(c,A3,clamp(exp(-r*5.)*.75*gl,0.,1.));
  { float px=1.3/res.y,d=length(vec2(P.x-S.x,(P.y-S.y)*(1.+.12*smoothstep(.60,.70,S.y)))),R=.0335,k=clamp((P.y-S.y)/R*.5+.5,0.,1.); /* the sun, a little flattened as it touches the horizon, warmer toward its foot */
    vec3 sc=mix(vec3(1.,.985,.925),mix(vec3(1.,.955,.80),vec3(1.,.80,.50),k),smoothstep(.58,.70,S.y));
    c=mix(c,sc,clamp(exp(-max(d-R,0.)*24.)*.62,0.,1.)*up);c=mix(c,sc,smoothstep(R+px,R-px,d)*up); }
  { float sf=smoothstep(.62,1.,p);if(sf>0.)c+=starfield(vec2(uv.x*asp,v),1.)*sf*smoothstep(.25,.75,e)*.9; }
  if(ak>0.){ vec2 w=vec2(vn(P*7.+vec2(t*.07,3.))-.5,vn(P*7.+vec2(9.,t*.06))-.5); /* the clouds breathe: they slowly well up and change as they glide */
    for(int i=0;i<4;i++){float fi=float(i); /* the high clouds, then the deck: far, middle, near */
      if(i==0?v>.60:v<(i==1?.46:i==2?.50:.55))continue;
      float z=1.+(i==0?.05:fi<1.5?.012:fi<2.5?.035:.10)*p,sl=i==0?-.35:fi<1.5?.22:fi<2.5?.52:1.;
      vec2 q=vec2(u/z+dr*room*1.5*sl-cam.x*(i==0?.003:.003+.0045*(fi-1.)*fi),HZ+(v-HZ)/z)+w*(i==0?.010:.0025+.0035*(fi-1.));
      vec4 m=i==0?lay(q,B0,TP.x,SC.x):i==1?lay(q,B1,TP.y,SC.y):i==2?lay(q,B2,TP.z,SC.z):lay(q,B3,TP.w,SC.w);if(m.a<=0.)continue;
      float l=clamp(mix(m.r,m.g,mx)*.94+(m.b-.35)*.40,0.,1.);vec3 k=ramp(l);
      k=mix(k,hz,i==0?.10:fi<1.5?.42:fi<2.5?.16:0.);k+=A3*exp(-r*5.5)*.20*gl;
      c=mix(c,min(k,vec3(1.)),m.a*ak*(i==0?smoothstep(.60,.50,v):1.)); } /* (the high clouds thin out toward the horizon) */
    c+=hz*exp(-pow((v-HZ-.012)/.045,2.))*exp(-abs(P.x-S.x)*3.2)*.16*gl; } /* the light pooling where the clouds meet the sky */
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

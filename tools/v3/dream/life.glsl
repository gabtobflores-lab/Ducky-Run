/* Dreamlit: a petal of light, or a butterfly's wing. art: the wings (their light, veins, shimmer; their shape below), the petal's veins, thinness and grain (bake/art.py).
   G: how brightly the flower's heart burns, how far the evening has come, the time, - */
varying vec4 q,k;varying vec3 n,e;uniform sampler2D art;uniform vec4 G,O;
#define S smoothstep
void main(){vec3 c;float a;vec3 E=normalize(e),N=normalize(n);float fr=1.-abs(dot(N,E));
  vec2 pu=vec2(512.+clamp(q.x*.5+.5,.01,.99)*192.,clamp(q.y,.004,.996)*384.)/vec2(1024.,512.),wu=vec2((q.z-2.)*256.+clamp(q.x,.004,.996)*256.,clamp(q.y,.004,.996)*256.)/vec2(1024.,512.);
  bool wing=q.z>1.5;vec3 T=texture2D(art,wing?wu:pu).rgb;float sh=texture2D(art,wu+vec2(0.,.5)).r;
  if(!wing){float u=abs(q.x)*1.05,v=q.y,w=max(k.y,.03),ed=1.-u,fw=G.w/w;a=S(0.,fw*1.7,ed)*S(1.,.985,v);
    float hd=k.x,ht=exp(-hd*4.2),rim=S(.22/w*.60,0.,ed)+S(.90,1.,v)*.8,li=.5+.5*dot(N,normalize(vec3(-.35,.75,-.55)))*sign(-dot(N,E)); /* glass-thin: clear in the middle, white along its edges */
    vec3 ir=.5+.5*cos(6.2832*(vec3(.02,.30,.58)+fr*.55+v*.40+q.w*.4+G.z*.015));
    c=mix(vec3(.700,.675,.880),vec3(.930,.880,.965),li*.60+T.g*.40);c=mix(c,vec3(1.,.90,.95),S(.55,1.,v)*.30);c+=(T.r-.22)*.13+(ir-.5)*.055;
    c=mix(c,vec3(1.,.985,.995),clamp(rim*.85+pow(fr,3.)*.35,0.,1.));c=mix(c,vec3(1.,.965,.945),clamp(ht*1.25*G.x,0.,1.));
    a*=clamp(.42+.22*fr+.54*clamp(rim,0.,1.)+ht*.9*G.x+T.r*.10+.16*li,0.,.96);}
  else{a=S(.30,.70,sh);c=mix(vec3(.930,.890,.975),vec3(1.,.985,1.),clamp(T.g+T.r*.8,0.,1.));c=mix(c,vec3(1.),exp(-k.x*4.)*.7);a*=.70+.28*max(T.g,T.r*.8);}
  c=mix(c*vec3(.88,.89,.98),c,.3+.7*G.y);a*=O.w;gl_FragColor=vec4(min(c,1.25)*a,a);}

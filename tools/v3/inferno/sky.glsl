/* 1.6 Inferno's live sky, painted: the owner's own artwork (sky.webp: the night, the clouds and the eruption, with what lies behind the
   mountain filled in), set in motion. Masks painted under it say what moves and how: the eruption climbs and leans away on the wind, its
   edges billowing as swells of heat travel up through it, brighter crescents rising inside; the cloud banks and the mist on the slopes
   breathe and drift. The mountain itself is a crisp layer in front (paint.js), so nothing here ever drags its edge along. */
uniform vec2 sp,ev;uniform float bk,ar;uniform sampler2D art;
const vec2 C0=vec2(.3646,.289);                                     /* the crater in the painting, in fractions of its height */
vec2 toQ(vec2 p,float k){return vec2(((p.x-.02)/k+C0.x)/.6662,(p.y-C0.y)/k+C0.y);}
vec3 pic(vec2 q){return texture2D(art,vec2(clamp(q.x,.002,.998),clamp(q.y,.002,.998)*1200./1504.)).rgb;}
vec3 msk(vec2 q){return texture2D(art,vec2(clamp(q.x,.01,.99)*.25,(1202.+clamp(q.y,.01,.99)*300.)/1504.)).rgb;}
float puff(vec2 g,float T){vec2 dr=vec2(-.45,1.);return vn(g*17.+dr*T*.60)*.70+vn(g*34.+dr*T*1.20+7.7)*.30;}   /* swells travelling up through the smoke */
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y,k=max(1.,asp*.5/.3);vec2 p=vec2((uv.x-.5)*asp+cam.x*.0105*asp,uv.y);
  vec3 col=mix(vec3(.07,.075,.09),vec3(.20,.17,.23),smoothstep(0.,.6,p.y));
  if(ar>.5){vec2 q=toQ(p,k);vec3 m=msk(q);float up=clamp((C0.y-q.y)/.29,0.,1.),T=t;
    /* the eruption: swells travelling up and away to the right, large and slow, then smaller and quicker riding on them */
    vec2 g=vec2(q.x*.6662,q.y),dr=vec2(-.45,1.);
    vec2 a=vec2(vn(g*13.+dr*T*.46),vn(g*13.+dr*T*.46+vec2(17.,5.)))-.5;
    vec2 b=vec2(vn(g*31.+a*1.6+dr*T*1.15),vn(g*31.+a*1.6+dr*T*1.15+vec2(3.,29.)))-.5;
    vec2 c=vec2(vn(g*74.+b*1.4+dr*T*2.3),vn(g*74.+dr*T*2.3+vec2(41.,7.)))-.5;
    float am=m.r*(.16+.84*smoothstep(.0,.34,up));
    vec2 d=(a*.034+b*.0135+c*.0042)*am;
    d+=vec2(-.006,.004)*sin(T*.21+up*3.)*am;                         /* the whole column leaning on the wind */
    /* clouds and mist: slow, soft, a long way off */
    vec2 e=vec2(vn(g*5.+vec2(-T*.05,T*.02)),vn(g*5.+vec2(9.,T*.045)))-.5,e2=vec2(vn(g*15.+vec2(-T*.10,0.)),vn(g*15.+vec2(5.,T*.08)))-.5;
    d+=(e*.030+e2*.008)*m.g+vec2(.0045*sin(T*.07),0.)*m.g;
    col=pic(q+vec2(d.x/.6662,d.y));
    /* light moving inside the smoke: round swells climbing through it, lit from the upper left; their far sides turn to peach and rose, never grey */
    float lu=dot(col,vec3(.3,.5,.2)),sm=m.r*smoothstep(.25,.5,lu);vec2 h=g+(a*.05+b*.012);
    float s1=puff(h,T),s2=puff(h+vec2(-.011,-.013),T),re=clamp((s1-s2)*3.2,-1.,1.);
    col=mix(col,col*vec3(1.,.83,.76),sm*smoothstep(.05,.9,-re)*.62);col=mix(col,min(col*vec3(1.05,1.10,1.12)+vec3(.035,.03,.02),vec3(1.)),sm*smoothstep(.05,.9,re)*.75);
    /* the fire below lights it from the crater, unevenly, as it surges */
    float su=.5+.3*sin(T*1.1)+.2*sin(T*2.7+1.3);vec2 cp=(q-vec2(C0.x/.6662,C0.y))*vec2(.6662,1.);float r=length(cp*vec2(1.,.85));
    col+=vec3(1.,.52,.20)*exp(-r*r/.0022)*(.05+.10*su)+vec3(1.,.36,.16)*exp(-r/.085)*.07*su;
    col*=1.+.05*(su-.5)*m.r;}
  gl_FragColor=vec4(col+dith(),1.);}

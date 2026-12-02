/* 1.2 Skybound's sky, built like the ice halo's: a clear, luminous midday sky, deep blue overhead and pale toward the far horizon; the sun as a
   camera sees it, high on the right; fine streaks of cirrus far above, sheared by the high wind; a few soft clouds lower down; the air
   brighter all round the sun. The islands and the sea of cloud are the scenery layers (bk), so the sky stays simple and calm */
uniform vec2 sp,ev;uniform float bk;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),S=vec2(sp.x*asp,sp.y);float r=length(P-S);
  vec3 sky=mix(vec3(.1,.32,.7),vec3(.48,.72,.95),pow(clamp(uv.y,0.,1.),.85));sky=mix(sky,vec3(.85,.92,.99),smoothstep(.5,.95,uv.y)*.75);
  sky+=vec3(.2,.17,.1)*exp(-r*2.4)*.55; /* the air glowing round the sun */
  float ci=fbm(vec2(P.x*1.3-P.y*1.2+t*.004,P.y*8.+.7*fbm3(P*1.8+vec2(t*.003,0.))));float fib=fbm(vec2(P.x*3.2-P.y*2.4+t*.006,P.y*36.+P.x*5.)); /* cirrus: long sheared streaks with fine fibres */
  float cm=smoothstep(.46,.8,ci)*smoothstep(.0,.06,uv.y)*smoothstep(.46,.18,uv.y);sky=mix(sky,vec3(.95,.97,1.),cm*(.36+.46*smoothstep(.45,.78,fib)));
  { vec4 k=skyCloud(P,1.25,.6,3.7,.33,.16);float band=smoothstep(.4,.54,uv.y)*(1.-smoothstep(.62,.74,uv.y));sky=mix(sky,mix(vec3(.66,.76,.93),vec3(1.,.99,.96),k.x),k.y*band*.6); } /* soft clouds low in the sky */
  vec3 L=sunCam(P,S,1.1)+vec3(1.,.97,.9)*exp(-r*1.5)*.05;
  vec3 c=1.-(1.-sky)*exp(-L);
  if(bk<.5){ float y=uv.y+.012*sin(P.x*14.)+.02*(fbm(vec2(P.x*6.,uv.y*8.))-.5); /* a plain sea of cloud, until the scenery is ready */
    c=mix(c,mix(vec3(.72,.8,.95),vec3(1.,.99,.97),smoothstep(.95,.8,y)),smoothstep(.78,.81,y)); }
  gl_FragColor=vec4(grade(c)+dith(),1.);}

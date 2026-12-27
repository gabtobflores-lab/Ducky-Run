/* everything that swims in Aqua. Each animal is one picture of it held straight (bake/dolphin.py, bake/fish.glsl); here a wave runs down its body, worked out anew for
   every pixel of every frame, so it swims as smoothly as the screen can show. A: where it is and half its size (pixels); B: which way it faces, its tilt, which animal
   (0 dolphin, 1 clownfish, 2 blue tang, 3 yellow tang), the wave's phase; C: how solid, how much water lies before it. til: Aqua's tile, for the light from the surface */
varying vec2 q;uniform vec4 A,B;uniform vec2 C;uniform sampler2D lf,til;
void main(){vec2 uv;float sh=0.,top,on=step(max(abs(q.x),abs(q.y)),1.);   /* (nothing stops early: the GPU picks how fine a picture to read from the pixels next door) */
  
  if(B.z<.5){vec2 P=q*vec2(.62,.31);float xb=.52-P.x/.98,s=xb,w=0.,k=0.,ph=B.w;   /* lengths in dolphins; s runs from the beak to the flukes */
    for(int i=0;i<3;i++){float e=min(s,.97),u=max(e-.30,0.),a=.010+.30*u*u,S=sin(ph-e*3.6);k=.60*u*S-3.6*a*cos(ph-e*3.6);float z=a*S+k*max(s-.97,0.)-.010*sin(ph-1.08),c=inversesqrt(1.+k*k);w=(P.y-z)*c;s=xb+w*k*c;}
    float f=smoothstep(.955,1.,s),fl=tan(-.275*sin(ph-2.7)),th=(.026-.052*(k+fl))/.047;th=sqrt(th*th+.10);w=mix(w,(w-(s-.965)*fl)/th-(s-.965)*.40,f);   /* the flukes trail behind the wave, now edge on, now showing their fork */
    uv=vec2((.52-s)*.98/1.24+.5,.5-w/.62);top=smoothstep(.56,.40,uv.y);sh=k*.10;on*=step(abs(uv.x-.5),.498)*step(abs(uv.y-.5),.498);uv=clamp(uv,.002,.998)*.75;}
  else{float x=q.x*1.18,u=clamp((.90-x/.913)/1.8,0.,1.),a=.015+.20*u*u,ph=B.w-u*3.6;x+=.408*a*sin(ph);sh=.55*(.222*u*sin(ph)-2.*a*cos(ph))*smoothstep(.1,.5,u);
    uv=vec2(x/1.18*.5+.5,.5-q.y*.5);top=smoothstep(.62,.36,uv.y);on*=step(abs(uv.x-.5),.496)*step(abs(uv.y-.5),.496);uv=(vec2(776.,(B.z-1.)*170.)+clamp(uv,.004,.996)*vec2(240.,168.))/vec2(1024.,512.);}
  vec4 c=texture2D(lf,uv)*on;if(c.a<.003){gl_FragColor=vec4(0.);return;}
  vec2 g=vec2(gl_FragCoord.x,gl_FragCoord.y*1.6)/res.y;float n=texture2D(til,g*1.15+vec2(t*.021,-t*.013)).b*texture2D(til,g*.94+vec2(-t*.017,t*.019)+.37).b;   /* nets of light from the surface run over its back */
  c.rgb*=1.+sh+(min(n*n*6.,1.3)-.16)*.42*top;c.rgb=min(c.rgb,vec3(c.a));c.rgb+=vec3(.157,.431,.549)*C.y*(c.a-c.rgb);gl_FragColor=c*C.x;}

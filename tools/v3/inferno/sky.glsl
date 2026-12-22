/* 1.3 Inferno's live sky: only what shows while the painting is being laid in (it then covers the whole screen): a charcoal-violet
   night, the eruption's glow, and a soft, simple volcano, so the painted scene fades in over its own shapes. Cheap. */
uniform vec2 sp,ev;uniform float bk;
const float XS=.02,YS=.3;                                           /* the crater, as the painting has it (X from the screen's middle, in height units) */
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;float X=(uv.x-.5)*asp,Y=uv.y;
  vec3 col=mix(vec3(.067,.067,.086),vec3(.16,.137,.2),smoothstep(0.,.62,Y));col=mix(col,vec3(.07,.06,.09),smoothstep(.78,1.,Y));
  float te=length(vec2(X-XS-.05,(Y-.19)*1.1));col=mix(col,vec3(.6,.3,.28),exp(-te/.13)*.5);
  float d=X-XS,sk=YS+(d<0.?-d*1.1:d*1.2);                           // the volcano, plainly
  if(Y>sk){vec3 v=mix(vec3(1.,.55,.18),vec3(.85,.22,.08),smoothstep(sk,sk+.25,Y));v=mix(v,vec3(.35,.06,.08),smoothstep(-.02,.08,d-.03*(Y-YS)));
    v=mix(v,vec3(.14,.1,.15),smoothstep(.7,.9,Y));col=mix(col,v,smoothstep(sk,sk+.003,Y));}
  gl_FragColor=vec4(col+dith(),1.);}

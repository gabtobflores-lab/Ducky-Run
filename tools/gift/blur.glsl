/* the glow of whatever is bright: a soft copy of it, wider at every step */
precision mediump float;uniform sampler2D s;uniform vec4 d;varying vec2 v;
void main(){vec3 c=texture2D(s,v).rgb*.2270;c+=(texture2D(s,v+d.xy*1.3846).rgb+texture2D(s,v-d.xy*1.3846).rgb)*.3162;c+=(texture2D(s,v+d.xy*3.2308).rgb+texture2D(s,v-d.xy*3.2308).rgb)*.0703;
  if(d.z>0.){c*=c;float l=max(c.r,max(c.g,c.b));c=sqrt(c*smoothstep(d.z,d.z+.35,l));}gl_FragColor=vec4(c,1.);}

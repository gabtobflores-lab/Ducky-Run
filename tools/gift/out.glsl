/* scene, glow, and a hint of the lens it is seen through */
precision highp float;uniform sampler2D s,g,g2;uniform vec4 k;varying vec2 v;
float h(vec2 p){p=fract(p*vec2(123.34,456.21));p+=dot(p,p+45.32);return fract(p.x*p.y);}
void main(){vec2 q=v-.5,o=q*dot(q,q)*k.y;vec3 c=vec3(texture2D(s,v+o).r,texture2D(s,v).g,texture2D(s,v-o).b);c*=c*5.;vec3 b=texture2D(g,v).rgb,w=texture2D(g2,v).rgb;c+=(b*b*1.5+w*w*2.4)*k.x;
  c=mix(vec3(dot(c,vec3(.3,.55,.15))),c,1.10)*.92;c=max(c,0.);c=(c*(2.51*c+.03))/(c*(2.43*c+.59)+.14);c*=1.-.45*dot(q,q);gl_FragColor=vec4(pow(clamp(c,0.,1.),vec3(.4545))+(h(gl_FragCoord.xy+k.z)-.5)/170.,1.);}

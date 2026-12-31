varying vec2 v;varying vec4 w;varying vec3 n; /* C0 its light, C1 its shade, B.w how many pictures there are to choose from */
void main(){float k=floor(w.z*B.w*.9999),b=w.y*3.4;vec2 u=vec2((k+v.x)/4.,v.y);u.y=1.-u.y;if(!gl_FrontFacing&&C3.x<.5)u.y=u.y*.5+.5;else u.y*=.5;vec4 t=texture2D(tb,u,b);if(t.a<.004)discard;t.rgb/=t.a;
  if(C3.x>.5){float al=t.a*w.x*C0.a*mix(1.,.42,w.y);gl_FragColor=C3.y>.5?vec4(mix(C1.rgb,C0.rgb,t.a*t.a)*al,0.):vec4(C0.rgb*al,al);return;}
  vec3 N=gl_FrontFacing?n:-n;float l=.5+.5*dot(N,normalize(vec3(-.5,.62,.6)));
  vec3 c=t.rgb*mix(C1.rgb,C0.rgb,l*l*1.15);c+=(1.-c)*C2.b*C2.a*.0;float sp=pow(sat(dot(N,normalize(vec3(-.25,.35,.9)))),22.);c+=sp*.14*C0.a;float al=t.a*mix(1.,.80,w.y);gl_FragColor=vec4(min(c,vec3(1.))*al,al);}

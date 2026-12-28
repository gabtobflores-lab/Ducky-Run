varying vec2 v;varying vec4 w;varying vec2 s; /* ta: four clouds, each with three lights (from the front, from behind, from the sky) above and how solid it is below. C0 the light in front, C1 the light behind it, C2 the light of the sky, C3 the air between us */
void main(){if(w.y<.004)discard;vec2 k=vec2(mod(w.x,2.),floor(w.x/2.)),g=(vec2(vn(v*3.1+w.w*17.+T*.35),vn(v*3.1+w.w*29.-T*.31))-.5)*.030*(1.-pow(abs(v.x-.5)*2.,6.))*(1.-pow(abs(v.y-.5)*2.,6.)),u=(k+clamp(v+g,.004,.996))*.5;
  float t=texture2D(ta,vec2(u.x,.5+u.y*.5)).x;if(t<.01)discard;vec3 l=texture2D(ta,vec2(u.x,u.y*.5)).rgb*vec3(.645,.87,1.);
  float a=R.x/R.y,r=length(s-vec2(a*.5+E.x,E.y)),e=d<.5?S(0.,.40,q):1.-S(.46,.92,q),n=vn(v*13.+w.w*50.+T*.2);
  float fl=E.w*(exp(-pow((q-.40)/.012,2.))*.7+exp(-pow((q-.455)/.020,2.)))*(1.-d);
  vec3 c=mix(vec3(2.5,2.35,2.2),C0.rgb,e)*l.x+(mix(vec3(.5),C1.rgb,e)*(.25+1.5*exp(-r*E.z))+vec3(3.4,3.7,5.)*fl*exp(-r*2.4))*l.y+mix(vec3(.62,.70,.82),C2.rgb,e)*l.z;c=1.-exp(-c*1.25);
  vec3 h=mix(vec3(.96,.965,.975),C3.rgb,e);c=mix(c,h,min(1.,w.z*.62+A.w));float al=S(.02,.98,t+(n-.5)*.22*(1.-t)*t*4.)*w.y;gl_FragColor=vec4(c*al,al);}

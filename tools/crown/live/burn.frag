/* what falls into the air burns: a blue-white head, a tail of gold that reddens as it cools, torn by the wind it makes (after NASA's and ESA's film of a spacecraft's re-entry) */
varying vec2 u;varying vec3 vb;
void main(){float s=clamp(u.x/vb.x,0.,1.),fl=u.x>0.?1.:0.,n=vn(vec2(u.x*.55-t*11.,u.y*1.2+vb.y*37.)),n2=vn(vec2(u.x*1.7-t*19.,u.y*3.1+vb.y*91.)),k=min(vb.z,1.);
  float wd=mix(.70,1.7,sqrt(s))*(.55+.65*n),tail=exp(-u.y*u.y/(wd*wd)*1.7)*pow(1.-s,1.7)*(.30+.62*n+.34*n2)*smoothstep(-.9,.25,u.x),core=exp(-u.y*u.y/(.055+.10*s))*pow(1.-s,3.)*fl*.75,r=length(u),hd=exp(-r*r*3.4)*1.5+exp(-r*2.1)*.20*smoothstep(2.6,1.2,r);
  float T=1.12-s*1.75+.22*(n-.5);vec3 c=mix(vec3(.50,.085,.02),vec3(1.,.46,.13),smoothstep(0.,.42,T));c=mix(c,vec3(1.,.80,.50),smoothstep(.38,.86,T));c=mix(c,vec3(1.,.96,.90),smoothstep(.85,1.1,T));
  vec3 o=c*tail+vec3(1.,.93,.80)*core+vec3(.86,.94,1.)*hd;
  if(vb.z>1.){vec2 q=mat2(.89,-.45,.45,.89)*u;float z=vb.z-1.;o+=vec3(.70,.86,1.)*z*(exp(-r*r*.55)*.8+exp(-r*.62)*.30*smoothstep(9.,4.,r)+(exp(-abs(q.y)*5.5)*exp(-abs(q.x)*.62)+exp(-abs(q.x)*5.5)*exp(-abs(q.y)*.62))*1.1*smoothstep(9.,5.,max(abs(q.x),abs(q.y))));}
  gl_FragColor=vec4(o*k,0.);}

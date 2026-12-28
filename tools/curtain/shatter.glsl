varying vec2 o,z;varying vec3 n;varying vec4 w; /* C0 the light on it, C1 the tint of its edge */
void main(){float s=w.w,ls=S(0.,.05,s),ed=(1.-w.x)*z.x,px=1./R.y;vec3 N=n.z<0.?-n:n;float ck=w.z;vec2 bn=(vec2(fract(z.y*7.3),fract(z.y*3.1))-.5)*.010*ck;vec3 c=room(o+bn+N.xy*.03*ls);
  float li=sat(dot(N,normalize(vec3(-.4,-.6,.75))));c*=1.+(z.y-.5)*.075*ck;c*=mix(1.,.76+.34*li,ls);
  float sp=pow(sat(dot(N,normalize(vec3(-.3,-.35,1.)))),60.);c+=C0.rgb*sp*.40*ls*S(.02,.12,s);c=mix(c,C1.rgb*1.12,.16*ls);
  float cr=1.-S(.0,.0011+px,ed),b2=1.-S(.0011,.0050+px,ed),b3=1.-S(.0,.022,ed);c=mix(c,C1.rgb*mix(.42,.80,ls),cr*ck*(.85-.35*ls));c=mix(c,vec3(1.),b2*(1.-cr)*ck*(.55+.4*z.y)*(1.-.75*ls));c=mix(c,C1.rgb*.92,b3*ck*.16);
  float al=mix(1.,.94,ls);gl_FragColor=vec4(min(c,vec3(1.))*al,al);}

varying vec2 o,z;varying vec3 n;varying vec4 w; /* C0 the light on it, C1 the tint of its edge. In its place a piece is the room itself, with fine cracks round it; loose it is clear glass: the sky shows through its middle, its rim is thick and bright, and light runs over its face as it tumbles */
void main(){float s=w.w,ls=S(0.,.05,s),gl=S(.015,.26,s),ed=(1.-w.x)*z.x,px=1./R.y;vec3 N=n.z<0.?-n:n;float ck=w.z;vec2 bn=(vec2(fract(z.y*7.3),fract(z.y*3.1))-.5)*.010*ck;vec3 c=room(o+bn+N.xy*.03*ls);
  float li=sat(dot(N,normalize(vec3(-.4,-.6,.75))));c*=1.+(z.y-.5)*.055*ck;c*=mix(1.,.80+.28*li,ls);
  float st=mix(S(.30,.72,vn(o*13.+z.y*3.)),1.,.30),cr=(1.-S(.0,.0008+px*.8,ed))*ck*(1.-ls),b2=(1.-S(.0008,.0036+px,ed))*ck*(1.-ls),b3=(1.-S(.0,.016,ed))*ck*(1.-ls);
  c=mix(c,C1.rgb*.98,b3*.14*st);c=mix(c,vec3(1.),b2*.75*st);c=mix(c,C1.rgb*.66,cr*.62*st);
  float fr=pow(1.-N.z,2.2),bv=1.-S(.0,.0065,ed),rm=1.-S(.0,.0014+px,ed),sw=dot(o,vec2(.8,.6))*2.6+N.x*3.4-N.y*2.6+z.y*5.,ba=exp(-pow((fract(sw)-.5)*7.,2.)),sp=pow(sat(dot(N,normalize(vec3(-.3,-.35,1.)))),40.);
  vec3 g=mix(c,mix(C1.rgb*1.06,vec3(1.),.30+.5*li),.30*ls+.70*gl);g+=C0.rgb*(.30*ba+.35*sp)*gl;g=mix(g,C1.rgb*mix(.80,1.22,step(.5,fract(sw*.5+.25))),bv*.75*gl);g=mix(g,vec3(1.),rm*.85*ls);
  float al=mix(1.,sat(.13+.60*fr+.26*ba+.55*sp+.42*bv+.60*rm),gl);gl_FragColor=vec4(min(g,vec3(1.))*al,al);}

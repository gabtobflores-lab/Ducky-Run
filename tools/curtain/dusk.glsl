/* the day runs out and the lights come on: evening colour sinks into the room from above, and with the first fireflies rising it turns to dusk. C0 the evening's gold, C1 its rose, C2 its violet */
void main(){vec2 p=uvO();float a=asp(),f=mix(q,q*q*(3.-2.*q),.5),Y=mix(1.42,-.46,f);float n=fbm(vec2(p.x*2.6+sd,p.y*2.2+T*.18)),y=p.y-Y+(n-.5)*.34+.05*sin(p.x*7.+T);
  float un=S(-.17,.17,y);vec3 r=room(p),sky=p.y<.5?mix(C2.rgb,C1.rgb,p.y*2.):mix(C1.rgb,C0.rgb,p.y*2.-1.);
  vec3 c;float ro;if(d<.5){float ev=S(0.,.42,q);c=mix(r,r*sky*1.12,ev*.80);c=mix(c,sky,ev*.34);ro=1.-un;}else{c=mix(r*sky*1.1,r,sat(S(.05,.75,y)+S(.75,1.,q)));ro=un;}
  float gl=exp(-pow(y/.20,2.))*S(0.,.12,q)*(1.-S(.86,1.,q));vec4 k=pm(c,ro);k=ov(pm(mix(C0.rgb,vec3(1.,.95,.80),gl*.5),gl*.50*(.7+.6*n)),k);put(k);}

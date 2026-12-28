/* the lights go out: a flicker, a second one, darkness; then a slit of light opens. Leaving, they catch once and come back on. C0 the light that finds you; A: xy where it comes from (x from the middle) */
float lamp(float x){return x<.07?mix(1.,.25,x/.07):x<.11?mix(.25,.95,(x-.07)/.04):x<.19?.95-.1*(x-.11)/.08:x<.225?mix(.85,.08,(x-.19)/.035):x<.26?.08:x<.285?mix(.08,.62,(x-.26)/.025):x<.33?.62:x<.40?mix(.62,.0,(x-.33)/.07):0.;}
void main(){vec2 p=uvO();float a=asp();vec2 e=p-vec2(a*.5+A.x,A.y);
  if(d<.5){float l=lamp(q),v=mix(1.,1.-.75*S(.15,.75,length((p-vec2(a*.5,.55))*vec2(1.3,1.))),1.-l);vec3 c=room(p);c=pow(c,vec3(1.+(1.-l)*vec3(1.8,1.7,1.25)))*l*v;
    float o=S(.44,.98,q),w=(.004+.10*S(.0,.6,o)+.34*o)*(.10+max(e.y,0.)*1.05),b=abs(e.x)/max(w,.001);
    float cone=S(-.012,.02,e.y)*exp(-b*b*1.5)*S(.44,.50,q)*(1.-S(.56,.92,q));float cl=mix(S(1.9,.6,b)*step(-.03,e.y),1.,S(.62,.98,q));float al=q<.40?1.:1.-cl*S(.42,.60,q);
    vec4 k=pm(c,al);float st=.75+.5*vn(vec2(e.x/max(w,.02)*4.,T*3.));put(ov(pm(C0.rgb,sat(cone*st*(.80-.35*S(.5,.7,q))*(1.-.45*sat(e.y)))),k));}
  else{float l=q<.42?.6*S(.36,.42,q):q<.50?mix(.6,.14,S(.42,.50,q)):mix(.14,1.,S(.50,.66,q)),v=mix(1.,1.-.6*S(.15,.75,length((p-vec2(a*.5,.5))*vec2(1.3,1.))),1.-l);vec3 c=room(p);c=pow(c,vec3(1.+(1.-l)*vec3(1.8,1.7,1.25)))*l*v;put(pm(c,S(.0,.34,q)));}}

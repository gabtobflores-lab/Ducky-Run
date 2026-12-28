/* all the light of the room is drawn together, out of the corners, into one burning ball, just where the event's star is and just as large; outside it there is only space. Leaving, the light at the heart of what is left opens again and grows into the room. A: where the star is (x from the middle), how large. C0 white hot, C1 gold, C2 its red air */
float tu(vec2 v,float r){vec2 o=v/max(r,1e-3);return fbm(o*2.1+vec2(sd,0.)+o*r*1.6-T*vec2(.10,.55))*.62+vn(o*7.+r*6.-T*1.6+sd)*.38;}
void main(){vec2 p=uvO();float a=asp();vec2 s=vec2(a*.5+A.x,A.y),v=p-s;float r=length(v),far=length(vec2(a*.5+abs(A.x),max(A.y,1.-A.y)))+.06;vec3 rm=room(p);
  if(d<.5){float f=sat(q/.62),e=f*f*(3.-2.*f);e=mix(e,1.-pow(1.-f,2.6),.45);float ra=mix(far,A.z,e),ht=S(.10,.80,f),k=tu(v,r),x=r-ra*(1.+(k-.5)*.16*ht*(1.-S(.80,1.,f)))-.002,px=1.6/R.y;
    vec2 o=v/max(ra,.05);float mu=sqrt(sat(1.-dot(o,o))),bz=1./(.45+.55*mu),g1=fbm(o*bz*7.+vec2(sd,T*.10)),g2=vn(o*bz*34.+sd-T*.25),g3=vn(o*bz*71.-sd+T*.3),cell=(g1-.5)*.9+(g2-.5)*.42+(g3-.5)*.30; /* a skin of fine boiling grains, brightest in the middle of the ball and red at its edge */
    float he=mix(.80,.60,S(.35,1.,f))-.40*(1.-S(0.,.62,mu))+cell*mix(.16,.62,S(.3,.9,f)); /* how hot each grain is: the colour follows from the heat alone, deep red, orange, gold, white */
    vec3 fi=mix(vec3(.66,.13,.015),vec3(.98,.40,.05),S(.05,.38,he));fi=mix(fi,vec3(1.,.70,.20),S(.34,.62,he));fi=mix(fi,vec3(1.,.90,.58),S(.58,.86,he));fi=mix(fi,C0.rgb,S(.84,1.08,he));
    vec3 c=mix(rm,C0.rgb,sat(S(.02,.40,ht)*S(-.42,.0,x)+S(.10,.55,ht)));c=mix(c,fi,S(.30,.95,ht));c+=C0.rgb*exp(-abs(x)/.012)*.6*S(.0,.06,q);
    float in_=1.-S(-.012,.004+px,x);in_*=1.-S(.56,.92,q);
    float ox=max(x,0.),on=S(.0,.07,q)*(1.-S(.66,.97,q)),st=pow(vn(vec2(atan(v.y,v.x)*26.,r*2.4+T*3.4)),7.)*exp(-ox/.34)*S(.1,.3,f)*2.2;
    vec3 L=C0.rgb*exp(-ox/.007)*.9+C1.rgb*exp(-ox/(.020+.05*k*k))*(.55+.8*k)*.8+C2.rgb*exp(-ox/(.10+.10*k))*.55+C1.rgb*st*.5;L*=on*exp(-max(-x,0.)/.022);float m=max(L.r,max(L.g,L.b));
    put(ov(pm(c,in_),pm(L/max(m,1e-3),sat(1.-exp(-m*1.25)))));}
  else{float f=sat((q-.05)/.95),e=pow(f,1.75)*.8+.2*f*f*f,ra=e*(far+.34)-.02,k=tu(v,r),x=r-ra+(k-.5)*.12*(1.-f)*S(0.,.25,ra),in_=1.-S(-.16-.12*f,.015,x);
    vec3 c=mix(rm,vec3(1.,.985,.965),S(-.42,-.02,x)*(1.-S(.86,1.,f)));float ox=max(x+.03,0.),on=S(0.,.12,q)*(1.-S(.88,1.,q));
    vec3 L=vec3(1.,.97,.95)*exp(-ox/.020)*1.1+C1.rgb*exp(-ox/(.05+.07*k))*(.35+.8*k)*.85+C2.rgb*exp(-ox/.20)*.40;L*=on;float m=max(L.r,max(L.g,L.b));put(ov(pm(c,in_),pm(L/max(m,1e-3),sat(1.-exp(-m*1.3)))));}}

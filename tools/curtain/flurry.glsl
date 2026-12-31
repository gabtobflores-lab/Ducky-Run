/* the snowfall thickens: flakes at every distance, the far ones as fine as dust, the near ones large and out of focus, until there is nothing but falling snow and white air; then it thins and the winter sky stands behind it. No edge anywhere. A: which way it falls; C1 the air above, C2 the air below, C3 the shade between the gusts */
void main(){vec2 p=uvO();float a=asp();vec2 D=normalize(A.xy),N=vec2(-D.y,D.x),e=p-vec2(a*.5,.5);float x=dot(e,D),u=dot(e,N),ln=(abs(D.x)*a+abs(D.y))*.5;
  float gu=fbm(vec2(u*5.2+sd+.5*sin(x*2.+T*.5),x*1.5-T*1.15)),n=fb3(vec2(u*2.1+sd*1.3,x*1.7-T*.6)),lag=(x/ln*.5+.5)*.18+(n-.5)*.24;
  float i=S(.03,.36,q-lag),o=1.-S(.52,.92,q-lag*.8+.04+(gu-.5)*.14),k=i*o; /* how thick it falls here */
  float bk=S(.12,.92,k+(gu-.5)*.55*(1.-k));
  vec3 air=mix(C1.rgb,C2.rgb,S(-.05,.90,p.y+(n-.5)*.45));air=mix(air,C3.rgb,.38*S(.45,.85,1.-gu));air=mix(air,vec3(.985,.99,1.),.62*S(.42,.80,gu)*S(.2,1.,k)+.16*k);
  float rm=d<.5?1.-step(.5,q):step(.5,q);vec4 c=ov(pm(air,bk),pm(room(p),rm));
  for(int j=0;j<9;j++){float f=float(j)/8.,s=100.*pow(.052,f),v=mix(.11,1.15,f*f);vec2 g=vec2(u+.016*sin(T*(1.1+f)+x*(6.-3.*f)+float(j)*2.),x)*s+vec2(float(j)*7.31+sd,-T*v*s);
    g.x+=.5*mod(floor(g.y),2.);vec2 id=floor(g),h=h2(id+float(j)*19.),r=g-id-.5-(h-.5)*.52;float on=S(0.,.16,k*mix(.80,.34,f)-hs(id+float(j)*5.7+3.)),hz=hs(id*1.7+9.),ra=mix(.10,.24,hz*hz)*mix(1.,1.25,f);
    r.y*=mix(1.,.66,f);float bl=mix(.07,.24,f),m=(1.-S(ra-bl*.8,ra+bl,length(r)))*on*mix(.62,.34,f)*mix(.7,1.3,h.x);c=ov(pm(vec3(1.),sat(m)),c);}
  put(c);}

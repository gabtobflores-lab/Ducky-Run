/* a cold night at the window: crystals of ice grow in from its frame while the pane mists over with our breath; then the mist draws back from the middle and there is the night outside, and last the ice at the rim melts. C0 the ice's light, C1 the night's blue */
vec2 ic1(vec2 v){return vec2(texture2D(ta,vec2(v.x*.66667,v.y)).x,texture2D(ta,vec2(.6687+clamp(v.x,.004,.996)*.3293,v.y*.5)).x);}
vec2 ice(vec2 p){float a=asp(),z=max(1.,a/.5);vec2 u=vec2((p.x-a*.5)/z/.5+.5,p.y/z);if(z<1.001)return ic1(u);return mix(ic1(u),ic1(vec2(u.x,1.-(1.-p.y)/z)),S(.42,.58,p.y));} /* a wide window has the same frost, larger */
void main(){vec2 p=uvO();float a=asp(),px=2.2/1024.;vec2 i=ice(p);float hx=ice(p+vec2(px,0.)).x-ice(p-vec2(px,0.)).x,hy=ice(p+vec2(0.,px)).x-ice(p-vec2(0.,px)).x;
  float rim=min(min(p.x,a-p.x),min(p.y,1.-p.y)),g=sat(q/.46)*1.12,on=S(i.y*.98+.02,i.y*.98+.09,g),ml=1.-S(.0,.34,(q-.66)/.34*1.34-(1.-S(0.,.13,rim))*.86-(1.-i.x)*.12); /* it comes from the frame inwards, and goes the other way round */
  float solid=S(.03,.20,i.x)*on*ml;vec2 c0=(p-vec2(a*.5,.45))*vec2(1.25,.80);float r=length(c0),n=fbm(p*3.1+sd),n2=vn(p*9.+sd*2.);
  float mi=S(0.,1.,(q-.05)/.33-(1.-S(0.,.42,rim+(n-.5)*.10))*-.0-S(0.,.55,rim+(n-.5)*.16)*.55),mo=S(-.03,.30,(q-.50)/.36*1.02-r*1.02-(n-.5)*.34-(n2-.5)*.10+.04),mist=mi*(1.-mo);
  float k=d<.5?S(.10,.46,q):1.-S(.46,.84,q);vec3 nb=mix(C1.rgb*1.22,C1.rgb*.72,p.y),air=mix(vec3(.93,.955,.985),nb,k);
  float gr=vn(p*vec2(210.)+sd)*.6+vn(p*vec2(420.)-sd)*.4;air+=(gr-.5)*.05*(1.-.4*k)+C0.rgb*k*.16*exp(-length(p-vec2(a*.70,.24))*3.2); /* the mist is made of the finest drops; the Moon stands behind it */
  float rimw=mist*(1.-mist)*4.;air+=rimw*.05;
  vec3 nn=normalize(vec3(-hx,-hy,.34));float li=sat(dot(nn,normalize(vec3(.50,-.62,.60)))),sp=pow(sat(dot(nn,normalize(vec3(.30,-.42,.86)))),20.);
  vec3 ib=mix(vec3(.62,.75,.90),C1.rgb*1.35,k),il=mix(vec3(1.),C0.rgb,k);vec3 c=mix(ib,il,sat(li*li*.85+i.x*.30))+sp*.42;
  float gl=pow(hs(floor(p*vec2(330.))+sd),70.)*S(.35,.7,i.x)*(.5+.5*sin(T*7.+hs(floor(p*330.))*40.));c+=gl*1.8;
  float rm=d<.5?1.-step(.5,q):step(.5,q);vec4 un=pm(room(p),rm);un=ov(pm(air,mist*.985),un);
  un=ov(pm(mix(ib,il,.45),on*ml*S(.22,.0,rim)*.42),un); /* a breath of rime between the crystals */
  put(ov(pm(c,solid*mix(.62,.96,i.x)),un));}

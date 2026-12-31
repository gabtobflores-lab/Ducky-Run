/* inside a cloud there is no edge to see, only light: it thickens, is all there is for a moment, and thins again. The clouds themselves (puff) fly through it. A.y: how deep its colour is; B.x: from above first, B.y: from the light first (when it thins), E: where the light is, how far it reaches, lightning; C0..C2 as for the clouds, C3 the air between them; C1.w: how much of the sun itself comes through, in rays, C2.w: how far the air takes on the sky's colour away from it, C0.w: how warm it stays while it pales */
vec3 low(vec3 c,vec2 v,float r,float k){vec2 g=v/max(r,.001);float y=S(.30,.72,vn(g*3.1+T*.10+sd)*.62+vn(g*8.3-T*.14)*.38);return 1.-(1.-min(c,vec3(1.)))*(1.-min(vec3(1.),k*(vec3(1.,.96,.84)*exp(-r*4.2)+vec3(1.,.74,.36)*exp(-r*1.9)*(.25+.75*y)*.55)));} /* the low sun shining through */
void main(){vec2 p=uvO();float a=asp();vec2 v=p-vec2(a*.5+E.x,E.y);float r=length(v);
  float n=fbm(p*vec2(1.7,2.3)+vec2(sd+T*.05,T*.12*B.w)),m=vn(p*vec2(1.1,1.5)+sd*1.7+T*.08);
  float l1=mix(1.-p.y,p.y,step(0.,B.x))*abs(B.x)+(1.-abs(B.x))*sat(1.-r*.8),l2=sat(r*.9)*B.y+(1.-B.y)*mix(p.y,1.-p.y,step(.5,B.z));
  float i=S(0.,1.,(q-.01-.17*l1)/.21+(n-.5)*.55)*S(0.,.07,q),o=1.-S(0.,1.,(q-.53-.14*l2)/.27+(n-1.)*.42);o*=1.-S(.90,1.,q);
  float u=d<.5?S(.08,.48,q):1.-S(.42,.86,q);vec3 k=mix(vec3(1.02,1.,.98),C3.rgb,u),b=mix(vec3(.90,.93,.97),C3.rgb*A.y,u);
  vec3 c=mix(k,b,S(.15,1.05,p.y*.8+(m-.5)*.7));c=mix(c,C2.rgb*(.9+.2*m),C2.w*u*S(.12,.95,r))*mix(vec3(1.),vec3(1.09,.95,.86),C0.w*4.*u*(1.-u));c+=C1.rgb*u*exp(-r*E.z)*.22;
  if(C1.w>0.)c=low(c,v,r,C1.w*u*(d<.5?.6+.9*q:1.));
  float fl=E.w*(exp(-pow((q-.40)/.012,2.))*.7+exp(-pow((q-.455)/.020,2.)))*(1.-d);c+=vec3(.70,.76,1.)*fl*(.30+.9*exp(-r*2.2));
  float rm=d<.5?1.-step(.5,q):step(.5,q);put(ov(pm(min(c,vec3(1.)),i*o),pm(room(p),rm)));}

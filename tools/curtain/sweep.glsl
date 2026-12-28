/* the wind's front, under the petals or the snow: the room up to it, nothing beyond. A as for them; C2 the powder that flies with it (a: how much) */
float wob(float u){return .055*sin(u*5.+sd)+.030*sin(u*13.-sd*2.)+.016*sin(u*29.+sd);}
void main(){vec2 p=uvO();float a=asp();vec2 D=normalize(A.xy),N=vec2(-D.y,D.x),e=p-vec2(a*.5,.5);float ln=(abs(D.x)*a+abs(D.y))*.5,f=mix(q,q*q*(3.-2.*q),.25),s=mix(-ln-A.z,ln+A.z,f),u=dot(e,N),x=dot(e,D)-s-wob(u);
  float n=fb3(vec2(u*9.+sd,x*3.-T*.8))-.5,seam=S(-.02,.02,x+n*.07);vec3 c=room(p);c*=1.-A.w*.22*exp(-abs(x)*7.);vec4 k=pm(c,mix(seam,1.-seam,d));
  if(C2.a>0.){float dr=dot(e,D)*2.-T*2.6;vec2 v=vec2(u*7.+sd+.6*vn(vec2(dr*.5,u*3.)),dr);float b=fbm(v),b2=fbm(vec2(u*24.+b*2.,dr*2.1-T*2.)),b3=vn(vec2(u*70.,dr*5.-T*5.));
    float fr=.5+.5*b,m=S(.0,1.,exp(-pow(x/(.21*fr),2.))*1.7*(.35+1.15*b));m=max(m,exp(-pow(x/.085,2.)));m=max(m,S(.52,.95,b2)*exp(-pow(x/.42,2.))*.75);
    float l=sat(.05+1.15*b2*.7+.45*b3*.5+(b-.45)*1.2+x*.6);vec3 pc=mix(C1.rgb,C2.rgb,S(.10,.85,l));m*=S(0.,.08,q)*(1.-S(.92,1.,q));k=ov(pm(pc,sat(m*C2.a)),k);}
  put(k);}

/* the wind's front, under the petals and leaves: the room up to it, nothing beyond. A as for them */
float wob(float u){return .055*sin(u*5.+sd)+.030*sin(u*13.-sd*2.)+.016*sin(u*29.+sd);}
void main(){vec2 p=uvO();float a=asp();vec2 D=normalize(A.xy),N=vec2(-D.y,D.x),e=p-vec2(a*.5,.5);float ln=(abs(D.x)*a+abs(D.y))*.5,f=mix(q,q*q*(3.-2.*q),.25),s=mix(-ln-A.z,ln+A.z,f),u=dot(e,N),x=dot(e,D)-s-wob(u);
  float n=fb3(vec2(u*9.+sd,x*3.-T*.8))-.5,seam=S(-.02,.02,x+n*.07);vec3 c=room(p);c*=1.-A.w*.22*exp(-abs(x)*7.);vec4 k=pm(c,mix(seam,1.-seam,d));
  put(k);}

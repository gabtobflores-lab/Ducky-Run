/* a bank of real cloud crosses the room. A: x how it lies (1 it rises, tops first; -1 it comes down, bellies first), y its size, z how thick the bank is, w how much shadow it throws ahead; C0 lit, C1 shade, C2 light from behind, C3 the shadow on the room */
float hump(float x,float k){return (vn(vec2(x*1.9+k*5.,k))-.5)*.30+(vn(vec2(x*5.3+k*9.,k+3.))-.5)*.10;} /* the towers of the bank */
vec4 bank(vec2 p,float e,float z,float k,float fx,float gl){ /* e: where its edge is; everything beyond is cloud, down to where it thins out */
  float hu=hump(p.x,k),y=(p.y-e)*A.x+hu;vec2 w=vec2(vn(p*3.+vec2(k,T*.25)),vn(p*3.+vec2(7.,k-T*.22)))-.5;
  vec2 u=vec2((p.x*fx+w.x*.05)*z+k,(y+w.y*.05)*z+.24);float o=u.y;u.y=o<.93?o:.93-abs(mod(o-.93,.84)-.42);
  if(o<=.0)return vec4(0.);vec3 t=texture2D(ta,u).xyz;float a=t.x*S(.0,.06,o);
  float dp=max(0.,o-.24);float mist=S(.05,.9,dp);float ky=S(.02,1.05,t.y);ky*=.80+.34*sat(hu*3.+.5);vec3 c=mix(C1.rgb,C0.rgb,mix(ky,.52,mist*.5));c*=mix(1.,.90,S(.0,.45,dp));
  c+=C2.rgb*C2.a*pow(t.z,2.6)*(1.-S(.0,.22,dp))*gl;
  float th=A.z*z,ho=S(0.,1.,(dp-th)/(.55*z)+(t.y-.5)*1.1+(fb3(p*4.+k)-.5)*.9);a*=1.-ho;return pm(c,a);}
void main(){vec2 p=uvO();float f=q*q*(3.-2.*q)*.5+q*.5,t=A.z+1.16;
  float e0=A.x>0.?mix(1.30,-t*1.02,f):mix(-.30,1.+t*1.02,f),e1=A.x>0.?mix(1.46,-t*1.12,f):mix(-.46,1.+t*1.12,f);
  float edge=(p.y-e0)*A.x+hump(p.x,sd);
  float cut=S(.24,.36,edge); /* the seam, deep inside the cloud */
  vec4 far=bank(p,e0,.95*A.y,sd,1.,.55),near=bank(p,e1,.60*A.y,sd*1.7+.37,-1.,1.);
  vec3 r=room(p);float sh=A.w*exp(-max(0.,-edge)*3.4)*S(0.,.12,q)*(1.-S(d>.5?.42:.9,d>.5?.86:1.,q));r=mix(r,r*C3.rgb,sh);
  vec4 c=pm(r,mix(1.-cut,cut,d));
  c=ov(far,c);c=ov(near,c);put(c);}
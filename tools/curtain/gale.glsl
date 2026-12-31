/* the wind takes the room with it: it frays into long streaming threads and is gone. A: x which way it blows (1 to the right, -1 to the left) */
void main(){vec2 p=uvO();float a=asp(),x=A.x>0.?p.x:a-p.x,f=mix(q,q*q*(3.-2.*q),.3),X=mix(-.62,a+.66,f);
  float y=p.y+.050*sin(x*3.4-T*2.1+p.y*4.+sd)+.022*sin(x*8.-T*3.6+p.y*9.),u=x-T*3.2;
  float n1=vn(vec2(u*1.15,y*13.+sd)),n2=vn(vec2(u*1.9+7.,y*37.)),n3=vn(vec2(u*3.1,y*96.+3.)),n4=vn(vec2(u*5.,y*230.));
  float n=n1*.38+n2*.27+n3*.21+n4*.14,e=x-X+(n-.5)*1.30; /* over 0: the wind has not got hold of it yet */
  float w=.055+.10*n3,un=S(-w,w,e),nr=exp(-pow((x-X)/.34,2.));float ro=d<.5?un:1.-un;
  vec2 g=vec2(-(.10+.22*n)*nr*A.x,(n1-.5)*.10*nr);vec3 c=room(p+g*(d<.5?1.:.25));
  float r=vn(vec2(u*1.9+7.,(y+.004)*37.))-n2+(vn(vec2(u*3.1,(y+.0022)*96.+3.))-n3)*.8;c*=1.+clamp(r*1.5,-.16,.10)*nr;
  vec4 k=pm(c,ro);float lt=S(.60,.86,n2*.6+n3*.4)*nr;k=ov(pm(vec3(1.),lt*.42),k);
  float sh=S(.0,.5,1.-un)*exp(-max(-e,0.)*5.)*nr*.20;k=ov(k,pm(vec3(.05,.10,.24),sh*step(d,.5)));put(k);}

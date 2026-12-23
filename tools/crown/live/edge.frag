/* every hard edge of the finished picture, smoothed along its own direction (after T. Lottes' FXAA): finds which way an edge runs, how far this pixel is from its ends, and leans that much toward the neighbour across it */
uniform sampler2D s;uniform vec4 zb; /* zb: the point the camera falls away from, and how far the picture runs toward it in one frame */ float lu(vec3 c){return sqrt(dot(c,vec3(.299,.587,.114)));}float at(vec2 u){return lu(texture2D(s,u).rgb);}
void main(){vec2 p=1./res,u=gl_FragCoord.xy*p;if(zb.z>.003){vec2 d=(zb.xy-u)*zb.z;vec3 a=vec3(0.);float j=fract(sin(dot(gl_FragCoord.xy,vec2(12.9898,78.233)))*43758.5453);for(int i=0;i<16;i++){vec3 q=texture2D(s,u+d*((float(i)+j)/16.-.5)).rgb;a+=q*q;}gl_FragColor=vec4(sqrt(a/16.),1.);return;}
  vec3 c=texture2D(s,u).rgb;float m=lu(c),n=at(u+vec2(0.,p.y)),o=at(u-vec2(0.,p.y)),e=at(u+vec2(p.x,0.)),w=at(u-vec2(p.x,0.)),hi=max(m,max(max(n,o),max(e,w))),lo=min(m,min(min(n,o),min(e,w))),R=hi-lo;
  if(R<max(.045,hi*.11)){gl_FragColor=vec4(c,1.);return;}
  float ne=at(u+p),nw=at(u+vec2(-p.x,p.y)),se=at(u+vec2(p.x,-p.y)),sw=at(u-p),L=((n+o+e+w)*2.+ne+nw+se+sw)/12.;bool H=abs(ne+se-2.*e)+2.*abs(n+o-2.*m)+abs(nw+sw-2.*w)>=abs(ne+nw-2.*n)+2.*abs(e+w-2.*m)+abs(se+sw-2.*o);
  float q=smoothstep(0.,1.,clamp(abs(L-m)/R,0.,1.));q=q*q*.7;float a=H?o:w,b=H?n:e,ga=a-m,gb=b-m,st=H?p.y:p.x,g=max(abs(ga),abs(gb))*.25,av;if(abs(ga)>=abs(gb)){st=-st;av=.5*(a+m);}else av=.5*(b+m);
  vec2 k=u+(H?vec2(0.,st*.5):vec2(st*.5,0.)),d=H?vec2(p.x,0.):vec2(0.,p.y),x=k-d,y=k+d;float ex=at(x)-av,ey=at(y)-av,z=1.5;bool dx=abs(ex)>=g,dy=abs(ey)>=g;
  for(int i=0;i<7;i++){if(dx&&dy)break;if(!dx){x-=d*z;ex=at(x)-av;dx=abs(ex)>=g;}if(!dy){y+=d*z;ey=at(y)-av;dy=abs(ey)>=g;}z=i<3?1.5+.5*float(i):8.;}
  float A=H?u.x-x.x:u.y-x.y,B=H?y.x-u.x:y.y-u.y;bool nr=A<B;float f=((nr?ex:ey)<0.)!=(m<av)?.5-min(A,B)/(A+B):0.;f=max(f,q);gl_FragColor=vec4(texture2D(s,u+(H?vec2(0.,f*st):vec2(f*st,0.))).rgb,1.);}

/* something enormous slides over the room and takes its light; in the dark the ship itself lights up, just where it is, then its beam comes down, then the night round it. Leaving, the beam is drawn up, the lights go out, and the shadow slides away. A: the ship (x from the middle, y), half its width, how its beam leans */
float lit(vec2 p,float g,float b,float r){vec2 v=p-vec2(asp()*.5+A.x,A.y),c=v-vec2(0.,A.z*.19);c=vec2(cos(A.w)*c.x-sin(A.w)*c.y,sin(A.w)*c.x+cos(A.w)*c.y);
  float e=length(v/A.z*vec2(.95,2.3)),m1=g*(1.-S(g*.9,g*1.9+.05,e)),w=A.z*.20+max(c.y,0.)*.34,y=b*1.25,m2=S(0.,.06,b)*(1.-S(.35,1.,abs(c.x)/w))*S(-.02,.03,c.y)*(1.-S(y-.30,y,c.y)),m3=S(0.,.75,r*2.1-length(v*vec2(1.,.8))*1.25);return 1.-(1.-m1)*(1.-m2)*(1.-m3);}
void main(){vec2 p=uvO();float a=asp(),bow=.16*pow((p.x-a*.5)/a*2.,2.);vec3 rm=room(p);
  if(d<.5){float Y=mix(-.42,1.42,S(0.,.42,q)),sh=S(.34,-.30,p.y+bow-Y),l=1.-sh;vec3 c=pow(rm,vec3(1.)+sh*vec3(2.2,1.9,1.5))*l*l;
    put(pm(c,1.-lit(p,S(.36,.62,q),S(.46,.80,q),S(.55,1.,q))));}
  else{float k=lit(p,1.-S(.12,.27,q),1.-S(.02,.20,q),1.-S(.0,.25,q)),Y=mix(1.46,-.50,S(.18,.98,q)),l=S(-.30,.36,p.y-bow-Y);vec3 c=pow(rm,vec3(1.)+(1.-l)*vec3(2.2,1.9,1.5))*l*l;put(pm(c,1.-k*(1.-S(.25,.30,q))));}}

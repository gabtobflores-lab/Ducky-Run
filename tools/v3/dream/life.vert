precision highp float;attribute vec2 p;attribute vec4 a,b;varying vec4 q,k;varying vec3 n,e;uniform vec2 res;uniform vec4 M,O,F; /* Dreamlit's living things. A petal: p: across (-1..1) and along (0..1); a: which way it stands, how far it leans, how much it curls up, its length; b: its width, how deep its bowl, its height on the heart, chance.
   A wing (b.x < 0): a: which wing (0 fore, 1 hind), which side, how far it is raised, how large. M: where (x, height over the water, distance), how large; O: turned, 1 or -1: mirrored in the water, how open, how solid; F: the camera's shift, how far a flower leans toward us and to the side, the time */
const float HZ=.655;uniform vec3 X,Y,Z; /* the butterfly's own axes: to its right, to its head, out of its back */
void main(){vec3 P,N,T;float v=p.y;
  if(b.x>=0.){float th=mix(.10+.06*b.w,a.y,O.z),cu=mix(.10,a.z,O.z),a0=th*(1.-.10*O.z)+.0001,a1=-cu*th-.0002,L=a.w*(.62+.38*O.z);v=max(v,0.);
    float s1=a0+a1*v;vec2 c=vec2((cos(a0)-cos(s1))/a1,(sin(s1)-sin(a0))/a1)*L; /* its middle line bends evenly, from its foot to its tip */
    float w=b.x*(.34+.66*O.z)*pow(max(sin(3.14159*pow(v*.95+.05,1.10)),0.),.92);vec3 R=vec3(cos(a.x),0.,sin(a.x)),B=vec3(-R.z,0.,R.x),tn=vec3(R.x*sin(s1),cos(s1),R.z*sin(s1));N=cross(B,tn);
    float bow=b.y*(1.-.45*v),u=p.x*1.05;P=R*(c.x+.05*O.z)+vec3(0.,c.y+b.z,0.)+B*u*w-N*bow*u*u*w*-1.;N=normalize(N-B*2.*bow*u);T=tn;q=vec4(p,1.,b.w);
    float co=cos(O.x),si=sin(O.x);P=vec3(P.x*co-P.z*si,P.y,P.x*si+P.z*co)*M.w;N=vec3(N.x*co-N.z*si,N.y,N.x*si+N.z*co);k=vec4(length(P)/(M.w*a.w),w/max(b.x,1e-3),b.z,a.w);
    float ct=cos(F.y),st=sin(F.y),cr=cos(F.z),sr=sin(F.z);P=vec3(P.x,P.y*ct+P.z*st,P.z*ct-P.y*st);N=vec3(N.x,N.y*ct+N.z*st,N.z*ct-N.y*st);P.xy=vec2(P.x*cr-P.y*sr,P.x*sr+P.y*cr);N.xy=vec2(N.x*cr-N.y*sr,N.x*sr+N.y*cr);} /* the whole flower leans toward us */
  else{vec2 l=vec2(p.x*.5+.5,p.y);float fw=1.-a.x,an=a.z,sd=a.y;vec2 g=fw>.5?vec2(l.x*1.02-.02,.70-l.y):vec2(l.x*.86-.02,.10-l.y*.94);float r=g.x*(1.-.10*sin(an)*g.x);
    vec3 W=X*sd*cos(an+.18*l.x)+Z*sin(an+.18*l.x);P=(W*r+Y*g.y+Z*.02)*a.w*M.w;N=normalize(cross(W*sd,Y));q=vec4(l,2.+a.x,an);k=vec4(r,sd,0.,0.);T=Y;}
  vec3 C=vec3(M.x,M.y,M.z);P+=C;e=normalize(P-vec3(0.,1.,0.));n=N;if(O.y<0.){P.y=-P.y;P.x+=sin(P.y*9.+F.w*1.7)*.012*M.w;}
  float zz=max(P.z,.2);gl_Position=vec4((P.x/zz+F.x)*2.*res.y/res.x*zz,(1.-2.*(HZ-(P.y-1.)/zz))*zz,0.,zz);}

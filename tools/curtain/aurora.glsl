/* night falls in the room, then the northern lights come down over it like a curtain: long rays standing on a bright, folded hem. Above the hem is the sky. C0 the green, C1 the violet high up, C2 the night, C3 the rose at the very hem */
float hem(float x,float k){return .085*sin(x*6.2+T*.9+k)+.040*sin(x*14.-T*1.5+k*2.3)+.10*(vn(vec2(x*4.+k,T*.6))-.5);}
void main(){vec2 p=uvO();float a=asp(),f=mix(q,q*q*(3.-2.*q),.6),Y=mix(-.26,1.30,f);float y0=Y+hem(p.x,sd);
  float ngt=S(0.,.30,q);vec3 r=room(p);vec3 night=mix(C2.rgb*.55,C2.rgb*1.25,S(.0,1.1,p.y))+C2.rgb*.12*fbm(p*3.);
  float un=S(-.012,.010,y0-p.y); /* 1: the hem has passed here */
  vec4 k;if(d<.5){float lit=exp(-max(p.y-y0,0.)*3.2);vec3 c=mix(r,r*C2.rgb*2.4,ngt*.75);c=mix(c,night,ngt*.80);c+=C0.rgb*lit*.20*ngt;k=pm(c,1.-un);}
  else{float dw=S(.0,.75,y0-p.y)+S(.72,1.,q);vec3 c=mix(night*1.2,r,sat(dw));c=mix(c,r,S(.0,.5,dw)*.5);k=pm(c,un);}
  vec3 g=vec3(0.);
  for(int i=0;i<3;i++){float n=float(i),yh=Y-.10*n*(.6+.4*sin(T*.4+n))+hem(p.x*(1.+.22*n),sd+n*2.7),h=yh-p.y; /* h: how high over this fold's hem */
    float fx=p.x*(1.+.22*n)+.02*sin(T*.7+n*2.)+hem(p.x,sd+n)*.25;
    float ray=vn(vec2(fx*26.+n*31.,T*.55+n))*.55+vn(vec2(fx*70.+n*13.,T*.9+n*3.))*.33+vn(vec2(fx*170.,T*1.3))*.12;ray=pow(ray,1.6)*2.1;
    float L=.16+.50*vn(vec2(fx*13.+n*7.,T*.4+4.)),b=h>0.?exp(-h/L)*1.:exp(h*62.);b*=(.95-.24*n);float hi=sat(h/.55);
    vec3 cc=mix(C0.rgb,C1.rgb,S(.12,.95,hi+.25*(1.-ray*.5)));cc=mix(C3.rgb,cc,S(-.022,.016,h)*.8+.2);cc+=vec3(.35,.45,.35)*exp(-abs(h-.022)*34.)*ray*.6;g+=cc*b*(.22+ray*.80);}
  float on=S(0.,.14,q)*(1.-S(.88,1.,q));g*=on;g=1.-exp(-g*1.25);float al=sat(max(g.r,max(g.g,g.b)));put(ov(pm(g/max(al,.02),al*mix(1.,.92,d)),k));}

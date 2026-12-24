const float HS=2.2,HB=1.55;const vec3 SO=vec3(-.300,.640,.707); /* the sun, above the water */
vec3 ray(vec2 p){vec3 d=normalize(vec3(p,.62));float c=cos(.436),s=sin(.436);return vec3(d.x,d.y*c+d.z*s,-d.y*s+d.z*c);}
/* the swell and the ripples: slope of the surface at a spot */
float wv(vec2 q){float h=0.;h+=.50*sin(dot(q,vec2(1.1,.7))+t*.9+1.3*vn(q*.6+t*.08));h+=.34*sin(dot(q,vec2(-1.3,1.9))+t*1.15+2.*vn(q*.9-t*.1));h+=.62*(vn(q*1.9+vec2(t*.35,-t*.22))-.5);h+=.34*(vn(q*4.1+vec2(-t*.5,t*.4))-.5);h+=.15*(vn(q*8.7+vec2(t*.8,t*.6))-.5);return h;}
vec2 slope(vec2 q){float e=.03,a=wv(q);return vec2(wv(q+vec2(e,0.))-a,wv(q+vec2(0.,e))-a)/e;}
vec3 sky(vec3 d){float y=max(d.y,.02);vec3 c=mix(vec3(.42,.78,1.),vec3(.03,.33,.86),pow(y,.60));vec2 q=d.xz/(y+.18)*1.25+vec2(.9,.2)+t*.006;float n=fbm(q*1.5),m=fbm(q*1.5+SO.xz*.16);float a=smoothstep(.57,.76,n);c=mix(c,mix(vec3(.72,.84,.95),vec3(1.06),clamp(.62+(n-m)*3.4,0.,1.)),a);
  float s=max(dot(d,SO),0.);return c+vec3(1.,.96,.84)*(pow(s,1800.)*26.+pow(s,220.)*.9+pow(s,18.)*.10);}
vec3 L(){vec3 l=vec3(-SO.x,0.,-SO.z)/1.333;return vec3(l.x,-sqrt(1.-dot(l,l)),l.z);} /* the way its light runs, under the water */
vec3 body(vec3 d){vec3 c=mix(vec3(.010,.360,.720),vec3(.060,.640,.930),smoothstep(-.05,.62,d.y));c=mix(c,vec3(.030,.520,.700),smoothstep(.10,-.28,d.y));float s=max(dot(d,-L()),0.);return c+vec3(.20,.36,.30)*pow(s,5.)+vec3(.35,.42,.36)*pow(s,26.);}
uniform sampler2D cau;
vec3 web(vec2 p){vec3 a=texture2D(cau,p*.155+vec2(t*.010,-t*.007)).rgb,b=texture2D(cau,mat2(.81,-.59,.59,.81)*p*.128+vec2(-t*.008,t*.011)+.37).rgb;a=min(a*a,b*b)*5.;return a+a*a*.30;} /* the net of light a rippled surface throws: two nets drifting through each other, lit where both are */
vec3 shafts(vec3 d,float far,float j){vec3 l=L(),c=vec3(0.);float n=0.;for(int i=0;i<12;i++){float s=(float(i)+j)/12.;s=s*s*far;vec3 P=d*s;vec2 q=P.xz-l.xz/l.y*(P.y-HS);float k=vn(q*1.15+vec2(t*.07,-t*.05))*.62+vn(q*2.9-vec2(t*.10,t*.07))*.38;n+=smoothstep(.52,.74,k)*exp(-(HS-P.y)*.16)*exp(-s*.08)*sqrt(s/far+.02);}return vec3(.50,.86,.95)*n/12.;}
vec3 sea(vec3 d,float j){vec3 c=body(d);float far=14.,hz=smoothstep(.012,.10,d.y);if(d.y>.012){vec3 c1=c;float s=HS/d.y;vec2 q=d.xz*s;vec2 g=slope(q)*.150*exp(-s*.055);vec3 n=normalize(vec3(-g.x,1.,-g.y));float ci=dot(d,n),k=1.-1.777*(1.-ci*ci);vec3 r=reflect(d,n),up=body(r)*.80+vec3(.10,.24,.20)*smoothstep(-.2,-.9,r.y);vec3 o=up;if(k>0.){float ct=sqrt(k),rs=(1.333*ci-ct)/(1.333*ci+ct),rp=(ci-1.333*ct)/(ci+1.333*ct),F=.5*(rs*rs+rp*rp);vec3 T=1.333*d+(ct-1.333*ci)*n;o=mix(sky(normalize(T))*1.18,up,F);}
    vec3 tr=exp(-s*vec3(.085,.022,.014));c=mix(c,o,exp(-max(s-2.2,0.)*.115))*mix(vec3(1.),tr,.9)+c*(1.-tr)*.55;c=mix(c1,c,hz);far=min(s,far);}
  return c+shafts(d,far,j)*1.25*(.45+.55*smoothstep(-.4,.3,d.y))*(1.-.75*smoothstep(.62,.80,d.y));}
vec3 film(vec3 c){c=max(c,0.);c=c/(1.+max(c-.75,0.)*.55);float l=dot(c,vec3(.2126,.7152,.0722));c=mix(vec3(l),c,1.12);c=clamp(c,0.,1.);return mix(c,c*c*(3.-2.*c),.18);}

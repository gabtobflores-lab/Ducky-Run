float hill(vec2 p,vec2 c,float r,float h){float d=dot(p-c,p-c)/(r*r);return h*exp(-d*1.6);}
float land(vec2 p){float h=.16*vn(p*.55)+.05*vn(p*1.7+3.);float g=hill(p,vec2(-3.9,9.2),3.9,2.75)+hill(p,vec2(4.6,12.5),4.8,3.05)+hill(p,vec2(.3,17.),6.,2.55)+hill(p,vec2(-9.5,17.),6.,3.6)+hill(p,vec2(2.9,6.0),1.9,.62);return h+g;}
float grass(vec2 p,float h){return smoothstep(.30,.52,h+.22*(vn(p*1.3)-.5)+.10*(vn(p*6.)-.5));}
float topo(vec2 p){float h=land(p),g=grass(p,h);return -HB+h+g*(.016*vn(p*9.)+.014*vn(p*23.));}
vec3 bed(vec3 d,vec3 bg,inout float far,float j){if(d.y>.22)return bg;float s=2.5+.2*j,hit=0.;for(int i=0;i<90;i++){vec3 P=d*s;float h=P.y-topo(P.xz);if(h<.0025*s){hit=1.;break;}s+=max(h*.50,.006*s);if(s>26.)break;}if(hit<.5)return bg;
  vec3 P=d*s;far=min(far,s);float e=.012+.004*s;vec2 q=P.xz;float h0=topo(q);vec3 n=normalize(vec3(h0-topo(q+vec2(e,0.)),e,h0-topo(q+vec2(0.,e)))),n1;float E=.25,l0=land(q);n1=normalize(vec3(l0-land(q+vec2(E,0.)),E,l0-land(q+vec2(0.,E))));float g=grass(q,l0);n=normalize(mix(n,n1,g*.45));
  vec3 l=-L();float nl=max(dot(n,l),0.),wrap=max(dot(n1,l)*.6+.4,0.);
  float rip=sin(dot(q,vec2(2.1,9.5))+3.*vn(q*1.4)+1.2*vn(q*5.));vec3 sand=mix(vec3(.86,.72,.48),vec3(1.,.88,.66),vn(q*2.1))*(1.+.07*rip)*(.93+.14*hs(floor(q*90.)));
  float b1=vn(q*vec2(26.,17.)+vn(q*3.)*3.),b2=vn(q*vec2(61.,39.));vec3 gr=mix(vec3(.12,.40,.03),vec3(.40,.72,.08),clamp(.10+.55*b1+.45*b2,0.,1.));gr=mix(gr,vec3(.62,.82,.13),.55*smoothstep(.35,.75,vn(q*.42+5.)));gr*=.80+.34*smoothstep(0.,2.2,l0);
  vec3 a=mix(sand,gr,g);vec2 u=P.xz+l.xz/l.y*(HS-P.y);vec3 w=web(u)*exp(-s*.045);vec3 lit=a*(vec3(.30,.50,.58)*(.55+.45*n1.y)+vec3(1.15,1.08,.90)*(mix(nl,wrap,g*.55)*(.40+1.05*w)));
  vec3 tr=exp(-s*vec3(.060,.018,.018));float m=1.-exp(-pow(s*.052,2.1));vec3 fogc=body(normalize(vec3(d.x,max(d.y,.02),d.z)));return mix(lit*tr+fogc*(1.-tr)*.35,fogc,m);}

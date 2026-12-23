/* 3.3 what never changes, painted once and only looked up after that: the Earth (r: land, g: cloud, b: where people live, a: how its tone wanders) and, with kd above 0, the light of deep space. Both unrolled round the axis */
uniform vec2 kd;
float n3(vec3 p){float i=floor(p.z),f=p.z-i;f=f*f*(3.-2.*f);return mix(vn(p.xy+i*vec2(37.1,17.7)),vn(p.xy+(i+1.)*vec2(37.1,17.7)),f);}
float f3(vec3 p){return n3(p)*.53+n3(p*2.07+3.1)*.27+n3(p*4.3+7.7)*.20;}
float f6(vec3 p){return f3(p)*.80+(n3(p*8.9+1.3)*.55+n3(p*18.3+5.9)*.28+n3(p*37.+2.7)*.17)*.20;}
void main(){vec2 q=gl_FragCoord.xy/res;float lo=(q.x-.5)*6.2831853,la=(q.y-.5)*3.1415927,cl=cos(la);vec3 m=vec3(cl*cos(lo),sin(la),cl*sin(lo));
  if(kd.x<.5){float ld=f3(m*2.3+1.7)+.18*n3(m*11.)+.075*(n3(m*27.+4.)-.5)+.045*(n3(m*61.+8.)-.5);
    vec3 w=vec3(n3(m*4.),n3(m*4.+9.),n3(m*4.+17.)),w2=vec3(n3(m*9.+w*2.),n3(m*9.+w*2.+5.),n3(m*9.+13.))-.5;float c=f3(m*3.1+w*1.3+w2*.30+11.)*.74+.17*f3(m*13.+w2*3.)+.11*f3(m*37.+w2*7.);
    gl_FragColor=vec4((ld-.38)/.30,(c-.30)/.70,n3(m*5.2+21.)*.50+n3(m*15.+5.)*.38+n3(m*39.+3.)*.12,n3(m*7.)*.40+n3(m*23.+3.)*.36+n3(m*57.+6.)*.24);return;}
  vec3 w=vec3(f3(m*2.1),f3(m*2.1+5.),f3(m*2.1+11.))-.5;float mw=dot(m,normalize(vec3(.42,.62,-.66)))+.16*(f3(m*2.6+w)-.5),bd=exp(-mw*mw*8.),co=exp(-mw*mw*60.),a=f6(m*3.1+w*1.7+2.),b=f6(m*6.7+w*3.1+a*1.5),h=f3(m*2.3+w*1.2+7.),dk=smoothstep(.47,.66,f6(m*5.6+w*3.6+9.)),fi=pow(1.-abs(2.*f6(m*4.4+w*2.6+4.)-1.),7.);
  vec3 c=mix(vec3(.045,.080,.27),vec3(.29,.055,.21),smoothstep(.38,.62,h))*smoothstep(.28,.78,b)*(.20+1.05*bd);c+=vec3(.024,.18,.20)*smoothstep(.46,.76,f6(m*4.3+w*2.+9.))*(.25+.8*bd);   /* blue, rose and teal gas */
  c+=mix(vec3(.10,.28,.62),vec3(.85,.26,.42),smoothstep(.42,.60,h))*fi*smoothstep(.40,.66,a)*(.05+.42*bd);                                                                                         /* its bright threads */
  c+=vec3(.42,.35,.40)*co*(.25+.9*b)*.42;c+=vec3(.95,.72,.55)*co*pow(b,3.)*.45;c*=1.-.72*dk*(.35+.65*bd);gl_FragColor=vec4(sqrt(clamp(c*1.6,0.,1.)),1.);}   /* the Milky Way along the middle, cut by its dark lanes */

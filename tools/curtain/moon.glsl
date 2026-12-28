/* the Moon passes close in front of you, a dark world with the sun behind its edge. What was there before it is gone once it has passed. A: xy which way it moves; C0 the light at its edge, C1 the glow round it */
void main(){vec2 p=uvO();float a=asp();vec2 dr=normalize(A.xy),c=vec2(a*.5,.5),n=vec2(-dr.y,dr.x);float ra=.70,f=mix(q,q*q*(3.-2.*q),.35);
  float w=length(vec2(a,1.))*.5,s=mix(-(ra+w+.12),ra+w+.12,f);vec2 m=c+dr*s+n*.05,e=p-m;float r=length(e),al=dot(e,dr); /* al over 0: ahead of it */
  float an=atan(e.y,e.x),rg=.0030*(vn(vec2(an*46.,3.))-.5)+.0016*(vn(vec2(an*130.,9.))-.5),rd=r-(ra+rg),px=1.3/R.y,in_=1.-S(-px,px,rd);
  vec2 u=e/ra;float z=sqrt(max(0.,1.-dot(u,u)));vec2 sp=u*(1.+.35*(1.-z))*7.;
  float b=fbm(sp+sd),b2=fbm(sp*3.1+4.),cr=0.;
  if(rd<.004)for(int k=0;k<3;k++){float sc=k==0?4.:k==1?9.:19.;vec2 g=u*sc*(1.+.3*(1.-z))+float(k)*7.3,i=floor(g);for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 o=vec2(float(x),float(y)),j=h2(i+o+sd);vec2 dd=i+o+j-g;float R0=.14+.30*j.x*j.y,l=length(dd)/R0;if(l<1.25){float h=(S(.72,.98,l)-S(.98,1.25,l));cr+=h*dot(dd/max(length(dd),.001),-dr)*(k==0?.9:k==1?.7:.45);}}}
  float gz=S(.40,1.,length(u)); /* only near the edge does the sun graze the ground */
  float side=dot(u,-dr)*.5+.5;vec3 g=vec3(.060,.066,.088)*(.25+1.3*b)*(.6+.8*b2)*(.55+.6*z)+vec3(.075,.082,.105)*max(0.,cr)*.75-vec3(.03)*max(0.,-cr)*.5;
  float lim=exp(-max(0.,-rd)*95.)*(.55+.9*b2)+exp(-max(0.,-rd)*18.)*.16*(.4+1.2*sat(cr+b));g+=C0.rgb*lim*(.35+.65*side)+C0.rgb*gz*max(0.,cr)*.10;
  float gl=exp(-max(0.,rd)*30.)*.95+exp(-max(0.,rd)*7.)*.34;gl*=S(0.,.12,q)*(1.-S(.88,1.,q));gl*=.8+.3*vn(vec2(an*22.,1.))*S(0.,.05,rd)+.2;
  float past=step(al,0.);float ahead=1.-past;float ro=mix(ahead,past,d);
  vec3 rm=room(p);float shd=S(0.,.30,q)*(1.-S(.72,1.,q))*exp(-max(0.,rd)*1.5);rm*=mix(vec3(1.),vec3(.40,.42,.56),shd);
  vec4 back=pm(rm,ro);back=ov(pm(mix(C1.rgb,C0.rgb,exp(-max(0.,rd)*40.)),sat(gl)*mix(1.,.9,ro)),back);
  put(ov(pm(g,in_),back));}

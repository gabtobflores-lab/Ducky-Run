/* we rise out of the warm room, past the edge of its roof: icicles, lit by the room below; the snow that lies there in soft drifts, blue in the moonlight; its crest, with a little of it blowing off; and there is the night outside. Leaving, we sink back in. A.x: where the edge of the roof is (from the top), A.y: how deep the snow on it is */
float lip(float x){return A.x+.046*vn(vec2(x*4.2+sd,1.3))+.014*vn(vec2(x*12.+sd,5.7));}
float cre(float x){return A.x-A.y+.052*vn(vec2(x*2.1+sd,9.1))+.010*vn(vec2(x*7.+sd,3.3));}
float lp(float x,float i){return S(.30,.68,vn(vec2(x*2.6+i*7.7+sd,i*3.1)));} /* how clearly the wind has shaped the lower edge of a drift here */
vec4 icicles(vec2 p,vec3 bg,float w,float lm,float o){ /* one row of them: each a slim cone of clear ice, a little wavy, that turns the light behind it round */
  float id=floor(p.x/w+o);vec4 c=vec4(0.);
  for(int k=-1;k<=1;k++){float i=id+float(k),h=hs(vec2(i,sd+o)),g=hs(vec2(i+3.7,sd-o));if(h<.18)continue;
    float xc=(i+.5+(g-.5)*.62-o)*w,L=lm*(.16+.84*pow(hs(vec2(i,sd+9.)),1.8)),y0=lip(xc)-.004,u=(p.y-y0)/L;if(u<-.2||u>1.)continue;
    float r=(.0032+.052*L)*(u<0.?1.6:pow(1.-u,.62))*(1.+.055*sin(u*L*(230.+150.*g)+h*40.)*S(0.,.25,u))+.0032*S(.16,.0,u)*S(-.2,0.,u),nx=(p.x-xc)/r,m=1.-S(1.-1.6/(r*R.y),1.,abs(nx));if(m<=0.)continue;
    float e=nx*nx;vec3 rf=mix(bg*vec3(.955,.98,1.),vec3(.40,.53,.76),S(.22,1.,e)*.80);rf=mix(rf,vec3(.66,.77,.93),.36*(1.-u));
    rf+=vec3(1.)*(exp(-pow((nx+.38)/.15,2.))*.55+exp(-pow((nx-.52)/.10,2.))*.28)*(.45+.55*sat(1.-u))*(.80+.20*sin(u*L*(230.+150.*g)+h*40.+1.))+vec3(1.,.86,.66)*.20*S(.45,1.,u);
    rf=mix(rf,vec3(.60,.68,.88),S(.20,-.06,u)*.9);c=ov(pm(min(rf,vec3(1.)),m*mix(.95,.82,S(0.,.9,u))),c);}
  return c;}
void main(){vec2 p=uvO();float a=asp(),px=1.1/R.y,yl=lip(p.x),yc=cre(p.x);vec4 c=vec4(0.);
  if(p.y>yl-.012){float dn=max(0.,A.x+.20);vec3 rm=room(p-vec2(0.,dn));float un=max(p.y-yl,0.),sh=S(0.,.03,A.x+.2)*(.22*exp(-un*9.)+.20*exp(-un*44.)); /* the room goes down with its roof; under the edge it lies in soft shade */
    rm*=mix(vec3(1.),vec3(.50,.60,.84),sh);c=pm(rm,1.);c=ov(icicles(p,rm,.031,.066,.37),c);c=ov(icicles(p,rm,.057,.165,0.),c);}
  if(p.y<yl+.02&&p.y>yc-.12){vec2 s=vec2(p.x,p.y-A.x);float dl=yl-p.y,dc=p.y-yc,up=S(1.,.0,dc/A.y);
    float bx=s.x-a*.5,v=s.y*4.6+(vn(vec2(s.x*1.7,s.y*1.1)+sd)-.5)*1.45+(vn(vec2(s.x*5.3,s.y*2.)-sd)-.5)*.42+bx*.42,id=floor(v),f=v-id,sx=s.x+.06*vn(s*9.); /* drift behind drift, each ending in a soft edge that the Moon catches and that throws a shadow on the next */
    float m0=lp(sx,id),m1=lp(sx,id+1.),l=.60+.16*(vn(s*vec2(2.1,3.)+sd*2.)-.5)*2.;
    l+=m1*(.30*exp(-(1.-f)*4.2)-.10*exp(-(1.-f)*26.));l-=m0*(.44*exp(-f*4.4)+.16*exp(-f*15.))*S(-.012,.012,f);
    l+=(fb3(mat2(.94,.34,-.34,.94)*s*vec2(15.,34.)+sd)-.5)*.13+(vn(mat2(.8,.6,-.6,.8)*s*190.)-.5)*.035;
    float rim=.42*exp(-dc*24.)+.20*exp(-dc*6.);l+=rim; /* over the crest the Moon looks straight at it */
    float wt=.030+.046*vn(vec2(s.x*3.4-sd,2.7)),t=dl/wt;l=mix(l,mix(.40,.84+.10*(vn(vec2(s.x*7.,s.y*9.)+sd)-.5),S(.05,.85,t)),S(2.1,.55,t)); /* the thick, rounded edge above the room */
    vec3 sn=mix(vec3(.140,.205,.445),vec3(.360,.480,.780),S(0.,.42,l));sn=mix(sn,vec3(.640,.755,.965),S(.36,.76,l));sn=mix(sn,vec3(.860,.925,1.),S(.72,1.20,l));sn*=mix(vec3(1.),vec3(.47,.52,.68),sat(S(-.25,.80,up)*(.55+.45*S(.45,1.15,A.x))+.10*S(.7,1.2,A.x)-rim*1.25)); /* the further from the room, the more it is night */
    sn=mix(sn,vec3(.86,.78,.86),.55*S(.0075,.0,dl));sn+=vec3(1.,.80,.62)*.075*S(.10,.0,dl); /* and the room's warm light on it from below */
    vec2 gc=s*vec2(150.),gi=floor(gc),gf=fract(gc)-.5-(h2(gi)-.5)*.6;float g=hs(gi+11.);sn+=vec3(.95,.98,1.)*step(.955,g)*exp(-dot(gf,gf)*42.)*pow(sat(.5+.5*sin(A.x*70.+g*900.)),6.)*S(.25,.7,l)*1.2;
    float sm=S(-px*1.4,px*1.4,dc)*S(-px*1.4,px*1.4,dl);
    float bl=fbm(vec2(p.x*5.2-T*1.5+sd,s.y*13.+p.x*3.)),dr=S(.44,.86,bl)*exp(-max(-dc,0.)*30.)*S(-.12,-.02,dc)*(1.-S(.0,.03,dc)); /* the wind takes a little of it along */
    c=ov(pm(min(sn,vec3(1.)),sm),c);c=ov(pm(vec3(.78,.86,1.),dr*.62),c);}
  put(c);}

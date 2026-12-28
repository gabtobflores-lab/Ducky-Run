/* Doomsday: a drowned avenue at the end of the world. The horizon burns, and the last tower stands in the way of its light; then it comes down across it, and the light it hid floods the street, until its own dust
   rolls up between the houses and night follows. The street was modelled and lit once (bake/city.py), the storm above it marched as a volume (bake/sky.py), the fall and its dust worked out as physics (bake/sim);
   here all of it is lit, veiled and mirrored anew for every frame. art: the street and the tower in the light of the fire. tnt: the storm, the mirror, the glow. lit: every other light, in grey. dst: the dust. twt: the tower as it is now (life.glsl).
   sht: the light in the air (pass.glsl). til: Aqua's tile (slopes in red and green, soft noise in alpha). All light is kept as its square root */
uniform vec2 sp,ev;uniform float bk;uniform sampler2D art,tnt,lit,til,dst,twt,sht,fir;uniform vec4 fd,fe;
uniform vec4 ky,am,sf,vw,du,dv,qk,ma,mb,ag,sa,sb,sc,bl,b1,b2,f1,f2,fw,fl,rg,lt; /* ky: the light at the end of the street, w: the fires. am: the light of the sky, w: how much of the last light is left up there. sf: whether the shadow in the air is the falling tower's, how much air light, how far the glow has opened, night.
   vw: the window the tower is drawn in. du: the two pictures of the dust, how far between them, how much of it. dv: how far it has blown. qk: how the ground shakes, the haze, the fires' draught, how the fall stirs the water.
   ma, mb: the two latest stones (where, how big, how bright); ag: how long ago each has struck; sa, sb, sc: small ones that burn up on the way; bl: a strike (where, its flash, the glow it leaves).
   b1, b2: a burst behind the last tower and one at its foot (where it stands, how large, how much of it); f1, f2: its two pictures, how far between them, which way round it is; fw: how wide each of the four looks; fl: the light the strikes throw down the street; rg: the blow in the air (where, how far it has got, how strong); lt: lightning inside the storm */
/*ATLAS*/const vec4 TW=vec4(0.86800,0.00282,0.12785,0.66056),TB=vec4(0.41440,0.03750,0.14800,0.58625),AM=vec4(0.00195,0.00162,0.61035,0.57443),TA=vec4(0.61621,0.00162,0.09033,0.37945),TF=vec4(0.71045,0.00162,0.09033,0.37945),DP=vec4(0.61621,0.38430,0.25439,0.23948),FI=vec4(0.00195,0.57929,0.30518,0.28722),FA=vec4(0.31104,0.62540,0.48828,0.16586),SK=vec4(0.00382,0.00275,0.97710,0.54608),SA=vec4(0.80322,0.62540,0.12500,0.08010),MI=vec4(0.00382,0.55296,0.59637,0.22008),MA=vec4(0.00195,0.86893,0.30518,0.12945),A0=vec4(0.31104,0.86893,0.12207,0.12945),A1=vec4(0.43701,0.86893,0.12207,0.12945),B0=vec4(0.60782,0.55296,0.23855,0.22008),B1=vec4(0.00382,0.77717,0.23855,0.22008);const float KC=2.20,KA=0.30,KF=2.50,KS=2.00,AK=7.00,BK=1.00,CW=0.86386,DH=3454.;const vec4 WC=vec4(6.,402.,1030.,0.250);const vec2 WI=vec2(50.,84.);const vec3 AC=vec3(1.5062,0.8827,0.6713);const vec2 DS=vec2(2424.,3613.);/*ATLAS*/
const vec3 FN=vec3(12.,46.,1806.);const vec2 FT=vec2(232.,256.),FS=vec2(2808.,2746.);const float KE=16.00,FM=0.160;const vec4 LA=vec4(1938.,10.,266.,402.);
const float HZ=-.10,FO=.75;const vec2 RD=vec2(-.42,1.50);   /* RD: every stone comes from there */
const vec3 COOL=vec3(.46,.80,1.12),WARM=vec3(1.,.335,.075),KEY=vec3(.02589,.98868,.14781);
vec3 pt(vec4 r,vec2 v){vec3 c=texture2D(tnt,r.xy+clamp(v,vec2(.002),vec2(.998))*r.zw).rgb;return c*c;}
float p1(vec4 r,vec2 v){return texture2D(lit,r.xy+clamp(v,vec2(.002),vec2(.998))*r.zw).r;}
float nz(vec2 p){return texture2D(til,p).a;}
vec3 glow(vec2 p){float d=length((p-bl.xy)*vec2(1.,1.1));return vec3(1.,.42,.12)*(bl.z*(exp(-d*8.)*2.2+exp(-d*2.6)*.45)+bl.w*exp(-d*11.)*.8)+vec3(1.,.80,.50)*bl.z*exp(-d*d*420.)*5.;}   /* the light of a strike beyond the houses */
/* the storm: two copies drift the way the smoke blows and take turns, so it climbs and boils without end; behind it the burning sky */
vec3 storm(vec2 p,float e,float c){vec2 v=vec2(p.x/.80+.5,(.5-p.y)/.62);float up=smoothstep(1.,.35,v.y);
  vec2 f=vec2(.018+.014*up,-.030*(.3+.7*up))+(texture2D(til,v*vec2(1.3,1.)+vec2(-t*.0035,t*.005)).rg-.498)*.075*(.3+.7*up);
  float a=fract(t*.050),b=fract(t*.050+.5),m=abs(2.*a-1.);vec2 g=v-f*(a-.5),h=v-f*(b-.5);vec3 s=mix(pt(SK,g),pt(SK,h),m)*KS*1.15;float k=mix(p1(SA,g),p1(SA,h),m);
  float low=smoothstep(.55,1.05,v.y);s*=mix(vec3(.58,.84,1.14),vec3(1.),smoothstep(.20,.86,v.y))*mix(am.w,1.,.35*low)*mix(vec3(1.),vec3(1.12,.62,.50),sf.w*(.4+.6*low));
  float c2=c*c,c10=c2*c2*c2*c2*c2,c30=c10*c10*c10;vec3 q=(vec3(1.,.33,.07)*(4.6*exp(-e*13.)*(.25+.75*c10)+1.1*exp(-e*4.)*c10*c2)+vec3(1.,.56,.22)*3.*exp(-e*26.)*c30)*ky.rgb+vec3(.020,.040,.052)*am.rgb;
  vec2 ld=(p-lt.xy)*vec2(1.,1.5);s+=(s+k*.020)*vec3(.55,.86,1.35)*lt.z*(exp(-dot(ld,ld)*46.)*(.35+1.3*nz(p*2.1+t*.004))+.06);return q*(1.-k)+s+s*(glow(p)*2.2+fl.rgb*.55*exp(-abs(p.y-HZ)*3.));}
float fg(float z,float h){return exp(-z/520.*(.12+.88*exp(-h/55.))*(1.+qk.y));}   /* how much light comes through the haze */
float flick(vec2 v){vec2 k=v*vec2(23.,17.);return (.74+.16*sin(t*7.3+k.x*2.1+sin(t*2.7+k.y))+.12*sin(t*12.7+k.y*2.7+k.x)+.07*sin(t*23.+k.x*5.))*(1.+qk.z);}
float lick(vec2 v){float l=nz(vec2(v.x*3.6+.25*sin(v.y*60.+t*3.),v.y*1.5+t*.30))*.62+nz(vec2(v.x*7.9+3.,v.y*3.4+t*.62))*.38;return smoothstep(.40,.64,l+.03*sin(v.x*90.+t*7.));}   /* flames climb through the burning rooms */
vec4 tower(vec2 p,float px){vec2 v=(p-vw.xy)*vw.zw;if(vw.z<=0.||v.x<.004||v.y<.004||v.x>.996||v.y>.996)return vec4(0.);vec2 d=vec2(px*.27)*vw.zw;vec4 o=(texture2D(twt,v+d)+texture2D(twt,v-d)+texture2D(twt,v+vec2(d.x,-d.y))+texture2D(twt,v+vec2(-d.x,d.y)))*.25;if(o.a<.004)return vec4(0.);vec3 c=o.rgb/o.a;return vec4(c*c*KC*o.a,o.a);}
/* the dust: every picture is carried on to the next along the way it moves */
float dg(float i,vec2 v){return texture2D(dst,(vec2(mod(i,12.)*202.,floor(i/12.)*206.)+.5+clamp(v,0.,1.)*vec2(199.,203.))/DS).r;}
vec2 dw(float i,vec2 v){vec2 k=.5+clamp(v,0.,1.)*vec2(49.,50.),o=vec2(mod(i,46.)*52.,DH+floor(i/46.)*53.),o2=vec2(mod(i+1.,46.)*52.,DH+floor((i+1.)/46.)*53.);return (vec2(texture2D(dst,(o+k)/DS).r,texture2D(dst,(o2+k)/DS).r)-.50196)*.20;}
float heads(vec2 g,float S){vec2 a=g*S*.42+vec2(t*.010,-dv.x*.05),b=g*S*1.03+vec2(-t*.013,-dv.x*.09)+.37,L=vec2(-.018,.034);float n=nz(a)*.55+nz(b)*.45;return (n-.5)*2.2+(n-nz(a+L*.6)*.55-nz(b+L)*.45)*3.2;}   /* the small heads the pictures are too coarse for, lit from above */
vec4 dust(vec2 p,float q){float s=p.x<0.?-1.:1.;vec2 v=vec2(s*pow(min(abs(p.x)/.392,1.),.74074)*.5+.5,(.5-p.y)/.70);float A=2.*du.x,B=2.*du.y;vec2 w=dw(A,v),a=v-w*du.z,b=v+w*(1.-du.z);
  float k=mix(dg(A+1.,a),dg(B+1.,b),du.z);if(k<.004)return vec4(0.);float l=mix(dg(A,a),dg(B,b),du.z);l=l*l*2.;
  if(q>.5){vec2 g=p*vec2(1.,1.15)+vec2(.02,-dv.x*.030);float m=heads(g,9.);k=clamp(k+m*k*(1.-k)*1.7,0.,1.);l*=clamp(1.+m*.55,.25,2.2);}
  l*=1.55/(1.+l*.45);vec3 c=l*vec3(1.,.37,.10)*ky.rgb+k*(vec3(.013,.016,.021)*am.rgb+glow(p)*.10+vec3(1.,.28,.05)*.020*ky.w*sf.w);k*=du.w;return vec4(c*du.w,k);}
/* the wall of dust that comes up the street. fd: this picture and the next, how far between, how much; fe: how far it has thinned, how long since it closed over the eye. z: how far off what stands there is, o: how much of it; q: with the fine heads */
float wg(float i,vec2 v){return texture2D(dst,(vec2(mod(i,WC.x)*(WC.y+2.),WC.z+floor(i/WC.x)*(WC.y+2.))+.5+clamp(v,0.,1.)*(WC.y-1.))/DS).r;}
float ws(float i,vec2 v){return texture2D(dst,(vec2(mod(i,46.)*52.,DH+floor(i/46.)*53.)+.5+clamp(v,0.,1.)*vec2(49.,50.))/DS).r;}
vec4 wall(vec2 p,float z,float o,float q){float fy=max(fe.y,0.);vec2 pz=(p-vec2(.01,-.02))*(1.-.05*fy)+vec2(.01,-.02-.012*fy);float s=pz.x<0.?-1.:1.;vec2 v=vec2(s*pow(min(abs(pz.x)/.392,1.),.74074)*.5+.5,pz.y>-.2?(.5-pz.y)*1.2:.84+(-.2-pz.y)*.53333);
  vec2 w=(vec2(ws(WI.x+2.*fd.x,v),ws(WI.x+2.*fd.x+1.,v))-.50196)*WC.w*2.,a=v-w*fd.z,b=v+w*(1.-fd.z);float k=mix(wg(2.*fd.x+1.,a),wg(2.*fd.y+1.,b),fd.z);if(k<.004)return vec4(0.);
  float x=mix(wg(2.*fd.x,a),wg(2.*fd.y,b),fd.z),D=mix(ws(WI.y+fd.x,a),ws(WI.y+fd.y,b),fd.z);x*=x*1.6;D*=D*256.;k*=mix(1.,smoothstep(D-3.,D+9.,z),o);
  if(q>.5){vec2 g=(p+vec2(0.,.1))*D*.012+vec2(.02,-dv.x*.02);float m=heads(g,7.);k=clamp(k+m*k*(1.-k)*1.5,0.,1.);x*=clamp(1.+m*.30,.4,1.8);}
  float in_=smoothstep(-.12,.30,fe.y),gl=0.;if(in_>0.){vec2 r=p-vec2(.012,-.05);float r2=dot(r,r),n=0.;for(int i=0;i<2;i++){float f=fract(fe.y*.55+float(i)*.5),z2=mix(1.5,.42,f),W=1.-abs(f*2.-1.);vec2 g=r*z2+vec2(.37*float(i)+floor(fe.y*.55+float(i)*.5)*.23,.11);n+=W*(nz(g*.95)*.55+nz(g*2.3+.31)*.30+nz(g*5.1+.7)*.15);}
    gl=exp(-r2*9.)*(.55+1.1*n);x=mix(x,.05+.24*smoothstep(.26,.76,n),in_);}
  if(fe.x>0.){float n=nz(p*vec2(.8,1.1)+vec2(t*.05,-t*.02))*.6+nz(p*vec2(2.1,2.6)+vec2(t*.09,.4))*.4;k*=1.-smoothstep(n*.55,n*.55+.45,fe.x);}
  vec3 c=max(x-.22,0.)*1.05*vec3(1.2,.46,.13)*ky.rgb+vec3(1.,.40,.12)*gl*.085*in_*(.35+ky.r)+(min(x,.30)+.012+.045*smoothstep(-.8,-.1,fe.y))*(vec3(.205,.172,.150)*am.rgb+vec3(.46,.205,.080)*(ky.rgb*.8+.2)+glow(p)*.9+fl.rgb*.14+vec3(.50,.62,.95)*lt.z*.05);
  float h=1.-fg(D,max(6.+(p.y-HZ)/FO*D,0.));c+=(WARM*ky.rgb*.055+vec3(.030,.058,.074)*am.rgb*.5)*h;k*=fd.w;return vec4(c*k,k);}
/* a burning stone: s, how far behind its head; w, how far beside its path; g, seconds since it struck */
vec3 stone(vec3 c,vec2 p,vec4 m,float g){if(m.z<=0.)return c;vec2 d=normalize(m.xy-RD),q=p-m.xy;float s=-dot(q,d),w=q.x*d.y-q.y*d.x;if(abs(w)>.26)return c;
  if(s>0.){float a=s*1.95+g,W=m.z*(.80+3.1*sqrt(a)),k=w+(nz(vec2(s*1.1+m.z*90.,t*.010))-.5)*.13*smoothstep(0.,2.2,a)+(nz(vec2(s*4.7-t*.02,m.z*70.+t*.015))-.5)*.030*smoothstep(0.,.7,a),n=nz(vec2(s*2.7-t*.010,w*4.6+t*.014))*.6+nz(vec2(s*7.3+t*.02,w*10.3-t*.03))*.4;   /* the smoke it leaves: it widens, breaks up and drifts off */
    float e=k/W,o=exp(-e*e)*smoothstep(.22,.66,n+.34*exp(-a*2.4)-.10*e*e)*exp(-a*.55)*smoothstep(0.,.012,s);c=mix(c,c*.25+vec3(.020,.017,.018)*am.rgb+vec3(.34,.12,.035)*ky.rgb*smoothstep(-.2,1.3,-e)*n+vec3(1.,.30,.06)*exp(-a*6.)*(.5+n)*m.w*1.6,min(o*1.05,.92));}
  if(m.w>0.){float u=max(s,0.),f=.30+1.25*nz(vec2(s*5.-t*1.7,w*11.))*nz(vec2(s*13.-t*3.1,w*23.+.3))*1.7,L=m.z*17.*f,W=m.z*(1.-.62*min(u/(L*1.6),1.)),e=w*w+min(s,0.)*min(s,0.),h=exp(-e/(W*W)),r=length(q);
    c+=(mix(vec3(1.,.24,.04),vec3(1.,.62,.24),exp(-u/(m.z*5.)))*h*exp(-u/L)*5.+vec3(1.,.90,.70)*exp(-(e+u*u*.12)/(m.z*m.z*.42))*9.+vec3(1.,.40,.11)*(exp(-r/(m.z*3.6))*1.1+exp(-r/(m.z*11.))*.26*smoothstep(.25,.10,r)))*m.w;}return c;}
/* a burst, worked out as physics beforehand (bake/boom.py): what burns, what the horizon lights, what it hides; each picture is carried on to the next the way the fire moves */
float ft(float i,vec2 v){return texture2D(fir,(vec2(mod(i,FN.x),floor(i/FN.x))*(FT+2.)+.5+clamp(v,0.,1.)*(FT-1.))/FS).r;}
float fo(float i,vec2 v){return texture2D(fir,(vec2(mod(i,FN.y)*60.,FN.z+floor(i/FN.y)*66.)+.5+clamp(v,0.,1.)*vec2(57.,63.))/FS).r;}
vec3 fire(float e){return vec3(e,min(.24*pow(e,1.36),e*.72),min(.030*pow(e,2.),e*.34));}   /* red, orange, yellow, white: the hotter the paler */
/* the last strike: a mountain of burning cloud behind the houses. f: two pictures, how far between; f.w: how far it climbs from one to the next */
float lg(float i,vec2 v){return texture2D(fir,(vec2(mod(i,LA.y)*(LA.z+2.),LA.x+floor(i/LA.y)*(LA.w+2.))+.5+clamp(v,0.,1.)*(LA.zw-1.))/FS).r;}
vec4 last(vec2 p,vec4 f,float q){vec2 v=vec2((p.x-.004)/.40+.5,1.-(p.y+.105)/.60);if(v.x<=0.||v.x>=1.||v.y>=1.)return vec4(0.);vec2 a=v+vec2(0.,f.w*f.z),b=v-vec2(0.,f.w*(1.-f.z));float W=smoothstep(.12,.88,f.z),k=mix(lg(2.*f.x+1.,a),lg(2.*f.y+1.,b),W);if(k<.004)return vec4(0.);
  float e=mix(lg(2.*f.x,a),lg(2.*f.y,b),W);if(q>.5){vec2 g=p*vec2(1.,1.1)-vec2(0.,(f.x+f.z)*f.w*.6);float n=(nz(g*2.3)-.5)*.6+(nz(g*6.1+t*.01)-.5)*.4;e*=1.+n*.45;}e=9.*pow(clamp(e,0.,1.15),3.);
  k*=smoothstep(0.,.10,v.x)*smoothstep(1.,.90,v.x);return vec4((fire(e)+vec3(.006,.008,.012)*am.rgb)*k,k);}
vec4 burst(vec2 p,vec4 b,vec4 f,vec2 w,float q){if(b.w<=0.)return vec4(0.);if(b.z<0.)return last(p,f,q)*b.w;vec2 d=(p-b.xy)/b.z;d.x*=f.w;vec2 v=vec2(d.x/w.x+.5,1.-d.y/w.x*FT.x/FT.y);if(v.x<=0.||v.x>=1.||v.y<=0.||v.y>=1.06)return vec4(0.);
  vec2 m=(vec2(fo(f.x*2.,v),fo(f.x*2.+1.,v))-.50196)*2.*FM,a=v-m*f.z,g=v+m*(1.-f.z);float h=w.x/w.y;g=vec2((g.x-.5)*h+.5,1.-(1.-g.y)*h);
  float k=mix(ft(f.x*3.+2.,a),ft(f.y*3.+2.,g),f.z);if(k<.004)return vec4(0.);float e=mix(ft(f.x*3.,a),ft(f.y*3.,g),f.z),l=mix(ft(f.x*3.+1.,a),ft(f.y*3.+1.,g),f.z);
  if(q>.5){vec2 c=d*1.5+vec2(b.x*7.,-f.w*.3);float n=(nz(c+m*3.)-.5)*.62+(nz(c*2.7-t*.010)-.5)*.38;k=clamp(k+n*k*(1.-k)*1.9,0.,1.);e*=1.+n*.55;l*=1.+n*.9;}   /* (the folds the pictures are too coarse for) */
  float ed=smoothstep(0.,.05,v.x)*smoothstep(1.,.95,v.x)*b.w;e=clamp(e,0.,1.2);e=9.*pow(e,3.3);l=l*l;
  return vec4(fire(e)*ed+l*vec3(1.,.36,.11)*ky.rgb*.26*ed+k*ed*(vec3(.012,.017,.024)*am.rgb+fl.rgb*.014),k*ed);}
vec3 dart(vec2 p,vec4 m){if(m.w<=0.)return vec3(0.);vec2 d=normalize(m.xy-RD),q=p-m.xy;float s=-dot(q,d),w=q.x*d.y-q.y*d.x,u=max(s,0.),W=m.z*(1.-.6*min(u/.09,1.));return mix(vec3(1.,.34,.09),vec3(1.,.78,.45),exp(-u*60.))*exp(-(w*w+min(s,0.)*min(s,0.))/(W*W))*exp(-u*26.)*m.w*3.;}
vec3 falls(vec3 c,vec2 p){c=stone(stone(c,p,ma,ag.x),p,mb,ag.y);return c+dart(p,sa)+dart(p,sb)+dart(p,sc);}
vec3 film(vec3 c){c=max(c,0.);float l=dot(c,vec3(.2126,.7152,.0722)),w=exp(-l*7.);c=c*(1.-w)+w*(l+(c-l)*.75)*vec3(.80,1.02,1.16);return pow(clamp(c*(2.51*c+.03)/(c*(2.43*c+.59)+.14),0.,1.),vec3(.4545));}
/* what stands above the water, along one line of sight. o: the street there (its light, and how much it covers), z: how far away; it comes back veiled by the haze */
vec3 air(vec2 p,float T,float e,float c6,vec2 uv){float a=texture2D(sht,uv).r;a*=a*AK*sf.y;return WARM*ky.rgb*a*(1.-T)+vec3(.030,.058,.074)*am.rgb*(1.-T)*(.6+.4*(1.-e))+WARM*ky.rgb*.10*(1.-T)*c6+glow(p)*.16*(1.-T);}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y,zm=min(1.,.772/asp),px=zm/res.y;vec2 p=vec2((uv.x-.5)*asp,.5-uv.y)*zm;p.x+=cam.x*.003;float rw=0.;if(rg.w>0.){vec2 rq=(p-rg.xy)*vec2(1.,1.15);float rl0=length(rq),x0=(rl0-rg.z)/(.012+rg.z*.05);rw=exp(-x0*x0)*rg.w;p+=rq/max(rl0,.001)*rw*x0*.012;}
  vec2 v=vec2(p.x/.78125+.5,.5-p.y);float dp=p1(DP,vec2(v.x,v.y/.8875));v.x=clamp(v.x+cam.x*.012*(dp-.2),.001,.999);   /* near walls slide past far ones */
  bool wet=p.y<=HZ;vec4 o=vec4(0.);if(v.y<.8875){vec2 u=vec2(v.x,v.y/.8875);o=texture2D(art,vec2(v.x*CW,u.y));if(o.a>.004){float m=p1(AM,u),f=p1(FI,u);float ff=f*f*KF;
      o.rgb=o.rgb*o.rgb*KC*(ky.rgb+fl.rgb)+m*m*KA*1.7*COOL*am.rgb+m*m*fl.rgb*.030+vec3(1.,.36,.075)*ff*ky.w*(ff>.02?mix(1.,.35+1.35*lick(v),smoothstep(.06,.5,ff)):1.)*flick(v)+glow(p)*(.02+.12*m);}}
  float z=60.*(1./max(dp,.015)-1.),k=(p.y-HZ)/FO,rl=inversesqrt(p.x*p.x+FO*FO+(p.y-HZ)*(p.y-HZ));vec3 d=vec3(p.x,FO,p.y-HZ)*rl;float e=max(d.z,0.),c=clamp(dot(d,KEY),0.,1.),c6=c*c*c;c6*=c6;
  float T=fg(z,max(6.+k*z,0.)),di=1e4,cv=1.;vec3 g;vec2 su=vec2((p.x-cam.x*.003)/zm/asp+.5,.5+p.y/zm);
  if(!wet){vec4 w=tower(p,px);float sky=1.,bu=0.;vec3 b=vec3(0.);float Tb=fg(1500.,6.+k*1500.);
    if(o.a<.996){float fa=p.y<.20?p1(FA,vec2(v.x,(v.y-.30)/.32)):0.;
      if(w.a<.996){b=storm(p,e,c);b=falls(b,p)+glow(p);b*=1.-.55*exp(-e*14.);if(b1.w>0.){vec4 u=burst(p,b1,f1,fw.xy,1.);float Tu=fg(420.,6.+k*420.);b=b*(1.-u.a)+u.rgb*mix(Tu,1.,.6);bu=u.a;}float Tf=fg(620.,max(6.+k*620.,0.));b=mix(b,vec3(.05,.022,.012)*ky.rgb*Tf,fa);Tb=mix(Tb,Tf,fa);sky=1.-fa;}
      float Tw=fg(246.,max(6.+k*246.,0.));b=b*(1.-w.a)+w.rgb*Tw;Tb=mix(Tb,Tw,w.a);sky*=1.-w.a;if(b2.w>0.){vec4 u=burst(p,b2,f2,fw.zw,1.);b=b*(1.-u.a)+u.rgb;bu=max(bu,u.a);}}
    sky*=1.-o.a;T=mix(Tb,T,o.a);g=b*(1.-o.a)+o.rgb*o.a*fg(z,max(6.+k*z,0.));float hs=1.-sky+sky*(.10+.90*exp(-e*9.));g+=air(p,T,e,c6,su)*hs*(1.-.55*w.a*(1.-o.a))*(1.-.72*bu*(1.-o.a));
    if(du.w>.002){vec4 m=dust(p,1.);m*=mix(1.,smoothstep(95.,215.,z),o.a);float D=fg(180.,max(6.+k*180.,0.));vec3 a=air(p,D,e,c6,su);g=g*(1.-m.a)+m.rgb*D+a*m.a*.5;cv*=1.-m.a;}cv*=1.-.5*w.a*(1.-o.a);}
  else{float y=max(HZ-p.y,.0006);di=6.*FO/y;vec2 q=vec2(p.x/FO*di,di),l=(texture2D(til,q*.034+vec2(t*.010,t*.014)).rg-.498)*.8+(texture2D(til,mat2(.8,.6,-.6,.8)*q*.093+vec2(-t*.016,t*.024)).rg-.498)*.8+(texture2D(til,q*.31+vec2(t*.05,-t*.04)).rg-.498)*(.34+qk.x*2.4+qk.w*1.6);   /* slow water; a tremor makes it shiver */
    float am2=min(y*22.,2.4);l*=vec2(.028,.080)*am2*(1.+.5*qk.w);vec2 pm=vec2(p.x+l.x,max(2.*HZ-p.y+l.y,HZ+.001)),vm=vec2(v.x+l.x,(.5-HZ*2.+pm.y-.6));vec4 r=vec4(0.);float zz=60.*(1./max(p1(DP,vec2(vm.x,(.5-pm.y)/.8875)),.015)-1.);
    vec2 m0=vec2(vm.x,vm.y/.4),mw=l*vec2(.55,1.1)+vec2(.0034,.0085)*am2;r.a=(p1(MA,m0)*2.+p1(MA,m0+mw)+p1(MA,m0-mw))*.25;r.rgb=(pt(MI,m0)*2.+pt(MI,m0+mw)+pt(MI,m0-mw))*.25*KC*(mix(vec3(.3)*mix(COOL,vec3(1.),.4),vec3(1.),ky.rgb)+fl.rgb*.8);   /* (three looks into the mirror: the water is never quite smooth, small lights run into each other) */
    float km=(pm.y-HZ)/FO,rm=inversesqrt(pm.x*pm.x+FO*FO+(pm.y-HZ)*(pm.y-HZ)),em=(pm.y-HZ)*rm,cm=clamp(dot(vec3(pm.x,FO,pm.y-HZ)*rm,KEY),0.,1.),cm6=cm*cm*cm;cm6*=cm6;vec3 b=vec3(0.);float Tb=fg(1500.,6.+km*1500.),s=1.;
    vec4 w=r.a<.98?tower(vec2(pm.x,pm.y-.0366),px*2.):vec4(0.);if(r.a<.98){b=storm(pm,em,cm);b=falls(b,pm)+glow(pm);b*=1.-.55*exp(-em*14.);if(b1.w>0.){vec4 u=burst(pm,b1,f1,fw.xy,0.);b=b*(1.-u.a)+u.rgb*.8;}float Tw=fg(246.,6.+km*246.);b=b*(1.-w.a)+w.rgb*Tw;Tb=mix(Tb,Tw,w.a);s=1.-w.a;if(b2.w>0.){vec4 u=burst(pm-vec2(0.,.004),b2,f2,fw.zw,0.);b=b*(1.-u.a)+u.rgb;}}s*=1.-r.a;
    float Tr=fg(zz,6.+km*zz);Tb=mix(Tb,Tr,r.a);b=b*(1.-r.a)+r.rgb*r.a*Tr;vec2 sm=vec2((pm.x-cam.x*.003)/zm/asp+.5,.5+pm.y/zm);b+=air(pm,Tb,em,cm6,sm)*(1.-s+s*(.10+.90*exp(-em*9.)));
    if(du.w>.002){vec4 m=dust(pm,0.);b=b*(1.-m.a)+m.rgb*.9;}if(fd.w>.002){vec4 m=wall(pm,zz,r.a,0.);b=b*(1.-m.a)+m.rgb*.9;}
    float co=y*rl,F=(.06+.94*pow(1.-co,5.))*.95,Tw=fg(min(di,3000.),0.);g=b*F+vec3(.004,.008,.011)*am.rgb+air(p,Tw,0.,c6,su)*.55;T=fg(z,0.);
    if(p.y>-.135&&o.a<.996){float fa=p1(FA,vec2(v.x,(v.y-.30)/.32)),Tf=fg(620.,2.),Tq=fg(246.,2.);g=mix(g,vec3(.05,.022,.012)*ky.rgb*Tf+air(p,Tf,0.,c6,su)*.9,fa);vec4 w=tower(p,px);g=g*(1.-w.a)+w.rgb*Tq+air(p,Tq,0.,c6,su)*w.a*.45;}   /* what stands far off reaches down to the water a little below the horizon */
    if(o.a>.004)g=g*(1.-o.a)+(o.rgb*T+air(p,T,0.,c6,su))*o.a;
    if(du.w>.002){vec4 m=dust(p,1.);m*=mix(1.,smoothstep(95.,215.,z),o.a);g=g*(1.-m.a)+m.rgb;cv*=1.-m.a;}}
  if(fd.w>.002){vec4 m=wall(p,z,o.a,1.);g=g*(1.-m.a)+m.rgb;cv*=1.-m.a;}
  g=g*(1.+rw*.45);g=g*.86+mix(pt(B1,v),pt(B0,v),sf.z)*BK*(ky.rgb+fl.rgb*.35)*mix(1.,1.15,sf.z)*cv;
  gl_FragColor=vec4(clamp(film(g)+dith(),0.,1.),1.);}

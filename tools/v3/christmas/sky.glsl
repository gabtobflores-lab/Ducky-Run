/* 1.6 Winter Night: the sky over a frozen mountain range, above a sea of cloud. Deep, clear indigo overhead, cold luminous blue toward the horizon;
   a full moon high on the right, the game's own photograph of it, veiled by the air; stars between the clouds; the game's own soft billows
   (skyCloud), silvered by the moon. Santa's team flies among them: only a dark silhouette, rimmed by the moon, lost and found as the clouds pass
   in front of it, and one red nose lighting the cloud round it (art: sixteen frames of the gallop; red = the shape, green = its moonlit edge) */
uniform vec2 sp,ev;uniform float bk,ar;uniform sampler2D tex,art;uniform vec4 sn,sf;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y);float y=uv.y;
  vec2 M=vec2((sp.x-cam.x*.006)*asp,sp.y),Pc=P+vec2(cam.x*.008*asp,0.);
  const float HZ=.80;
  vec3 c=mix(vec3(.016,.028,.085),vec3(.035,.066,.175),smoothstep(.0,.26,y));       /* deep indigo overhead */
  c=mix(c,vec3(.085,.150,.330),smoothstep(.20,.52,y));                               /* luminous blue lower down */
  c=mix(c,vec3(.240,.310,.540),smoothstep(.46,.72,y));c=mix(c,vec3(.50,.52,.72),smoothstep(.66,.82,y));   /* and cold, pale air over the clouds */
  vec2 d=P-M;float r=length(d),Rm=.072*asp;float rq=r/Rm,mo=max(rq-1.,0.);vec2 mq=d/Rm;
  vec3 mN=vec3(1.,.95,.84),mF=vec3(.62,.70,.98);                                      /* moonlight: cream close in, scattered blue further out */
  vec3 glo=mF*exp(-mo*.22)*.13+mix(mF,mN,.5)*exp(-mo*1.1)*.16+mN*exp(-mo*4.5)*.22+mN*exp(-mo*16.)*.20;
  c+=glo*(1.-c);
  if(rq<4.5){float veil=smoothstep(.3,.72,fbm3(vec2(Pc.x*3.4+t*.004,Pc.y*8.)+7.))*smoothstep(4.5,1.5,rq);   /* thin high veil near it, and the coloured corona it makes */
    c+=(vec3(.68,.80,1.)*exp(-pow((rq-1.75)/.25,2.))+vec3(1.,.80,.62)*exp(-pow((rq-2.35)/.30,2.))+vec3(.75,.68,1.)*exp(-pow((rq-3.1)/.35,2.))*.6)*.05*veil;}
  if(rq<1.04){vec3 tc=texture2D(tex,mq*.5*.9875+.5).rgb;float e0=1.6/(res.y*Rm);float edge=1.-smoothstep(1.-e0*1.8,1.+e0*.4,rq);
    tc=.2+.8*tc;vec3 mc=(1.-exp(-tc*3.2))*vec3(1.,.97,.90);
    mc=mc*.9+c*.1+mN*.05;mc*=1.-.12*pow(rq,6.);
    c=mix(c,mc,edge);}
  float ml=exp(-mo*.8),mr=exp(-mo*.3);
  vec2 gg=uv*vec2(240.,520.);vec2 g=floor(gg);vec2 o=fract(gg)-.5-(vec2(h12(g+7.),h12(g+9.))-.5)*.6;   /* stars, gently twinkling, fading toward the glow and round the moon */
  float st=step(.986,h12(g))*smoothstep(.52,.08,y)*(.25+.75*pow(h12(g+3.),2.))*smoothstep(.32,.0,length(o))*smoothstep(.12,.3,r);
  float tw=.7+.3*sin(t*(1.+2.*h12(g+5.))+h12(g)*30.);
  vec3 sc=mix(vec3(.82,.88,1.),vec3(1.,.92,.80),step(.7,h12(g+11.)));
  float clr=1.,fog=0.;
  vec2 nq=vec2(9.);
  for(int i=0;i<3;i++){float fi=float(i);   /* a broad bank low behind the peaks, a few wisps high up, then the drifting bank Santa's team flies through */
    if(i==2&&sf.y>.001){vec2 v=P-vec2(sn.x*asp,sn.y);float ca=cos(sn.w),sa=sin(sn.w);v=vec2(ca*v.x+sa*v.y,-sa*v.x+ca*v.y)/sn.z;v.y*=512./168.;   /* the team, behind that bank */
      nq=(v+.5-sf.zw)*vec2(1.,168./512.)*sn.z;
      if(abs(v.x)<.497&&abs(v.y)<.49){vec2 f=vec2(mod(sf.x,4.),floor(sf.x*.25+.01));vec3 k=texture2D(art,(f+v+.5)*.25).rgb;
        float cv=smoothstep(.18,.72,k.r)*sf.y;vec3 sh=mix(vec3(.020,.028,.078),c,.10);sh+=mix(mF,mN,.5)*k.g*(.10+.55*exp(-mo*.55));   /* dark against the sky, its upper edges silvered, most of all near the moon */
        c=mix(c,sh,cv);clr*=1.-cv;}}
    float band=fi<.5?smoothstep(.44,.58,y)*(1.-smoothstep(.76,.84,y)):fi<1.5?smoothstep(.02,.12,y)*(1.-smoothstep(.20,.30,y))*.5:smoothstep(.20,.33,y)*(1.-smoothstep(.42,.54,y));
    band*=mix(1.,fi<1.5?.5:.8,smoothstep(3.5,1.,rq));
    if(band<.001)continue;   /* (no cloud here: nothing to work out) */
    vec4 k=skyCloud(Pc*vec2(1.,fi<.5?1.5:fi<1.5?2.4:2.6)+vec2(fi*.37,fi*.11),fi<.5?1.3:fi<1.5?2.6:2.1,.25+fi*.15,fi*5.1+3.,fi<.5?.56:fi<1.5?.46:.545,.17);
    float hgt=smoothstep(.75,.15,y);
    vec3 dk=mix(vec3(.24,.29,.50),vec3(.075,.110,.265),hgt),lt=mix(vec3(.66,.72,.92),vec3(.46,.55,.84),hgt);
    vec3 cl=mix(dk,lt,k.x);
    cl+=mN*(.10+.42*(1.-k.y))*ml*(.35+.65*k.x)+vec3(.06,.07,.12)*mr*k.x;        /* silvered by the moon, the thin edges most */
    float a=k.y*band*(fi<.5?.72:fi<1.5?.5:.72);c=mix(c,cl,a);clr*=1.-a;if(i==2)fog=a;}
  if(sf.y>.001){float rn=length(nq);   /* the nose: a small, hot red light; the cloud in front dims it and glows with it */
    float pu=.88+.12*sin(t*5.);c+=(vec3(1.,.10,.055)*(exp(-rn*rn/.0000055)*1.6*(1.-.75*fog)+exp(-rn/.0065)*.50*(1.-.5*fog)+exp(-rn/.024)*(.10+.34*fog))+vec3(1.,.70,.58)*exp(-rn*rn/.0000014)*(1.-.8*fog))*pu*sf.y;}
  c+=sc*st*tw*clr;
  if(bk<1.){float hy=HZ-.03*vn(vec2(P.x*4.,1.))-.015*vn(vec2(P.x*11.,4.));                /* stand-in: a soft sea of cloud until the scenery is ready */
    c=mix(c,mix(vec3(.50,.55,.78),vec3(.22,.28,.52),smoothstep(HZ,1.,y)),smoothstep(hy-.004,hy+.02,y)*(1.-bk));}
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);}

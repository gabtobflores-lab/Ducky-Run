/* Autumn: a clear golden-hour sky over a high mountain valley. Deep clean blue overhead warming to amber at the horizon; the low sun at the upper left
   as a camera sees it, its warmth soaking the air round it; a drift of soft altocumulus lit gold on the side facing the sun, cool lavender in shade,
   with silver linings where they thin near the sun; a few high cirrus strands; faint rays fanning through the haze. The light deepens a little
   across the event (ev.y). The valley itself is rendered once on the phone (bk = 1); without it, a simple painted silhouette stands in */
uniform vec2 sp,ev;uniform float bk;
vec3 skyGrad(float y,float r,float w){vec3 top=vec3(.12,.29,.57),mid=vec3(.40,.57,.80),low=mix(vec3(.98,.84,.62),vec3(1.,.76,.5),w-1.);
  vec3 s=mix(top,mid,smoothstep(.0,.4,y));s=mix(s,low,smoothstep(.26,.7,y)*.9);
  return s+vec3(1.,.64,.3)*exp(-r*2.8)*.26*w+vec3(1.,.86,.62)*exp(-r*8.)*.18*w;}
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),S=vec2(sp.x*asp,sp.y);float px=1.2/res.y;
  float w=1.+.18*smoothstep(.0,1.,ev.y); /* the light warms as the event goes on */
  vec2 d=P-S;float r=length(d);
  vec3 sky=skyGrad(uv.y,r,w);
  { float ci=fbm(vec2(P.x*1.6-P.y*.9+t*.004,P.y*14.+P.x*2.)+vec2(fbm3(P*2.3)*.8,0.)); /* high cirrus: fine strands, brushed by the wind */
    float band=smoothstep(.02,.1,uv.y)*(1.-smoothstep(.2,.3,uv.y));float a=smoothstep(.56,.8,ci)*band*.4;sky=mix(sky,mix(vec3(.9,.9,.96),vec3(1.,.9,.74),exp(-r*2.)),a); }
  vec3 L=vec3(0.);
  { float an=atan(d.y,d.x);float ray=fbm3(vec2(an*6.,t*.02))*.65+vn(vec2(an*19.,t*.04))*.35;ray=smoothstep(.48,.86,ray); /* faint rays fanning through the haze */
    L+=vec3(1.,.76,.44)*ray*exp(-r*2.4)*.15*smoothstep(.02,.18,r)*w; }
  L+=sunCam(P,S,1.05)*vec3(1.,.95,.86);
  vec3 c=1.-(1.-sky)*exp(-L);
  for(int i=0;i<2;i++){float fi=float(i); /* soft altocumulus in two depths, drifting slowly; lit from the sun's side */
    float y0=fi<.5?.13:.27,y1=fi<.5?.3:.42;if(uv.y<y0-.08||uv.y>y1+.06)continue;
    vec2 q=vec2(P.x*(fi<.5?3.2:2.2),P.y*(fi<.5?6.:4.6))+vec2(t*(.006+fi*.004)+fi*5.3,fi*1.7);
    vec2 wv=vec2(fbm3(q*.5+vec2(t*.01,0.)),fbm3(q*.5+vec2(4.,t*.008)));vec2 to=normalize(S-P);
    float f=fbm(q+wv*1.3),f2=fbm(q+wv*1.3+vec2(to.x*.09,to.y*.09));
    float band=smoothstep(y0-.06,y0+.04,uv.y)*(1.-smoothstep(y1-.04,y1+.06,uv.y));
    float dn=smoothstep(.56,.74,f+.12*band-.1)*band; /* clumps, never a blanket */
    float lit=clamp((f2-f)*6.+.55,0.,1.),near=exp(-r*3.5);
    vec3 sh=mix(vec3(.58,.56,.7),vec3(.72,.62,.66),near),li=mix(vec3(1.,.88,.7),vec3(1.,.94,.84),near)*(1.+near*.25);
    vec3 cc=mix(sh,li,lit);cc+=vec3(1.,.9,.7)*smoothstep(.35,.0,dn)*near*.6*step(.001,dn); /* silver linings where the cloud thins near the sun */
    c=mix(c,cc,dn*(fi<.5?.8:.9));}
  c+=vec3(1.,.72,.4)*exp(-r*2.)*.03*w; /* a veil of light over everything near the sun */
  if(bk<.5){ /* without the rendered valley: twin peaks, wooded valley walls and the lake, simply painted */
    float x=P.x/asp;
    float pk=max(.405+.29*abs(x-.4)/.18,.42+.3*abs(x-.66)/.17);pk=min(pk,.7);float mP=smoothstep(pk-px,pk+px,uv.y);
    vec3 pc=mix(vec3(.66,.42,.36),vec3(.42,.34,.42),step(.4,x)*step(x,.52)+step(.66,x));pc=mix(pc,vec3(.88,.78,.68),.25);c=mix(c,pc,mP);
    float yl=.76-.3*smoothstep(.5,-.1,x),yr=.76-.28*smoothstep(.5,1.1,x);float wl=min(yl,yr);
    float mW=smoothstep(wl-px,wl+px,uv.y);vec3 wc=mix(vec3(.36,.26,.12),vec3(.86,.58,.2),smoothstep(.45,.6,x));c=mix(c,wc,mW);
    float mL=smoothstep(.79-px,.79+px,uv.y);vec3 lc=mix(mix(vec3(.82,.62,.36),vec3(.2,.26,.3),smoothstep(.79,1.,uv.y)),vec3(.5,.6,.72),.2);c=mix(c,lc,mL);}
  gl_FragColor=vec4(grade(c)+dith(),1.);}

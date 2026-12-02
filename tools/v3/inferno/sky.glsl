/* Inferno, after the Ice Halo: dusk over Volcan de Fuego. A clear deep sky running from indigo through dusky rose to a gold horizon;
   the low sun as a camera sees it, sinking toward the far ridges on the left; long sunset streaks lit gold; the eruption's ash spreading
   downwind high in the sky, dark, its undersides lit crimson; the crater's glow on the air; the first stars as the event goes on.
   bk: 1 while the scenery layers are drawn (then the sky leaves its own land out). ev.y: progress through the event */
uniform vec2 sp,ev;uniform float bk;
vec3 duskSky(vec2 uv){float y=uv.y; /* the same gradient the scenery's haze and the lake's reflection use */
  vec3 c=mix(vec3(.05,.045,.13),vec3(.19,.09,.23),smoothstep(.0,.3,y));
  c=mix(c,vec3(.5,.19,.3),smoothstep(.22,.47,y));
  c=mix(c,vec3(.93,.43,.25),smoothstep(.4,.58,y));
  c=mix(c,vec3(1.,.7,.42),smoothstep(.52,.64,y));
  return mix(c,c*vec3(.8,.82,1.04),smoothstep(.15,.95,uv.x)*.4*smoothstep(.2,.6,y));} /* cooler away from the sun */
float fH(float v){v=abs(v-.02);return clamp(1.-pow(v/1.25,.62)*1.1,0.,1.);} /* a plain cone, only while the painted volcano is not ready */
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),S=vec2(sp.x*asp,sp.y);float pr=ev.y;
  vec3 sky=duskSky(uv);vec2 d=P-S;float r=length(d);
  sky+=vec3(1.,.5,.22)*exp(-length(d*vec2(.55,1.6))/.16)*.42+vec3(1.,.58,.3)*exp(-length(d*vec2(.35,1.))/.42)*.16; /* the afterglow round the sun, spread along the horizon */
  vec2 C=vec2(.45*asp,.47);sky+=vec3(1.,.3,.1)*exp(-length((P-C)*vec2(1.,.7))/.09)*.2; /* the crater lights the air above it */
  { float f=fbm(vec2(P.x*1.3+t*.004,uv.y*26.+.6*fbm3(P*vec2(2.,9.)))); /* long thin streaks of altostratus low in the west, lit gold from beneath */
    float band=exp(-pow((uv.y-.5)/.07,2.))*smoothstep(1.1,.1,uv.x);float s=smoothstep(.52,.78,f)*band;
    sky=mix(sky,mix(vec3(1.,.66,.45),vec3(1.,.86,.62),exp(-r/.2)),s*.55);sky=mix(sky,sky*vec3(.72,.6,.7),smoothstep(.4,.52,f)*band*.25*(1.-s)); }
  { vec4 k=skyCloud(P*vec2(.75,1.7),1.3,.7,3.1,.44,.2); /* the ash cloud: the plume flattening into a broad dark sheet that drifts away downwind, high over the right of the sky */
    float reg=smoothstep(.25,.75,uv.x+.5*(uv.y-.12))*smoothstep(.0,.07,uv.y)*(1.-smoothstep(.2,.36,uv.y+.05*sin(P.x*4.+t*.02)));
    vec3 ac=mix(vec3(.11,.06,.11),mix(vec3(.85,.26,.24),vec3(1.,.48,.32),smoothstep(.15,.3,uv.y)),pow(k.x,1.6)*.85);
    sky=mix(sky,ac,k.y*reg*.88); }
  { vec2 g=P*vec2(70.,70.);vec2 id=floor(g);float h=hs(id+5.);if(h>.975){vec2 f=fract(g)-.5;float tw=.6+.4*sin(t*(1.+h*3.)+h*40.); /* the first stars, coming out as dusk deepens */
    sky+=vec3(1.,.95,.88)*exp(-dot(f,f)*90.)*tw*(.25+.5*pr)*(1.-smoothstep(.05,.3,uv.y))*(fract(h*37.)*.7+.3); } }
  sky*=1.-.1*pr*(1.-smoothstep(.3,.65,uv.y)); /* the sky darkens a little across the event */
  vec3 L=sunCam(P,S,.85)*vec3(1.,.8,.58);vec3 c=1.-(1.-sky)*exp(-L);
  { /* the eruption column, live: a dense dark turbulent stem from the crater; higher up the wind shears it into a broad canopy drifting right and thinning into haze.
       its billows are fractal noise rising and shearing slowly, so it evolves rather than repeats: shadowed cores deep umber and violet, the sunset-facing
       upper rims lit rose and gold, its base lit orange-red by the fire beneath (anchored to the crater as the scenery drifts with the camera) */
    float cx=(.45-cam.x*.0105)*asp+.0056,CY=.47,PH=.41;float s=(CY-uv.y)/PH;
    if(s>-.02&&s<1.25){float sp=max(s,0.),can=smoothstep(.38,1.,sp);
      float xc=cx+.035*sp+.24*can*sp+.008*sin(sp*6.-t*.15);
      float w=.013+.07*sp,wl=w+.025*can,wr=w+.2*can;float dx=P.x-xc,a=dx/(dx<0.?wl:wr);
      if(a>-1.9&&a<1.9){
        float vv=log(w/.013)*6.5-t*.1;           /* height counted in the column's own width, so the billows swell as they rise; scrolling upward */
        vec2 q=vec2(dx/(w+.03*can)*1.5-can*t*.03,vv); /* billows sized by the column's width, never stretched; the canopy shearing away downwind */
        vec2 wq=(vec2(fbm3(q*.55+vec2(t*.02,0.)),fbm3(q*.55+vec2(4.,t*.015)))-.5)*1.3;
        float n=fbm(q+wq),n2=fbm(q+wq+vec2(-.2,.18)); /* a second look a little toward the sun: where the ash thins that way, its rim is lit */
        float prof=1.-a*a;
        float top=smoothstep(.8,1.2,sp)*1.2+can*.1;float d=prof*1.4+(n-.5)*1.6-.25-top;
        float d2=(1.-(a-.12)*(a-.12))*1.4+(n2-.5)*1.6-.25-top;
        float al=smoothstep(.0,.45,d)*smoothstep(-.02,.03,s)*mix(1.,.82,can);
        if(al>.003){float lit=clamp((d-d2)*2.6,0.,1.),sunlit=smoothstep(.12,.6,sp);
          vec3 col=mix(vec3(.13,.075,.08),vec3(.22,.14,.21),can*.8+.2*(1.-smoothstep(.0,.6,d)))*(.75+.5*n);
          col+=vec3(1.,.57,.4)*lit*sunlit*.95+vec3(.6,.32,.38)*(1.-smoothstep(.0,.5,d))*sunlit*.35; /* rose and gold rims; the thin edges glowing with the sky behind */
          float fire=exp(-sp/.13);col+=vec3(1.,.3,.07)*fire*(.55+.6*(1.-smoothstep(.0,.7,d)))+vec3(1.,.62,.28)*exp(-sp/.025)*1.3; /* the fire beneath */
          c=mix(c,col,al*.97);}}}}
  if(bk<.5){float v=(P.x-.45*asp)/.31,h=(.77-uv.y)/.31;float m=smoothstep(-.004,.004,fH(v)-h); /* a plain volcano and lake until the painted ones are ready */
    vec3 vc=mix(vec3(.12,.09,.16),vec3(.3,.18,.22),smoothstep(.2,-.6,v));vc+=vec3(1.,.4,.12)*exp(-length(vec2(v-.02,(1.-h)*1.6))/.05)*.7;c=mix(c,vc,m);
    float lk=smoothstep(.773,.777,uv.y);c=mix(c,mix(vec3(.1,.07,.12),vec3(.04,.04,.08),smoothstep(.78,1.,uv.y)),lk);}
  gl_FragColor=vec4(grade(c)+dith(),1.);}

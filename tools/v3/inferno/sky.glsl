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
vec2 ash(vec2 q){vec2 wq=(vec2(fbm3(q*.55+vec2(t*.02,0.)),fbm3(q*.55+vec2(4.,t*.015)))-.5)*1.3; /* billowing ash: warped fractal noise, and a second look toward the sun */
  return vec2(fbm(q+wq)-.5,fbm(q+wq+vec2(-.2,.18))-.5)*1.6-.25;}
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
  { /* the eruption column, live: a dense dark turbulent stem from the crater; above, the wind shears it into a broad canopy that drifts away to the right,
       thickening as it goes and thinning into haze. Its billows are fractal noise rising and flowing slowly, so it evolves rather than repeats:
       shadowed cores deep umber and violet, the sunset-facing upper rims lit rose and gold, its base lit orange-red by the fire beneath.
       (anchored to the crater as the scenery drifts with the camera) */
    float cx=(.45-cam.x*.0105)*asp+.0056;vec2 p=vec2(P.x-cx,.47-uv.y); /* from the crater, y up */
    const float Hb=.15,R=.16,TH=1.1;vec2 T=vec2(sin(TH),cos(TH)),Nr=vec2(cos(TH),-sin(TH)),E=vec2(R-R*cos(TH),Hb+R*sin(TH));
    p.x-=.008*sin(p.y*30.-t*.25)*smoothstep(.0,.1,p.y); /* the stem sways a little */
    /* the plume's path: up the stem, round a wide bend, then away downwind. Nearest point on each piece: how far along, and how far across (right of the path +) */
    float s1=clamp(p.y,0.,Hb);float dS=length(p-vec2(0.,s1)),al0=s1,ac=sign(p.x)*dS;
    { vec2 d=p-vec2(R,Hb);float an=atan(d.y,d.x);an=an<0.?(d.x<0.?3.14159:3.14159-TH):clamp(an,3.14159-TH,3.14159);
      vec2 Q=vec2(R,Hb)+R*vec2(cos(an),sin(an));float dA=length(p-Q);if(dA<abs(ac)){ac=sign(R-length(d))*dA;al0=Hb+R*(3.14159-an);} }
    { float u=max(dot(p-E,T),0.);float dL=length(p-E-T*u);if(dL<abs(ac)){ac=sign(dot(p-E,Nr))*dL;al0=Hb+R*TH+u;} }
    float D=-1.,D2=-1.,sh=0.,fire=0.;
    if(p.y>-.01){float wb=.016+.1*al0+.12*max(al0-.25,0.),w=wb*(ac>0.?1.+.25*smoothstep(.2,.5,al0):1.); /* swelling as it rises; sagging a little below as it streams away */
      float a=ac/w;if(abs(a)<1.9){float vv=al0<.25?14.*log(wb/.016):14.*log(.041/.016)+6.36*log(wb/.041); /* along the path in units of its width: round billows, as long as they are wide */
        vec2 q=vec2(a*1.4,vv-t*.16);vec2 r=ash(q);float tp=smoothstep(.5,.85,al0)*1.3;
        float tb=1.+.7*smoothstep(.0,1.,a)*sh; /* ragged underneath, where it sags and tears */
        D=(1.-a*a)*1.4+r.x*tb-tp;D2=(1.-(a-.12)*(a-.12))*1.4+r.y*tb-tp;fire=exp(-al0/.12);sh=smoothstep(.06,.4,al0);}}
    float al=smoothstep(.0,.5,D)*smoothstep(-.01,.02,p.y)*(1.-.4*smoothstep(.1,.45,p.x));
    if(al>.003){float lit=clamp((D-D2)*2.6,0.,1.),thin=1.-smoothstep(.0,.55,D);
      vec3 col=mix(vec3(.12,.07,.075),vec3(.22,.14,.21),sh*.7+.3*thin);
      col+=vec3(1.,.57,.4)*lit*sh*.95+vec3(.62,.33,.38)*thin*sh*.38; /* rose and gold rims; the thin edges glowing with the sky behind */
      col+=vec3(1.,.3,.07)*fire*(.55+.6*thin)+vec3(1.,.62,.28)*exp(-p.y/.012)*1.3; /* the fire beneath */
      c=mix(c,col,al*.97);} }
  if(bk<.5){float v=(P.x-.45*asp)/.31,h=(.77-uv.y)/.31;float m=smoothstep(-.004,.004,fH(v)-h); /* a plain volcano and lake until the painted ones are ready */
    vec3 vc=mix(vec3(.12,.09,.16),vec3(.3,.18,.22),smoothstep(.2,-.6,v));vc+=vec3(1.,.4,.12)*exp(-length(vec2(v-.02,(1.-h)*1.6))/.05)*.7;c=mix(c,vc,m);
    float lk=smoothstep(.773,.777,uv.y);c=mix(c,mix(vec3(.1,.07,.12),vec3(.04,.04,.08),smoothstep(.78,1.,uv.y)),lk);}
  gl_FragColor=vec4(grade(c)+dith(),1.);}

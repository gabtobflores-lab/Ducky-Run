// ---- SKY: late-afternoon anime sky. Luminous gradient, low gold sun with bloom + soft rays,
// painted cumulus built from flat overlapping lobes (painted terminators, lit rims; no 3D shading),
// cirrus wisps & horizontal flecks. ~1 fbm + 1 fbm3 per pixel.
vec3 skyGrad(vec2 uv,vec2 P,vec2 S){
  float y=uv.y;
  vec3 top=vec3(.13,.33,.70), mid=vec3(.33,.58,.88), low=vec3(.78,.83,.88);
  vec3 c=mix(top,mid,smoothstep(.0,.34,y));
  c=mix(c,low,smoothstep(.22,.56,y));
  float d=length((P-S)*vec2(.8,1.2));
  c=mix(c,vec3(1.,.87,.64),exp(-d*4.2)*.85*smoothstep(.05,.40,y)); // warm air around the low sun
  c=mix(c,vec3(1.,.84,.66),smoothstep(.38,.70,y)*.55);           // peach haze toward the horizon
  return c;
}
// one cumulus lobe painted flat: soft-crisp billowed silhouette, light/shadow split along a painted
// terminator blended with the cloud's vertical value plan, glowing lining on the sun side.
vec4 lobe(vec2 q,vec2 c,float r,float e,vec2 L,vec2 Ls,float sunW,float vy,vec3 skyc){
  vec2 v=q-c;float d=length(v)-r+e*(.6+r);
  float a=1.-smoothstep(-.014,.004,d);
  if(a<=0.)return vec4(0.);
  vec2 n=v/r;
  // painted crescent: lit shape = the lobe shape nudged toward the light, shrinking on the lower tiers
  float k=length(v-L*r*(.30+.25*vy))-r*(1.02-.42*vy)+e*1.3;
  float lit=(1.-smoothstep(-.012,.03,k))*.88+(1.-smoothstep(-.25*r,.2*r,k))*.12;
  vec3 sh=mix(vec3(.66,.62,.84),vec3(.90,.70,.74),sunW*.8);       // lavender -> rose shadow
  sh=mix(sh,skyc,.18+.18*vy);
  sh=mix(sh,vec3(.98,.82,.74),.25*smoothstep(.5,1.,vy));        // warm bounce on the belly                                       // shadow takes sky colour
  vec3 li=mix(vec3(1.,.97,.93),vec3(1.,.90,.72),sunW);              // cream -> gold
  vec3 col=mix(sh,li,lit);
  float rim=smoothstep(-.07,-.006,d)*smoothstep(-.1,.7,dot(n,L))*(1.-.6*vy);
  col=mix(col,mix(vec3(1.,1.,.98),vec3(1.,.95,.80),sunW),rim*.45);
  float gl=smoothstep(-.09,-.005,d)*smoothstep(.25,.85,dot(n,Ls));   // warm sun-side lining on edges
  col=mix(col,vec3(1.,.86,.62),gl*(.35+.5*sunW));
  return vec4(col,a);
}
vec4 cumulus(vec2 p,vec2 o,float s,float sd,vec2 S,float e,vec3 skyc,float W,float H,float hz){
  vec2 q=(p-o)/s;                                  // cloud space; base at y=0, towers upward (y<0)
  if(abs(q.x)>W+.6||q.y<-H-.7||q.y>.3)return vec4(0.);
  vec2 L=normalize(vec2((S.x-o.x)*1.5,-1.));
  float sunW=exp(-length(S-o)*2.5);
  vec2 Ls=normalize(S-o);
  vec4 acc=vec4(0.);
  for(int i=0;i<3;i++){float fi=float(i);            // body masses that bind the towers together
    acc=over(acc,lobe(q,vec2((fi-1.)*W*.45,-.35*H*(1.-.3*abs(fi-1.))),W*.42*(1.-.2*abs(fi-1.)),e,L,Ls,sunW,.35,skyc));}
  for(int i=0;i<24;i++){float fi=float(i);
    float tier=fi/23.;                              // back/top -> front/bottom
    float x=(hs(vec2(sd,fi))*2.-1.)*W*(.6+.25*tier);
    float prof=max(1.-(x*x)/(W*W),0.);
    float yy=-H*prof*(1.-tier)*(.75+.25*hs(vec2(fi,sd+3.)))-.08;
    float r=(.15+.16*hs(vec2(sd+fi,7.)))*(.75+.5*prof)*(1.-.15*tier)*min(1.,.45+.5*H);
    float vy=tier*.8+.2*smoothstep(-.4,0.,yy);
    acc=over(acc,lobe(q,vec2(x,yy),r,e,L,Ls,sunW,vy,skyc));}
  acc.a*=1.-smoothstep(-.02,.10,q.y+e*.8);         // soft flat base
  acc.rgb=mix(acc.rgb,mix(skyc,vec3(.93,.95,1.),.6),hz);                 // atmospheric perspective for distant clouds
  return acc;
}
vec4 skyL(vec2 uv,float asp,float t){
  vec2 P=vec2(uv.x*asp,uv.y),S=vec2(SUN.x*asp,SUN.y);
  vec3 c=skyGrad(uv,P,S);
  // high cirrus: brushed horizontal veils
  float ci=fbm(vec2(P.x*2.4+t*.005,P.y*14.)+vec2(0.,P.x*2.5));
  float cm=smoothstep(.56,.80,ci)*smoothstep(.03,.10,uv.y)*(1.-smoothstep(.20,.38,uv.y));
  c=mix(c,vec3(.94,.95,1.),cm*.40);
  // low sunset streaks glowing gold near the sun (reuse the same brush field)
  float sd0=length((P-S)*vec2(.7,1.6));
  float lm=smoothstep(.58,.70,ci)*smoothstep(.30,.36,uv.y)*(1.-smoothstep(.40,.47,uv.y));
  c=mix(c,mix(vec3(.98,.80,.72),vec3(1.,.93,.70),exp(-sd0*4.)),lm*.45);
  // small horizontal cloud flecks
  vec2 g=vec2(P.x*8.+t*.010,P.y*30.);vec2 gi=floor(g),gf=fract(g)-.5;float hr=hs(gi);
  float fl=step(.86,hr)*smoothstep(.5,.15,length((gf-vec2((hs(gi+3.)-.5)*.5,0.))*vec2(1.,3.4)/(.35+.6*hs(gi+7.))));
  c=mix(c,vec3(.97,.97,1.),fl*.7*smoothstep(.05,.12,uv.y)*(1.-smoothstep(.20,.30,uv.y)));
  // cumulus with shared billow-edge noise (cauliflower sub-lobes)
  float e=(fbm3(P*44.+vec2(t*.03,0.))-.5)*.13;
  float span=asp+1.4,dr=t*.0035;
  vec4 cl=vec4(0.);
  cl=over(cl,cumulus(P,vec2(mod(.80+dr*.7,span)-.55,.075),.085,8.,S,e*.6,c,1.7,.55,.22)); // small far
  cl=over(cl,cumulus(P,vec2(mod(1.02+dr,span)-.55,.215),.16,4.,S,e,c,1.3,1.2,0.));   // right mass
  cl=over(cl,cumulus(P,vec2(mod(.50+dr,span)-.55,.30),.17,2.,S,e,c,1.25,1.5,0.));    // left mass
  // sun bloom + gentle god rays behind the clouds, slow shimmer
  vec2 dv=P-S;float d=length(dv);
  vec2 dn=dv/max(d,1e-4);                          // seamless angular coordinate
  float ry=vn(dn*4.+vec2(t*.05,0.))*.65+vn(dn*9.+vec2(3.,-t*.07))*.35;
  c+=vec3(1.,.88,.66)*smoothstep(.45,.85,ry)*exp(-d*2.2)*smoothstep(.02,.12,d)*.13;
  c=mix(c,cl.rgb,cl.a);
  // sun disc + bloom (bloom spills over cloud edges)
  c+=vec3(1.,.70,.35)*exp(-d*9.)*.22+vec3(1.,.88,.62)*exp(-d*30.)*.45;
  c=mix(c,vec3(1.,.99,.95),smoothstep(.026,.020,d));
  return vec4(c,1.);
}

/* 1.2 Ducks' scenery, rendered once: the far shore of the lake. Low hills soft and blue with distance, a long wooded shore with rounded crowns,
   lit on the sun's side (the right), a pale strip of shore at the water, and the whole shore mirrored, softened and darker, in the still water.
   variant 0. Straight colour + alpha. */
const float HZ=.705;
vec4 shore(vec2 uv,vec2 P){vec4 o=vec4(0.);
  float hz=HZ-.042-.02*sin(P.x*2.1+1.3)-.012*sin(P.x*5.3)+.012*smoothstep(.3,.9,P.x/asp);       // the hills behind, far off
  float hm=smoothstep(hz-px,hz+px,uv.y)*step(uv.y,HZ);
  vec3 hc=mix(vec3(.55,.68,.84),vec3(.62,.74,.88),smoothstep(hz,HZ,uv.y));
  o=over(o,vec4(hc,hm));
  float tt=HZ-.006-.018*canopy(P.x,46.,3.)-.008*canopy(P.x*1.7+2.,90.,7.)-.006*(.5+.5*sin(P.x*3.1));   // the wooded shore
  float tm=smoothstep(tt-px,tt+px,uv.y)*step(uv.y,HZ+.001);
  float h=clamp((uv.y-tt)/(HZ-tt+1e-4),0.,1.);
  float lit=.5+.5*sin(P.x*46.*6.283/6.+1.)*0.;
  float cr=fbm3(vec2(P.x*60.,uv.y*90.));
  vec3 tc=mix(vec3(.3,.48,.42),vec3(.22,.38,.38),h);
  tc=mix(tc,vec3(.42,.6,.48),smoothstep(.55,.8,cr)*(1.-h)*.6);       // crowns catching the sun
  tc=mix(tc,vec3(.6,.72,.84),.35);                                  // haze: it is far
  o=over(o,vec4(tc,tm));
  float sb=smoothstep(HZ-.0045,HZ-.003,uv.y)*step(uv.y,HZ+.0005);o=over(o,vec4(.86,.88,.8,sb*.9));   // a pale strip of shore
  if(uv.y>HZ){float d=uv.y-HZ;float my=HZ-d*1.;                        // the shore mirrored in the water, softened and darker
    float wob=.0018*sin(P.x*90.+uv.y*400.)*smoothstep(0.,.03,d);float ttr=HZ-.006-.018*canopy(P.x+wob,46.,3.)-.008*canopy((P.x+wob)*1.7+2.,90.,7.)-.006*(.5+.5*sin(P.x*3.1));
    float rm=smoothstep(ttr-px*3.,ttr+px*3.,my)*(1.-smoothstep(.0,.05,d));float hzr=HZ-.042-.02*sin(P.x*2.1+1.3)-.012*sin(P.x*5.3)+.012*smoothstep(.3,.9,P.x/asp);
    float hr=smoothstep(hzr-px*3.,hzr+px*3.,my)*(1.-smoothstep(.0,.07,d));
    o=over(o,vec4(mix(vec3(.5,.64,.8),vec3(.36,.5,.62),.5),hr*.35));
    o=over(o,vec4(vec3(.2,.34,.36),rm*.55*(.85+.15*sin(uv.y*900.))));}
  return o;}
vec4 scene(vec2 uv,vec2 P){if(uv.y<.6||uv.y>.8)return vec4(0.);return shore(uv,P);}

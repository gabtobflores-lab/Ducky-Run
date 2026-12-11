/* 1.2 Ducks' scenery, rendered once: the far shore of the lake. Low hills soft and blue with distance, a long wooded shore with rounded crowns,
   lit on the sun's side (the right), a pale strip of shore at the water, and the whole shore mirrored, softened and darker, in the still water.
   variant 0. Straight colour + alpha. */
const float HZ=.6;
float farH(float x){return HZ-.05-.022*sin(x*2.1+1.3)-.014*sin(x*4.7+.4)-.006*fbm3(vec2(x*6.,1.));}   // the far hills' skyline
float midH(float x){return HZ-.026-.016*sin(x*3.3+2.)-.01*sin(x*7.9)-.004*fbm3(vec2(x*14.,3.));}       // the nearer hills
vec4 crowns(vec2 P,float y,out float top){ /* the wooded shore: a row of rounded tree crowns, each a ball lit from the sun's side (the right), in spring greens,
                                              now and then a pale yellow-green or a white blossoming tree; smaller crowns behind fill the gaps */
  vec4 o=vec4(0.);top=1.;
  for(int row=0;row<2;row++){float fr=float(row);float sp=fr<.5?.016:.011,base=HZ-.004-fr*.004;
    float id0=floor(P.x/sp);
    for(int k=-1;k<=1;k++){float id=id0+float(k);float h1=hs(vec2(id,fr+1.)),h2=hs(vec2(id,fr+3.)),h3=hs(vec2(id,fr+5.));
      float r=sp*(.5+.6*h1)*(fr<.5?1.:.85);vec2 c=vec2((id+.5+(h2-.5)*.5)*sp,base-r*(.55+.5*h3)-fr*.004);
      vec2 q=(vec2(P.x,y)-c)/r;q.y*=1.08;float d=length(q);
      vec2 q2=q-vec2(-.42+.2*h2,-.55),q3=q-vec2(.4-.2*h3,-.48);float d2=length(q2)/.62,d3=length(q3)/.58;   // three leafy lobes: a crown, not a ball
      float dm=min(d,min(d2,d3));if(dm==d2){q=q2/.62;d=d2;}else if(dm==d3){q=q3/.58;d=d3;}
      float edge=dm-1.-.08*(vn(vec2(atan(q.y,q.x)*4.+id,id))-.5);   // a leafy, slightly broken outline
      if(edge<.02&&y<base+.001){float a=smoothstep(.02,-.02,edge);
        vec3 n=normalize(vec3(q,sqrt(max(0.,1.-min(d*d,1.)))));float lam=clamp(dot(n,normalize(vec3(.65,-.55,.55))),0.,1.);
        float leaf=vn(vec2(P.x,y)*900.)*.5+vn(vec2(P.x,y)*420.+3.)*.5;
        float ty=hs(vec2(id,fr+9.));vec3 dk=ty<.06?vec3(.7,.55,.6):ty<.28?vec3(.36,.5,.22):vec3(.15,.32,.24),lt=ty<.06?vec3(.99,.86,.9):ty<.28?vec3(.78,.86,.42):vec3(.42,.64,.36);   // now and then a pale pink blossoming tree, fresh yellow-green, deep green
        vec3 col=mix(dk,lt,smoothstep(.15,.85,lam+(leaf-.5)*.35));
        col=mix(col,vec3(.62,.74,.86),.22+fr*.12);   // the air between: it is a little way off
        o=over(o,vec4(col,a));top=min(top,c.y-r);}}}
  return o;}
vec4 land(vec2 uv,vec2 P,float y){vec4 o=vec4(0.);   // everything on the far side, at height y (used again, mirrored, for the reflection)
  float f=farH(P.x);if(y>f-px){vec3 c=mix(vec3(.6,.72,.88),vec3(.7,.8,.92),smoothstep(f,HZ,y));c+=vec3(.06,.05,.03)*smoothstep(.0,.02,farH(P.x-.01)-f);o=over(o,vec4(c,smoothstep(f-px,f+px,y)));}   // far hills, blue in the haze, a touch warmer where they face the sun
  float m=midH(P.x);if(y>m-px){float sl=(midH(P.x+.006)-midH(P.x-.006));vec3 c=mix(vec3(.42,.58,.6),vec3(.5,.66,.64),smoothstep(m,HZ,y));
    c=mix(c,vec3(.6,.74,.6),smoothstep(-.0005,.002,-sl)*.55*smoothstep(m+.02,m,y));   // their slopes toward the sun lit, fresh green
    o=over(o,vec4(c,smoothstep(m-px,m+px,y)));}
  float tp;vec4 cw=crowns(P,y,tp);o=over(o,cw);
  float bk=smoothstep(HZ-.0055,HZ-.0045,y)*step(y,HZ+.0005);o=over(o,vec4(mix(vec3(.46,.62,.34),vec3(.82,.84,.7),smoothstep(HZ-.003,HZ-.0005,y)),bk));   // a grassy bank, a pale edge at the water
  return o;}
vec4 shore(vec2 uv,vec2 P){
  if(uv.y<=HZ)return land(uv,P,uv.y);
  float d=uv.y-HZ;if(d>.075)return vec4(0.);   // the shore mirrored in the water: darker, a little blurred, broken by the ripples
  float wob=.0016*sin(P.x*40.+uv.y*300.)*smoothstep(0.,.02,d)+.0007*sin(P.x*110.-uv.y*520.);
  vec4 r=land(uv,vec2(P.x+wob,P.y),HZ-d*1.02-.0008);
  float fade=1.-smoothstep(.01,.075,d);
  return vec4(r.rgb*vec3(.72,.82,.88),r.a*fade*(.82-.25*smoothstep(.0,.06,d))*(.95+.05*sin(uv.y*900.+P.x*30.)));}
vec4 scene(vec2 uv,vec2 P){if(uv.y<.5||uv.y>.7)return vec4(0.);return shore(uv,P);}

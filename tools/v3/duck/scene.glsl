/* 1.2 Ducks' scenery, rendered once: the far shore of the lake, as a calm anime background paints it. A far range of mountains pale with distance,
   lit on the sun's side (the right) with a clean cel edge running down from each peak; rolling green hills in front, each lit as a rounded form; a
   long wooded shore of rounded crowns in three flat greens (a few tall poplars, now and then a pink blossoming tree), a little white cottage with a red
   roof among them, a grassy bank with a pale edge at the water; and the whole shore mirrored (by the overlay), softened and darker, in the still water.
   variant 0. Straight colour + alpha. */
const float HZ=.6;
vec4 crowns(vec2 P,float y,float row){ /* one row of the wooded shore: rounded crowns, each lit from the sun's side in three flat greens */
  vec4 o=vec4(0.);float fr=row;bool nr=fr>1.5;float sp=nr?.021:fr<.5?.0125:.016,base=nr?HZ-.0028:HZ-.0045-(1.-fr)*.0025;
  float id0=floor(P.x/sp);
  for(int k=-2;k<=2;k++){float id=id0+float(k);float h1=hs(vec2(id,fr+1.)),h2=hs(vec2(id,fr+3.)),h3=hs(vec2(id,fr+5.)),ty=hs(vec2(id,fr+9.));
    float tall=step(.93,hs(vec2(id,fr+13.)))*step(.5,fr);   // now and then a tall poplar
    float ex=(id+.5)*sp/asp,env=nr?max(1.-smoothstep(.06,.17,ex),smoothstep(.8,.93,ex)):1.;if(env<.15)continue;   // the nearer wood only on the two points of land, tallest at the edges
    float r=sp*(.55+.55*h1)*(fr<.5?.9:1.)*(nr?.55+.75*env:1.);vec2 c=vec2((id+.5+(h2-.5)*.6)*sp,base-r*(.5+.45*h3)-tall*r*.45);
    vec2 q=(vec2(P.x,y)-c)/r;q.y*=mix(1.06,.68,tall);float d=length(q);
    vec2 q2=q-vec2(-.45+.2*h2,-.5),q3=q-vec2(.42-.2*h3,-.45),q4=q-vec2(.05,-.85);float d2=length(q2)/.6,d3=length(q3)/.56,d4=length(q4)/.45;   // leafy lobes: a crown, not a ball
    float dm=min(min(d,d4),min(d2,d3));vec2 nq=q;if(dm==d2)nq=q2/.6;else if(dm==d3)nq=q3/.56;else if(dm==d4)nq=q4/.45;
    float edge=dm-1.-.07*(vn(vec2(atan(nq.y,nq.x)*4.+id,id))-.5);
    float trunk=step(abs(P.x-c.x),r*.07)*step(c.y,y)*step(y,base)*(1.-step(.2,h3));   // a trunk showing under a few of them
    if((edge<.03&&y<base+.001)||trunk>0.){float a=max(smoothstep(.03,-.03,edge)*step(y,base+.001),trunk);
      vec3 n=normalize(vec3(nq,sqrt(max(0.,1.-min(dot(nq,nq),1.)))));vec3 n0=normalize(vec3(q,sqrt(max(0.,1.-min(d*d,1.)))));
      float lam=clamp(dot(normalize(n+n0*.6),normalize(vec3(.7,-.6,.5))),0.,1.);
      vec3 dk,md,lt;
      if(ty<.05){dk=vec3(.83,.56,.67);md=vec3(.93,.7,.79);lt=vec3(.99,.86,.9);}                // a pink blossom
      else if(ty<.22){dk=vec3(.3,.53,.32);md=vec3(.45,.68,.38);lt=vec3(.66,.82,.48);}          // a fresher spring green
      else{dk=vec3(.2,.43,.33);md=vec3(.31,.58,.4);lt=vec3(.5,.72,.45);}                       // the wood's own greens
      if(nr){dk=vec3(.12,.34,.3);md=vec3(.22,.5,.38);lt=vec3(.46,.7,.4);}                       // the nearer wood deeper and richer, out of the haze
      vec3 col=lam>.62?lt:lam>.3?md:dk;
      col=mix(col,dk*.82,smoothstep(base-r*.5,base,y)*.8);                                   // in shade low down, under the canopy
      if(trunk>0.&&edge>-.02)col=vec3(.36,.28,.24);
      col=mix(col,vec3(.62,.76,.88),fr<.5?.3:nr?0.:.05);                                     // the back row blue with air
      if(nr&&lam>.62&&edge>-.09)col=mix(col,vec3(.78,.9,.55),.65);                              // the near crowns' sunlit rims, crisp
      o=over(o,vec4(col,a));}}
  return o;}
vec4 cottage(vec2 P,float y){ /* a little white cottage with a red roof, half among the trees */
  vec2 c=vec2(.2*asp,HZ-.0045);float x=P.x-c.x,w=.0085,hw=.0062,rh=.0068;vec4 o=vec4(0.);
  if(abs(x)<w&&y<c.y&&y>c.y-hw){vec3 col=x>w*.15?vec3(.97,.95,.89):vec3(.8,.8,.82);   // its walls, the sunny gable end lit
    if(abs(x-w*.55)<w*.14&&y>c.y-hw*.7&&y<c.y-hw*.3)col=vec3(.35,.45,.55);                  // a window
    if(abs(x+w*.4)<w*.16&&y>c.y-hw*.75)col=vec3(.5,.36,.28);                                  // the door
    o=vec4(col,1.);}
  float ry=c.y-hw-y;if(ry>-.0006&&ry<rh&&abs(x)<(w*1.18)*(1.-ry/rh)+.0004){vec3 col=x>-w*.1+ry*.6?vec3(.86,.38,.32):vec3(.66,.25,.24);   // the roof, lit on the sun's side
    o=vec4(ry<.0006?vec3(.5,.2,.2):col,1.);}
  if(abs(x-w*.5)<.0012&&ry>rh*.35&&ry<rh*1.05)o=vec4(.62,.42,.36,1.);                         // its chimney
  return o;}
vec4 land(vec2 uv,vec2 P,float y){vec4 o=vec4(0.);   // everything on the far side, at height y (used again, mirrored, for the reflection)
  for(int i=0;i<6;i++){float fi=float(i);float xi=(fi*.19+.05+.06*hs(vec2(fi,1.)))*2.6-.2,hi=.024+.028*hs(vec2(fi,2.)),wi=.16+.12*hs(vec2(fi,3.));   // the far range: peaks one behind another, each with a clean cel edge running down from its top
    float u=min(abs(P.x-xi)/wi,1.),pr=(exp(-u*u*3.2)-.04)/.96,top=HZ-.024-hi*pr-hi*.06*(vn(vec2(P.x*30.,fi))-.5)*pr;
    if(u<1.&&y>top-px){bool lit=P.x-xi>-(y-HZ+.024+hi)*.45+.004*(vn(vec2(y*160.,fi))-.5);vec3 c=lit?vec3(.72,.82,.94):vec3(.58,.7,.87);
      c=mix(c,vec3(.8,.89,.97),smoothstep(HZ-.05,HZ-.01,y)*.6+fi*.03);o=over(o,vec4(c,smoothstep(top-px,top+px,y)));}}
  for(int i=0;i<7;i++){float fi=float(i);float xi=fi*.17-.15+.08*hs(vec2(fi,11.)),wi=.13+.09*hs(vec2(fi,12.)),hi=.016+.016*hs(vec2(fi,13.));   // the green hills, each a rounded form lit from the right, the nearer over the farther
    float u=(P.x-xi)/wi;if(abs(u)<1.){float nz=sqrt(1.-u*u),top=HZ-.01-hi*nz;if(y>top-px){float v=(y-top)/(hi*nz+.001);
      float lam=u*.8+nz*.35-.45*v;vec3 c=lam>.2?vec3(.56,.75,.6):vec3(.41,.62,.58);c=mix(c,vec3(.7,.82,.88),.2+.06*mod(fi,2.));
      o=over(o,vec4(c,smoothstep(top-px,top+px,y)));}}}
  o=over(o,crowns(P,y,0.));o=over(o,crowns(P,y,1.));o=over(o,cottage(P,y));o=over(o,crowns(P,y,2.));   // the far wood in two rows, the cottage, and a nearer wood on the points of land either side
  float bk=smoothstep(HZ-.0055,HZ-.0045,y)*step(y,HZ+.0005);o=over(o,vec4(mix(vec3(.24,.47,.33),vec3(.95,.98,1.),smoothstep(HZ-.0022,HZ-.0008,y)),bk));   // a grassy bank, a pale edge at the water
  return o;}
vec4 shore(vec2 uv,vec2 P){   /* the land only: its mirror image in the lake is the overlay's (the shore flipped and cut into thin strips the water slides about) */
  return uv.y<=HZ?land(uv,P,uv.y):vec4(0.);}
vec4 scene(vec2 uv,vec2 P){if(uv.y<.5||uv.y>.7)return vec4(0.);return shore(uv,P);}

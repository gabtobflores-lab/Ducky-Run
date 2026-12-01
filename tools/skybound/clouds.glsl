// SEA OF CLOUDS + foreground wisps. Pure 2D painter's layering: every row is a silhouette of rounded
// domes (union of circle profiles along x), painted in flat tones: lit top band, lavender shadow body,
// luminous mist where the next row overlaps. No normals, no volumetrics. Rows composited front-to-back with early exit.

// union of rounded domes along x (x in cell units). returns heights at x and at x+sh (shifted copy for the light/shadow split)
vec2 cdome(float x,float sh,float seed,float tt){
  sh=clamp(sh,-.9,.9);float i=floor(x);vec2 h=vec2(0.);
  for(int k=-2;k<=2;k++){
    float c=i+float(k);
    float r1=hs(vec2(c,seed)),r2=hs(vec2(seed+3.1,c));
    float cx=c+.5+(r1-.5)*.6;
    float rad=(.62+.42*r2)*(1.+.09*sin(tt+r1*6.283));        // billows breathe gently
    float tall=.5+.7*r1*r1;                                   // each dome its own height
    vec2 u=(vec2(x,x+sh)-cx)/rad;
    h=max(h,rad*tall*sqrt(max(vec2(0.),1.-u*u)));
  }
  return h;
}

// one cloud row: straight colour + coverage
vec4 cloudRow(vec2 P,vec2 uv,float t,float z,float id,float n){
  float w=mix(.012,.26,pow(z,1.7));                           // billow cell width (perspective: far small)
  float sq=mix(.3,.8,z);                                      // far rows flatter
  float yb=CLOUDSEA+.008+(1.14-CLOUDSEA)*pow(z,1.75);         // row baseline
  yb+=(vn(vec2(P.x*4.+id*9.1+t*(.002+.028*z*z)*4.,id))-.5)*.5*(1.14-CLOUDSEA)*1.75*pow(z,.75)/10.; // rows undulate
  float hu=w*sq;                                              // dome unit height in uv
  if(uv.y<yb-hu*4.4)return vec4(0.);
  float spd=.002+.028*z*z;                                    // parallax drift (P units / s)
  float x=(P.x+t*spd)/w+id*17.3;
  float tt=t*.22+id;
  float lx=SUN.x-uv.x;                                        // light comes from the sun side
  float sh=-clamp(lx*1.2,-.45,.45);                           // shadow silhouette shifted away from the sun
  vec2 hb=cdome(x,sh,id*7.1,tt);
  vec2 hd=cdome(x*2.7+3.,sh*2.7,id*7.1+40.,tt*1.3)*mix(.22,.4,z); // smaller cauliflower billows riding the domes
  float env=vn(vec2(x*.21,id*3.7+t*.008));                    // groups: big mounds and low valleys along the row
  float amp=.4+mix(.7,2.1,smoothstep(.12,.4,z)*smoothstep(.9,.55,z))*env*env*env; // towering heads mid-distance, front stays low
  float fl=.1+.35*vn(vec2(x*.7,id*5.3));                      // valley floor undulates (no flat straight runs)
  if(z>.45)hd+=cdome(x*6.9+7.,sh*2.,id*7.1+60.,tt*1.7)*.12*smoothstep(.45,.8,z); // fine billows on near rows
  float H=(max(hb.x,fl)+hd.x*smoothstep(0.,.3,hb.x))*amp;
  float H2=(max(hb.y,fl)+hd.y*smoothstep(0.,.3,hb.y))*amp;
  float ytop=yb-H*hu+(n-.5)*hu*.05*z;                         // tiny painterly wobble on near edges
  float d=uv.y-ytop;                                          // depth below top edge (uv)
  float px=1.3/852.;
  float e=max(px*(1.+1.5*(1.-z)),hu*mix(.16,.012,z));                          // crisp-soft painted edge (softer when far/hazy)
  float cov=smoothstep(-e,e,d);
  if(cov<=0.)return vec4(0.);
  // light/shadow terminator: same silhouette shrunk, shifted, sitting a band lower; brush-wobbled
  float sx=exp(-abs(lx)*3.);                                  // sun proximity along x
  float band=hu*mix(.26,.2,z)*(.75+.6*sx);
  float ysh=yb-H2*hu+band+(n-.5)*hu*.1;
  float lit=smoothstep(hu*.014+px,-hu*.014-px,uv.y-ysh);
  float lg=clamp((uv.y-ytop)/max(ysh-ytop,1e-4),0.,1.);       // position within the lit band
  // lower billows inside the body: second silhouette with its own dimmer lit rim
  vec2 hs2=cdome(x*1.35+.5,sh*1.35,id*7.1+80.,tt*.8);
  float ysub=yb+hu*.5-max(hs2.x,.08)*hu*.8*amp;
  float dsub=uv.y-ysub;
  float sube=smoothstep(-e,e,dsub);
  float sub=sube*smoothstep(hu*.24,hu*.2,dsub+(n-.5)*hu*.2);
  // colours
  float haze=pow(1.-z,1.5);
  vec3 hazeC=mix(vec3(.82,.84,.93),vec3(1.,.9,.8),sx*.65);
  vec3 litC=mix(vec3(.99,.98,.95),vec3(1.,.89,.72),sx*.65);
  vec3 shC=mix(vec3(.5,.53,.77),vec3(.64,.58,.76),sx*.45);
  shC*=.96+.08*n;                                             // faint brush variation in shadow
  vec3 midC=mix(shC,litC,.38)+vec3(.03,0.,.02);
  vec3 mistC=mix(vec3(.86,.82,.92),vec3(1.,.86,.74),sx);
  float deep=smoothstep(ysh,ysh+hu*1.5,uv.y);
  vec3 c=mix(shC,mistC,deep*.8);                              // shadow body glowing into luminous mist below
  c=mix(c,shC*.9,sube*(1.-sub)*(1.-deep)*.5);                 // shade tucked under an inner billow
  c=mix(c,midC,sub);                                          // inner billow rims catch reflected light
  c=mix(c,litC*mix(vec3(1.),vec3(.95,.91,.93),lg*lg),lit);   // lit band warms/cools slightly toward the terminator
  float rim=exp(-max(d,0.)/(hu*.05+px))*(.2+.8*sx);           // silver lining on the very top edge
  c+=vec3(1.,.86,.62)*rim*.25*z;
  c=mix(c,hazeC,haze*.9);                                     // atmospheric perspective
  return vec4(c,cov*mix(.6,1.,smoothstep(0.,.3,z)));
}

vec4 wisp(vec2 uv,float asp,float t,vec2 cen,vec2 sz,float sd){
  vec2 q=(uv-cen)/sz;
  float m=1.-dot(q,q);
  if(m<=0.)return vec4(0.);
  float n=fbm(vec2(uv.x*asp*2.6-t*.025+sd,uv.y*19.+sd)+vec2(0.,t*.01));
  float a=smoothstep(.45,.85,n*.8+m*.5)*sqrt(m);
  vec3 c=mix(vec3(1.,.97,.9),vec3(.68,.68,.86),smoothstep(-.3,.9,q.y));
  return vec4(c,a*.85);
}

vec4 cloudsL(vec2 uv,float asp,float t){
  if(uv.y<CLOUDSEA-.13)return vec4(0.);
  vec2 P=vec2(uv.x*asp,uv.y);
  float n=fbm3(vec2(P.x*24.+t*.01,uv.y*60.));                // shared brush-texture noise
  vec3 col=vec3(0.);float T=1.;
  const int N=11;
  for(int i=N-1;i>=0;i--){                                    // front-to-back
    float z=float(i)/float(N-1);
    vec4 r=cloudRow(P,uv,t,z,float(i),n);
    col+=T*r.a*r.rgb;T*=1.-r.a;
    if(T<.004)break;
  }
  // thin haze lying on the far edge of the sea
  float hz=pow(smoothstep(CLOUDSEA-.06,CLOUDSEA+.012,uv.y),2.)*.3;
  vec3 hzC=mix(vec3(.84,.86,.94),vec3(1.,.9,.8),exp(-abs(SUN.x-uv.x)*3.));
  col+=T*hz*hzC;T*=1.-hz;
  vec4 o=vec4(col/max(1.-T,1e-4),1.-T);
  // soft wisps drifting in front at the edges
  float wx=sin(t*.045)*.05;
  o=over(o,wisp(uv,asp,t,vec2(.03+wx,.655),vec2(.34,.04),3.));
  o=over(o,wisp(uv,asp,t,vec2(1.-wx,.83),vec2(.36,.045),11.));
  return o;
}

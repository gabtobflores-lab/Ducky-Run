// SEA OF CLOUDS + foreground wisps. Pure 2D painter's layering, anime-film style.
// The sea is a stack of depth layers. Each layer is a chain of big cumulus MASSES of varied size (some low, some heaped,
// towering heads near the screen edges); each mass is built from three tiers of round cauliflower lobes, back tier on top,
// lower tiers overlapping in front. Every tier is painted with flat tones: a warm sunlit cap whose thickness comes from the
// same silhouette shifted toward the sun (2D terminator trick), a blue-lavender shadow body deepening into shadow pockets
// where the next tier overlaps, and a glowing rim where light bleeds through the thin top edge.
// No normals, no volumetrics. Layers composited front-to-back with early exit.

float cl2(float x){return x*x;}
float ch(float c,float sd){float p=fract((c+sd*57.13)*.1031+.37);p*=p+33.33;p*=p+p;return fract(p);} // cheap hash (no sin) for the lobe loops
// union of round lobes along X (P units), lobe radius ~r; returns height above the lobe baseline (uv units)
float cLobes(float X,float r,float sd,float tt){
  float cw=r*1.25,x=X/cw,i=floor(x),h=0.;
  for(int k=-1;k<=1;k++){
    float c=i+float(k),a=ch(c,sd),b=ch(c+.5,sd+5.3);
    float cx=(c+.5+(a-.5)*.5)*cw;
    float rr=r*(.68+.52*b)*(1.+.07*sin(tt+a*6.283));          // lobes breathe slowly
    float u=(X-cx)/rr;
    h=max(h,rr*sqrt(max(0.,1.-u*u)));
  }
  return h;
}
// mass envelope: big heaped mounds along X; drift = offset from layer X back to screen P.x
float cMass(float X,float s,float sq,float sd,float zt,float asp,float drift){
  float cw=s*1.7,x=X/cw,i=floor(x),h=0.;
  for(int k=-1;k<=1;k++){
    float c=i+float(k),a=ch(c,sd+.7),b=ch(c+.5,sd+2.9),d=ch(c+.25,sd+8.1);
    float cx=(c+.5+(a-.5)*.4)*cw;
    float hw=s*(.72+.6*b);
    float ht=hw*sq*mix(.1,1.9,pow(d,2.4))*mix(1.,.5,smoothstep(.5,.85,s/.33)); // heaped masses beside low ones and gaps; near ones kept low for play
    float ux=(cx-drift)/asp;                                   // where this mass sits on screen
    ht=min(ht,hw*sq*mix(1.9,.85,smoothstep(.2,.55,s/.33)));    // middle/near masses never get cliff-steep flanks
    ht*=1.-.45*smoothstep(.3,.08,abs(ux-.5))*smoothstep(.15,.45,s/.33); // middle/near heaps stay lower in the play lane
    float u=(X-cx)/hw;
    h=max(h,ht*pow(max(0.,1.-u*u),1.05));                      // rounded mound, no vertical cliff at its edges
  }
  return h;
}

// one depth layer: straight colour + coverage
vec4 cLayer(vec2 P,vec2 uv,float t,float z,float id,float n,float asp){
  float s=mix(.016,.33,pow(z,1.45));                          // mass half-width (perspective: far small)
  float sq=mix(.52,.95,z);                                    // far masses seen edge-on: flatter
  float yb=CLOUDSEA+.01+(1.2-CLOUDSEA)*pow(z,1.6);            // where this layer's masses sit
  float zt=0.;
  float maxH=s*sq*2.6+s*.7*sq;
  if(uv.y<yb-maxH)return vec4(0.);
  float spd=.0025+.03*z*z;                                    // parallax drift
  float drift=t*spd+id*3.7;
  float X=P.x+drift;
  float tt=t*.2+id*1.7;
  float sx=exp(-abs(SUN.x-uv.x)*2.6);                         // sun proximity along x
  float dl=clamp((SUN.x-uv.x)*5.,-1.,1.)*s*.3;                                         // silhouette shift toward the sun
  float sd=id*13.7;
  float E=cMass(X,s,sq,sd,zt,asp,drift),Es=cMass(X+dl,s,sq,sd,zt,asp,drift);
  float fz=mix(1.,.72,smoothstep(.5,1.,z));                  // near layers: finer lobes (more cauliflower, less blob)
  float r0=s*.22*fz,r1=s*.3*fz,r2=s*.36*fz;
  float vg=.3+.7*smoothstep(0.,s*.3*sq,E);                    // valleys between masses stay low: shadow pockets show through
  float top0=E+(cLobes(X,r0,sd+1.,tt)+.7*cLobes(X,r0*.45,sd+61.,tt*1.3))*sq*vg,
        top0s=Es+(cLobes(X+dl,r0,sd+1.,tt)+.7*cLobes(X+dl,r0*.45,sd+61.,tt*1.3))*sq*vg;
  float top1=E*.62+cLobes(X+r1*.6,r1,sd+21.,tt*1.1)*sq-s*.06*sq,
        top1s=Es*.62+cLobes(X+dl+r1*.6,r1,sd+21.,tt*1.1)*sq-s*.06*sq;
  float top2=E*.26+cLobes(X+r2*.3,r2,sd+41.,tt*.9)*sq-s*.17*sq, top2s=Es*.26+cLobes(X+dl+r2*.3,r2,sd+41.,tt*.9)*sq-s*.17*sq;
  float wob=(n-.5)*s*.02*z;                                   // painterly wobble on near edges
  float y=uv.y;
  float px=1.2/852.;
  float e=max(px*(1.+1.2*(1.-z)),s*mix(.03,.005,z));
  float d0=y-(yb-top0)-wob,d1=y-(yb-top1)-wob,d2=y-(yb-top2)-wob;
  float c0=smoothstep(-e,e,d0),c1=smoothstep(-e,e,d1),c2=smoothstep(-e,e,d2);
  float cov=max(c0,max(c1,c2));
  if(cov<=0.)return vec4(0.);
  // palette: white-cream highlight -> peach transition -> lavender shadow -> deep violet pockets
  float sw=.25+.75*sx;                                        // warmth of the light: golden toward the sun
  vec3 litC=mix(vec3(1.,.98,.95),vec3(1.,.9,.72),sw*.75);
  vec3 peachC=mix(vec3(.96,.83,.86),vec3(1.,.76,.58),sw*.8);
  vec3 shC=mix(vec3(.52,.55,.82),vec3(.66,.58,.8),sx*.45)*(.97+.06*n);
  vec3 deepC=mix(vec3(.33,.35,.64),vec3(.45,.37,.62),sx*.4);
  vec3 rimC=mix(vec3(1.,.95,.86),vec3(1.,.84,.52),sw);
  vec3 col=vec3(0.);
  float topss[3];float ds[3];float rs[3];float cs[3];
  topss[0]=top0s;topss[1]=top1s;topss[2]=top2s;
  ds[0]=d0;ds[1]=d1;ds[2]=d2;rs[0]=r0;rs[1]=r1;rs[2]=r2;cs[0]=c0;cs[1]=c1;cs[2]=c2;
  for(int k=0;k<3;k++){
    float fk=float(k);
    float r=rs[k]*sq,d=ds[k];
    float band=r*(.38+.4*sx)*(1.-.25*fk);
    float yter=yb-topss[k]+band+(n-.5)*r*.12;                // terminator: shifted silhouette, a band lower
    float lit=smoothstep(px*1.2+r*.02,-px*1.2-r*.02,y-yter);
    float lg=clamp(d/max(band+(yb-topss[k])-(y-d),1e-4),0.,1.); // 0 at the top edge .. 1 at the terminator
    float pocket=smoothstep(0.,r*1.3,y-yter);
    vec3 sc=mix(shC,deepC,pocket*(.9-.2*fk));
    // the crown is in full sun; lower tiers sit in the shade of the mass above and only catch softer light
    float sun=k==0?1.:k==1?.62:.42;
    vec3 lc=mix(litC,peachC,smoothstep(.7,.95,lg));
    lc=mix(mix(shC,peachC,.5),lc,sun);
    vec3 c=mix(sc,lc,lit);
    float rim=exp(-max(d,0.)/(r*.05+px*1.2))*(.3+.7*sx)*sun;  // light bleeding through the thin top edge
    c=mix(c,rimC,clamp(rim*.55,0.,1.));
    col=k==0?c:mix(col,c,cs[k]);
  }
  // atmospheric perspective
  vec3 hazeC=mix(vec3(.83,.85,.94),vec3(1.,.91,.81),sx*.65);
  col=mix(col,hazeC,pow(1.-z,1.35)*.9);
  // keep the play area calm where the balls run (soft lift of the shadows, less contrast)
  float lane=exp(-cl2((uv.y-.79)/.075))*smoothstep(.18,.32,uv.x)*smoothstep(.82,.68,uv.x);
  col=mix(col,vec3(.87,.86,.93),lane*.2);
  return vec4(col,cov*mix(.62,1.,smoothstep(0.,.25,z)));
}


// TOWERING CUMULUS by the islands: a 2D cluster of round lobes (circle union). Lit side found by testing the same shape
// shifted toward the sun (2D terminator trick); inner pockets deepen with distance from the lit edge.
float tCl(vec2 q,float W,float Ht,float sd,float tt){
  float d=1e3;
  for(int j=0;j<8;j++){
    float f=float(j)/7.,h1=hs(vec2(float(j),sd)),h2=hs(vec2(sd,float(j)+.5));
    vec2 c=vec2(W*(h1-.5)*1.2*(1.-f*.5),-Ht*f*.8);
    float r=W*(.6-.34*f)*(.8+.35*h2)*(1.+.05*sin(tt+h1*6.283));
    d=min(d,length(q-c)-r);
  }
  for(int j=0;j<7;j++){                                       // cauliflower crown lobes
    float f=float(j)/6.,h1=hs(vec2(float(j)+20.,sd)),h2=hs(vec2(sd+4.,float(j)));
    vec2 c=vec2(W*(h1-.5)*1.3*(1.-f*.45),-Ht*(.3+.62*f));
    float r=W*(.24-.08*f)*(.7+.6*h2)*(1.+.06*sin(tt*1.4+h2*6.283));
    d=min(d,length(q-c)-r);
  }
  return d;
}
vec4 tower(vec2 P,float t,vec2 base,float W,float Ht,float sd,float n,float asp){
  vec2 q=P-base;
  if(abs(q.x)>W*1.4||q.y<-Ht-W*.4||q.y>W*.8)return vec4(0.);
  vec2 L=normalize(vec2(SUN.x*asp,SUN.y)-vec2(base.x,base.y-Ht*.6));     // toward the sun
  float tt=t*.15+sd;
  float d=tCl(q,W,Ht,sd,tt);
  float px=1.2/852.,e=px*1.3;
  float cov=smoothstep(e,-e,d+(n-.5)*W*.015);
  if(cov<=0.)return vec4(0.);
  float ds=tCl(q+L*W*.42,W,Ht,sd,tt);
  float lit=smoothstep(-px*1.5,px*1.5,ds+(n-.5)*W*.02);
  float pocket=smoothstep(0.,W*.35,-ds);
  float hgt=clamp(-q.y/Ht,0.,1.);
  vec3 litC=vec3(1.,.95,.86),peachC=vec3(1.,.81,.7);
  vec3 shC=vec3(.56,.57,.82)*(.97+.06*n),deepC=vec3(.38,.38,.66);
  vec3 lc=mix(peachC,litC,smoothstep(0.,W*.06,ds));
  vec3 c=mix(mix(shC,deepC,pocket*(.6+.3*(1.-hgt))),lc,lit);
  float rim=exp(d/(W*.03+px))*(.4+.6*lit);
  c=mix(c,vec3(1.,.9,.72),clamp(rim*.5,0.,1.));
  c=mix(c,mix(vec3(.84,.86,.95),vec3(.98,.9,.84),hgt*.5),.12+.38*smoothstep(.5,0.,hgt)); // aerial haze, base sinks into mist
  return vec4(c,cov*smoothstep(W*.8,0.,q.y));
}

vec4 wisp(vec2 uv,float asp,float t,vec2 cen,vec2 sz,float sd){
  vec2 q=(uv-cen)/sz;
  float m=1.-dot(q,q);
  if(m<=0.)return vec4(0.);
  float n=fbm(vec2(uv.x*asp*2.6-t*.025+sd,uv.y*19.+sd)+vec2(0.,t*.01));
  float a=smoothstep(.45,.85,n*.8+m*.5)*sqrt(m);
  vec3 c=mix(vec3(1.,.96,.88),vec3(.7,.7,.88),smoothstep(-.3,.9,q.y));
  return vec4(c,a*.8);
}

vec4 cloudsL(vec2 uv,float asp,float t){
  if(uv.y<CLOUDSEA-.2)return vec4(0.);
  vec2 P=vec2(uv.x*asp,uv.y);
  float n=fbm3(vec2(P.x*24.+t*.01,uv.y*60.));                // shared brush-texture noise
  vec3 col=vec3(0.);float T=1.;
  const int N=9;
  for(int i=N-1;i>=0;i--){                                    // front-to-back
    if(i==2&&(uv.x<.32||uv.x>.72)){                           // towers stand between the middle and far layers
      vec4 tw=tower(P,t,vec2(.045*asp,.79),.08,.27,3.,n,asp);
      tw=over(tower(P,t,vec2(.985*asp,.8),.068,.2,7.,n,asp),tw);
      col+=T*tw.a*tw.rgb;T*=1.-tw.a;
    }
    float z=float(i)/float(N-1);
    vec4 r=cLayer(P,uv,t,z,float(i),n,asp);
    col+=T*r.a*r.rgb;T*=1.-r.a;
    if(T<.004)break;
  }
  // thin haze lying on the far edge of the sea
  float hz=pow(smoothstep(CLOUDSEA-.07,CLOUDSEA+.015,uv.y),2.)*.32;
  vec3 hzC=mix(vec3(.84,.86,.94),vec3(1.,.9,.8),exp(-abs(SUN.x-uv.x)*3.));
  col+=T*hz*hzC;T*=1.-hz;
  vec4 o=vec4(col/max(1.-T,1e-4),1.-T);
  // soft wisps drifting in front at the edges
  float wx=sin(t*.045)*.05;
  o=over(o,wisp(uv,asp,t,vec2(.03+wx,.655),vec2(.34,.04),3.));
  o=over(o,wisp(uv,asp,t,vec2(1.-wx,.85),vec2(.36,.045),11.));
  return o;
}

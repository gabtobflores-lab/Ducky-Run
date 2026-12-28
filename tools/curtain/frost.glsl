/* ice grows over the window in ferns, then lets go of it again from the middle. A: x when it has covered the pane, y when it begins to clear; C0 its light, C1 its shade */
vec2 ice(vec2 v){return vec2(texture2D(ta,vec2(v.x*.66667,v.y)).x,texture2D(ta,vec2(.66667+v.x*.33333,v.y*.5)).x);}
void main(){vec2 p=uvO(),v=vec2(p.x/asp(),p.y);float z=max(1.,asp()/.5);v=(v-.5)*vec2(asp()/.5/z,1./z)*.985+.5;vec2 i=ice(v);float px=1.5/1024.;
  float hx=ice(v+vec2(px*2.,0.)).x-ice(v-vec2(px*2.,0.)).x,hy=ice(v+vec2(0.,px)).x-ice(v-vec2(0.,px)).x;
  float g=q/A.x,grow=S(0.,1.,g),k=i.y*.86+.05,on=S(k,k+.05,g*1.02),tip=on*(1.-S(k+.05,k+.22,g*1.02));
  float m=sat((q-A.y)/(1.-A.y)),r=length((p-vec2(asp()*.5,.46))*vec2(1.25,.72)),w=m*1.75-r*.95-.05; /* what has let go: first the film, then the barbs, last the stems */
  float film=on*(1.-S(-.16,.02,w)),rib=on*S(.06,.4,i.x)*(1.-S(.0+i.x*.34,.10+i.x*.42,w));
  vec3 n=normalize(vec3(-hx,-hy,.55));float li=sat(dot(n,normalize(vec3(-.45,-.7,.6)))),sp=pow(sat(dot(n,normalize(vec3(-.25,-.5,.9)))),18.);
  vec3 bh=room(p+n.xy*.02);float lg=.80+.26*exp(-length((p-vec2(asp()*.62,.30))*vec2(1.2,.8))*1.7)-.02*p.y;vec3 dp_=C1.rgb*lg*(.90+.20*vn(p*3.+sd));vec3 c=mix(dp_*.92,C0.rgb*min(lg*1.10,1.),sat(.02+.98*li*li+.48*i.x))+sp*.25;c=mix(c,C0.rgb*lg,tip*.30);
  float gl=pow(hs(floor(v*vec2(300.,600.))+sd),60.)*S(.3,.6,i.x)*(.5+.5*sin(T*9.+hs(floor(v*300.))*40.));c+=gl*2.;
  float sw=S(A.x-.03,A.y+.02,q);vec4 under=pm(mix(room(p),bh,on*(1.-S(-.16,.30,w))),mix(1.-sw,sw,d));
  vec4 fi=pm(mix(dp_,C0.rgb*lg,.22+.25*i.x),film*mix(.62,.985,S(.6,1.,g))),ri=pm(c,rib*.96);
  put(ov(ri,ov(fi,under)));}

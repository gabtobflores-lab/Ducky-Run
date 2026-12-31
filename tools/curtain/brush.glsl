/* somebody paints the new picture over the room, in a few broad strokes of a wet brush. A: x how many strokes, y how slanted; C0 the paint still wet at the brush, C1 its darker edge */
void main(){vec2 p=uvO();float a=asp(),nS=A.x,al=0.,wet=0.,rd=0.,top=0.;vec2 u=vec2((p.x-a*.5)*.985+(p.y-.5)*A.y,p.y-(p.x-a*.5)*A.y);
  for(int k=0;k<7;k++){float n=float(k);if(n>=nS)break;float dir=mod(n,2.)<.5?1.:-1.,cy=(n+.5)/nS*1.16-.08,st=n/nS*.70,du=.30;
    float t=(q-st)/du;if(t<=0.)continue;float x=u.x*dir,w=.68/nS*1.22,arc=.030*sin((u.x/a+.5)*3.1+n*1.7),y=(u.y-cy-arc)/w; /* -1..1 across the brush */
    float hd=mix(-a*.5-.22,a*.5+.30,1.-pow(1.-min(t,1.),1.7))-.10*y*y-.02*sin(y*7.+n);float s=hd-x;
    float br=vn(vec2(y*46.+n*19.,x*1.5+n*3.))*.6+vn(vec2(y*120.+n*7.,x*3.+n))*.4;float dry=S(.55,1.15,x/a+.62+(n>4.?.0:0.))*.55; /* the brush runs dry toward the end of its stroke */
    float edge=1.-S(.80,1.02,abs(y)+(br-.5)*.36);float tipf=S(0.,.05+.10*br,s);float ink=edge*tipf*S(dry-.25,dry+.05,br+.26);ink=max(ink,edge*S(.35,.7,s)*1.);
    ink*=step(0.,s);float ww=ink*exp(-s*7.)*(.75+.5*br);al=max(al,ink);wet=mix(wet,ww,ink);rd=mix(rd,(br-.5)*exp(-s*3.),ink);top=max(top,edge*exp(-abs(s)*55.)*(1.-S(.95,1.05,t)));}
  float fin=S(.74,.96,q);al=max(al,fin);vec3 r=room(p);vec4 k=pm(r,mix(1.-al,al,d));
  vec3 pc=mix(C1.rgb,C0.rgb,sat(.5+rd*1.5));k=ov(pm(pc,sat(wet*.86)*(1.-fin)),k);k=ov(pm(C1.rgb*.8,top*.22),k);put(k);}

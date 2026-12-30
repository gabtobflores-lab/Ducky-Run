/* the black hole takes the room: all of it is drawn into one point, turning as it goes, pulled into threads and glowing with the fall. A: xy where it stands (x from the middle), z how big its shadow is; C0 white, C1 gold, C2 ember */
float vp(vec2 p,float n){vec2 i=floor(p),f=p-i;f=f*f*(3.-2.*f);float y=(i.y+f.y+.5)/256.;return mix(texture2D(nz,vec2((mod(i.x,n)+.5)/256.,y)).x,texture2D(nz,vec2((mod(i.x+1.,n)+.5)/256.,y)).x,f.x);} /* noise that closes round the circle */
void main(){vec2 p=uvO();float a=asp(),x=d<.5?q:1.-q;vec2 o=vec2(a*.5+A.x,A.y),e=p-o;float r=length(e),an=atan(e.y,e.x);
  float Rm=length(vec2(a*.5+abs(A.x),max(A.y,1.-A.y)))*1.10,f=x*x*(1.7-.7*x),k=f*Rm*Rm*1.02;
  float r0=sqrt(r*r+k),tw=(f*2.3+pow(f,3.)*4.)/(.32+r*2.2);float a0=an-tw,pull=S(0.,.7,f)/(1.+r*3.);
  float t0=a0/6.28318+9.;float n2=vp(vec2(t0*139.,r0*2.6+sd),139.),n3=vp(vec2(t0*241.,r0*4.),241.),th=vp(vec2(t0*43.,r0*1.6-pull*2.+sd),43.)*.55+n2*.30+n3*.15; /* threads along the fall */
  float fi=1.-S(.16,.52,f),fr=n3*.45+vp(vec2(t0*512.,r0*3.+sd),512.)*.55,wd=.46*S(.0,.20,f)*fi; /* where the room lets go it thins out into fine streaks of light: no edge to be seen */
  vec2 s=o+vec2(cos(a0),sin(a0))*r0;vec3 c=room(s);float ed=Rm*(1.-.52*(mix(.5,th,1.-fi*.75)-.18)*S(.05,.75,f))-r0; /* over 0: still room */
  float ln=sat(ed/max(wd,.001)),al=S(-.004-.10*S(.3,1.,f),.012+.05*f,ed);al=mix(al,S(0.,1.,ln*(1.+(fr-.5)*2.4*(1.-ln))),S(.0,.10,wd))*(1.-S(.90,1.,x));float heat=S(.10,.95,f)*.9+S(.30,.0,ed)*S(.02,.3,f)*.55+(1.-ln)*.62*S(.02,.16,wd)+pull*.45*S(.05,.4,f);
  float cr=.5+.5*sin(a0*9.+r0*30.);c*=mix(1.,.72+.5*th,S(0.,.4,f));vec3 fire=mix(C1.rgb,C2.rgb,S(.35,.75,1.-th));fire=mix(fire,C0.rgb,S(.55,.95,th)*.9);
  c=mix(c,c*vec3(1.05,.86,.66),sat(heat*.9));c=mix(c,fire*(.75+.7*th),S(.45,1.15,heat));c=mix(c,mix(vec3(1.,.92,.82),vec3(1.12,.55,.27),S(.0,.80,1.-ln))*(.84+.40*fr),S(.0,.10,wd)*S(.05,.70,1.-ln)*.88);
  float sz=A.z*S(.02,.55,x),hol=(1.-S(sz*.98,sz*1.03+.002,r))*step(.004,x);float rim=exp(-abs(r-sz*1.06)/(.0035+.02*sz))*S(.03,.2,x)*(1.-S(.93,1.,x));
  vec4 o4=pm(c,al*(1.-hol));o4=ov(o4,pm(vec3(0.),hol*(1.-S(.80,1.,x))*step(.001,x)));o4=ov(pm(mix(C1.rgb,C0.rgb,.6),sat(rim)),o4);
  float wg=exp(-max(r-sz,0.)*mix(20.,9.,f))*S(.05,.4,x)*(1.-S(.80,1.,x))*.55;o4=ov(pm(C1.rgb,sat(wg)*al*(1.-hol)),o4);put(o4);}

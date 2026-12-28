/* the light itself takes the room: a sun comes up too bright to look at, for a blink there is nothing but light, then your eyes get used to it. A: xy where the sun stands (in heights, x from the middle), z when it is brightest, w how wide the light spreads; C0 the heart, C1 the glow, C2 the far edge */
void main(){vec2 p=uvO(),s=vec2(asp()*.5+A.x,A.y),e=p-s;float r=length(e),an=atan(e.y,e.x);
  float up=S(0.,1.,q/A.z),dn=sat((q-A.z)/(1.-A.z));
  float st=vn(vec2(cos(an)*3.+sd,sin(an)*3.+r*.6-T*.5))*.6+vn(vec2(cos(an)*8.-sd,sin(an)*8.+r*1.4-T*.8))*.4; /* streamers, soft, no two alike */
  vec3 white=mix(C1.rgb,C0.rgb,sat(.25+.9*exp(-r*1.5)));
  if(q<A.z){float re=.015+pow(up,1.7)*A.w,x=r/re*(1.10-.22*st);float g=exp(-pow(x,1.5)*1.5),g2=exp(-x*.95)*up;float cv=sat(g*1.5*S(0.,.25,up)+g2*1.25+S(.80,1.,up)*1.2);
    vec3 c=mix(C2.rgb,mix(C1.rgb,white,sat(cv*1.4-.4)),sat(cv*1.6));vec3 rm=d<.5?room(p):vec3(0.);if(d<.5){rm*=1.-.10*up;put(pm(mix(rm,c,cv),1.));}else put(pm(c,cv));}
  else{float w=mix(1.45,.0,pow(dn,.55)),x=r/max(w*(.88+.26*st),.001);float a=sat(1.5*exp(-pow(x,1.35)*1.5)*S(0.,.10,w)+(1.-S(0.,.12,dn))*1.);a=mix(a,1.,1.-S(.0,.05,dn));a*=1.-S(.86,1.,dn);
    vec3 c=mix(C2.rgb,mix(C1.rgb,white,sat(a*1.7-.7)),sat(a*1.5));vec4 lt=pm(c,a);put(d<.5?lt:ov(lt,pm(room(p),1.)));}}

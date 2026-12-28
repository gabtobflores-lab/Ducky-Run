/* we go up: the light of the room turns to sky, the sky deepens to indigo and to black, stars come out; then the first sunlight runs along the real edge of the Earth and the whole view comes up behind it. Leaving, we sink back into the blue and out into the day. A: the edge's highest and brightest place (x over the width, y), how much it curves */
vec3 air(float s,vec3 rm){vec3 c=mix(rm,vec3(.66,.84,.985),S(.0,.26,s));c=mix(c,vec3(.20,.47,.88),S(.18,.46,s));c=mix(c,vec3(.035,.105,.34),S(.40,.68,s));return mix(c,vec3(.004,.007,.018),S(.60,.95,s));}
void main(){vec2 p=uvO();float a=asp(),y=p.y;vec3 rm=room(p);float n=fb3(vec2(p.x*2.2+sd,y*1.4+T*.2));
  if(d<.5){float f=sat(q/.50),s=mix(f,f*f*(3.-2.*f),.5)*1.50-y*.46-(n-.5)*.07;vec3 c=air(s,rm);
    float wi=fbm(vec2(p.x*3.1+sd,y*1.7-q*5.2)),wk=S(.50,.86,wi)*S(.04,.20,s)*(1.-S(.34,.62,s));c=mix(c,vec3(1.),wk*.50); /* the last clouds, falling away below */
    vec2 g=p*34.,gi=floor(g),gf=fract(g)-.5-(h2(gi)-.5)*.7;float h=hs(gi+5.);c+=vec3(.92,.95,1.)*step(.74,h)*exp(-dot(gf,gf)*mix(900.,300.,hs(gi+8.)))*S(.86,1.12,s)*S(.66,.5,y);
    float x=p.x-A.x*a,yl=A.y+A.z*x*x,dy=abs(y-yl),t=sat((q-.40)/.60),al_=S(0.,.30,t*2.6-abs(x)*1.8/max(a,.4)*.9),m1=al_*exp(-pow(dy/(.007+.16*t*t+.02*t),2.))*S(0.,.08,t),m2=S(0.,.62,t*2.45-dy*1.35-abs(x)*.25-.62);
    put(pm(c,1.-sat(m1+m2)));}
  else{float s=1.12-q*1.66+(1.-y)*.50+(n-.5)*.07;vec3 c=air(max(s,0.),rm);c=mix(c,vec3(1.),S(.52,.86,fbm(vec2(p.x*3.1+sd,y*1.7+q*4.)))*S(.04,.20,s)*(1.-S(.34,.62,s))*.45);put(pm(c,1.-S(.62,1.10,s)));}}

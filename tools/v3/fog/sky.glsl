/* 2.0 Fog: a mountain forest swallowed by drifting fog, looked down on from the slope across the valley. Four distances of trees (trees.webp: x from the middle, y from the top, both in screen heights), and between them the
   fog itself, alive: it pours over the far crowns, pools in the valley, tears open and closes again. What is near is dark and sharp, what is far is only a breath of itself */
uniform vec2 sp,ev;uniform float bk,ak;uniform sampler2D art;
#define S(a,b,x) smoothstep(a,b,x)
/* its noise is turned at every scale: no straight edge can show in it */
float f4(vec2 p){p=mat2(.866,.5,-.5,.866)*p;float s=0.,a=.5;for(int i=0;i<4;i++){s+=a*vn(p);p=mat2(1.616,1.212,-1.212,1.616)*p+vec2(3.1,1.7);a*=.5;}return s*1.0667;}
float f3(vec2 p){p=mat2(.906,-.423,.423,.906)*p;float s=0.,a=.5;for(int i=0;i<3;i++){s+=a*vn(p);p=mat2(1.616,1.212,-1.212,1.616)*p+vec2(3.1,1.7);a*=.5;}return s*1.143;}
/* one picture: o: its corner on the sheet, s: how many of the sheet's dots make up a screen height, y0, y1: where it stands on the screen */
vec4 lay(vec2 q,vec2 o,float s,float y0,float y1){float x=q.x+.42;if(q.y<y0||x<.002||x>.838)return vec4(0.);vec4 c=texture2D(art,(o+vec2(x,min(q.y,y1-.004)-y0)*s)/vec2(1428.,2012.));c.a*=S(.002,.010,x)*S(.838,.830,x)*ak;return c;}
vec3 fc(float y){float k=S(.30,.74,y);return vec3(.625,.705,.720)-vec3(.185,.150,.155)*k;}   /* the fog's own colour, darker where it lies deep */
vec3 ov(vec3 c,vec4 m,float hz,float ti,vec3 f){return mix(c,mix(m.rgb*ti,f,clamp(hz,0.,1.)),m.a);}
void main(){
  vec2 uv=camUV(UV()),q=vec2((uv.x-.5)*res.x/res.y,uv.y);float x=q.x,y=q.y,T=t;vec2 pr=vec2(cam.x*.004,0.);
  vec2 fl=vec2(T*.0185,-T*.0045);
  float n1=f4(vec2(x*3.1+1.3,y*4.2)-fl*1.3),w=n1-.5,n2=f4(vec2(x*5.2+9.+w*1.1,y*8.5+4.+w*.8)-fl*2.6),n3=f3(vec2(x*6.5+20.-w*.8,y*11.+9.+n2*.7)-vec2(fl.x*4.4,fl.y*2.));
  float yy=y+w*.26;vec3 f=fc(y);
  /* the sky: fog all the way up, bright where the day stands behind it, a wooded slope showing dark through a gap on the right */
  vec3 c=mix(vec3(.872,.896,.914),vec3(.590,.682,.700),S(.08,.50,yy));c=mix(c,vec3(.585,.678,.705),S(.56,.26,n1)*S(.58,.03,y)*.95);
  float sl=S(.38,.05,length(vec2((x-.26),(y-.32)*.82)+vec2(w,n2-.5)*.34));c=mix(c,vec3(.205,.318,.332),sl*S(.30,.66,n1*.45+n2*.55+.10)*1.05);
  c=mix(c,vec3(.885,.905,.922),S(.50,.80,n2)*S(.50,.10,y)*.62);
  float sw=sin(T*.62+x*17.+y*6.)*.00085+sin(T*1.07+x*31.)*.0004;   /* the crowns give a little in the air */
  float v=S(.37,.53,y+(n2-.5)*.17);
  c=ov(c,lay(q+vec2(.075,-.052)+pr*.5,vec2(716.,1640.),840.5,.30,.62),.78+.22*v,1.,f);                          /* the farthest: shadows in the fog */
  c=ov(c,lay(q+pr*.8+vec2(sw*.5,0.),vec2(716.,1640.),840.5,.30,.62),.20+.84*v,.92,f);
  c=mix(c,f*1.02,S(.39,.53,y+(n2-.5)*.16)*(.60+.40*n1));                                                        /* the bank they stand in */
  c=ov(c,lay(q+pr*1.2+vec2(sw*.7,0.),vec2(0.,1640.),840.5,.46,.90),.46-2.0*(y-.5)+(n3-.5)*1.2*S(.82,.5,y),1.16,f);
  c=mix(c,f*1.05,S(.44,.74,n2)*S(.42,.52,y)*S(.72,.54,y)*.50);
  c=ov(c,lay(q+pr*2.+vec2(sw,0.),vec2(0.,0.),1700.,.42,1.),.05-.5*(y-.44)+(n3-.5)*.66*S(.68,.46,y),.86,f);
  c=mix(c,f*.95,S(.48,.80,n3)*S(.50,.60,y)*S(.80,.60,y)*.20);
  vec4 fr=lay(q+pr*3.+vec2(sw*1.3,0.),vec2(0.,990.),1700.,.62,1.);fr.rgb*=vec3(1.05,.98,.84);c=ov(c,fr,.0,1.24,f);
  c*=1.-.30*S(.60,.98,y);float l=dot(c,vec3(.333));c*=mix(.46,1.,S(.03,.32,l));c+=(c-l)*.22*S(.42,.12,l);c+=vec3(-.004,.003,.007)*(1.-l);   /* the darks stay dark and a little cold */
  gl_FragColor=vec4(clamp(c,0.,1.)+dith(),1.);
}

/* Autumn: the sky over layered ranges in golden haze. Lavender blue overhead, rose through the middle, amber gold toward the low sun at the left;
   the sun soft and warm in the haze with very soft rays; thin stratus lit gold near the sun, rose further off, drifting slowly. The light warms a
   little across the event (ev.y). The ranges, mist and hills are rendered once on the phone (bk = 1); without them, soft hazy ranges stand in */
uniform vec2 sp,ev;uniform float bk;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),S=vec2(sp.x*asp,sp.y);
  vec2 d=P-S;float r=length(d);float w=1.+.12*smoothstep(0.,1.,ev.y);
  vec3 c=mix(vec3(.46,.55,.78),vec3(.80,.71,.80),smoothstep(.0,.42,uv.y));
  c=mix(c,vec3(1.,.83,.62),smoothstep(.30,.56,uv.y)*.8*(.55+.45*exp(-abs(d.x)*2.)));
  c+=vec3(1.,.80,.55)*(exp(-r*5.)*.42+exp(-r*18.)*.35)*w;
  { float an=atan(d.y,d.x);float ray=smoothstep(.35,1.,vn(vec2(an*6.+t*.005,2.)))*vn(vec2(an*15.-t*.004,5.)); /* very soft rays, turning slowly */
    c+=vec3(1.,.86,.66)*ray*.06*(.85+.15*sin(t*.3))*exp(-r*3.)*smoothstep(.03,.15,r); }
  { float st=fbm(vec2(P.x*2.+3.+t*.004,uv.y*18.))*smoothstep(.20,.30,uv.y)*smoothstep(.47,.37,uv.y);st=smoothstep(.56,.74,st); /* thin stratus, drifting */
    c=mix(c,mix(vec3(.92,.78,.80),vec3(1.,.92,.78),exp(-r*3.5)),st*.5); }
  c=mix(c,vec3(1.,.98,.92),smoothstep(.024,.018,r));
  if(bk<1.){float in0=1.-bk; /* stand-in landscape: soft hazy ranges and the valley mist, fading as the real ones fade in */
    vec3 hz=mix(vec3(.79,.70,.80),vec3(1.,.84,.64),exp(-r*3.));float px=1.2/res.y;
    for(int i=0;i<4;i++){float fi=float(i);float hy=.56+fi*.05-(.06-fi*.01)*vn(vec2(P.x*(6.-fi)+fi*3.,fi));
      vec3 lc=mix(mix(vec3(.33,.22,.34),vec3(.48,.24,.20),fi/3.),hz,.82-fi*.14);lc=mix(lc,hz,smoothstep(hy+.01,hy+.06,uv.y)*.6);
      c=mix(c,lc,smoothstep(hy-px,hy+px,uv.y)*in0);}
    c=mix(c,mix(hz,vec3(1.,.92,.84),.3),smoothstep(.70,.77,uv.y)*.75*in0); }
  gl_FragColor=vec4(c+dith(),1.);}

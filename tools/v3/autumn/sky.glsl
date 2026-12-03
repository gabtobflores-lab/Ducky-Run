/* Autumn: the sky over layered ranges in golden haze. Lavender blue overhead, rose through the middle, amber gold toward the low sun at the left;
   the sun soft and warm in the haze with a few very soft rays; thin stratus lit gold near the sun, rose further off, drifting slowly.
   The light warms a little across the event (ev.y). The ranges, mist and near ridge are rendered once on the phone (bk = 1); without them,
   a few soft hazy ranges stand in */
uniform vec2 sp,ev;uniform float bk;
void main(){vec2 uv=camUV(UV());float asp=res.x/res.y;vec2 P=vec2(uv.x*asp,uv.y),S=vec2(sp.x*asp,sp.y);
  vec2 d=P-S;float r=length(d);float w=1.+.12*smoothstep(0.,1.,ev.y);
  vec3 c=mix(vec3(.45,.54,.78),vec3(.80,.71,.81),smoothstep(.0,.42,uv.y));
  c=mix(c,vec3(1.,.83,.63),smoothstep(.30,.55,uv.y)*.8*(.55+.45*exp(-abs(d.x)*2.)));
  c+=vec3(1.,.80,.56)*(exp(-r*5.)*.40+exp(-r*18.)*.32)*w;
  { float an=atan(d.y,d.x);float ray=smoothstep(.4,1.,vn(vec2(an*5.+t*.006,2.)))*vn(vec2(an*13.-t*.004,5.)); /* very soft rays, turning slowly */
    c+=vec3(1.,.87,.68)*ray*.05*(.85+.15*sin(t*.3))*exp(-r*3.)*smoothstep(.04,.16,r); }
  { float st=fbm(vec2(P.x*2.+3.+t*.004,uv.y*18.))*smoothstep(.20,.30,uv.y)*smoothstep(.47,.37,uv.y);st=smoothstep(.56,.74,st); /* thin stratus, drifting */
    c=mix(c,mix(vec3(.92,.79,.81),vec3(1.,.93,.80),exp(-r*3.5)),st*.45); }
  { float ci=fbm(vec2(P.x*1.4-P.y*.6+t*.003,P.y*22.+P.x*2.)+vec2(fbm3(P*2.1)*.7,0.));float band=smoothstep(.04,.10,uv.y)*(1.-smoothstep(.20,.30,uv.y)); /* a few high cirrus strands */
    c=mix(c,vec3(.93,.90,.96),smoothstep(.58,.80,ci)*band*.28); }
  c=min(c+vec3(1.,.96,.88)*exp(-r*80.)*.7,vec3(1.));
  if(bk<.5){ /* stand-in landscape: soft hazy ranges and the valley mist */
    vec3 hz=mix(vec3(.78,.71,.82),vec3(1.,.85,.65),exp(-r*3.));float px=1.2/res.y;
    for(int i=0;i<4;i++){float fi=float(i);float hy=.56+fi*.05-(.06-fi*.01)*vn(vec2(P.x*(6.-fi)+fi*3.,fi));
      vec3 lc=mix(mix(vec3(.36,.25,.38),vec3(.62,.30,.22),fi/3.),hz,.78-fi*.14);lc=mix(lc,hz,smoothstep(hy+.01,hy+.06,uv.y)*.6);
      c=mix(c,lc,smoothstep(hy-px,hy+px,uv.y));}
    c=mix(c,mix(hz,vec3(1.,.93,.86),.3),smoothstep(.70,.77,uv.y)*.75); }
  gl_FragColor=vec4(c+dith(),1.);}

vec3 above(vec2 uv){float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));return o.rgb;}
void main(){vec2 uv=gl_FragCoord.xy/res;uv.y=1.-uv.y;float asp=res.x/res.y;vec4 o=vec4(skyL(uv,asp,t),1.);
  o=over(o,plumeL(uv,asp,t));o=over(o,volcanoL(uv,asp,t));o=over(o,waterL(uv,asp,t));
  vec3 c=o.rgb;vec2 P=vec2(uv.x*asp,uv.y);
  /* one shared oil-paint finish over the whole scene, so every layer carries the same brushwork: strokes follow the forms
     (horizontal in the sky and water, down the slopes on the mountain, upward in the smoke), soft and broad, never scratchy */
  vec2 C=vec2(CRATER.x*asp,CRATER.y);float onCone=smoothstep(.0,.04,uv.y-CRATER.y)*smoothstep(WATER,WATER-.06,uv.y)*smoothstep(.55,.0,abs(P.x-C.x)-(uv.y-C.y)*1.2);
  float inSmoke=smoothstep(.0,-.05,uv.y-CRATER.y)*smoothstep(.45,.0,abs(P.x-C.x-.15*(C.y-uv.y)));
  float ang=mix(mix(.04*sin(P.y*9.),atan(uv.y-C.y,P.x-C.x),onCone),1.45+.25*sin(P.y*7.),inSmoke);
  vec2 dir=vec2(cos(ang),sin(ang)),q=vec2(dot(P,dir),dot(P,vec2(-dir.y,dir.x)));
  float st=vn(q*vec2(14.,110.))*.6+vn(q*vec2(30.,220.)+3.7)*.4;                 /* elongated brush strokes */
  float patchy=smoothstep(.3,.8,vn(P*5.));                                      /* stroke texture strong in places, faint elsewhere */
  c*=1.+(st-.5)*mix(.05,.11,patchy);
  float lum=dot(c,vec3(.3,.59,.11));c=mix(vec3(lum),c,1.04);                     /* gentle colour unify: a little richer, */
  c=mix(c,c*vec3(1.035,.985,.95),.6);c=c*.96+.012;                               /* warmer, slightly lower contrast, like varnished oil */
  vec2 g=gl_FragCoord.xy;float weave=(sin(g.x*1.9)*sin(g.y*1.9))*.008;c+=weave;  /* faint canvas weave */
  c+=(hs(gl_FragCoord.xy+fract(t*13.)*91.)-.5)*.012;gl_FragColor=vec4(c,1.);}

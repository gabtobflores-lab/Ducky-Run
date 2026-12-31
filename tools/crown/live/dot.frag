varying vec4 vc;varying vec2 vk;
void main(){vec2 q=gl_PointCoord*2.-1.;q.y=-q.y;float r=length(q),aa=2.5/vk.y;
  if(vk.x>1.5){float g=exp(-r*r*3.6)*smoothstep(1.,.6,r);gl_FragColor=vec4(vc.rgb*g*vc.a,0.);return;} /* light: added */
  if(vk.x>.5){float b=smoothstep(1.,1.-max(aa,.42),r);gl_FragColor=vec4(vc.rgb*(.92+.12*smoothstep(.3,.7,r)),1.)*(b*vc.a);return;} /* a disc of the lens */
  float b=smoothstep(1.,1.-max(aa,.25),r*(1.+.22*sin(atan(q.y,q.x)*3.+vc.g*90.)*step(5.,vk.y))),l=smoothstep(-.35,.55,dot(q,vec2(.72,.69)));gl_FragColor=vec4(mix(vec3(.030,.045,.080),vc.rgb,vk.y<4.?.62:l),1.)*(b*vc.a);} /* a crumb of rock, lit from the sun's side */

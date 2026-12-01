// OWNER: volcano agent. the volcano (lava channels), the distant ranges and mist down to the waterline. colour + alpha.
vec4 volcanoL(vec2 uv,float asp,float t){float d=abs(uv.x-CRATER.x);float top=CRATER.y+d*.6;return vec4(vec3(.3,.25,.27),step(top,uv.y)*step(uv.y,WATER));}

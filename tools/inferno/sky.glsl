// OWNER: sky agent. sky + drifting clouds (everything behind the plume and mountains). Must return an opaque colour.
vec3 skyL(vec2 uv,float asp,float t){return mix(vec3(.25,.22,.26),vec3(1.,.55,.2),smoothstep(.2,.6,uv.y));}

// OWNER: water agent. the lake below WATER and the dark foreground rocks. above(uv) returns the composited scene above the
// waterline at uv (sky+plume+volcano) so the water can reflect it. colour + alpha.
vec4 waterL(vec2 uv,float asp,float t){if(uv.y<WATER)return vec4(0.);vec3 r=above(vec2(uv.x,2.*WATER-uv.y));return vec4(r*.7,1.);}

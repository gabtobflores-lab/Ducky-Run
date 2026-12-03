// joins one event's layer shaders into a single fragment shader (used by scene-render.js and scene-embed.py's twin)
const fs=require('fs'),path=require('path');
module.exports=ev=>{const D=path.join(__dirname,ev),rd=f=>fs.readFileSync(path.join(D,f),'utf8');const L=rd('layers.txt').trim().split(/\s+/);
return 'precision highp float;uniform vec2 res;uniform float t;\n'+rd('common.glsl')+'\n'+L.map(l=>rd(l+'.glsl')).join('\n')+'\n'+rd('main.glsl');};

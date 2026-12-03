// node tools/scene-render.js <event> out.png [t=10] [w=393] [h=852]
// joins tools/<event>/{common,<layers...>,main}.glsl (layers from tools/<event>/layers.txt, back to front) and renders it with WebGL;
// writes out-compare.png next to tools/<event>/reference.png when one exists (style reference only; never shipped)
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');
const a=process.argv.slice(2);const ev=a[0],out=a[1]||'out.png',T=+(a[2]||10),W=+(a[3]||393),H=+(a[4]||852);const D=path.join(__dirname,ev);
const src=require('./scene-src.js')(ev);fs.writeFileSync(path.join(D,'combined.frag'),src);
(async()=>{const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await b.newPage({viewport:{width:W,height:H}});
await p.setContent('<body style="margin:0"><canvas id=c width='+W+' height='+H+'></canvas></body>');
const err=await p.evaluate(({src,W,H,T})=>{const gl=document.getElementById('c').getContext('webgl',{preserveDrawingBuffer:true});
const sh=(ty,s)=>{const o=gl.createShader(ty);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw gl.getShaderInfoLog(o);return o};
try{const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,'attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}'));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,src));gl.linkProgram(pr);gl.useProgram(pr);
const bf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,bf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);const l=gl.getAttribLocation(pr,'p');gl.enableVertexAttribArray(l);gl.vertexAttribPointer(l,2,gl.FLOAT,false,0,0);
gl.uniform2f(gl.getUniformLocation(pr,'res'),W,H);gl.uniform1f(gl.getUniformLocation(pr,'t'),T);gl.drawArrays(gl.TRIANGLES,0,3);gl.finish();}catch(e){return String(e)}return null},{src,W,H,T});
if(err){console.log('SHADER ERROR:\n'+err);process.exit(1);}
await p.locator('#c').screenshot({path:out});await b.close();
const ref=path.join(D,'reference.png');if(fs.existsSync(ref)){require('child_process').execSync(`python3 -c "
from PIL import Image
a=Image.open('${out}').convert('RGB');r=Image.open('${ref}').convert('RGB');r=r.resize((int(r.width*a.height/r.height),a.height))
c=Image.new('RGB',(a.width+r.width+8,a.height));c.paste(a,(0,0));c.paste(r,(a.width+8,0));c.save('${out.replace(/\.png$/,'')}-compare.png')"`);}
console.log('ok',out);})();

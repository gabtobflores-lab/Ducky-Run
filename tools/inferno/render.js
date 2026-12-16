// node render.js out.png [t=10] [w=393] [h=852] [--only=layer]  -> renders the composed shader; also writes out-compare.png (render | reference)
const {chromium}=require('playwright');const fs=require('fs');const path=require('path');const D=__dirname;
const a=process.argv.slice(2);const out=a[0]||'out.png',T=+(a[1]||10),W=+(a[2]||393),H=+(a[3]||852);
const head='precision highp float;uniform vec2 res;uniform float t;\n';
const src=head+['common','sky','plume','volcano'].map(f=>fs.readFileSync(path.join(D,f+'.glsl'),'utf8')).join('\n')+'\n'+fs.readFileSync(path.join(D,'main.glsl'),'utf8').split('\n')[0]+'\n'+fs.readFileSync(path.join(D,'water.glsl'),'utf8')+'\n'+fs.readFileSync(path.join(D,'main.glsl'),'utf8').split('\n').slice(1).join('\n');
fs.writeFileSync(path.join(D,'combined.frag'),src);
(async()=>{const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});const p=await b.newPage({viewport:{width:W,height:H}});
await p.setContent('<body style="margin:0"><canvas id=c width='+W+' height='+H+'></canvas></body>');
const err=await p.evaluate(({src,W,H,T})=>{const gl=document.getElementById('c').getContext('webgl',{preserveDrawingBuffer:true});
const sh=(ty,s)=>{const o=gl.createShader(ty);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw gl.getShaderInfoLog(o);return o};
try{const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,'attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}'));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,src));gl.linkProgram(pr);gl.useProgram(pr);
const bf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,bf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);const l=gl.getAttribLocation(pr,'p');gl.enableVertexAttribArray(l);gl.vertexAttribPointer(l,2,gl.FLOAT,false,0,0);
gl.uniform2f(gl.getUniformLocation(pr,'res'),W,H);gl.uniform1f(gl.getUniformLocation(pr,'t'),T);gl.drawArrays(gl.TRIANGLES,0,3);gl.finish();}catch(e){return String(e)}return null},{src,W,H,T});
if(err){console.log('SHADER ERROR:\n'+err);process.exit(1);}
await p.locator('#c').screenshot({path:out});await b.close();
const {execSync}=require('child_process');execSync(`python3 -c "
from PIL import Image
a=Image.open('${out}').convert('RGB');r=Image.open('${path.join(D,'reference.png')}').convert('RGB').resize(a.size)
c=Image.new('RGB',(a.width*2+8,a.height));c.paste(a,(0,0));c.paste(r,(a.width+8,0));c.save('${out.replace(/\.png$/,'')}-compare.png')"`);console.log('ok',out);})();

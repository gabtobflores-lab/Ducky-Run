// renders the game's own live aurora shader (mirror.html) to PNG frames, so the video looks exactly like the live sky
// usage: node render-live.js W H outdir from to fps seconds
const {chromium}=require('playwright');const fs=require('fs');
(async()=>{const [W,H,out,from,to,fps,secs]=[+process.argv[2],+process.argv[3],process.argv[4],+process.argv[5],+process.argv[6],+process.argv[7],+process.argv[8]];
const src=fs.readFileSync(__dirname+'/../../mirror.html','utf8');
const grab=(start)=>{const i=src.indexOf(start)+start.length;return src.slice(i,src.indexOf('`',i));};
const COMMON=grab('const COMMON = `');let A=grab('    aurora: `');
A=A.replace('col*=auroraCalm(UV().y);','').replace('col+dith()','col'); // the video pass applies the calm itself
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader']});
const p=await b.newPage({viewport:{width:W,height:H},deviceScaleFactor:1});
await p.setContent('<body style="margin:0"><canvas id=c width='+W+' height='+H+'></canvas></body>');
const err=await p.evaluate(({F,W,H})=>{const gl=document.getElementById('c').getContext('webgl',{preserveDrawingBuffer:true});
const sh=(ty,s)=>{const o=gl.createShader(ty);gl.shaderSource(o,s);gl.compileShader(o);if(!gl.getShaderParameter(o,gl.COMPILE_STATUS))throw gl.getShaderInfoLog(o);return o};
try{const pr=gl.createProgram();gl.attachShader(pr,sh(gl.VERTEX_SHADER,'attribute vec2 p;void main(){gl_Position=vec4(p,0.,1.);}'));gl.attachShader(pr,sh(gl.FRAGMENT_SHADER,F));gl.linkProgram(pr);gl.useProgram(pr);
const bf=gl.createBuffer();gl.bindBuffer(gl.ARRAY_BUFFER,bf);gl.bufferData(gl.ARRAY_BUFFER,new Float32Array([-1,-1,3,-1,-1,3]),gl.STATIC_DRAW);const a=gl.getAttribLocation(pr,'p');gl.enableVertexAttribArray(a);gl.vertexAttribPointer(a,2,gl.FLOAT,false,0,0);
gl.uniform2f(gl.getUniformLocation(pr,'res'),W,H);const ab=gl.getUniformLocation(pr,'aurB');if(ab)gl.uniform1f(ab,0);
window.draw=tt=>{gl.uniform1f(gl.getUniformLocation(pr,'t'),tt);gl.drawArrays(gl.TRIANGLES,0,3);gl.finish();};}catch(e){return String(e)}return null},{F:COMMON+A,W,H});
if(err){console.log(err);process.exit(1);}
const N=Math.round(fps*secs);fs.mkdirSync(out,{recursive:true});
for(let i=from;i<Math.min(to,N);i++){const f=`${out}/f${String(i).padStart(4,'0')}.png`;if(fs.existsSync(f))continue;await p.evaluate(tt=>draw(tt),20+i/fps);
const d=await p.evaluate(()=>document.getElementById('c').toDataURL('image/png'));fs.writeFileSync(f,Buffer.from(d.split(',')[1],'base64'));}
await b.close();})();

// which step of an event's sky costs what, on the chip this runs on: the sky as it is, and with one of its GPU draws left out, take turns; the time saved is what that draw costs. ONLY: kind:seconds,...
const MC = new MessageChannel(), w = ms => new Promise(r => { const z = performance.now(); MC.port1.onmessage = () => performance.now() - z >= ms ? r() : MC.port2.postMessage(0); MC.port2.postMessage(0); });
const out = [], say = x => { try { webkit.messageHandlers.say.postMessage(x); } catch (e) { out.push(x); } }, med = a => a.sort((x, y) => x - y)[a.length >> 1], f2 = v => v.toFixed(2).padStart(6);
for (let i = 0; i < 100 && typeof WX === 'undefined'; i++) await w(100);
await w(1500); mode = 'infinite'; show('#menu', false); state = 'play'; reset(); await w(500); window.__stop = true; await w(80); window.die = () => {};
const gl = skyCv.getContext('webgl'), px = new Uint8Array(4), PER = typeof N_PER === 'number' ? N_PER : 12, ROUNDS = PER > 6 ? 7 : 1;
const CASES = (ONLY || 'supernova:1,supernova:5,supernova:8,supernova:12,supernova:18,duck:9.9,dream:12,blossom:9,aurora:9,alien:9.9,light:12,crown:6').split(',').map(x => x.split(':'));
const names = new Map(), P = WebGLRenderingContext.prototype, dA = gl.drawArrays, uP = gl.useProgram, bF = gl.bindFramebuffer, vP = gl.viewport; let cur = null, fb = null, vw = 0, vh = 0, skip = null, seen = null;
const label = p => { if (!names.has(p)) { const s = gl.getAttachedShaders(p).map(x => gl.getShaderSource(x)), f = s.find(x => /gl_FragColor/.test(x)) || '', m = f.slice(f.indexOf('void main')); names.set(p, f.length + ' ' + m.slice(12, 70).replace(/\s+/g, ' ')); } return names.get(p); };
gl.useProgram = function (p) { cur = p; return uP.call(gl, p); }; gl.bindFramebuffer = function (a, b) { fb = b; return bF.call(gl, a, b); }; gl.viewport = function (x, y, a, b) { vw = a; vh = b; return vP.call(gl, x, y, a, b); };
gl.drawArrays = function (m, a, n) { const k = label(cur) + ' @' + vw + 'x' + vh + (n > 6 ? ' ' + n + ' points' : '') + (fb ? '' : ' to screen'); if (seen) seen.set(k, (seen.get(k) || 0) + 1); if (k === skip) return; return dA.call(gl, m, a, n); };
for (const [k, T0] of CASES) { const T = +T0; try { const f = V3FX[k], z0 = performance.now();
    if (k === 'supernova') while (!f.laid() && performance.now() - z0 < 12000) { f.ready(); await w(8); } if (k === 'aqua') for (let i = 0; i < 900 && !SKYGL.aqTex(); i++) await w(4); if (k === 'dream') for (let i = 0; i < 900 && !SKYGL.drReady(); i++) await w(4); if (k === 'crown') for (let i = 0; i < 300 && !SKYGL.crReady(); i++) await w(8); if (f && f.ready) for (let i = 0; i < 200; i++) { f.ready(); await w(2); }
    state = 'play'; reset(); wx.kind = ''; drawSky0(); wx.kind = k; wx.phase = 'on'; wx.a = wx.p = 1; t = 40; let i0 = 0;
    const one = () => { wx.t = T + (i0++ % 60) / 60; t += 1 / 60; state = 'play'; skyQs = 1; skyMore = 0; skyHalf = false; drawSky0(); }, sync = () => gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px);
    for (let i = 0; i < 60; i++) { one(); if (i % 6 === 0) { sync(); await w(2); } } const run = n => { const z = performance.now(); for (let i = 0; i < n; i++) one(); sync(); return (performance.now() - z) / n; };
    run(PER); const all = []; for (let i = 0; i < ROUNDS; i++) { all.push(run(PER)); await w(1); } seen = new Map(); for (let i = 0; i < 12; i++) one(); const L = [...seen]; seen = null; sync();
    say(`== ${k} ${T}s: the whole sky ${f2(med(all))} ms a frame, ${skyCv.width}x${skyCv.height}`); const res = [];
    for (const [q, n] of L) { const d = []; for (let r = 0; r < ROUNDS; r++) { const a = run(PER); skip = q; const v = run(PER); skip = null; d.push((a + run(PER)) / 2 - v); await w(1); } res.push([med(d), n, q]); }
    res.sort((a, b) => b[0] - a[0]); say(res.map(r => `   ${f2(r[0])}  x${(r[1] / 12).toFixed(2)}  ${r[2]}`).join('\n')); await w(10);
  } catch (e) { say(k + ' failed: ' + e.message); } }
return out.join('\n');

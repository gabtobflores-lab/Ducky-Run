// the longest frames a player meets in each event, on the chip this runs on: a quiet spell while the event gets itself ready, its arrival, its first seconds and its leaving, played as in the game; every frame is waited for
const MC = new MessageChannel(), w = ms => new Promise(r => { const z = performance.now(); MC.port1.onmessage = () => performance.now() - z >= ms ? r() : MC.port2.postMessage(0); MC.port2.postMessage(0); });
const out = [], say = x => { try { webkit.messageHandlers.say.postMessage(x); } catch (e) { out.push(x); } };
for (let i = 0; i < 100 && typeof WX === 'undefined'; i++) await w(100);
await w(1500); mode = 'infinite'; show('#menu', false); state = 'play'; reset(); await w(500); window.__stop = true; await w(80); window.die = () => {}; wx.cool = 1e9;
const gl = sky.getContext('webgl'), px = new Uint8Array(4), only = (ONLY || '').split(',').filter(Boolean), PACE = typeof N_PACE === 'number' ? N_PACE : 11, QUIET = typeof N_QUIET === 'number' ? N_QUIET : 200;
const fin = () => { const z = performance.now(); ctx.getImageData(0, 0, 1, 1); const y = performance.now(); gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px); return [y - z, performance.now() - y]; }; // how long the canvas, then the sky, was waited for
const slow = [], put = gl.texImage2D.bind(gl); gl.texImage2D = (...a) => { const z = performance.now(); put(...a); const d = performance.now() - z, s = a[a.length - 1]; if (d > 3) slow.push((s && (s.naturalWidth || s.width) ? (s.naturalWidth || s.width) + 'x' + (s.naturalHeight || s.height) : a[3] + 'x' + a[4]) + ' ' + d.toFixed(0) + ' ms'); };
let L = [], last = 0; const frame = async tag => { const z = performance.now(); state = 'play'; try { update(1 / 60); } catch (e) { say('update: ' + e.message); } draw(); const js = performance.now() - z, q = fin(), d = performance.now() - z; L.push([d, js, tag(), q[0] > q[1] ? 'canvas' : 'sky']); last = performance.now(); await w(Math.max(0, PACE - d)); };
for (let i = 0; i < 60; i++) await frame(() => '');
for (const k of Object.keys(WX)) { if (only.length && !only.includes(k)) continue;
  try { state = 'play'; reset(); wx.kind = wx.phase = ''; wx.cool = 1e9; wx.nx = k; runT0 = performance.now() - 6000; L = []; last = performance.now();
    for (let i = 0; i < QUIET; i++) { wx.cool = 1e9; await frame(() => 'before ' + (i / 60).toFixed(1)); }
    const Q = L; L = []; wx.kind = k; wx.phase = 'warn'; wx.t = 0; wx.nx = ''; if (k === 'wind') windDir = 1; if (k === 'rain') wx.rv = 'dense';
    const tag = () => wx.phase + ' ' + (+wx.t || 0).toFixed(1) + (typeof CT !== 'undefined' && CT.on ? ' crossing' : ''); for (let i = 0; i < 60 * (WX[k].warn + 5) && wx.kind; i++) await frame(tag);
    if (wx.phase === 'on') wx.t = Math.max(wx.t, WX[k].dur - .6); if (k === 'bhole') { BH.hold = false; BH.st = 'away'; } if (k === 'shrink') SH.st = 'out';
    for (let i = 0; i < 60 * 7 && wx.kind; i++) await frame(tag);
    const top = A => A.slice(1).sort((a, b) => b[0] - a[0]).slice(0, 4).map(f => f[0].toFixed(0) + ' (' + f[2] + (f[1] > f[0] * .6 ? ', our code ' + f[1].toFixed(0) : ', ' + f[3]) + ')').join('  '), s = L.slice().sort((a, b) => a[0] - b[0]);
    say(k.padEnd(10) + ' usual ' + s[s.length >> 1][0].toFixed(1).padStart(5) + '  over 16.7: ' + String(L.filter(f => f[0] > 16.7).length).padStart(3) + ' of ' + L.length + '  longest ' + top(L) + '   | quiet: over 16.7: ' + Q.filter(f => f[0] > 16.7).length + ' of ' + Q.length + '  longest ' + top(Q) + (slow.length ? '   | slow uploads: ' + slow.splice(0).join(', ') : ''));
  } catch (e) { say(k + ' failed: ' + e.message); wx.kind = wx.phase = ''; } }
// handing a picture to the sky: with its colours multiplied by the graphics side, or as they are
for (const [n, src] of [['aqua', V3FX.aqua.art()], ['doomsday', (V3FX.doomsday.pics() || [])[0]]]) if (src) { const T = [[], []]; for (let i = 0; i < 6; i++) { const m = new Image(); m.src = src.src; await m.decode(); await w(60); const x = gl.createTexture(); fin(); gl.activeTexture(gl.TEXTURE6); gl.bindTexture(gl.TEXTURE_2D, x); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, !!(i % 2)); const z = performance.now(); put(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, m); const y = performance.now(); fin(); T[i % 2].push((y - z).toFixed(1) + '+' + (performance.now() - y).toFixed(1)); gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false); gl.deleteTexture(x); gl.activeTexture(gl.TEXTURE0); } say('upload ' + n + ' ' + src.naturalWidth + 'x' + src.naturalHeight + '  as it is ' + T[0].join(' ') + '   multiplied ' + T[1].join(' ')); }
return out.join('\n');

// what one frame of every event costs on the graphics chip this runs on, at an iPhone's size and sharpness (tools/bench/speed.swift runs it in the same web view the app uses)
const MC = new MessageChannel(), w = ms => new Promise(r => { const z = performance.now(); MC.port1.onmessage = () => performance.now() - z >= ms ? r() : MC.port2.postMessage(0); MC.port2.postMessage(0); }); // (timers run slowly in a window nobody sees; messages do not)
const say = x => { try { webkit.messageHandlers.say.postMessage(x); } catch (e) { out.push(x); } }, out = [], med = a => a.sort((x, y) => x - y)[a.length >> 1];
for (let i = 0; i < 100 && typeof WX === 'undefined'; i++) await w(100);
await w(1500); mode = 'infinite'; show('#menu', false); state = 'play'; reset(); await w(500); window.__stop = true; await w(80); window.die = () => {};
const gl = sky.getContext('webgl'), px = new Uint8Array(4), fin = () => gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px);
{ const x = gl.getExtension('WEBGL_debug_renderer_info'); say('chip ' + (x ? gl.getParameter(x.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER)) + ', ' + innerWidth + 'x' + innerHeight + ' at ' + devicePixelRatio); }
const AT = { crown: [.5, 2, 6, 12], supernova: [1, 5, 8, 12, 18], light: [3, 10] }, only = (ONLY || '').split(',').filter(Boolean);
for (const k of Object.keys(WX)) { if (only.length && !only.includes(k)) continue;
  try { const f = V3FX[k]; if (k === 'aqua') for (let i = 0; i < 900 && !SKYGL.aqTex(); i++) await w(4); else if (k === 'doomsday') for (let i = 0; i < 900 && !SKYGL.ddTex(); i++) await w(4); else if (f && f.ready) for (let i = 0; i < 300 && f.ready() !== true && !(f.art && f.art()); i++) await w(8);
    if (k === 'crown') { SKYGL.crReady(); await w(6000); } if (k === 'supernova') { for (let i = 0; i < 1500 && !f.laid(); i++) { f.ready(); await w(8); } }
    for (const T of AT[k] || [WX[k].dur * .45]) { state = 'play'; reset(); wx.kind = ''; drawSky0(); wx.kind = k; wx.phase = 'on'; wx.a = wx.p = 1; wx.t = T; t = 40;
      const run = (n, fn) => { const a = []; for (let i = 0; i < n; i++) { const z = performance.now(); for (let j = 0; j < 4; j++) { wx.t = T + (i * 4 + j) / 60; t += 1 / 60; skyQs = 1; skyMore = 0; skyHalf = false; fn(); } a.push((performance.now() - z) / 4); } return [med(a.slice(1)), Math.max(...a.slice(1))]; };
      const S = run(9, () => { drawSky0(); fin(); }); await w(10);
      const A = run(7, () => { things = things.filter(o => !(o.k === 'b' && o.y > BY - 40)); try { update(1 / 60); } catch (e) {} state = 'play'; draw(); ctx.getImageData(0, 0, 1, 1); fin(); });
      say([k.padEnd(10), String(T.toFixed(1)).padStart(5), 's  sky', S[0].toFixed(2).padStart(6), ' whole frame', A[0].toFixed(2).padStart(6), ' slowest', A[1].toFixed(2).padStart(6)].join(' ')); await w(20); }
  } catch (e) { say(k + ' failed: ' + e.message); } }
return out.join('\n');

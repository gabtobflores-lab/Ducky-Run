// what a whole frame is made of, on the chip this runs on: each frame is timed as it is, then again and again with one part of the drawing left out; the time saved is what that part costs
const MC = new MessageChannel(), w = ms => new Promise(r => { const z = performance.now(); MC.port1.onmessage = () => performance.now() - z >= ms ? r() : MC.port2.postMessage(0); MC.port2.postMessage(0); });
const out = [], say = x => { try { webkit.messageHandlers.say.postMessage(x); } catch (e) { out.push(x); } }, med = a => a.sort((x, y) => x - y)[a.length >> 1], f2 = v => v.toFixed(2).padStart(6);
for (let i = 0; i < 100 && typeof WX === 'undefined'; i++) await w(100);
await w(1500); mode = 'infinite'; show('#menu', false); state = 'play'; reset(); await w(500); window.__stop = true; await w(80); window.die = () => {};
const gl = sky.getContext('webgl'), px = new Uint8Array(4), only = (ONLY || '').split(',').filter(Boolean), PER = typeof N_PER === 'number' ? N_PER : 24;
const CASES = [['', 0], ['fog', 8], ['storm', 9.9], ['wind', 5], ['snow', 9.9], ['aurora', 11], ['duck', 9.9], ['supernova', 8], ['supernova', 18], ['aqua', 10], ['doomsday', 11], ['bhole', 10]];
const names = Object.getOwnPropertyNames(window).filter(n => /^(draw[A-Z]|glassPane|cloudCues|bannerUI|pGlass|nightfall|hudGlass|txt$|sceneTick|snowBlock|ltStreak|tiBlock|ruBlock|blkBlit|sunGlint|softBlob)/.test(n) && typeof window[n] === 'function' && !/^(drawPreview|drawSky0?)$/.test(n));
const blocks = () => { things = []; for (let r = 0; r < 4; r++) for (const l of [r % N, (r + 2) % N, (r + 3) % N]) things.push({ k: 'b', l, y: 130 + r * 118, row: r }); things.push({ k: 'g', l: 1, y: 188, ph: 1 }, { k: 'g', l: 4, y: 424, ph: 2 }); };
for (const [k, T] of CASES) { if (only.length && !only.includes(k || 'none')) continue;
  try { const f = V3FX[k]; if (k === 'aqua') for (let i = 0; i < 900 && !SKYGL.aqTex(); i++) await w(4); else if (k === 'doomsday') for (let i = 0; i < 900 && !SKYGL.ddTex(); i++) await w(4); else if (f && f.ready) for (let i = 0; i < 300 && f.ready() !== true && !(f.art && f.art()); i++) await w(8);
    if (k === 'supernova') for (let i = 0; i < 1500 && !f.laid(); i++) { f.ready(); await w(8); }
    state = 'play'; reset(); wx.kind = ''; drawSky0(); if (k) { wx.kind = k; wx.phase = 'on'; wx.a = wx.p = 1; } wx.t = T; t = 40; for (let i = 0; i < 6; i++) { wx.t = T; state = 'play'; try { update(1 / 60); } catch (e) {} blocks(); draw(); await w(2); }
    let i0 = 0; const one = () => { i0++; if (k) wx.t = T + (i0 % 60) / 60; t += 1 / 60; state = 'play'; skyQs = 1; skyMore = 0; skyHalf = false; }, sync = () => { ctx.getImageData(0, 0, 1, 1); if (k) gl.readPixels(0, 0, 1, 1, gl.RGBA, gl.UNSIGNED_BYTE, px); };
    const run = (n, fn) => { const a = []; for (let i = 0; i < n / 2; i++) { const z = performance.now(); one(); fn(); sync(); one(); fn(); sync(); a.push((performance.now() - z) / 2); } return med(a.slice(1)); };
    blocks(); const nil = run(PER, () => {}), full = run(PER * 2, draw); let js = 0; { const z = performance.now(); for (let i = 0; i < 20; i++) { one(); draw(); } js = (performance.now() - z) / 20; sync(); }
    say(`== ${k || 'no event'} ${T}s: whole frame ${f2(full)} (reading back alone ${f2(nil)}), of it our own code ${f2(js)}`); await w(20);
    const calls = {}, keep = {}; for (const n of names) { keep[n] = window[n]; calls[n] = 0; window[n] = function (...a) { calls[n]++; return keep[n].apply(this, a); }; } one(); draw(); for (const n of names) window[n] = keep[n];
    const res = [], test = async (label, on, off) => { on(); let v; try { v = run(PER, draw); } finally { off(); } const again = run(PER / 2, draw); res.push([label, (full + again) / 2 - v]); await w(4); };
    for (const n of names) if (calls[n]) await test(n + ' x' + calls[n], () => { window[n] = n === 'softBlob' ? keep[n] : () => {}; }, () => { window[n] = keep[n]; });
    { const th = things; await test('all blocks and gems', () => { things = []; }, () => { things = th; }); }
    { const P = CanvasRenderingContext2D.prototype, d = Object.getOwnPropertyDescriptor(P, 'shadowBlur'); await test('every shadow', () => Object.defineProperty(P, 'shadowBlur', { configurable: true, get() { return 0; }, set() {} }), () => Object.defineProperty(P, 'shadowBlur', d)); }
    if (k) { const h = drawSky0; let a0 = 0; drawSky0(); a0 = skyE; await test('the sky (kept from the frame before)', () => { window.drawSky0 = () => { skyE = a0; return true; }; }, () => { window.drawSky0 = h; }); }
    res.sort((a, b) => b[1] - a[1]); say(res.filter(r => r[1] > .25).map(r => '   ' + f2(r[1]) + '  ' + r[0]).join('\n') || '   (nothing above 0.25)'); await w(10);
  } catch (e) { say((k || 'none') + ' failed: ' + e.message); } }
return out.join('\n');

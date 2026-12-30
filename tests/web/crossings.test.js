// How an event takes the room and gives it back, checked in the real game in Chromium (Playwright).
//   node tests/web/crossings.test.js           (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };

(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] }), errs = [];
  const page = async (o = {}) => { const p = await (await browser.newContext({ viewport: { width: 260, height: 563 }, ...o })).newPage(); p.on('pageerror', e => errs.push(e.message)); await p.addInitScript(() => { const raf = window.requestAnimationFrame; window.requestAnimationFrame = f => window.__stop ? 0 : raf.call(window, f); }); await p.goto(FILE); await p.waitForTimeout(600);
    await p.evaluate(async () => { mode = 'normal'; show('#menu', false); state = 'play'; reset(); await new Promise(r => setTimeout(r, 200)); window.__stop = true; await new Promise(r => setTimeout(r, 60)); window.die = () => {}; t = 40;
      window.announce = async k => { wx.kind = k; wx.phase = 'warn'; wx.a = wx.p = 0; const z = performance.now(); while (performance.now() - z < 25000) { wx.phase = 'warn'; wx.t = .3; t += .016; draw(); await new Promise(r => setTimeout(r, 25)); if (!CURT.has(k) || !SKYGL.ok() || (CURT.warm(k) && SKYGL.ready(k) && skyTry.k === k)) break; } wx.t = WX[k].warn - .02; };
      window.go = n => { const seen = []; for (let i = 0; i < n; i++) { state = 'play'; resumeT = 0; update(1 / 60); draw(); if (seen[seen.length - 1] !== CT.st) seen.push(CT.st); } return seen.join('>'); }; }); return p; };
  try {
    const p = await page();
    console.log('Every event');
    const all = await p.evaluate(() => Object.keys(WX).filter(k => !CURT.has(k)).sort().join());
    ok(all === 'aqua,shrink', `has a crossing of its own; Aqua keeps the way it always came, Shrink has no scene (${all})`);
    const room = await p.evaluate(async () => { const out = {}, left = window.left = [], a = document.createElement('canvas'), b = document.createElement('canvas'); for (const c of [a, b]) { c.width = cv.width; c.height = cv.height; } const A = a.getContext('2d', { willReadFrequently: true }), B = b.getContext('2d', { willReadFrequently: true }), k0 = ctx;
      A.setTransform(ctx.getTransform()); ctx = A; try { drawBackground(0); } finally { ctx = k0; } const P = A.getImageData(0, 0, a.width, a.height).data; const g = ctGeo(0); g.pu = 0;
      for (const k in CURT.KD) { const z = performance.now(); while (!CURT.warm(k) && !CURT.err && performance.now() - z < 25000) await new Promise(r => setTimeout(r, 25)); for (const [d, q] of CURT.KD[k].o ? [[0, 1], [1, 0]] : [[0, 1]]) { if (!CURT.draw(k, d, q, g)) continue; B.clearRect(0, 0, b.width, b.height); CURT.pict(B, 0, 0, b.width, b.height); const Q = B.getImageData(0, 0, b.width, b.height).data; let n = 0; for (let i = 3; i < Q.length; i += 4) if (Q[i] > 12) n++; if (n / Q.length * 400 > 2) left.push(`${k}${d}: ${(n / Q.length * 400).toFixed(1)} %`); } for (const [d, q] of CURT.KD[k].o ? [[0, 0], [1, 1]] : [[0, 0]]) { if (!CURT.draw(k, d, q, g)) { out[k + d] = 'not painted ' + CURT.err; continue; } B.clearRect(0, 0, b.width, b.height); CURT.pict(B, 0, 0, b.width, b.height); const Q = B.getImageData(0, 0, b.width, b.height).data; let n = 0; for (let i = 0; i < P.length; i += 4) if (Math.max(Math.abs(P[i] - Q[i]), Math.abs(P[i + 1] - Q[i + 1]), Math.abs(P[i + 2] - Q[i + 2])) > 9 || Q[i + 3] < 250) n++; out[k + d] = n / P.length * 400; } } return out; });
    const off = Object.entries(room).filter(([, v]) => !(v < 2.5)); // under 2.5 % of the picture: the first flakes and the guides' dashes, whose edges fall between two pixels
    ok(!off.length && Object.keys(room).length > 45, `starts from the very room you are in and ends in it: nothing jumps (${off.length ? JSON.stringify(off) : Object.keys(room).length + ' looked at'})`);
    const left = await p.evaluate(() => window.left); ok(!left.length, `and leaves nothing of itself over the event once it is there (${left.join(', ') || 'clear'})`);
    const warm = await p.evaluate(() => { const B = document.createElement('canvas'); B.width = 60; B.height = 130; const g = B.getContext('2d', { willReadFrequently: true }), s = ctGeo(0), was = [CT.d, CT.q]; CT.d = 0; CT.q = .5; const o = ['golden', 'rain', 'storm', 'fog'].map(k => { CURT.draw(k, 0, .5, s); g.clearRect(0, 0, 60, 130); CURT.pict(g, 0, 0, 60, 130); const Q = g.getImageData(0, 0, 60, 65).data; let r = 0; for (let i = 0; i < Q.length; i += 4) r += Q[i] - Q[i + 2]; return Math.round(r / Q.length * 4); }); [CT.d, CT.q] = was; return o; });
    ok(warm[0] > 30 && warm.slice(1).every(v => v < 6), `the low sun shines through Golden Hour's clouds, and only through those (${warm})`);
    console.log('A crossing');
    const run = async k => { await p.evaluate(k => announce(k), k); const a = await p.evaluate(() => go(200)); const b = await p.evaluate(k => { wx.phase = 'on'; wx.t = WX[k].dur - .3; wx.a = wx.p = 1; return go(420); }, k); return [a, b, await p.evaluate(() => [CT.on, document.body.classList.contains('crossing'), wx.kind].join())]; };
    let r = await run('hail'); ok(/in>full$/.test(r[0]) && /^full>out>gone/.test(r[1]) && r[2] === 'false,false,', `in, there, out, gone (Hail: ${r})`);
    r = await run('wind'); ok(/in>full$/.test(r[0]) && /out>gone/.test(r[1]) && r[2] === 'false,false,', `Wind too, though it has less time to leave (${r})`);
    await p.evaluate(() => announce('snow')); const early = await p.evaluate(() => { const a = go(50); wx.phase = 'out'; wx.t = 0; const q0 = CT.q; go(12); const q1 = CT.q; go(120); return [a, q1 < q0, CT.on, document.body.classList.contains('crossing')].join(); });
    ok(/in,true,false,false$/.test(early), `an event cut short goes back the way it came (${early})`);
    await p.evaluate(() => announce('hail')); const held = await p.evaluate(() => { go(30); const q = CT.q; state = 'paused'; for (let i = 0; i < 20; i++) { update(1 / 60); draw(); } const same = CT.q === q; go(30); return [same, CT.q > q || CT.st === 'full'].join(); });
    ok(held === 'true,true', `a pause holds it, and it goes on from there (${held})`);
    const jump = await p.evaluate(() => { wx.kind = 'hail'; wx.phase = 'on'; wx.t = 6; wx.a = wx.p = 1; CT.k = ''; CT.st = ''; go(1); return CT.st; }); ok(jump === 'full', 'met halfway (a jump in a replay) it is simply there');
    ok(await p.evaluate(() => { wx.kind = 'hail'; wx.phase = 'on'; wx.t = 6; go(1); goMenu(); draw(); return !CT.on && !document.body.classList.contains('crossing'); }), 'the menu is never left behind one');
    console.log('What it must not touch');
    const play = await p.evaluate(async () => { const one = plain => { let s = 12345; const mr = Math.random; Math.random = () => (s = (s * 16807) % 2147483647) / 2147483647; const has = CURT.has; if (plain) CURT.has = () => false; mode = 'normal'; state = 'play'; reset(); wx.kind = 'aurora'; wx.phase = 'warn'; wx.t = WX.aurora.warn - .02; t = 40; const L = []; for (let i = 0; i < 260; i++) { state = 'play'; resumeT = 0; update(1 / 60); ctTick(); } for (const o of things) L.push(o.k + Math.round(o.x) + ',' + Math.round(o.y)); Math.random = mr; CURT.has = has; if (CT.on) ctOff(''); return L.join(' '); }; const a = one(false), b = one(true); return [a === b, a.length > 40]; });
    ok(play[1], 'blocks fall during it');
    const sees = await p.evaluate(() => { const s = ctSound.toString() + ctTick.toString() + ctFront.toString(); return /things|speed|half\b|setPos|setHalf/.test(s); }); ok(!sees, 'a crossing never reads or moves blocks, balls or speed: it is only something to look at');
    await p.context().close();
    const q = await page({ reducedMotion: 'reduce' }); await q.evaluate(() => announce('golden')); const rm = await q.evaluate(() => go(120) + '|' + CT.on); ok(rm === '|false', `Reduce Motion: a plain fade instead (${rm})`); await q.context().close();
    const b2 = await chromium.launch({ args: ['--disable-gpu', '--disable-3d-apis'] }); const g = await (await b2.newContext({ viewport: { width: 260, height: 563 } })).newPage(); g.on('pageerror', e => errs.push(e.message)); await g.goto(FILE); await g.waitForTimeout(500); const no = await g.evaluate(() => { mode = 'normal'; show('#menu', false); state = 'play'; reset(); window.die = () => {}; wx.kind = 'golden'; wx.phase = 'on'; wx.t = 0; for (let i = 0; i < 90; i++) { state = 'play'; update(1 / 60); draw(); } return CT.st + '|' + CT.on + '|' + (wx.a > .1); }); ok(no === '|false|true', `no graphics chip to use: the plain fade (${no})`); await b2.close();
    console.log('The moment Mirror Fractal arrives');
    const h = await (await browser.newContext({ viewport: { width: 200, height: 420 } })).newPage(); h.on('pageerror', e => errs.push(e.message)); await h.goto(FILE); await h.waitForTimeout(700); const film = await h.evaluate(async () => { const c = document.createElement('canvas'), g0 = c.getContext.bind(c); c.getContext = (t, o) => g0(t, { ...o, preserveDrawingBuffer: true }); if (!await GIFT.prep(c)) return 'its shaders do not build'; const w = 200, H = 420, d = document.createElement('canvas'); d.width = w; d.height = H; const x = d.getContext('2d', { willReadFrequently: true });
      const look = t => { GIFT.paint(t, w, H); x.drawImage(c, 0, 0); const D = x.getImageData(0, 0, w, H).data; let sum = 0, skew = 0; for (let y = 0; y < H; y += 3) for (let i = 0; i < w / 2; i += 2) { const a = (y * w + i) * 4, b = (y * w + w - 1 - i) * 4; sum += D[a] + D[a + 1] + D[a + 2]; skew += Math.abs(D[a + 1] - D[b + 1]); } const n = Math.ceil(H / 3) * w / 4; return [sum / n / 3, skew / n]; };
      const dark = look(.1), hit = look(1.58), mir = look(3.8), end = look(8); return [dark[0] < 30, hit[0] > dark[0] + 60, mir[0] > 50 && mir[1] < 6, end[0] > dark[0] && end[0] < 80, c.getContext('webgl').getError()].join(); }); ok(film === 'true,true,true,true,0', `darkness, the flash, a picture that mirrors itself, and the stone left alone at the end (${film})`); await h.context().close();
    ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();

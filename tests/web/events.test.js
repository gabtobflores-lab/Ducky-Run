// Event cards (all free but Proton's and the Ducks') and the event boards: the most points made while one event was on, the best five on its page.
// Also: background preparation keeps out of the way while the player is doing something.   node tests/web/events.test.js   (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const { SOCIAL_MOCK } = require('./social-mock');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };
const NOGL = () => { const g = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return /webgl/.test(k) ? null : g.call(this, k, o); }; };
const foe = (ev, i, score) => ({ ev, pid: 'T:p' + i, alias: 'player' + i, name: 'P' + i, tier: 0, score, at: 1000 + i });
async function open(browser, seed) { const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } }), p = await ctx.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message)); await p.addInitScript(NOGL); if (seed) await p.addInitScript(SOCIAL_MOCK, seed); await p.goto(FILE); await p.waitForTimeout(700); return { ctx, p, errs }; }
(async () => {
  const browser = await chromium.launch();
  try {
    const { p, ctx, errs } = await open(browser, { me: { pid: 'T:me', alias: 'tester', user: '_me' }, profiles: [], crews: [], friends: [],
      events: [foe('aurora', 1, 300), foe('aurora', 2, 250), foe('aurora', 3, 200), foe('aurora', 4, 150), foe('aurora', 5, 100), foe('storm', 1, 90), foe('storm', 2, 999999)] });
    console.log('Event cards');
    ok(await p.evaluate(async () => { const P = CanvasRenderingContext2D.prototype, f = P.fillText, bad = []; let n = 0; P.fillText = function (...a) { n++; if (this.fillStyle instanceof CanvasGradient && (this.shadowBlur > 0 || this.shadowOffsetY) && !/, 0\)$/.test(this.shadowColor)) bad.push(a[0]); return f.apply(this, a); };
      const o = { score: 346, cols: 4, head: 'NORMAL', hot: true, verified: true, tiles: [['×8', 'BEST COMBO'], ['100,264', 'MIRROR SHARDS']], name: 'tester' }; for (const x of [{}, { gold: true }, { theme: 'purple' }, { event: 'aurora' }]) await scoreCard(Object.assign({}, o, x)); P.fillText = f; return n > 20 && !bad.length; }), 'no card draws lettering with a gradient and a shadow at once (iPhones put that shadow in the wrong place, cut off in a box)');
    ok(await p.evaluate(() => { runEv = null; const L = EVINFO.map(e => e[0]).filter(k => !cvEvOpen(k)).sort(); return L.join() === 'duck,light'; }), 'every event card is free except Proton and the Ducks');
    ok(await p.evaluate(() => { prof.st.ev.duck = 1; prof.st.ev.light = 1; const r = cvEvOpen('duck') && cvEvOpen('light'); prof.st.ev.duck = prof.st.ev.light = 0; return r; }), 'riding one of those two out opens its card');

    ok(await p.evaluate(() => { const keep = [prof.runs, prof.combo, wal.sh, fx.maxCombo, runEarned, runSec, runGot, runPrevBest, ent], bad = []; const chk = n => { for (const r of [true, false]) { const t = cardInfo(46, r).tiles, l = t.map(x => x[1]); if (t.length !== 4 || new Set(l).size !== 4 || t.some(x => /undefined|NaN|–/.test(x.join('')))) bad.push(n + r + JSON.stringify(t)); } };
      prof.runs = 1; prof.combo = 0; wal.sh = 0; fx.maxCombo = 0; runEarned = runSec = runGot = 0; runPrevBest = 0; chk('new'); fx.maxCombo = 8; runEarned = 85; chk('two'); prof.runs = 200; prof.combo = 12; runSec = 95; runGot = 40; runPrevBest = 30; wal.sh = 900; chk('all');
      [prof.runs, prof.combo, wal.sh, fx.maxCombo, runEarned, runSec, runGot, runPrevBest, ent] = keep; window.__bad = bad; return !bad.length; }), 'a score card always carries four different numbers, from the very first run on' + (await p.evaluate(() => window.__bad.join(' '))));
    console.log('Event boards');
    await p.waitForFunction(() => socRead(), null, { timeout: 15000 }); await p.evaluate(() => evFlush()); await p.waitForTimeout(300);
    ok(await p.evaluate(async () => (await evBoard('aurora', true)).map(e => e.score).join() === '300,250,200,150,100'), 'an event\'s page lists the five best');
    ok(await p.evaluate(async () => (await evBoard('storm', true)).length === 1), 'an impossible score is left out');
    await p.evaluate(async () => { mode = 'normal'; show('#menu', false); state = 'play'; reset(); runRanked = null; score = 40; wx.kind = 'aurora'; wx.phase = 'on'; wx.t = WX.aurora.dur - .001; wx.s0 = 15; score = 275; update(1 / 60); state = 'menu'; });
    ok(await p.evaluate(() => prof.st.evS.aurora === 260 && prof.st.evQ.aurora === 1), 'riding an event out records the points made while it was on');
    await p.evaluate(() => { evScored('aurora', 90); }); ok(await p.evaluate(() => prof.st.evS.aurora === 260), 'a lower one never replaces it');
    await p.evaluate(() => evFlush()); await p.waitForTimeout(500);
    ok(await p.evaluate(() => EVB.aurora.list.findIndex(e => e.me) === 1 && !prof.st.evQ.aurora && __soc.DB.EventScore['es_aurora_' + Array.from(new TextEncoder().encode('T:me'), b => b.toString(16).padStart(2, '0')).join('')].score === 260), 'it is sent after the run, and places second');
    ok(await p.evaluate(() => { const d = document.createElement('div'); d.innerHTML = evTopHTML('aurora'); return /WORLD TOP 5/.test(d.textContent) && /tester/.test(d.textContent) && /260/.test(d.textContent) && !/player5/.test(d.textContent); }), 'the event\'s page shows the five, you among them');
    ok(await p.evaluate(() => { const was = prof.st.evS.storm; mode = 'zen'; state = 'play'; reset(); wx.kind = 'storm'; wx.phase = 'on'; wx.t = WX.storm.dur - .001; score = 50; update(1 / 60); state = 'menu'; mode = 'normal'; return prof.st.evS.storm === was; }), 'Zen never counts');

    console.log('Crown');
    { const r = await p.evaluate(() => { const at = q => CRN.scene(q, 741, 1603), C = [.9, CRN.T0 + 3, CRN.T0 + 23, 28].map(q => { const c = CRN.cam(q); return { w: c.wide, D: c.D, e: c.e, r: c.ring, v: c.su[3] }; }), still = Math.max(...[4, 9, 14, 20].map(q => Math.max(...[0, 1, 2].map(i => Math.abs(CRN.cam(q).p[i] - CRN.cam(3.5).p[i]))))), as = [CRN.cam(6).asp, sky.width / sky.height], a = at(0).runs.reduce((n, x) => n + x[2], 0), b = at(9).dots;
      const H = [.2, .5, .9].map(asd => { const o = { asd, l: 2, ay0: -300, y: 0 }, S = []; let j = 0, p0 = null; for (let y = -300; y < BY; y += 4) { o.y = y; const s = astSpot(o); if (p0) j = Math.max(j, Math.hypot(s.x - p0.x, s.y - p0.y)); p0 = s; S.push([y, s]); } const e = S.filter(x => x[0] >= BY - 340); return { ok: e.every(([y, s]) => s.x === LX[2] && s.y === y && s.k === 1), small: S[2][1].k < .2, j }; });
      wx.kind = 'crown'; wx.phase = 'on'; wx.t = CRN.TA + .06; const k = CRN.quake(); wx.t = 1; const k0 = CRN.quake(); wx.kind = ''; wx.phase = ''; wx.t = 0; return { C, as, still, a, b, H, k, k0 }; });
      ok(r.C[0].w === 0 && r.C[0].D < 2 && r.C[0].r === 0, 'it opens on the share card\'s own shot, just above the Earth'); ok(r.C[1].w === 1 && r.C[1].D > 10 && r.C[1].r === 1 && r.a > 20 && r.b > 20, `then the camera is thrown back to the whole Earth and its ring (${r.a} pieces close up, then ${r.b} catching the light in the ring)`); ok(r.still === 0, 'and from there it does not move'); ok(r.C[1].e === 0 && r.C[2].e === 1 && r.C[2].v === 0 && r.C[3].v > .5, 'until the end: the Earth covers the sun, and then the sun comes out'); ok(Math.abs(r.as[0] - r.as[1]) < .001, 'the pieces and the sky share one camera, whatever the screen\'s shape'); ok(r.k > 3 && r.k0 === 0, 'it lands with a jolt, and is steady before');
      ok(r.H.every(h => h.small && h.ok), 'a rock that breaks away starts small and is exactly in its column well before the balls'); ok(r.H.every(h => h.j < 14), `and never jumps on the way (${Math.max(...r.H.map(h => h.j)).toFixed(1)} at most a step)`); }

    console.log('Quiet while you use it');
    ok(await p.evaluate(() => { busyT = 0; const a = calm(); document.body.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true })); const b = calm(); busyT = 0; state = 'menu'; openSheet('s'); const c = calm(); closeSheet(); return a && !b && !c; }), 'background work waits while a finger is down or a page is opening');
    ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
    await ctx.close();
    const o = await open(browser); await o.p.waitForTimeout(2600);
    ok(await o.p.evaluate(() => !!AB && srows.querySelectorAll('[data-sec="ach"]').length === 1 && !pSheet.classList.contains('on') && pSheet.style.visibility === ''), 'sound and the profile page are ready before the first tap');
    ok(!o.errs.length, 'no page errors on a fresh start'); await o.ctx.close();

    console.log('Supernova');
    { const gb = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] }), gp = await gb.newPage({ viewport: { width: 240, height: 520 } }), ge = []; gp.on('pageerror', e => ge.push(e.message)); await gp.goto(FILE); await gp.waitForTimeout(700); // with a GPU, on a small screen
      const r = await gp.evaluate(async () => { const X = V3FX.supernova, cv = document.getElementById('sky'); mode = 'normal'; show('#menu', false); state = 'play'; reset(); wx.kind = 'supernova'; wx.phase = 'on'; wx.t = 0; wx.a = 1;
        const look = async T => { for (let i = 40; i >= 0; i--) { wx.a = 1; wx.t = T - Math.min(i, 14) / 60; state = 'play'; things = []; draw(); if (i) await new Promise(r => setTimeout(r, 16)); } const gl = cv.getContext('webgl'), w = gl.drawingBufferWidth, h = gl.drawingBufferHeight, a = new Uint8Array(w * h * 4); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, a); let warm = 0; for (let i = 0; i < a.length; i += 4) if (a[i] > 150 && a[i] > a[i + 2] * 1.5) warm++; return { warm: warm / (w * h), err: gl.getError(), a, w, h }; };
        X.ready(); for (let i = 0; i < 100 && !X.art(); i++) await new Promise(r => setTimeout(r, 50)); const early = await look(14); wx.t = 2; const t0 = performance.now(); for (let i = 0; i < 1500 && !X.laid(); i++) { wx.t = 2; await new Promise(r => setTimeout(r, 10)); } const took = performance.now() - t0;
        const A = await look(14), B = await look(14.5); let d = 0; for (let i = 0; i < A.a.length; i += 4) if (Math.abs(A.a[i] - B.a[i]) > 24) d++; wx.kind = ''; wx.phase = ''; wx.t = 0; state = 'menu'; return { early: early.err, laid: X.laid(), took, warm: A.warm, err: A.err || B.err, moved: d / (A.w * A.h) }; });
      ok(r.early === 0, 'the sky is drawn even if the gas is not laid out yet'); ok(r.laid, `the gas is laid out (${(r.took / 1000).toFixed(1)} s)`); ok(r.warm > .04 && r.err === 0, `the blast is on screen, drawn live (${(r.warm * 100).toFixed(0)}% of the sky aflame)`); ok(r.moved > .04, `and it moves all the time (${(r.moved * 100).toFixed(0)}% of the sky changed in half a second)`);
      ok(await gp.evaluate(async () => { const X = V3FX.supernova, mix = X.mix, seen = []; X.mix = (...q) => { const p = q[2]; seen.push(p ? [p.v === q[1], q[1].tb, q[1].RN] : null); return mix(...q); }; reset(); wx.kind = 'supernova'; wx.phase = 'on'; wx.a = 1; wx.t = 8; state = 'play'; for (let i = 0; i < 70; i++) { things = []; update(1 / 60); state = 'play'; } for (let i = 0; i < 8; i++) { draw(); await new Promise(r => setTimeout(r, 30)); } seen.length = 0; try { for (const T of [12, 17]) { wx.t = T; for (let i = 0; i < 12; i++) { things = []; update(1 / 60); state = 'play'; skyQs = 1; draw(); } } } finally { X.mix = mix; }
        const s = seen.slice(4, 12).concat(seen.slice(16)); return s.length > 12 && s.every(Boolean) && s.every((q, i) => q[0] && (!i || q[1] > s[i - 1][1] && q[2] > s[i - 1][2])); }), 'the cloud is drawn anew in every single frame, as it is at that moment: no picture of it is shown twice');
      ok(await gp.evaluate(() => { const X = V3FX.supernova, U = T => ({ cam: [0, 0], ev: [1, T / WX.supernova.dur] }), a = X.view(U(9.3), 390, 844), b = X.view(U(10), 390, 844), c = X.view(U(25), 390, 844); return a.e === 0 && a.RN === 0 && b.RN > 1 && c.RN > b.RN && c.e > .99 && X.light.length === 0; }), 'nothing before the star goes; then it only ever grows'); ok(!ge.length, 'no page errors with the GPU' + (ge.length ? ': ' + ge.join(' | ') : '')); await gb.close(); }
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

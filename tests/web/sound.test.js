// What the game sounds like, measured: the audio is rendered offline, in step with the real game, in Chromium (Playwright).
//   node tests/web/sound.test.js           (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0; const out = [];
const ok = (cond, msg) => { if (cond) { passed++; out.push('  ok  ' + msg); } else { failed++; out.push('  FAIL ' + msg); } };

(async () => {
  const browser = await chromium.launch({ args: ['--autoplay-policy=no-user-gesture-required'] }), errs = [];
  const page = async () => { const p = await (await browser.newContext({ viewport: { width: 390, height: 844 } })).newPage(); p.on('pageerror', e => errs.push(e.message)); await p.addInitScript(() => { const raf = window.requestAnimationFrame; window.requestAnimationFrame = f => window.__stop ? 0 : raf.call(window, f); }); await p.goto(FILE); await p.waitForTimeout(500); return p; };
  // one event, rendered: loudness (dB) of every tenth of a second
  const render = (p, K, secs, snd = {}) => p.evaluate(async ([K, secs, snd]) => {
    window.__stop = true; draw = () => {}; prof.snd = { fx: snd.fx !== false, music: snd.music !== false }; const sr = 44100, off = new OfflineAudioContext(2, secs * sr, sr), go = () => OfflineAudioContext.prototype.resume.call(off);
    Object.defineProperty(off, 'state', { get: () => 'running' }); off.resume = () => Promise.resolve(); AB = null; ac = off; for (const n of Object.keys(AMBL)) delete AMBL[n]; audioGraph();
    mode = 'normal'; show('#menu', false); state = 'play'; reset(); wx.kind = K; wx.phase = 'on'; wx.t = 0; wx.a = 1; t = 40;
    const step = i => { const q = 128 / sr, at = Math.ceil((i + 1) / 60 / q) * q; if (at >= secs - q) return; off.suspend(at).then(() => { state = 'play'; things = []; if (wx.kind === K && wx.phase === 'on') update(1 / 60); state = 'play'; things = []; sndTick(1 / 60); step(i + 1); go(); }); }; step(0);
    const B = await off.startRendering(), L = B.getChannelData(0), R = B.getChannelData(1), n = sr / 10, db = []; let peak = 0, bad = 0; for (let i = 0; i + n <= L.length; i += n) { let s = 0; for (let j = i; j < i + n; j++) { const v = (L[j] + R[j]) / 2; if (!(v === v)) bad++; s += v * v; peak = Math.max(peak, Math.abs(L[j]), Math.abs(R[j])); } db.push(+(10 * Math.log10(s / n + 1e-12)).toFixed(1)); }
    return { db, peak, bad }; }, [K, secs, snd]);
  const mean = a => 10 * Math.log10(a.reduce((s, v) => s + Math.pow(10, v / 10), 0) / a.length);
  try {
    await Promise.all([
      (async () => { // the Supernova's score sits on the picture
        const p = await page(), r = await render(p, 'supernova', 12.4), d = r.db, top = d.indexOf(Math.max(...d)), hush = mean(d.slice(88, 90)), b = d[94] > d[95] ? d[94] : d[95];
        const hit = d.findIndex(v => v > d[top] - 2); // (the blast is noise, and stays within a decibel or so for half a second: which tenth of it is the very loudest is luck, but when it strikes is not)
        ok(hit >= 94 && hit <= 95 && top <= 99, `the blast is the loudest moment, and lands with the star (strikes at ${(hit / 10).toFixed(1)} s, loudest at ${(top / 10).toFixed(1)} s)`);
        ok(b - hush > 20, `a held breath just before it (${hush.toFixed(0)} dB, then ${b.toFixed(0)} dB)`);
        ok(mean(d.slice(20, 80)) > -48, `music and a heartbeat before it (${mean(d.slice(20, 80)).toFixed(0)} dB)`); ok(r.peak < .95 && !r.bad, `never clips (peak ${r.peak.toFixed(2)})`); })(),
      (async () => { // every event is heard, and the two switches are obeyed
        const p = await page(), silent = await p.evaluate(() => Object.keys(WX).filter(k => !EVMUS[k] && !WXNORM[k] && k !== 'alien')); ok(silent.length === 0 || silent.every(k => ['shrink'].includes(k)), `every event has music${silent.length ? ' (all but ' + silent + ', which leaves the game as it is)' : ''}`);
        for (const k of ['skybound', 'christmas', 'duck', 'autumn', 'prism', 'aqua', 'doomsday', 'dream']) { const r = await render(p, k, 4); const v = mean(r.db.slice(15, 40)); ok(v > -46 && v < -20 && r.peak < .6 && !r.bad, `${k} can be heard, at a comfortable level (${v.toFixed(0)} dB)`); }
        const m = await render(p, 'duck', 3, { fx: false, music: false }); ok(m.peak < 1e-4, `both switches off: silence (${m.peak.toExponential(1)})`); const f = await render(p, 'prism', 3, { fx: false }); ok(mean(f.db.slice(10)) > -50, 'music only, with the effects off'); })(),
      (async () => { // the plucked strings are in tune
        const p = await page(), c = await p.evaluate(async () => { const res = [], sr = 44100; for (const n of [45, 62, 74]) { const off = new OfflineAudioContext(1, sr * .7, sr); Object.defineProperty(off, 'state', { get: () => 'running' }); AB = null; ac = off; audioGraph(); AB.sc.gain.value = 1; pluck(mid(n), .04); const d = (await off.startRendering()).getChannelData(0); let best = 0, bc = 99; for (let c = -40; c <= 40; c += 2) { const w = 2 * Math.PI * mid(n) * Math.pow(2, c / 1200) / sr; let re = 0, im = 0; for (let i = 0; i < 16384; i++) { const v = d[6000 + i] * (.5 - .5 * Math.cos(2 * Math.PI * i / 16384)); re += v * Math.cos(w * i); im += v * Math.sin(w * i); } if (re * re + im * im > best) { best = re * re + im * im; bc = c; } } res.push(bc); } return res; });
        ok(c.every(x => Math.abs(x) <= 6), `the strings are in tune (${c.join(', ')} cents)`); })(),
      (async () => { // menus: one sound to a tap, none from the menus while playing; and the firefly gems roam
        const p = await page(); await p.evaluate(() => { prof.snd = { fx: true, music: false }; window.__n = []; for (const C of [OscillatorNode, AudioBufferSourceNode]) { const f = C.prototype.start; C.prototype.start = function (...a) { __n.push(performance.now()); return f.apply(this, a); }; } audioGraph(); draw = () => {}; });
        const heard = (f, wait = 420) => p.evaluate(async ([f, wait]) => { await new Promise(r => setTimeout(r, 350)); for (let i = 0; i < 40 && performance.now() - sndAt < 300; i++) await new Promise(r => setTimeout(r, 50)); /* (the last step's sound may come late on a busy machine) */ __n.length = 0; eval(f); await new Promise(r => setTimeout(r, wait)); const g = __n.map(x => x - __n[0]); return { n: g.length, late: g.filter(x => x > 150).length }; }, [f, wait]);
        const q = s => `document.querySelector('${s}').click()`, L = [['profile opens', q('#pfp')], ['another tab', q('#stabs [data-t="s"]')], ['the leaderboard tab', q('#stabs [data-t="l"]')], ['the profile tab', q('#stabs [data-t="p"]')], ['the sheet closes', q('#sdone')]], bad = [];
        for (const [n, f] of L) { const r = await heard(f); if (!r.n) bad.push(n + ': silent'); } ok(!bad.length, 'every menu step can be heard' + (bad.length ? ': ' + bad.join(', ') : ''));
        const tap = await heard("haptic('selection')"), both = await heard("beep(700, .1); haptic('selection')"), play = await heard("state = 'play'; haptic('selection'); state = 'menu'"); ok(tap.n === 1 && both.n === 1 && play.n === 0, `a tap makes one sound, never two, and none during play (${tap.n}, ${both.n}, ${play.n})`);
        const x = await p.evaluate(() => { window.__stop = true; mode = 'normal'; show('#menu', false); state = 'play'; reset(); t = 0; /* always the same part of its swing */ things = [{ k: 'g', l: 1, y: 0, row: 1, ph: 0, ff: true }]; const o = things[0], s = []; for (let i = 0; i < 90 && things.includes(o) && !o.got; i++) { update(1 / 60); state = 'play'; s.push(o.ex); } state = 'menu'; return { r: Math.max(...s) - Math.min(...s), lane: W / N }; });
        ok(x.r > x.lane * .5, `a firefly gem roams between the columns (${(x.r / x.lane).toFixed(1)} of a column)`); })(),
    ]);
    ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
  } catch (e) { failed++; out.push('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(out.join('\n') + `\n\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();

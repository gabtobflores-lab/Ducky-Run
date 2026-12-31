// Everything that follows a finger. In the game: the balls under a sliding finger, however fast it goes, with a second finger about, and after a pause.
// Then the switches that slide (columns, mode, the Survival vote), dragged very slowly with a real touch: the pill stays under the finger, nothing is chosen
// before the finger lets go, and a touch the phone takes away chooses nothing. Run against the real mirror.html.   node tests/web/slide.test.js   (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const { SOCIAL_MOCK } = require('./social-mock');
const { MATCH_MOCK } = require('./match-mock');
const FILE = 'file://' + path.resolve(process.env.GAME || path.join(__dirname, '../../mirror.html'));
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };
const NOGL = () => { const g = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return /webgl/.test(k) ? null : g.call(this, k, o); }; };
const seed = { me: { pid: 'T:me', alias: 'tester', user: '_me' }, friends: [], profiles: [], admin: { admins: [] }, duels: [], duelScores: [] };

(async () => {
  const browser = await chromium.launch(), ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, hasTouch: true, isMobile: true });
  await ctx.addInitScript(NOGL); await ctx.addInitScript(SOCIAL_MOCK, seed); await ctx.addInitScript(MATCH_MOCK, {});
  const p = await ctx.newPage(), errs = []; p.on('pageerror', e => errs.push(e.message)); const cdp = await ctx.newCDPSession(p);
  const touch = (type, x, y) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: type === 'touchEnd' || type === 'touchCancel' ? [] : [{ x, y, id: 1 }] });
  // one slow slide to the neighbouring segment: off = how far the pill was from the finger once it had caught up (px), early = something was chosen before the end
  const slide = async (sel, val, { stop = 1, end = 'touchEnd', every = '', wob = 4 } = {}) => {
    const g = await p.evaluate(([s, v]) => { const t = document.querySelector(s), r = t.getBoundingClientRect(), q = t.querySelector('.pill').getBoundingClientRect(); return { x: q.left + q.width / 2, y: q.top + q.height / 2, w: q.width, right: q.left + q.width / 2 < (r.left + r.right) / 2, from: eval(v) }; }, [sel, val]);
    const d = (g.right ? 1 : -1) * g.w * stop, N = 26; let off = 0, early = false; await touch('touchStart', g.x, g.y);
    for (let i = 1; i <= N; i++) { const x = g.x + d * i / N; await touch('touchMove', x, g.y + wob * Math.sin(i / 3)); if (every) await p.evaluate(every); await p.waitForTimeout(40);
      const [q, v] = await p.evaluate(([s, e]) => { const r = document.querySelector(s).querySelector('.pill').getBoundingClientRect(); return [r.left + r.width / 2, eval(e)]; }, [sel, val]); if (i > N * .6) off = Math.max(off, Math.abs(q - x)); if (v !== g.from) early = true; }
    await touch(end); await p.waitForTimeout(800); const [to, x] = await p.evaluate(([s, e]) => { const r = document.querySelector(s).querySelector('.pill').getBoundingClientRect(); return [eval(e), r.left + r.width / 2]; }, [sel, val]); return { from: g.from, to, off, early, moved: (x - g.x) / g.w * (g.right ? 1 : -1) }; };
  try {
    await p.goto(FILE); await p.waitForTimeout(1200);
    console.log('The menu');
    const C = '#menu .seg:not(#mode)'; let r = await slide(C, 'per');
    ok(!r.early && r.off < 5, `a slow slide on the columns: the pill stays under the finger (${r.off.toFixed(1)} px) and nothing is chosen on the way`); ok(r.to !== r.from && Math.abs(r.moved - 1) < .03, 'letting go chooses the other one, and the pill settles on it');
    r = await slide(C, 'per', { stop: .3 }); ok(r.to === r.from && Math.abs(r.moved) < .03, 'let go before half way, it goes back');
    r = await slide(C, 'per', { stop: .9, end: 'touchCancel' }); ok(!r.early && r.to === r.from && Math.abs(r.moved) < .03, 'a touch the phone takes away chooses nothing');
    r = await slide('#mode', 'mode', { wob: 7 }); ok(!r.early && r.off < 5 && r.to !== r.from, 'the mode switch does the same, with an unsteady finger');
    console.log('The Survival vote');
    await p.evaluate(() => document.querySelector('#duob').click()); await p.waitForTimeout(700); await p.evaluate(() => document.querySelector('[data-act=ptlive]').click());
    await p.waitForFunction(() => LV && LV.ph === 'lobby' && lvBots().length && document.querySelector('.lvcs'), null, { timeout: 20000 });
    r = await slide('.lvcs', 'lvMe().co', { every: 'for (const x of lvBots()) { x.vote = Math.random() * 5 | 0; x.co = 2 + (Math.random() * 2 | 0); } lvLobby();' });
    ok(!r.early && r.off < 5, `others voting all the while: the pill stays under the finger (${r.off.toFixed(1)} px) and nothing is chosen on the way`); ok(r.to !== r.from && Math.abs(r.moved - 1) < .03, 'letting go casts the vote');
    console.log('The Classic app icon');
    await p.reload(); await p.waitForTimeout(1200);
    { await p.evaluate(() => { Object.defineProperty(document, 'hidden', { value: false, configurable: true }); prof.sup.icon = 'classic'; openSheet('s'); }); await p.waitForTimeout(1500);
      const at = await p.evaluate(async () => { document.querySelector('[data-sec=icons]').scrollIntoView({ block: 'center' }); await new Promise(r => setTimeout(r, 700)); const r = document.querySelector('.icsw .icpages').getBoundingClientRect(); return [r.x + 31, r.y + 31]; });
      const st = () => p.evaluate(() => { const T = document.querySelector('.icsw'), [a, b] = [...T.querySelectorAll('.icp')].map(n => { const r = n.getBoundingClientRect(); return [r.x, r.width, +getComputedStyle(n).opacity]; }); return { v: T.dataset.v, gap: b[0] - a[0] - a[1], a, b, tab: sTab, top: srows.scrollTop }; }), T = (type, x) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: x === undefined ? [] : [{ x: at[0] + x, y: at[1], id: 1 }] });
      const s0 = await st(); await T('touchStart', 20); await T('touchMove', 11); await T('touchMove', 10); const g = []; for (const d of [12, 25, 37]) { await T('touchMove', 10 - d); await p.waitForTimeout(30); g.push(await st()); }
      ok(g.every((s, i) => s.gap > 3 && Math.abs(s.a[0] + s.a[1] / 2 - at[0] + [12, 25, 37][i]) < 1.5), `both icons stay whole, side by side, under the finger (gaps ${g.map(s => s.gap.toFixed(1)).join(' ')} px)`);
      await p.evaluate(() => { const T = document.querySelector('.icsw'), t0 = performance.now(); window.__s = []; (function f() { __s.push([performance.now() - t0, icNow(T)]); if (performance.now() - t0 < 900) requestAnimationFrame(f); })(); }); await T('touchEnd'); await p.waitForTimeout(1000);
      const j = await p.evaluate(() => { let m = 0; for (let i = 1; i < __s.length; i++) { const dt = Math.max(16, __s[i][0] - __s[i - 1][0]); m = Math.max(m, Math.abs(__s[i][1] - __s[i - 1][1]) / dt); } return [m * 16, __s[__s.length - 1][1]]; }), s1 = await st(); ok(j[0] < .2 && j[1] === 1 && s1.v === 'modern' && s1.b[2] === 1 && s1.a[2] === 0 && s1.tab === 's', `on release it glides on to Modern without a jump (at most ${(j[0] * 100).toFixed(0)}% of the way in one frame), and the page behind stays`);
      await p.evaluate(() => renderSheet()); const s2 = await st(); ok(s2.v === 'modern' && s2.b[2] === 1, 'a refresh keeps the icon that is on show'); await p.evaluate(() => { prof.sup.icon = 'modern'; renderSheet(); }); await p.touchscreen.tap(at[0], at[1]); await p.waitForTimeout(900); const s3 = await st(); ok(s2.v === 'modern' && s3.v === 'classic' && s3.a[2] === 1, 'a tap on the icon in use shows the other one'); ok(s0.v === 'classic', 'it opens on the icon in use'); }
    console.log('Sliding in the game');
    await p.reload(); await p.waitForTimeout(1200);
    const F = new Map(), send = (type) => cdp.send('Input.dispatchTouchEvent', { type, touchPoints: [...F].map(([id, [x, y]]) => ({ x, y, id })) }); // several fingers at once
    const down = async (id, x, y = 700) => { F.set(id, [x, y]); await send('touchStart'); }, go = async (id, x, y = 700) => { F.set(id, [x, y]); await send('touchMove'); }, up = async (id, how = 'touchEnd') => { const q = F.get(id); F.delete(id); await cdp.send('Input.dispatchTouchEvent', { type: how, touchPoints: F.size ? [{ x: q[0], y: q[1], id }] : [] }); }; // (with other fingers still down, the point named is the one that lifts)
    await p.evaluate(() => { window.__edge = []; const n = Capacitor.nativePromise; Capacitor.nativePromise = (a, b, o) => { if (b === 'playing') { __edge.push(o.on); return Promise.resolve({}); } return n(a, b, o); }; ctl = 'slide'; mode = 'infinite'; per = 3; layout(); show('#menu', false); state = 'play'; reset(); wx.cool = 1e9; window.die = () => {}; window.__log = []; const s = setPos; window.setPos = (...a) => { const o = pos; s(...a); if (pos !== o) __log.push(pos); }; const h = setHalf; window.setHalf = (...a) => { const o = SH.hp; h(...a); if (SH.hp !== o) __log.push(SH.hp); }; window.__x = g => ((g * W / N) * scale + offX) / dpr + VX; });
    const [x0, x1] = await p.evaluate(() => [__x(0), __x(1)]), X = g => x0 + (x1 - x0) * g, P = () => p.evaluate(() => pos), log = () => p.evaluate(() => { const l = __log; window.__log = []; return l; }); // X: where a finger at column g is on the screen
    const put = async g => { if (F.has(1)) await up(1); await down(1, X(g)); };
    await put(.5); const a0 = await P(); await go(1, X(2.08)); const a1 = await P(); await go(1, X(.94)); const a2 = await P(); ok(a0 === 0 && a1 === 2 && a2 === 0, `a flick two columns away that ends right at a column's edge takes the balls there and back (${a0} ${a1} ${a2})`);
    await put(1.5); await go(1, X(.05)); const b1 = await P(); await go(1, X(2.5)); await go(1, Math.max(0, X(-.2))); const b2 = await P(); await go(1, X(3.5)); await go(1, Math.min(389, X(6.2))); const b3 = await P(); ok(b1 === 0 && b2 === 0 && b3 === 0, `a quick slide to the very edge of the screen reaches the outer column, on both sides (${b1} ${b2} ${b3})`);
    await put(.5); await log(); for (let i = 0; i < 40; i++) await go(1, X(1 + .13 * Math.sin(i * 1.7))); const c1 = (await log()).length; ok(c1 <= 1, `a finger resting on the line between two columns never makes them flicker (${c1} changes)`);
    await put(.5); await down(2, X(4.5)); const d1 = await P(); await up(2); await p.waitForTimeout(60); const d2 = await P(); await go(1, X(.55)); const d3 = await P(); await go(1, X(2.5)); const d4 = await P(); ok(d1 === 1 && d2 === 1 && d3 === 1 && d4 === 2, `a second finger leads while it is there; when it lifts nothing jumps, and the first one leads again as soon as it moves (${d1} ${d2} ${d3} ${d4})`);
    await put(.5); await down(2, X(.6), 760); await go(1, X(2.5)); const e1 = await P(); await go(1, X(1.5)); const e2 = await P(); await up(2); await go(1, X(2.5)); const e3 = await P(); await up(1); ok(e1 === 2 && e2 === 1 && e3 === 2, `a finger that only rests on the screen never blocks the one that slides (${e1} ${e2} ${e3})`);
    await put(.5); await up(1, 'touchCancel'); await down(1, X(2.5)); const f1 = await P(); await up(1); ok(f1 === 2, 'after a touch the phone took away, the next one works at once');
    await put(.5); await p.evaluate(() => { resumeT = .5; }); await go(1, X(2.4)); const g1 = await P(); await p.waitForFunction(() => resumeT <= 0, null, { timeout: 9000 }); await p.waitForTimeout(120); const g2 = await P(); await up(1); ok(g1 === 0 && g2 === 2, `a finger waiting still while the countdown runs has the balls with it from the first moment (${g1} ${g2})`);
    await put(.5); const k = await p.evaluate(() => { const was = BH.st, tr = bhTry, c = document.getElementById('c'), ev = (n, id, g) => (n === 'pointerdown' ? c : window).dispatchEvent(new PointerEvent(n, { pointerId: id, pointerType: 'touch', clientX: __x(g), clientY: 700, bubbles: true, cancelable: true })); // (all within one frame)
      bhTry = () => true; BH.st = 'esc'; ev('pointerdown', 77, 1.5); ev('pointermove', 77, 2.5); const a = pos; BH.st = was; bhTry = tr; ev('pointermove', 77, 2.45); const b = pos; ev('pointerup', 77, 2.45); return [a, b]; }); await up(1); ok(k[0] === 0 && k[1] === 2, `pushing away from the black hole with a sliding finger never moves the balls; once free, they follow it again (${k})`);
    const fuzz = async half => { let bad = 0, seed = half ? 11 : 5; const rnd = () => (seed = seed * 16807 % 2147483647) / 2147483647; await p.evaluate(h => { if (h) { wx.kind = 'shrink'; wx.phase = 'on'; wx.t = 1; wx.a = wx.p = 1; window.shEnd = () => {}; shStart(); } }, half); if (half) await p.waitForFunction(() => shSmall(), null, { timeout: 9000 }); await put(.5);
      for (let i = 0; i < 160; i++) { const g = rnd() * 6; if (half) await p.evaluate(() => { wx.t = 1; }); await go(1, X(g)); const r = await p.evaluate(([v, h]) => { if (h && !shSmall()) return false; const n = h ? per * 2 : per, q = h ? v * 2 : v, c = h ? SH.hp : pos, at = l => q > l - .17 && q < l + 1.17; return at(c) || at(n * 2 - 1 - c); }, [g, half]); if (!r) bad++; } await up(1); return bad; };
    const h1 = await fuzz(false); ok(h1 === 0, `160 wild moves: a ball is under the finger after every one (${h1} missed)`); const h2 = await fuzz(true); ok(h2 === 0, `the same with the small balls of Pocket Size (${h2} missed)`);
    const ed = await p.evaluate(async () => { const w = () => new Promise(r => setTimeout(r, 400)); state = 'menu'; await w(); return __edge; }); ok('' + ed === 'true,false', `the app hears when play starts and stops, to keep the screen's edges for the game only then (${ed})`);
    ok(!errs.length, 'no script errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
  } catch (e) { ok(false, 'stopped: ' + e.message.split('\n')[0]); }
  await browser.close(); console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

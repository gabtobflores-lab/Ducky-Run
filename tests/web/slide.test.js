// The switches that slide (columns, mode, the Survival vote), dragged very slowly with a real touch: the pill stays under the finger, nothing is chosen
// before the finger lets go, and a touch the phone takes away chooses nothing. Run against the real mirror.html.   node tests/web/slide.test.js   (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const { SOCIAL_MOCK } = require('./social-mock');
const { MATCH_MOCK } = require('./match-mock');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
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
    ok(!errs.length, 'no script errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
  } catch (e) { ok(false, 'stopped: ' + e.message.split('\n')[0]); }
  await browser.close(); console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

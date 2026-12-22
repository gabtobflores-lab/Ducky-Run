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
    ok(await p.evaluate(() => { runEv = null; const L = EVINFO.map(e => e[0]).filter(k => !cvEvOpen(k)).sort(); return L.join() === 'duck,light'; }), 'every event card is free except Proton and the Ducks');
    ok(await p.evaluate(() => { prof.st.ev.duck = 1; prof.st.ev.light = 1; const r = cvEvOpen('duck') && cvEvOpen('light'); prof.st.ev.duck = prof.st.ev.light = 0; return r; }), 'riding one of those two out opens its card');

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

    console.log('Quiet while you use it');
    ok(await p.evaluate(() => { busyT = 0; const a = calm(); document.body.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true })); const b = calm(); busyT = 0; state = 'menu'; openSheet('s'); const c = calm(); closeSheet(); return a && !b && !c; }), 'background work waits while a finger is down or a page is opening');
    ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
    await ctx.close();
    const o = await open(browser); await o.p.waitForTimeout(2600);
    ok(await o.p.evaluate(() => !!AB && srows.querySelectorAll('[data-sec="ach"]').length === 1 && !pSheet.classList.contains('on') && pSheet.style.visibility === ''), 'sound and the profile page are ready before the first tap');
    ok(!o.errs.length, 'no page errors on a fresh start'); await o.ctx.close();
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

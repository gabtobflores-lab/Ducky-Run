// The native Liquid Glass chrome (GLASS in mirror.html), checked against the real game in Chromium (Playwright).
//   node tests/web/glass.test.js            (exit code 0 = all passed)
// A stand-in for the iPhone app records every Glass.set list the page sends and answers { ok: true }, as the app does on iOS 26.
// It checks: the lists carry each round button's true place (getBoundingClientRect) and look; buttons show only once settled and
// hide while covered, moving or gone; nothing is sent while nothing changes; window.__glassTap clicks the right HTML button;
// and without the app's native-glass class (a browser, older iOS) nothing runs at all. What only a device or simulator can show
// (the real material, the overlay's taps and hit testing, VoiceOver and XCUITest) is listed in the report and covered by CI.
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');

let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };

const NATIVE = glass => {
  if (glass) window.__nativeGlass = 1; // what the app's start-up script does on iOS 26
  window.__calls = []; window.__glass = [];
  window.Capacitor = { isNativePlatform: () => true, nativePromise: (plugin, method, opts) => {
    if (plugin === 'Glass') { window.__glass.push({ t: performance.now(), list: JSON.parse(JSON.stringify(opts.controls)) }); return Promise.resolve({ ok: true }); }
    window.__calls.push({ plugin, method });
    if (plugin === 'Preferences' && method === 'get') return Promise.resolve({ value: null });
    if (plugin === 'GameCenter' && (method === 'signIn' || method === 'player')) return Promise.resolve({ authenticated: false });
    if (plugin === 'App' && method === 'copyImage') return Promise.resolve({ copied: true });
    return Promise.resolve({});
  } };
};

async function page(browser, glass = true, vp = { width: 390, height: 844 }) {
  const ctx = await browser.newContext({ viewport: vp });
  await ctx.addInitScript(NATIVE, glass);
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto(FILE); await p.waitForTimeout(1500);
  await p.evaluate(() => { const realDie = die; window.__god = false; die = function (...a) { if (window.__god) return; return realDie.apply(this, a); };
    window.__crash = () => { const g = window.__god; window.__god = false; die(bx[0], BY, 0, null); window.__god = g; }; });
  return { p, errs, ctx };
}
const until = (p, fn, arg, ms = 15000) => p.waitForFunction(fn, arg, { timeout: ms, polling: 50 }).then(() => true, () => false);
// the latest list's entry for a control, and the control's real rect
const entry = (p, id) => p.evaluate(id => { const L = window.__glass.length ? window.__glass[window.__glass.length - 1].list : []; return L.find(c => c.id === id) || null; }, id);
const shown = (p, id, on = true) => until(p, ([id, on]) => { const L = window.__glass.length ? window.__glass[window.__glass.length - 1].list : []; const c = L.find(c => c.id === id); return on ? !!(c && c.shown) : !c || !c.shown; }, [id, on]);
const rectOf = (p, sel) => p.evaluate(sel => { const r = document.querySelector(sel).getBoundingClientRect(); return { x: r.left, y: r.top, w: r.width, h: r.height }; }, sel);
const near = (a, b) => a && b && ['x', 'y', 'w', 'h'].every(k => Math.abs(a[k] - b[k]) <= 1);
const fmt = r => r ? `${r.x},${r.y} ${r.w}x${r.h}` : 'none';
async function checkPlace(p, id, sel, what) { const e = await entry(p, id), r = await rectOf(p, sel); ok(near(e, r), `${what}: the list has its real place (${fmt(e)} vs ${fmt(r)})`); return e; }

(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  try {
    console.log('Home Screen: the Daily calendar and the profile picture');
    { const { p, errs, ctx } = await page(browser);
      ok(await shown(p, 'dcal') && await shown(p, 'pfp'), 'both round buttons are sent as shown once the menu settles');
      const d = await checkPlace(p, 'dcal', '#dcal', 'Daily calendar');
      ok(d && d.shape === 'circle' && d.sym === 'calendar' && Array.isArray(d.tint) && d.tint.length === 4 && d.tint[3] > 0 && d.tint[3] < .5, `Daily calendar: a circle, an SF Symbol, a slight tint (${JSON.stringify(d && { shape: d.shape, sym: d.sym, tint: d.tint })})`);
      const f = await checkPlace(p, 'pfp', '#pfp', 'Profile picture');
      ok(f && (f.av || f.img !== undefined) && f.badge && f.badge.sym === 'trophy.fill', 'Profile picture: carries the avatar and the trophy badge');
      ok(await until(p, () => document.querySelector('#dcal').classList.contains('gx-on') && document.querySelector('#pfp').classList.contains('gx-on')), 'after the native glass fades in, the HTML look steps aside (.gx-on)');
      const lab = await p.evaluate(() => document.querySelector('#pfp').getAttribute('aria-label'));
      ok(/profile and leaderboard/i.test(lab), `the HTML button keeps its label for VoiceOver and the UI tests (${lab})`);
      // idle: nothing is sent
      const n0 = await p.evaluate(() => window.__glass.length); await p.waitForTimeout(2500); const n1 = await p.evaluate(() => window.__glass.length);
      ok(n1 === n0, `nothing is sent while nothing changes (${n1 - n0} lists in 2.5 s)`);
      const imgSent = await p.evaluate(() => window.__glass.filter(g => g.list.some(c => c.id === 'pfp' && 'img' in c)).length);
      ok(imgSent <= 1, `the profile picture is sent once, not with every list (${imgSent})`);
      // a tap on the native profile button opens the profile, as a finger on the HTML button does
      ok(await p.evaluate(() => window.__glassTap('pfp')) === true, '__glassTap(pfp) answers true');
      ok(await until(p, () => document.querySelector('#sheet').classList.contains('on')), '__glassTap(pfp) clicks the HTML profile button: the profile sheet opens');
      ok(await shown(p, 'pfp', false) && await shown(p, 'dcal', false), 'with the profile sheet over the menu, the native buttons hide');
      ok(await p.evaluate(() => !document.querySelector('#pfp').classList.contains('gx-on')), 'and the HTML look comes back underneath');
      await p.evaluate(() => closeSheet()); ok(await shown(p, 'pfp') && await shown(p, 'dcal'), 'the sheet closed: both come back');
      // the window turns or resizes: the places follow
      await p.setViewportSize({ width: 430, height: 932 }); await p.waitForTimeout(100);
      ok(await until(p, () => { const L = window.__glass[window.__glass.length - 1].list, c = L.find(c => c.id === 'pfp'), r = document.querySelector('#pfp').getBoundingClientRect(); return c.shown && Math.abs(c.x - r.left) < 1 && Math.abs(c.y - r.top) < 1; }), 'after a resize the profile button is sent at its new place');
      // the menu shrinks with CSS zoom on short screens: the place still matches the screen
      await p.setViewportSize({ width: 375, height: 560 }); await p.waitForTimeout(800);
      const z = await p.evaluate(() => document.querySelector('#menu').style.zoom);
      ok(await until(p, () => { const L = window.__glass[window.__glass.length - 1].list, c = L.find(c => c.id === 'dcal'), r = document.querySelector('#dcal').getBoundingClientRect(); return c.shown && Math.abs(c.x - r.left) < 1 && Math.abs(c.y - r.top) < 1 && Math.abs(c.w - r.width) < 1; }), `with the menu zoomed (${z || 'no zoom'}) the calendar's place matches the screen`);
      ok(await p.evaluate(() => GLASS.zoomFix === false), 'Chromium reports zoomed rects already (no zoom correction)');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('A run: the pause button; the crash screen: share; the share screen');
    { const { p, errs, ctx } = await page(browser);
      await p.evaluate(() => { mode = 'normal'; sliderV = 50; diff = SECT_DIFF[2]; startGame(); window.__god = true; });
      ok(await shown(p, 'dcal', false) && await shown(p, 'pfp', false), 'the menu leaves: its buttons are hidden');
      ok(await shown(p, 'pbtn', true), 'in the run the pause button is sent as shown');
      await checkPlace(p, 'pbtn', '#pbtn', 'Pause');
      const pb = await entry(p, 'pbtn'); ok(pb.sym === 'pause.fill' && pb.shape === 'circle', 'Pause: pause.fill in a circle');
      const n0 = await p.evaluate(() => window.__glass.length); await p.waitForTimeout(2500); const n1 = await p.evaluate(() => window.__glass.length);
      ok(n1 - n0 <= 1, `while playing, no per-frame traffic (${n1 - n0} lists in 2.5 s)`);
      ok(await p.evaluate(() => window.__glassTap('pbtn')), '__glassTap(pbtn) answers true');
      ok(await until(p, () => state === 'paused'), '__glassTap(pbtn) pauses the run');
      ok(await shown(p, 'pbtn', false), 'paused: the pause button hides');
      const fade = await p.evaluate(() => { const g = window.__glass.find(g => g.list.some(c => c.id === 'pbtn' && !c.shown)); return g && g.list.find(c => c.id === 'pbtn').fade; });
      ok(fade > 0, `it fades out with its screen (fade ${fade}s)`);
      await p.evaluate(() => resumeGame()); await until(p, () => state === 'play' && resumeT <= 0, null, 10000);
      ok(await shown(p, 'pbtn', true), 'resumed: the pause button is back');
      await p.evaluate(() => window.__crash());
      ok(await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')), 'the run ends');
      ok(await shown(p, 'pbtn', false), 'the pause button is gone');
      ok(await shown(p, 'oshare', true), 'the crash screen\'s share button is sent once it has settled');
      await checkPlace(p, 'oshare', '#oshare', 'Share');
      // a run's unlock offer can slide up over the crash screen: close it if it is there
      await p.evaluate(() => { try { if (document.querySelector('#unl').classList.contains('on')) closeUnlock(); } catch (e) {} }); await p.waitForTimeout(700);
      ok(await p.evaluate(() => window.__glassTap('oshare')), '__glassTap(oshare) answers true');
      ok(await until(p, () => document.querySelector('#cardv').classList.contains('open')), '__glassTap(oshare) opens the share screen');
      ok(await shown(p, 'oshare', false), 'the share screen covers the crash screen: its share button hides');
      for (const [id, sel] of [['cvclose', '#cvclose'], ['cvcopy', '#cvcopy .cvic'], ['cvsave', '#cvsave .cvic'], ['cvmore', '#cvmore .cvic']]) {
        ok(await shown(p, id, true), `${id} is sent once the sheet has slid up and settled`); await checkPlace(p, id, sel, id); }
      ok(!(await entry(p, 'cvsend')), 'Send to Contacts keeps its PLAY-style capsule (no native glass)');
      await until(p, () => cvData, null, 10000);
      ok(await p.evaluate(() => window.__glassTap('cvcopy')), '__glassTap(cvcopy) answers true');
      ok(await until(p, () => window.__calls.some(c => c.method === 'copyImage')), '__glassTap(cvcopy) clicks Copy Image (the app is asked to copy the picture)');
      ok(await until(p, () => /copied/.test(document.querySelector('#cvmsg').textContent)), 'the share screen confirms the copy');
      { // the cards, in three neat categories
        const cats = await p.evaluate(() => [...document.querySelectorAll('#cvseg button')].map(b => b.textContent)); ok(cats[0] === 'Standard' && cats[1] === 'Events' && (cats.length === 2 || cats[2] === 'Others'), `the cards come in categories: ${cats.join(', ')}`);
        const chips = i => p.evaluate(i => [...document.querySelectorAll(`#cvrows .cvev[data-i="${i}"] button`)].map(b => [b.dataset.k, b.classList.contains('lock'), b.classList.contains('on')]), i);
        const st = await chips(0); ok(st.map(x => x[0]).join() === 'classic,gold,purple' && st.filter(x => x[2]).length === 1, 'Standard holds Standard, Gold and VIP');
        ok((await chips(1)).length === await p.evaluate(() => cvEvKeys().length), 'Events holds every event with a card');
        if (st[1][1]) { await p.evaluate(() => document.querySelector('#cvrows [data-k="gold"]').click()); ok(await p.evaluate(() => /Supporter/.test(document.querySelector('#cvmsg').textContent) && cvVar(cvCards[0]).key === 'classic'), 'a card you don\'t have stays locked and says what it comes with'); }
        await p.evaluate(() => { ent = 4; vip = true; closeFsh(cardv); }); await p.waitForTimeout(700); await p.evaluate(() => shareScore(120)); await until(p, () => document.querySelector('#cardv').classList.contains('open') && cvCards.length > 1 && !cvS.raf, null, 6000);
        await p.evaluate(() => document.querySelector('#cvrows [data-k="purple"]').click()); await p.waitForTimeout(900); ok(await p.evaluate(() => cvKey(cvCards[0]) === 'std:purple' && cvIdx === 0 && !!cvPicAt(0) && cvStage.children[0].dataset.vk === 'std:purple'), 'choosing VIP deals its card');
        await p.click('#cvseg button:nth-of-type(2)'); await until(p, () => cvIdx === 1 && !cvS.raf, null, 5000); ok(await p.evaluate(() => document.querySelector('#cvrows .cvev.on').dataset.i === '1' && document.querySelector('#cvseg button.on').textContent === 'Events' && getComputedStyle(document.querySelector('#cvrows .cvev[data-i="0"]')).visibility === 'hidden'), 'a tap on Events goes there, with its own row of cards');
        await p.click('#cvseg button:nth-of-type(1)'); await until(p, () => cvIdx === 0 && !cvS.raf, null, 5000); ok(await p.evaluate(() => cvStage.children[0].dataset.vk === 'std:purple'), 'and each category remembers the card chosen in it');
        await p.evaluate(() => { ent = 0; vip = false; }); }
      ok(await p.evaluate(() => window.__glassTap('nope')) === false, 'an unknown id does nothing');
      await p.waitForTimeout(400);
      ok(await p.evaluate(() => window.__glassTap('cvclose')), '__glassTap(cvclose) answers true');
      ok(await shown(p, 'cvclose', false) && await shown(p, 'cvcopy', false), 'closing: the share screen\'s glass goes at once (the sheet slides away)');
      ok(await until(p, () => !document.querySelector('#cardv').classList.contains('open')), 'the share screen closes');
      ok(await shown(p, 'oshare', true), 'the crash screen\'s share button comes back');
      // the app hid everything (the window turned): the page goes back to the HTML look and sends again
      await p.evaluate(() => window.__glassReset());
      ok(await p.evaluate(() => !document.querySelector('#oshare').classList.contains('gx-on')), '__glassReset: the HTML look is back at once');
      ok(await until(p, () => { const L = window.__glass[window.__glass.length - 1].list; return L.some(c => c.id === 'oshare' && c.shown); }), '__glassReset: the share button is sent again');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Play together: the labels that say what works offline, and nothing else');
    { const { p, errs, ctx } = await page(browser);
      await p.evaluate(() => ptOpen());
      for (const [id, sym, t] of [['ptsame', 'checkmark', 'Works offline'], ['ptduel', 'wifi', 'Online'], ['ptlive', 'wifi', 'Online']]) {
        ok(await shown(p, id, true), `${id} is sent once the sheet has settled`); const e = await checkPlace(p, id, `.ptt[data-act=${id}] .ptn`, id);
        ok(e && e.shape === 'capsule' && e.sym === sym && e.title === t && e.ts > 9 && e.ts < 16, `${id}: a capsule with ${sym} and \u201c${t}\u201d (${JSON.stringify(e && { shape: e.shape, sym: e.sym, title: e.title, ts: e.ts })})`); }
      ok(await until(p, () => [...document.querySelectorAll('#pthome .ptn')].every(e => e.classList.contains('gx-on'))), 'the drawn labels step aside for Apple\u2019s');
      ok(await p.evaluate(() => window.__glass[window.__glass.length - 1].list.filter(c => c.shown).every(c => /^pt(same|duel|live)$/.test(c.id))), 'nothing else on the sheet is glass');
      ok(await p.evaluate(() => window.__glassTap('ptduel')), 'a tap on a label counts as a tap on its tile');
      ok(await until(p, () => document.querySelector('#ptduel').classList.contains('on')) && await shown(p, 'ptduel', false) && await shown(p, 'ptsame', false), 'on the duel page the labels are gone');
      await p.evaluate(() => ptGo('home')); ok(await shown(p, 'ptlive', true), 'back again: they return');
      await p.evaluate(() => ptClose()); ok(await shown(p, 'ptlive', false), 'the sheet closed: gone');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('A browser, or iOS before 26: nothing runs');
    { const { p, errs, ctx } = await page(browser, false);
      await p.waitForTimeout(1500);
      const r = await p.evaluate(() => ({ sent: window.__glass.length, tap: typeof window.__glassTap, gx: document.querySelectorAll('.gx-on').length, on: GLASS.on }));
      ok(r.sent === 0 && r.tap === 'undefined' && r.gx === 0 && r.on === false, `no lists, no tap hook, no hidden looks (${JSON.stringify(r)})`);
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();

// The profile's shelf of event scenes and the page a scene grows into, checked in the real game in Chromium (Playwright).
//   node tests/web/scenes.test.js           (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };

(async () => {
  const browser = await chromium.launch();
  try {
    const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, hasTouch: true }), p = await ctx.newPage(), errs = [];
    p.on('pageerror', e => errs.push(e.message)); await p.goto(FILE); await p.waitForTimeout(600);
    await p.evaluate(() => { Object.assign(prof.st.ev, { crown: 3, storm: 14, aurora: 9 }); prof.st.evh.crown = 2; prof.st.died.crown = 1; openSheet('p'); });
    await p.waitForTimeout(2600); await p.evaluate(() => srows.querySelector('.evsh').scrollIntoView({ block: 'center' }));
    await p.waitForFunction(() => [...srows.querySelectorAll('.evt canvas')].every(c => c._k) && Object.keys(prof.evRev || {}).length >= 3, null, { timeout: 40000 }).catch(() => {}); await p.waitForTimeout(1200); // the pictures are made one at a time: wait for them, not for a clock
    const s = await p.evaluate(() => ({ n: srows.querySelectorAll('.evt').length, all: evScenes().length, un: srows.querySelectorAll('.evt.un').length, head: srows.querySelector('.evsh h3 small').textContent, first: [...srows.querySelectorAll('.evt')].slice(0, 3).map(b => b.dataset.k),
      drawn: [...srows.querySelectorAll('.evt canvas')].filter(c => c._k).length, rev: Object.keys(prof.evRev).sort().join(), mys: srows.querySelector('.evt[data-k=light]').textContent + '|' + srows.querySelector('.evt[data-k=light]').getAttribute('aria-label'), html: srows.querySelector('.evsh').innerHTML.match(/Photon|Proton/) !== null }));
    console.log('The shelf');
    ok(s.n === s.all && s.n > 10, `a tile for every event with a scene (${s.n})`);
    ok(s.un === s.n - 3 && s.head === `3 of ${s.n}`, `three seen, the rest locked (${s.head})`);
    ok(s.first.join() === 'crown,aurora,storm', `yours come first, the rarest in front (${s.first})`);
    ok(s.drawn === s.n, `every tile has its picture (${s.drawn})`);
    ok(s.rev === 'aurora,crown,storm', `the ones just earned have been unveiled, once (${s.rev})`);
    ok(/^\?\?\?\|A mystery event/.test(s.mys) && !s.html, `Photon stays a mystery (${s.mys})`);
    console.log('The page');
    const open = async k => { await p.evaluate(k => srows.querySelector(`.evt[data-k=${k}]`).scrollIntoView({ inline: 'center', block: 'nearest' }), k); await p.waitForTimeout(250); await p.tap(`.evt[data-k=${k}]`); await p.waitForFunction(() => evpg.classList.contains('live'), null, { timeout: 15000 }).catch(() => {}); };
    const shut = () => p.waitForFunction(() => !evpg.classList.contains('on'), null, { timeout: 15000 }).catch(() => {});
    const st = () => p.evaluate(() => ({ on: evpg.classList.contains('on'), text: evC.querySelector('.evin').innerText.replace(/\s+/g, ' '), share: !!evC.querySelector('.evb'), hidden: [...srows.querySelectorAll('.evt')].filter(t => t.style.visibility).length, ghosts: evpg.querySelectorAll('.gh').length }));
    await open('crown'); let a = await st();
    ok(a.on && /Crown/.test(a.text) && /3 Ridden out/i.test(a.text) && /2 On Hard or up/i.test(a.text) && /1 Crashes/i.test(a.text) && a.share, `a tap opens the scene with your numbers (${a.text.slice(0, 40)}…)`);
    ok(a.hidden === 1 && a.ghosts === 0, 'its tile is lifted out of the shelf meanwhile');
    { const r = await p.evaluate(() => { const c = evC.getBoundingClientRect(), i = evC.querySelector('.evin').getBoundingClientRect(); return i.top > c.top && i.bottom < c.bottom && c.left >= 0 && c.right <= innerWidth && c.top >= 0 && c.bottom <= innerHeight; }); ok(r, 'the page and its words fit the screen'); }
    await p.keyboard.press('Escape'); await shut(); a = await st();
    ok(!a.on && a.hidden === 0 && a.ghosts === 0 && await p.evaluate(() => pSheet.classList.contains('open')), 'Escape folds it back into its tile, and the profile stays open');
    await open('storm'); await p.mouse.move(195, 250); await p.mouse.down(); await p.mouse.move(200, 330, { steps: 4 }); await p.mouse.move(200, 430, { steps: 4 }); await p.mouse.up(); await shut(); a = await st();
    ok(!a.on && a.hidden === 0, 'pulling it down lets it go');
    await open('light'); a = await st();
    ok(a.on && /\?\?\?/.test(a.text) && !/Photon|Proton|bands of light/i.test(a.text) && !a.share, 'the mystery event gives nothing away and has no card to share');
    await p.tap('.evx'); await shut(); a = await st(); ok(!a.on, 'the cross closes it');
    await open('aurora'); await p.tap('.evb'); await p.waitForFunction(() => document.querySelector('#cardv').classList.contains('open'), null, { timeout: 20000 }).catch(() => {});
    ok(await p.evaluate(() => cvEv === 'aurora' && document.querySelector('#cardv').classList.contains('open') && !evpg.classList.contains('on')), 'Share card opens that event’s own card');
    ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
    await ctx.close();
    console.log('The phone takes the graphics memory back, and gives it back'); // (iOS does that to an app that was in the background)
    const g = await (await browser.newContext({ viewport: { width: 200, height: 433 } })).newPage(); await g.addInitScript(() => { window.__G = []; const f = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (t, o) { const c = f.call(this, t, o); if (c && /^webgl/.test(t) && !__G.includes(c)) __G.push(c); return c; }; });
    await g.goto(FILE); await g.waitForTimeout(1500); const L = await g.evaluate(async () => { const rest = q => new Promise(r => setTimeout(r, q)), z = () => performance.now(); SCENE.warm(); await rest(500); const X = __G.map(c => c.getExtension('WEBGL_lose_context')); X.forEach(x => x.loseContext()); await rest(300); const lost = !SKYGL.ok() || !SCENE.ok(); X.forEach(x => x.restoreContext()); await rest(300);
      mode = 'infinite'; show('#menu', false); state = 'play'; reset(); window.die = window.abduct = () => {}; const out = {}; for (const k of ['skybound', 'crown']) { wx.cool = 1e9; wx.kind = k; wx.phase = 'warn'; wx.t = 0; const t0 = z(); let sky = false, land = false; while (z() - t0 < 45000 && !(sky && land)) { wx.t = Math.min(wx.t, .35); sky = sky || SKYGL.ready(k); land = land || !SCENES[k] || sceneIn(k) >= 1; await rest(40); } out[k] = [sky, land]; } return { lost, out }; });
    ok(L.lost, 'the game notices the loss'); for (const k in L.out) ok(L.out[k][0] && L.out[k][1], `${k} gets its sky and its landscape ready again (${L.out[k]})`);
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();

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
    { const m = await (await browser.newContext({ viewport: { width: 200, height: 433 } })).newPage(); await m.goto(FILE); const r = await m.evaluate(async () => { const z = performance.now(), f = dayInfo(dkey()).feat; while (performance.now() - z < 40000 && !(wx.nx && SKYGL.ready(wx.nx) && SKYGL.ready(f))) await new Promise(r => setTimeout(r, 50)); return [wx.nx, wxMay(wx.nx), SKYGL.ready(wx.nx), f, SKYGL.ready(f), state]; });
      ok(r[0] && r[1] && r[2] && r[5] === 'menu', `the first event of the coming run is settled in the menu, and its sky is ready there (${r[0]})`); ok(r[4], `so is the Daily Challenge's (${r[3]})`); await m.close(); }
    console.log('The phone takes the graphics memory back, and gives it back'); // (iOS does that to an app that was in the background)
    const g = await (await browser.newContext({ viewport: { width: 200, height: 433 } })).newPage(); await g.addInitScript(() => { window.__G = []; const f = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (t, o) { const c = f.call(this, t, o); if (c && /^webgl/.test(t) && !__G.includes(c)) __G.push(c); return c; }; });
    await g.goto(FILE); await g.waitForTimeout(1500); const L = await g.evaluate(async () => { const rest = q => new Promise(r => setTimeout(r, q)), z = () => performance.now(); SCENE.warm(); await rest(500); const X = __G.map(c => c.getExtension('WEBGL_lose_context')); X.forEach(x => x.loseContext()); await rest(300); const lost = !SKYGL.ok() || !SCENE.ok(); X.forEach(x => x.restoreContext()); await rest(300);
      mode = 'infinite'; show('#menu', false); state = 'play'; reset(); window.die = window.abduct = () => {}; const out = {}; for (const k of ['skybound', 'crown']) { wx.cool = 1e9; wx.kind = k; wx.phase = 'warn'; wx.t = 0; const t0 = z(); let sky = false, land = false; while (z() - t0 < 45000 && !(sky && land)) { wx.t = Math.min(wx.t, .35); sky = sky || SKYGL.ready(k); land = land || !SCENES[k] || sceneIn(k) >= 1; await rest(40); } out[k] = [sky, land]; } return { lost, out }; });
    ok(L.lost, 'the game notices the loss'); for (const k in L.out) ok(L.out[k][0] && L.out[k][1], `${k} gets its sky and its landscape ready again (${L.out[k]})`);
    const C = await g.evaluate(async () => { const out = {}; for (const k of ['skybound', 'duck', 'blossom']) { wx.cool = 1e9; wx.kind = k; wx.phase = 'warn'; const z = performance.now(); while (performance.now() - z < 20000 && !SCENES[k].every((_, i) => SCENE.get(k + i))) { wx.t = Math.min(wx.t, .35); await new Promise(r => setTimeout(r, 20)); }
      let all = 0, kept = 0, fits = true; SCENES[k].forEach((_, i) => { const L = SCENE.get(k + i); if (!L) { fits = false; return; } all += L.w * L.h; kept += L.c.width * L.c.height; fits = fits && L.x >= 0 && L.y >= 0 && L.x + L.c.width <= L.w && L.y + L.c.height <= L.h && Math.abs(L.h - cv.height * (1 - L.top)) <= 1 && Math.abs(L.w - cv.width * L.ov) <= 1; }); out[k] = [fits, +(kept / all).toFixed(2)]; } return out; });
    for (const k in C) ok(C[k][0] && C[k][1] < .7, `${k}: only the part of its landscape that has something on it is kept and drawn (${Math.round(C[k][1] * 100)} % of the whole)`);
    // the same while the sky of an event is just being built: the half-built one must not be taken for a finished (or a broken) one, and nothing of the old memory may be used again
    const h = await (await browser.newContext({ viewport: { width: 200, height: 433 } })).newPage(); await h.addInitScript(() => { window.__E = []; window.__G = []; const f = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (t, o) { const c = f.call(this, t, o); if (c && /^webgl/.test(t) && !__G.includes(c)) { __G.push(c); const L = c.linkProgram; c.linkProgram = function (p) { L.call(c, p); c.__n = (c.__n || 0) + 1; }; } return c; }; });
    await h.goto(FILE); const Q = await h.evaluate(async () => { const rest = q => new Promise(r => setTimeout(r, q)), z = () => performance.now(); let g = null; for (let i = 0; i < 400 && !g; i++) { g = __G.find(c => c.canvas === skyCv && c.__n); await rest(10); } if (!g) return { none: 1 };
      wx.cool = 1e9; mode = 'infinite'; show('#menu', false); state = 'play'; reset(); window.die = window.abduct = () => {}; const n0 = g.__n; wx.kind = 'dream'; wx.phase = 'warn'; wx.t = 0; for (let i = 0; i < 600 && g.__n === n0; i++) { wx.t = Math.min(wx.t, .35); await rest(5); } const built = g.__n - n0, x = g.getExtension('WEBGL_lose_context'); x.loseContext(); await rest(200); x.restoreContext(); await rest(150); while (g.getError()); const bad = [];
      for (const n of ['bindFramebuffer', 'bindBuffer', 'useProgram', 'bindTexture', 'getProgramParameter']) { const f = g[n]; g[n] = function (...a) { const r = f.apply(g, a), e = g.getError(); if (e) bad.push(n + ' ' + e); return r; }; }
      const t0 = z(); let sky = false; while (z() - t0 < 40000 && !sky) { wx.t = Math.min(wx.t, .35); sky = SKYGL.ready('dream'); await rest(40); } await rest(1500); return { built, sky, bad: bad.slice(0, 4) }; });
    ok(Q.built > 0 && Q.sky, `lost while a sky is being built: it is built again (${JSON.stringify(Q)})`); ok(Q.bad && !Q.bad.length, 'and nothing that was made in the old memory is used again');
    // and what comes back is the very same picture: Cherry Blossom used to come back black, the Alien Invasion with red smears (both read the soft clouds of the old memory)
    const same = await Promise.all(['alien', 'blossom', 'storm', 'duck'].map(async k => { const c = await browser.newContext({ viewport: { width: 200, height: 433 } }), q = await c.newPage(); await q.goto(FILE); await q.waitForTimeout(500);
      const r = await q.evaluate(async k => { mode = 'normal'; show('#menu', false); state = 'play'; reset(); window.die = window.abduct = () => {}; await new Promise(r => setTimeout(r, 200)); window.requestAnimationFrame = () => 0; const rest = q => new Promise(r => setTimeout(r, q)), gl = skyCv.getContext('webgl');
        const pose = () => { state = 'play'; wx.cool = 1e9; wx.kind = k; wx.phase = SKYGL.ready(k) ? 'on' : 'warn'; wx.a = wx.p = 1; wx.t = 7; t = 47; CT.k = k; CT.st = 'full'; things.length = 0; skyQs = 1; skyMore = 0; draw(); }, run = async () => { const z = performance.now(); let g = 0; while (g < 25 && performance.now() - z < 40000) { pose(); await rest(14); if (SKYGL.ready(k)) g++; } pose(); const [w, h] = SKYGL.size(), a = new Uint8Array(w * h * 4); gl.readPixels(0, 0, w, h, gl.RGBA, gl.UNSIGNED_BYTE, a); return a; };
        const A = await run(), x = gl.getExtension('WEBGL_lose_context'); x.loseContext(); await rest(120); x.restoreContext(); await rest(200); const B = await run(); let d = 0, m = 0; for (let i = 0; i < A.length; i += 4) { if (Math.abs(A[i] - B[i]) > 24 || Math.abs(A[i + 1] - B[i + 1]) > 24) d++; m += A[i + 2]; } return [A.length === B.length, +(400 * d / A.length).toFixed(2), Math.round(4 * m / A.length), gl.getError()]; }, k); await c.close(); return [k, r]; }));
    for (const [k, r] of same) ok(r[0] && r[1] < 3 && r[2] > 4 && !r[3], `${k} looks the same as before the loss (${r[1]} % of it differs)`);
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`);
  process.exit(failed ? 1 : 0);
})();

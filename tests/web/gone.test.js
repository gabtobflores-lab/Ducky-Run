// iOS can stop the process that holds every picture of the page. All canvases drawn before are blank afterwards. Here the same is done to the real game in Chromium, in every event and in the menus:
// each 2D canvas is wiped, the graphics contexts are lost and given back. From then on nothing may be drawn from a wiped canvas, and none may be left on the screen.
//   node tests/web/gone.test.js [event,event]           (exit code 0 = all passed; OLD=1 switches the game's own repair off: then it has to fail)
const path = require('path');
const { chromium } = require('playwright');
const FILE = process.env.F ? 'file://' + path.resolve(process.env.F) : 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };

const watch = () => { // which canvas is wiped, and who still uses it
  const all = window.__C = [], gls = window.__G = [], used = window.__U = {}; const ce = document.createElement.bind(document), P = CanvasRenderingContext2D.prototype, get = HTMLCanvasElement.prototype.getContext, wipe0 = P.clearRect, set = P.setTransform, save = P.save, rest = P.restore; window.__on = false;
  HTMLCanvasElement.prototype.getContext = function (t, o) { const c = get.call(this, t, o); if (c && !this.__s) { this.__s = 1; (t === '2d' ? all : gls).push(new WeakRef(this)); } return c; };
  for (const n of ['fill', 'stroke', 'fillRect', 'strokeRect', 'fillText', 'strokeText', 'putImageData']) { const f = P[n]; P[n] = function (...a) { if (this.canvas.__w) this.canvas.__w = 0; return f.apply(this, a); }; }
  const note = (c, how) => { if (!window.__on || !c || !c.__w) return; const at = new Error().stack.split('\n').slice(3, 7).map(l => (l.match(/at (?:Object\.|async |new )*([\w.$<>]+)/) || [])[1] || '?').join(' < '); const k = `${how} ${c.width}x${c.height}  ${at}`; used[k] = (used[k] || 0) + 1; };
  const di = P.drawImage; P.drawImage = function (c, ...a) { if (c instanceof HTMLCanvasElement) note(c, 'drawImage'); if (this.canvas.__w && !(c && c.__w)) this.canvas.__w = 0; return di.call(this, c, ...a); };
  const cp = P.createPattern; P.createPattern = function (c, r) { note(c, 'createPattern'); return cp.call(this, c, r); }; const gd = P.getImageData; P.getImageData = function (...a) { if (!this.canvas.__quiet) note(this.canvas, 'getImageData'); return gd.apply(this, a); };
  for (const Q of [WebGLRenderingContext.prototype]) for (const n of ['texImage2D', 'texSubImage2D']) { const f = Q[n]; Q[n] = function (...a) { const c = a[a.length - 1]; if (c instanceof HTMLCanvasElement) note(c, n); return f.apply(this, a); }; }
  window.__wipe = async () => { const X = gls.map(r => r.deref()).filter(Boolean).map(c => { const g = get.call(c, 'webgl') || get.call(c, 'webgl2'); return g && !g.isContextLost() && g.getExtension('WEBGL_lose_context'); }).filter(Boolean); let n = 0;
    SENT.__quiet = 1; for (const r of all) { const c = r.deref(); if (!c || !c.width) continue; const g = get.call(c, '2d'); if (!g) continue; save.call(g); set.call(g, 1, 0, 0, 1, 0, 0); wipe0.call(g, 0, 0, c.width, c.height); rest.call(g); c.__w = 1; n++; }
    for (const x of X) x.loseContext(); await new Promise(r => setTimeout(r, 300)); for (const x of X) x.restoreContext(); await new Promise(r => setTimeout(r, 300)); goneCheck(); window.__on = true; return [n, X.length]; };
  // (.ct, the layer behind the blocks while an event comes or goes, is wiped and drawn anew in every frame anyway and is empty in most; what a full page covers is drawn again when the page goes: checked at the end)
  window.__shown = () => { const top = [...document.querySelectorAll('.fsh.open,#duo.on')].pop(); return [...document.querySelectorAll('canvas')].filter(c => !c.classList.contains('ct') && (!top || top.contains(c)) && c.__w && c.width > 2 && c.checkVisibility({ checkOpacity: true, checkVisibilityCSS: true }) && c.getBoundingClientRect().width > 0).map(c => `${c.id || c.className || c.parentNode.className || c.parentNode.id} ${c.width}x${c.height}`); };
};

(async () => {
  const browser = await chromium.launch(), only = process.argv[2] && process.argv[2].split(',');
  try {
    const page = async (w = 200, h = 433) => { const p = await (await browser.newContext({ viewport: { width: w, height: h }, hasTouch: true })).newPage(); p.errs = []; p.on('pageerror', e => p.errs.push(e.message)); await p.addInitScript(watch); await p.goto(FILE); if (process.env.OLD) await p.evaluate(() => { window.goneCheck = () => false; }); await p.waitForTimeout(700); return p; };
    const first = await page(), kinds = (await first.evaluate(() => Object.keys(WX))).filter(k => !only || only.includes(k)); await first.context().close();
    console.log('Every event, its pictures taken away while it plays');
    for (const k of ['halo', 'skybound', 'autumn']) if (kinds.includes(k)) kinds.push(k + ' on an iPhone SE'); // (its shape has no finished pictures: it paints its landscapes itself)
    const Q = kinds.slice(), res = {}, one = async () => { for (let k; k = Q.shift();) { const p = await page(200, / SE$/.test(k) ? 356 : 433); res[k] = await p.evaluate(async k => { k = k.split(' ')[0]; const rest = q => new Promise(r => setTimeout(r, q)), z = () => performance.now();
      window.die = window.abduct = window.bhFail = () => {}; mode = 'infinite'; show('#menu', false); state = 'play'; reset(); wx.cool = 1e9; wx.kind = k; wx.phase = 'warn'; wx.t = 0; let t0 = z(); while (z() - t0 < 40000 && !(wx.phase === 'on' && wx.a > .9)) { wx.t = Math.max(wx.t, WX[k].warn - .3); await rest(50); } await rest(1500);
      if (k === 'bhole') wx.t = 1; skyMore = SKYLIVE[k] ? 0 : 2; /* (as on a phone that is busy: its sky is painted over several frames; then live again) */ const n = await __wipe(); t0 = z(); while (z() - t0 < 5000) { if (!SKYLIVE[k]) skyMore = z() - t0 < 2500 ? 2 : 0; wx.nextBolt = Math.min(wx.nextBolt || 0, .3); if (wx.phase === 'on') wx.t = Math.min(wx.t, 9); await rest(50); } wx.phase = 'out'; wx.t = 0; await rest(1200); return { n, on: wx.kind, used: __U, shown: __shown() }; }, k).catch(e => ({ n: [0, 0], used: { [String(e).slice(0, 200)]: 1 }, shown: [] })); res[k].errs = p.errs; await p.context().close(); } };
    await Promise.all([one(), one(), one()]);
    for (const k of kinds) { const r = res[k], u = Object.entries(r.used); ok(r.n[0] > 5 && !u.length && !r.shown.length && !r.errs.length, `${k}: ${r.n[0]} canvases wiped, ${r.n[1]} graphics contexts lost, all drawn again` + (u.length ? '\n        still used: ' + u.slice(0, 8).map(([a, b]) => `${a} (${b})`).join('\n                    ') : '') + (r.shown.length ? '\n        blank on the screen: ' + r.shown.join(', ') : '') + (r.errs.length ? '\n        ' + r.errs.join(' | ') : '')); }
    if (!only || only.includes('menus')) { console.log('The menus');
      const go = async (name, open, ms = 2500) => { const p = await page(390, 844); await p.evaluate(open); await p.waitForTimeout(ms); const n = await p.evaluate(() => __wipe()); await p.waitForTimeout(4500); const r = await p.evaluate(() => ({ used: __U, shown: __shown() })), u = Object.entries(r.used); if (process.env.SHOT) await p.screenshot({ path: `${process.env.SHOT}${name.replace(/\W+/g, '_')}.png` });
        ok(n[0] > 3 && !u.length && !r.shown.length && !p.errs.length, `${name}: ${n[0]} wiped, all drawn again` + (u.length ? '\n        still used: ' + u.slice(0, 8).map(([a, b]) => `${a} (${b})`).join('\n                    ') : '') + (r.shown.length ? '\n        blank on the screen: ' + r.shown.join(', ') : '') + (p.errs.length ? '\n        ' + p.errs.join(' | ') : '')); await p.context().close(); };
      await Promise.all([go('the menu', () => {}), go('the profile', () => { Object.assign(prof.st.ev, { crown: 3, storm: 14, aurora: 9 }); openSheet('p'); }, 5000), go('the settings', () => openSheet('s'))]);
      await Promise.all([go('Play together', () => ptOpen(), 4000), go('two players', () => { ptOpen(); document.querySelector('[data-act="ptsame"]').click(); }, 4000), go('the share cards', () => shareScore(null, null, null, null, 'profile'), 6000)]);
      await Promise.all([go('paused', () => { mode = 'infinite'; show('#menu', false); state = 'play'; reset(); setTimeout(() => document.querySelector('#pbtn').click(), 1200); }), go('after a crash', () => { mode = 'infinite'; show('#menu', false); state = 'play'; reset(); score = 5; setTimeout(() => die(things[0]), 900); }, 4000)]); }
  } finally { await browser.close(); }
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

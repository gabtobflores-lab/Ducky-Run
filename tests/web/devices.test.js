// Screens of every shape: phones, iPad and the iPhone Duo, upright and on their side.   node tests/web/devices.test.js   (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };
const NOGL = () => { const g = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return /webgl/.test(k) ? null : g.call(this, k, o); }; };
const D = [['iPhone SE', 375, 667], ['iPhone', 402, 874], ['Duo folded', 466, 678], ['Duo open', 669, 951], ['Duo open, on its side', 951, 669], ['iPad mini', 744, 1133], ['iPad 13"', 1032, 1376], ['iPad 13", on its side', 1376, 1032], ['Split View', 507, 1032]];
(async () => {
  const browser = await chromium.launch();
  try {
    await Promise.all([0, 1, 2].map(async w => { for (let i = w; i < D.length; i += 3) { const [n, W, H] = D[i], p = await browser.newPage({ viewport: { width: W, height: H } }), errs = []; p.on('pageerror', e => errs.push(e.message)); await p.addInitScript(NOGL); await p.goto(FILE); await p.waitForTimeout(700);
      const m = await p.evaluate(() => { const b = [...document.querySelectorAll('#menu .btn, #menu .card, #menu .logo')].filter(e => e.offsetParent).map(e => vRect(e)); return { in: b.length > 3 && b.every(r => r.left >= -1 && r.right <= innerWidth + 1 && r.top >= -1 && r.bottom <= innerHeight + 1), scroll: document.querySelector('#menu').scrollHeight - document.querySelector('#menu').clientHeight }; });
      ok(m.in && m.scroll <= 2, n + ': the whole menu is on screen');
      const lb = await p.evaluate(() => ['play', 'retry'].map(id => { const b = document.getElementById(id); if (id === 'retry') { document.querySelector('#over').classList.add('on'); setBtn(b, 'TRY AGAIN', '', false); } const l = b.querySelector('.bt'), r = b.getBoundingClientRect(), q = l.getBoundingClientRect(), c = getComputedStyle(l); const o = { dx: Math.abs((q.left + q.right) / 2 - (r.left + r.right) / 2), dy: Math.abs((q.top + q.bottom) / 2 - (r.top + r.bottom) / 2), fs: parseFloat(c.fontSize), pos: c.position }; if (id === 'retry') document.querySelector('#over').classList.remove('on'); return o; }));
      ok(lb.every(q => q.dx < 3 && q.dy < 5 && q.fs >= 14 && q.pos === 'static'), n + ': PLAY and TRY AGAIN are written large, in the middle of their buttons ' + (lb.every(q => q.dx < 3 && q.dy < 5) ? '' : JSON.stringify(lb)));
      const r = await p.evaluate(() => { mode = 'normal'; show('#menu', false); state = 'play'; reset(); const wide = innerWidth > innerHeight * .82, was = ctl, c = document.getElementById('c').getBoundingClientRect(); ctl = 'slide'; const L = []; for (let i = 0; i < N * 2; i++) { slideTo(VX + (offX + (i + .5) * W / N / 2 * scale) / dpr, false); L.push(pos); } ctl = was; return { wide, vx: VX, vw: VW, left: Math.round(c.left), cw: Math.round(c.width), lanes: L, n: per, ring: cv.width / cv.height, screen: sideW }; });
      ok(r.left === r.vx && r.cw === r.vw && r.wide === r.vx > 0 && r.vw + 2 * r.vx <= W + 1, n + (r.wide ? ': the scene stands in the middle, its light on both sides' : ': the scene fills the screen'));
      ok(new Set(r.lanes).size === r.n && r.lanes.every((v, i, a) => v === a[a.length - 1 - i]), n + ': the balls go to the lane under the finger, mirrored');
      await p.evaluate(() => { score = 40; pauseGame(); resumeGame(); });
      ok(await p.waitForFunction(() => { const z = document.getElementById('cdn').getBoundingClientRect(); return z.width > 40 && Math.abs((z.left + z.right) / 2 - innerWidth / 2) < 3; }, null, { timeout: 2600, polling: 40 }).then(() => true, () => false), n + ': 3, 2, 1 is counted in the middle');
      await p.evaluate(() => { resumeT = 0; things = [{ k: 'b', y: 9999, lane: 0 }]; die(bx[0], BY, 0, things[0]); }); await p.waitForFunction(() => document.querySelector('#over').classList.contains('on'), null, { timeout: 9000 }); await p.waitForTimeout(500);
      const o = await p.evaluate(() => { const b = [...document.querySelectorAll('#over .btn')].filter(e => e.offsetParent).map(e => vRect(e)), l = vRect(document.querySelector('#over .logo')); return { ok: b.length > 1 && b.every(r => r.bottom <= innerHeight + 1 && r.left >= 0 && r.right <= innerWidth), top: l.top }; });
      ok(o.ok && (W < 560 || o.top > 60), n + ': the crash screen fits' + (W < 560 ? '' : ', with room for the achievement banner'));
      ok(!errs.length, n + ': no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await p.close(); } }));
  } finally { await browser.close(); }
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });

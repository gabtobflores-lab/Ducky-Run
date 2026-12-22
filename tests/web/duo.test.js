// Dual Player: two people on one screen.   node tests/web/duo.test.js   (exit code 0 = all passed)
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };
const NOGL = () => { const g = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (k, o) { return /webgl/.test(k) ? null : g.call(this, k, o); }; };
const D = [['iPhone SE', 375, 667, 0], ['iPhone', 402, 874, 0], ['Duo open', 669, 951, 0], ['Duo open, on its side', 951, 669, 1], ['iPad', 820, 1180, 0], ['iPad, on its side', 1180, 820, 1]];
const finger = (p, id, x, y) => p.evaluate(([id, x, y]) => { const c = document.getElementById('duoc'); for (const t of ['pointerdown', 'pointerup']) c.dispatchEvent(new PointerEvent(t, { pointerId: id, clientX: x, clientY: y, bubbles: true, cancelable: true })); }, [id, x, y]);
const step = (p, n, dt = .016) => p.evaluate(([n, dt]) => { for (let i = 0; i < n; i++) DUO.tick(dt); }, [n, dt]); // the match, stepped by hand: the same on a slow machine as on a fast one
(async () => {
  const browser = await chromium.launch();
  try {
    await Promise.all([0, 1, 2].map(async w => { for (let i = w; i < D.length; i += 3) {
      const [n, W, H, side] = D[i], p = await browser.newPage({ viewport: { width: W, height: H } }), errs = []; p.on('pageerror', e => errs.push(e.message)); await p.addInitScript(NOGL); await p.goto(FILE); await p.waitForTimeout(700);
      await p.click('#duob'); ok(await p.waitForFunction(() => DUO.on && DUO.ph === 'lobby', null, { timeout: 5000 }).then(() => true, () => false), n + ': the 2P button opens the two-player screen');
      await p.evaluate(() => { window.requestAnimationFrame = () => 0; }); // from here the test moves the clock
      const G = await p.evaluate(() => DUO.geo().map(g => ({ x: g.x, y: g.y, w: g.w, h: g.h, turn: g.turn, by: BY * g.s, left: g.ox * g.s, fw: W * g.s })));
      ok(G.every(g => g.left >= 0 && g.left * 2 + g.fw <= g.w + 1 && g.by + 24 < g.h) && G[0].w * G[0].h === G[1].w * G[1].h, n + ': two equal halves, each with its whole field');
      ok(side ? G[0].x === 0 && G[1].x > 0 && !G[1].turn : G[0].y > 0 && G[1].y === 0 && G[1].turn, n + (side ? ': side by side' : ': face to face, the far half turned round'));
      const at = G.map(g => [g.x + g.w * .4, g.y + g.h * .5]);
      await p.waitForFunction(() => document.querySelectorAll('.dsel')[0].getBoundingClientRect().height > 40 && +getComputedStyle(document.querySelector('.dcue')).opacity > .95, null, { timeout: 5000, polling: 50 });
      const K = await p.evaluate(() => [0, 1].map(i => [...document.querySelectorAll('.dh')[i].querySelectorAll('.dsw button,.dsel')].map(b => { const r = b.getBoundingClientRect(), g = DUO.geo()[i]; return { x: r.left + r.width / 2, y: r.top + r.height / 2, in: r.left >= g.x && r.right <= g.x + g.w && r.top >= g.y && r.bottom <= g.y + g.h, big: r.width >= 100 && r.height >= 44 }; })));
      ok(K.every(k => k.length === 3 && k.every(b => b.in && b.big)), n + ': each player is asked: Tap or Slide, then Select, on their own half');
      const press = (i, c, id) => p.evaluate(([x, y, id]) => { const b = document.elementFromPoint(x, y).closest('button'); b.dispatchEvent(new PointerEvent('pointerdown', { pointerId: id, clientX: x, clientY: y, bubbles: true, cancelable: true })); }, [K[i][c].x, K[i][c].y, id]);
      const mvs = c => p.evaluate(c => { DUO.pick(0, c); const s = new Set(); let far = 0; for (let i = 0; i < 260; i++) { DUO.tick(.016); s.add(DUO.PL[0].pos); far = Math.max(far, Math.abs(DUO.PL[0].bx[0] + DUO.PL[0].bx[1] - W)); } return s.size === per && far < 1; }, c);
      ok(await mvs('slide') && await mvs('tap'), n + ': the balls show the way that is picked, mirrored, through every column');
      await press(0, 1, 1); ok(await p.evaluate(() => DUO.PL[0].ctl === 'slide' && DUO.PL[1].ctl === 'tap' && !DUO.PL[0].rdy), n + ': the switch changes only that player\u2019s controls');
      await press(0, 0, 1); await press(0, 2, 1); const one = await p.evaluate(() => [DUO.PL[0].rdy, DUO.PL[1].rdy, DUO.ph]); ok(one[0] && !one[1] && one[2] === 'lobby', n + ': nothing starts until both are ready');
      await press(1, 2, 2); await p.waitForFunction(() => DUO.ph === 'count', null, { timeout: 5000 }); await step(p, 140); ok(await p.evaluate(() => DUO.ph) === 'play', n + ': 3, 2, 1, and the round begins');
      const mv = await p.evaluate(() => DUO.PL.map(q => q.pos)); await finger(p, 1, ...at[0]); const m1 = await p.evaluate(() => DUO.PL.map(q => q.pos)); await finger(p, 2, ...at[1]); const m2 = await p.evaluate(() => DUO.PL.map(q => q.pos));
      ok(m1[0] !== mv[0] && m1[1] === mv[1] && m2[0] === m1[0] && m2[1] !== m1[1], n + ': a tap moves only the balls of the player who tapped');
      const sl = await p.evaluate(() => { const c = document.getElementById('duoc'), g = DUO.geo()[1], ev = (n, k) => { const l = (g.ox + (k + .5) * W / N) * g.s, x = g.x + (g.turn ? g.w - l : l); (n === 'pointerdown' ? c : window).dispatchEvent(new PointerEvent(n, { pointerId: 7, clientX: x, clientY: g.y + g.h / 2, bubbles: true, cancelable: true })); }; DUO.PL[1].ctl = 'slide'; const a = DUO.PL[0].pos, o = []; ev('pointerdown', 0); for (let k = 0; k < N; k++) { ev('pointermove', k); o.push(DUO.PL[1].pos); } ev('pointerup', 0); ev('pointermove', 0); const end = DUO.PL[1].pos, want = [...Array(N).keys()].map(k => k < per ? k : N - 1 - k); DUO.PL[1].ctl = 'tap'; return { ok: '' + o === '' + want && end === want[N - 1], other: DUO.PL[0].pos === a }; });
      ok(sl.ok && sl.other, n + ': with Slide the balls follow that player\u2019s finger, and nobody else\u2019s');
      // both kept on the safe path for a while; then player one is steered into a block
      const r = await p.evaluate(() => { const safe = () => { const o = things.filter(o => o.y < BY + 44).sort((a, b) => b.y - a.y)[0]; if (!o) return null; const b = things.filter(q => q.row === o.row).map(q => q.l < per ? q.l : N - 1 - q.l); return [...Array(per).keys()].find(i => !b.includes(i)); }; window.__safe = safe;
        let bad = 0; const rows = {}; for (let i = 0; i < 1900 && DUO.ph === 'play'; i++) { const s = safe(); if (s != null) DUO.PL.forEach(q => { q.pos = s; q.bx = [LX[s], LX[N - 1 - s]]; q.bv = [0, 0]; }); for (const o of things) (rows[o.row] = rows[o.row] || new Set()).add(o.l < per ? o.l : N - 1 - o.l); if (things.some(o => o.k !== 'b')) bad++; DUO.tick(.016); }
        return { ph: DUO.ph, bad, open: Object.values(rows).every(s => s.size === per - 1), n: Object.keys(rows).length, v: speed > params().start }; });
      ok(r.ph === 'play' && r.open && r.n > 12 && !r.bad, n + ': every row leaves exactly one way through, and following it never crashes');
      const c = await p.evaluate(() => { for (let i = 0; i < 1500 && DUO.ph === 'play'; i++) { const s = window.__safe(); if (s != null) { DUO.PL[1].pos = s; DUO.PL[1].bx = [LX[s], LX[N - 1 - s]]; const x = (s + 1) % per; DUO.PL[0].pos = x; DUO.PL[0].bx = [LX[x], LX[N - 1 - x]]; } DUO.tick(.016); } const a = DUO.ph; for (let i = 0; i < 60 && DUO.ph === 'fall'; i++) { const s = window.__safe(); if (s != null) { DUO.PL[1].pos = s; DUO.PL[1].bx = [LX[s], LX[N - 1 - s]]; } DUO.tick(.016); } return { a, ph: DUO.ph, won: DUO.PL.map(q => q.won), out: DUO.PL.map(q => q.out) }; });
      ok(c.a === 'fall' && c.ph === 'point' && c.won[0] === 0 && c.won[1] === 1 && c.out[0] === 1, n + ': a crash gives the other player the round');
      const d = await p.evaluate(() => { for (let i = 0; i < 400 && DUO.ph !== 'play'; i++) DUO.tick(.016); const b4 = DUO.PL.map(q => q.won); for (let i = 0; i < 1500 && DUO.ph !== 'point'; i++) { const s = window.__safe(); if (s != null && DUO.ph === 'play') { const x = (s + 1) % per; DUO.PL.forEach(q => { q.pos = x; q.bx = [LX[x], LX[N - 1 - x]]; }); } DUO.tick(.016); } return { b4, now: DUO.PL.map(q => q.won), tx: document.querySelector('.dres b').textContent }; });
      ok('' + d.b4 === '' + d.now && d.tx === 'DRAW', n + ': both hitting the same row is a draw, and nobody scores');
      const h = await p.evaluate(() => { for (let i = 0; i < 400 && DUO.ph !== 'play'; i++) DUO.tick(.016); DUO.hold(true); const y = things.map(o => o.y).join(); for (let i = 0; i < 60; i++) DUO.tick(.016); const still = y === things.map(o => o.y).join(); DUO.hold(false); for (let i = 0; i < 10; i++) DUO.tick(.016); return { still, on: y !== things.map(o => o.y).join() }; });
      ok(h.still && h.on, n + ': paused, everything waits; then it goes on');
      const cg = await p.evaluate(() => { const b = document.querySelectorAll('.dchg')[1], tx = () => b.textContent.trim() + DUO.PL[1].ctl + DUO.PL[0].ctl, a = tx(); DUO.swap(1); const no = tx(); DUO.hold(true); b.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, cancelable: true })); const c = tx(); DUO.swap(1); const d = tx(); DUO.hold(false); return [a, no, c, d].join(); });
      ok(cg === 'Taptaptap,Taptaptap,Slideslidetap,Taptaptap', n + ': paused, a player\u2019s corner shows their controls and a tap switches them');
      const o = await p.evaluate(() => { DUO.PL[1].won = 2; for (let i = 0; i < 1500 && DUO.ph !== 'over'; i++) { const s = window.__safe(); if (s != null) { DUO.PL[1].pos = s; DUO.PL[1].bx = [LX[s], LX[N - 1 - s]]; const x = (s + 1) % per; if (!DUO.PL[0].out) { DUO.PL[0].pos = x; DUO.PL[0].bx = [LX[x], LX[N - 1 - x]]; } } DUO.tick(.016); } for (let i = 0; i < 120; i++) DUO.tick(.016); return { ph: DUO.ph, t: [...document.querySelectorAll('.dres b')].map(b => b.textContent), pips: document.querySelectorAll('.dh')[1].querySelectorAll('.dpip.on').length }; });
      ok(o.ph === 'over' && o.t[1] === 'YOU WIN' && o.pips === 3, n + ': the first to three wins the match');
      ok(await p.waitForFunction(() => { const L = [...document.querySelectorAll('.dend button')]; return L.length === 2 && L.every(b => { const r = b.getBoundingClientRect(); return r.left >= 0 && r.right <= innerWidth && r.bottom <= innerHeight && r.height >= 40; }); }, null, { timeout: 5000, polling: 50 }).then(() => true, () => false), n + ': Play Again and Menu are on screen');
      const z = await p.evaluate(() => { const best = JSON.stringify(bests), was = JSON.stringify(prof.st); document.querySelector('[data-d=again]').click(); const again = DUO.ph === 'count' && DUO.PL.every(q => q.won === 0); DUO.close(); return { again, st: state, menu: document.querySelector('#menu').classList.contains('on'), same: best === JSON.stringify(bests) && was === JSON.stringify(prof.st), by: BY === H - 250 }; });
      ok(z.again && z.st === 'menu' && z.menu && z.same && z.by, n + ': Play Again starts afresh; leaving gives the game back as it was, with no scores touched');
      ok(!errs.length, n + ': no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await p.close(); } }));
    { const p = await browser.newPage({ viewport: { width: 402, height: 874 } }); await p.addInitScript(NOGL); await p.goto(FILE); await p.waitForTimeout(700);
      const r = await p.evaluate(() => { mode = 'zen'; syncDiffUI(); const off = document.querySelector('#duob').classList.contains('off'), lk = !canStart(); mode = 'normal'; syncDiffUI(); return { off, lk, back: !document.querySelector('#duob').classList.contains('off') }; });
      ok(r.off === r.lk && r.back, 'the 2P button folds away while PLAY offers an unlock, and comes back'); await p.close(); }
  } finally { await browser.close(); }
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });

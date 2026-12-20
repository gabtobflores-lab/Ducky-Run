// Regression tests for Mirror Drop's progression rules, run against the real mirror.html in Chromium (Playwright).
//   node tests/web/progression.test.js            (exit code 0 = all passed)
// The page runs as the App Store app would: a stand-in for the native bridge answers Game Center, Preferences and the store,
// and records every Game Center score submission, so the test can check what the leaderboards would receive.
const path = require('path');
const { chromium } = require('playwright');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');

let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };

// the native bridge, as the app provides it (a recording stand-in)
const NATIVE = () => {
  window.__calls = []; window.__ranks = { boards: {} };
  window.Capacitor = { isNativePlatform: () => true, nativePromise: (plugin, method, opts) => {
    window.__calls.push({ plugin, method, opts: JSON.parse(JSON.stringify(opts || {})) });
    if (plugin === 'Preferences' && method === 'get') return Promise.resolve({ value: null });
    if (plugin === 'GameCenter' && (method === 'signIn' || method === 'player')) return Promise.resolve({ authenticated: true, alias: 'tester' });
    if (plugin === 'GameCenter' && method === 'ranks') return Promise.resolve(window.__ranks);
    if (plugin === 'GameCenter' && method === 'friends') return Promise.resolve({ entries: [], friends: [], boards: {} });
    if (plugin === 'GameCenter' && method === 'submitScore') return Promise.resolve({});
    return Promise.resolve({});
  } };
};

async function page(browser, setup) {
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } });
  if (setup) await ctx.addInitScript(setup);
  await ctx.addInitScript(NATIVE);
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto(FILE); await p.waitForTimeout(1200);
  // god mode: the balls pass through blocks while the test says so; gems are dropped onto the balls to score
  await p.evaluate(() => { const realDie = die; window.__god = false; die = function (...a) { if (window.__god) return; return realDie.apply(this, a); };
    window.__feed = () => { if (state === 'play' && resumeT <= 0 && !things.some(o => o.k === 'g' && o.y > BY - 160 && o.y < BY)) things.push({ k: 'g', l: pos, y: BY - 120, ph: 0, row: -1 }); };
    setInterval(() => window.__god && window.__feed(), 60);
    window.__crash = () => { const g = window.__god; window.__god = false; die(bx[0], BY, 0, null); window.__god = g; }; });
  return { p, errs, ctx };
}
const until = async (p, fn, arg, ms = 30000) => { await p.waitForFunction(fn, arg, { timeout: ms, polling: 50 }); };

async function normalStart(p, sc) { await p.evaluate(sc => { mode = 'normal'; sliderV = 50; diff = SECT_DIFF[2]; wal.cont = 9; wal.sh = 0; startGame(); score = sc; }, sc); await p.waitForTimeout(300); }

(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  try {
    // ---- 1. crash before 1,000 → Continue → reach 1,000 (the finish line still ends the run) ----
    console.log('Normal: crash before 1,000, continue, reach 1,000');
    { const { p, errs, ctx } = await page(browser);
      await normalStart(p, 900); await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on'));
      ok(await p.evaluate(() => canContinue()), 'a crash at 900 offers Continue');
      await p.evaluate(() => doContinue()); await p.evaluate(() => { window.__god = true; score = Math.max(score, 980); });
      await until(p, () => won && state === 'dead', null, 40000);
      const r = await p.evaluate(() => ({ score, best: bests[bkey()], top: board[bkey()][0], runCont }));
      ok(r.score >= 1000, `the run reaches the finish line (${r.score})`);
      ok(r.best === r.score, `the best is the final score (${r.best})`);
      ok(r.top && r.top.s === r.score && r.top.c === 1, 'the board keeps one entry for the run, with its continue');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    // ---- 2. reach 1,000 → Keep going → past 1,000 → crash → Continue → further; best, board, Game Center and share card ----
    console.log('Extended Normal: keep going past 1,000, crash, continue');
    { const { p, errs, ctx } = await page(browser);
      await normalStart(p, 995); await p.evaluate(() => { window.__god = true; });
      await until(p, () => won && state === 'dead', null, 40000);
      await until(p, () => document.querySelector('#oext').classList.contains('on'), null, 10000);
      ok(true, 'the finish line offers Keep going');
      await p.evaluate(() => keepGoing());
      const past = await until(p, () => state === 'play' && score >= 1060, null, 60000).then(() => true, () => false);
      ok(past, `Extended Normal climbs past 1,060 (score now ${await p.evaluate(() => score)})`); if (!past) throw new Error('stuck at the 1,000 cap');
      const mid = await p.evaluate(() => score); await p.waitForTimeout(1500);
      const later = await p.evaluate(() => score);
      ok(later > mid, `Extended Normal keeps scoring past 1,000 with gems (${mid} → ${later})`);
      await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on'));
      const atCrash = await p.evaluate(() => ({ score, best: bests[bkey()], top: board[bkey()][0] }));
      ok(atCrash.best === atCrash.score && atCrash.score > 1000, `a crash past 1,000 keeps its true score as the best (${atCrash.best})`);
      ok(await p.evaluate(() => canContinue()), 'Extended Normal offers Continue after a crash');
      await p.evaluate(() => doContinue()); await p.evaluate(() => { window.__god = true; });
      await until(p, () => state === 'play' && resumeT <= 0, null, 10000);
      const s0 = await p.evaluate(() => score);
      await until(p, s0 => score >= s0 + 60, s0, 60000);
      await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on'));
      await p.waitForTimeout(500);
      const r = await p.evaluate(() => ({ score, best: bests[bkey()], L: board[bkey()], subs: window.__calls.filter(c => c.method === 'submitScore').map(c => c.opts), pend: pendingGc.slice(), info: cardInfo(score, true), shown: document.querySelector('#oscore').textContent }));
      ok(r.score > s0, `the continued run kept scoring (${s0} → ${r.score})`);
      ok(r.best === r.score, `the saved best is the final score ${r.score} (got ${r.best})`);
      ok(r.L.length === 1 && r.L[0].s === r.score && r.L[0].c === 1, `the local board holds one entry for the run at ${r.score} with 1 continue (${JSON.stringify(r.L)})`);
      const all = r.subs.concat(r.pend), last = all.filter(s => !/daily/.test(s.leaderboardId)).map(s => s.score);
      ok(Math.max(...last) === r.score, `Game Center receives the final score ${r.score} (max sent ${Math.max(...last)})`);
      ok(r.info.score === r.score, `the share card shows ${r.score}`);
      ok(+r.shown === r.score, `the crash screen shows ${r.score}`);
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    // ---- 3. the Normal and Infinite boards merge: old saves migrate without losing a run; both modes rank together ----
    console.log('Merged leaderboards: migration, ranking, Game Center ids');
    { const OLD = { mirrorBests: { '3_2': 640, '3_2_inf': 1830, '2_4': 300, '2_4_inf': 120, '3_3_zen': 55 },
        mirrorBoard: { '3_2': [{ s: 640, d: 1, c: 0 }, { s: 410, d: 2 }], '3_2_inf': [{ s: 1830, d: 3, c: 2 }, { s: 640, d: 4, c: 1 }, { s: 90, d: 5 }], '2_4': [{ s: 300, d: 6 }], '2_4_inf': [{ s: 120, d: 7, c: 1 }] } };
      const { p, errs, ctx } = await page(browser, `(() => { if (sessionStorage.seeded) return; sessionStorage.seeded = 1; const O = ${JSON.stringify(OLD)};
        localStorage.mirrorBests = JSON.stringify(O.mirrorBests); localStorage.mirrorBoard = JSON.stringify(O.mirrorBoard);
        localStorage.mirrorProfile = JSON.stringify({ name: 'Old', bests: O.mirrorBests, runs: 12, combo: 3, st: { runs: 12, score: 4000, time: 900, gems: 40, longest: 120, daily: 0, conts: 3, diff: [0,0,8,2,2,0], first: 1, ev: {}, place: {} }, ach: { r1: 5 } }); })()`);
      const m = await p.evaluate(() => ({ bests: Object.assign({}, bests), board: JSON.parse(JSON.stringify(board)), backup: !!localStorage.mirrorBoardV1, lbv: prof.lbv, saved: JSON.parse(localStorage.mirrorBoard) }));
      ok(m.bests['3_2'] === 1830 && m.bests['2_4'] === 300, `bests merge to the higher of Normal and Infinite (${m.bests['3_2']}, ${m.bests['2_4']})`);
      ok(!m.board['3_2_inf'] && !m.board['2_4_inf'], 'the separate Infinite boards are gone');
      const L = m.board['3_2'] || [];
      ok(L.length === 5, `every run from both old boards is kept (${L.length} of 5)`);
      ok(L.map(e => e.s).join() === '1830,640,640,410,90', `merged order by score (${L.map(e => e.s).join()})`);
      ok(L[1].s === 640 && (L[1].c | 0) === 0 && L[2].c === 1, 'a tie goes to fewer continues (640 with 0 ahead of 640 with 1)');
      ok(L[0].m === 'i' && L[1].m === 'n', 'entries remember the mode they came from');
      ok(m.board['2_4'].length === 2 && m.board['2_4'][1].c === 1, 'continues survive the migration and a reload');
      ok(m.backup && m.lbv === 2 && !m.saved['3_2_inf'], 'the old save is backed up and the merged board is saved');
      // a Normal run and an Infinite run now land on the same board, and Game Center gets the merged ids (once they exist) plus the earlier ones
      await p.evaluate(() => { per = 3; layout(); mode = 'infinite'; ent = 4; sliderV = 50; diff = SECT_DIFF[2]; startGame(); score = 2000; });
      await p.waitForTimeout(200); await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on'));
      await p.evaluate(() => { mode = 'normal'; startGame(); score = 700; }); await p.waitForTimeout(200); await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on'));
      await p.waitForTimeout(400);
      const r = await p.evaluate(() => ({ L: board['3_2'].map(e => e.s + e.m), best: bests['3_2'], subs: window.__calls.filter(c => c.method === 'submitScore').map(c => c.opts.leaderboardId), pend: pendingGc.map(x => x.leaderboardId) }));
      ok(r.L[0] === '2000i' && r.L.includes('700n'), `Infinite 2,000 and Normal 700 share the Normal · 6 columns board (${r.L.join(' ')})`);
      ok(r.best === 2000, 'one best for the merged board');
      ok(r.subs.includes('mirrordrop.infinite.normal') && r.subs.includes('mirrordrop.normal'), 'until the new boards exist, scores still reach the earlier boards');
      ok(!r.subs.includes('mirrordrop.normal.6col') && r.pend.includes('mirrordrop.normal.6col'), 'the merged board\'s score waits until that board exists');
      await p.evaluate(() => { window.__ranks = { boards: { 'mirrordrop.normal.6col': { total: 3, rank: 2, score: 1500, top: [] } } }; loadRanks(true); });
      await p.waitForTimeout(800);
      const r2 = await p.evaluate(() => ({ v2: gcV2, subs: window.__calls.filter(c => c.method === 'submitScore').map(c => c.opts), id: lbId(), pend: pendingGc.length }));
      const sent = r2.subs.filter(x => x.leaderboardId === 'mirrordrop.normal.6col');
      ok(r2.v2 && r2.id === 'mirrordrop.normal.6col', 'once Game Center lists the new boards the game switches to them');
      ok(sent.length === 1 && sent[0].score === 2000, `the waiting best goes to mirrordrop.normal.6col (${JSON.stringify(sent)})`);
      ok(r2.pend === 0, 'nothing is left waiting');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }
  } finally { await browser.close(); }
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });

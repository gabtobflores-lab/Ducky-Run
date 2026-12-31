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

    // ---- VIP: one continue in each day's Daily Challenge, and half as many shards again ----
    console.log('VIP: the Daily\'s one continue, and 1.5x shards');
    { const { p, errs, ctx } = await page(browser);
      const crashAt = async sc => { await until(p, () => state === 'play'); await p.evaluate(sc => { resumeT = 0; score = sc; window.__crash(); }, sc); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')); };
      await p.evaluate(() => { vip = false; wal.cont = 9; wal.sh = 0; startDaily(); }); await crashAt(20);
      ok(await p.evaluate(() => mode === 'daily' && !canContinue() && !document.querySelector('#ocont').classList.contains('on')), 'without VIP the Daily has no continue, however many are saved');
      await p.evaluate(() => { vip = true; vipWeek(); goMenu(); startDaily(); }); await crashAt(30);
      ok(await p.evaluate(() => canContinue() && /VIP continue/.test(document.querySelector('#ocont').textContent)), 'a VIP is offered one');
      const w0 = await p.evaluate(() => { const w = [wal.cont, wal.vf]; doContinue(); return w; }); await crashAt(64);
      const r = await p.evaluate(() => ({ again: canContinue(), w: [wal.cont, wal.vf], top: board[bkey()][0], best: bests[bkey()], rk: runRanked, saved: JSON.parse(localStorage.mirrorWallet).dc === dayKey() }));
      ok(!r.again, 'and only one'); ok(r.w.join() === w0.join(), 'it costs no saved continue'); ok(r.rk === null && r.best >= 64 && r.top.s === r.best && r.top.c === 1, `the whole run counts, marked with its continue (${r.best}, ↻${r.top.c})`);
      await p.evaluate(() => { goMenu(); startDaily(); }); await crashAt(10); ok(r.saved && !(await p.evaluate(() => canContinue())), 'the next run today has none');
      ok(await p.evaluate(() => { wal.dc = '2020-01-01'; dailyFor = '2026-03-04'; const past = canContinue(); dailyFor = null; return !past && canContinue(); }), 'a new day brings a new one, for that day\'s challenge only');
      const sh = await p.evaluate(() => [false, true].map(v => { goMenu(); vip = v; mode = 'normal'; reset(); wal.sh = 0; prof.st.shEarn = 0; runShards = 90; runCont = 0; fx.maxCombo = 0; bankRun(); return [wal.sh, runEarned, prof.st.shEarn].join(); }));
      ok(sh[0] === '90,90,90' && sh[1] === '135,135,135', 'a VIP earns 135 shards where others earn 90');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close(); }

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
      await p.waitForTimeout(500); await until(p, () => +document.querySelector('#oscore').textContent === score, null, 8000).catch(() => {}); // the score counts up on the crash screen: let it settle (a wrong final number still fails below)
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

    // ---- 4. achievements, titles, Official vs Practice scores, the continue economy ----
    console.log('Achievements, titles and the continue economy');
    { const OLD_IDS = ['r1','r50','r500','s100','s500','s1k','c5','c10','g100','g1k','d1','d30','h1','i1','t1','t10','ev8','storm','ecl','duck','fried','tiny1','tiny150','inf1','sky1','prism1','aur3','gold3','ev50','crown1','light1','bh1','ev200','r1k','g10k','top100','h500','ins500','allev','top10','div','legend','zero','top3','unr','myth','secret','lightd','omni'];
      const { p, errs, ctx } = await page(browser, `(() => { if (sessionStorage.seeded) return; sessionStorage.seeded = 1;
        localStorage.mirrorProfile = JSON.stringify({ name: 'Old', bests: { '3_2': 400 }, runs: 30, st: { runs: 30, score: 5000, time: 4000, gems: 120, longest: 70, daily: 0, conts: 0, diff: [0,0,30,0,0,0], first: 1, ev: { fog: 2 }, place: {} }, ach: { r1: 5, s100: 6, storm: 7 }, achSeed: 1, title: 'storm' }); })()`);
      const r = await p.evaluate(() => { const c = {}; ACH.forEach(a => c[a[4] | 0] = (c[a[4] | 0] || 0) + 1); return { n: ACH.length, c, ids: ACH.map(a => a[0]), soon: ACH.filter(a => a[5] && a[5].soon).length, first: prof.st.first, title: prof.title, kept: ['r1', 's100', 'storm'].every(k => prof.ach[k]), seeded: !!prof.ach.r25 && !!prof.ach.fog1 }; });
      ok(r.n === 351, `350 achievements, and Game Over on top of them (${r.n})`);
      ok(JSON.stringify(r.c) === JSON.stringify({ 0: 112, 1: 56, 2: 49, 3: 35, 4: 28, 5: 28, 6: 21, 7: 15, 8: 7 }), `tiers 112/56/49/35/28/28/21/14/7, and Game Over in Divine (${JSON.stringify(r.c)})`);
      ok(OLD_IDS.every(i => r.ids.includes(i)), 'every earlier achievement id is kept' + (OLD_IDS.filter(i => !r.ids.includes(i)).join(',') ? ': missing ' + OLD_IDS.filter(i => !r.ids.includes(i)).join(',') : ''));
      ok(r.kept && r.title === 'storm', 'earned achievements and the worn title survive the update');
      ok(r.seeded, 'what an existing player already did unlocks quietly (Creature of Habit, Into the Mist)');
      ok(r.soon === 0, 'none of them waits for something the game does not have');
      const h = await p.evaluate(() => { const A = prof.ach, W = prof.st.bossW, G = prof.soc.gifts, pq = [achQ, prof.title], o = {}; const has = k => !!prof.ach[k];
        prof.st.bossW = {}; achCheck(); o.b0 = has('boss1'); prof.st.bossW = { u1: 1 }; achCheck(); o.b1 = [has('boss1'), has('boss2')].join(); prof.st.bossW = { u1: 1, u2: 1, u3: 1 }; achCheck(); o.b3 = has('boss3');
        prof.soc.gifts = {}; o.f0 = has('fractal'); prof.soc.gifts = { fractal: 5 }; achCheck(); o.f1 = has('fractal');
        const A1 = ACH.find(a => a[0] === 'omni'), A2 = ACH.find(a => a[0] === 'over'), G1 = ACH.find(a => a[4] === 6)[0]; o.name = A2[1] + '|' + A2[4]; prof.ach = {}; ACH.forEach(a => { if (!['omni', 'over', G1].includes(a[0])) prof.ach[a[0]] = 1; }); prof.ach.gone_id = 1; o.n = A1[5].prog(prof.st).join('/') + ' ' + A2[5].prog(prof.st).join('/'); o.o0 = A1[3](prof.st, 0) || A2[3](prof.st, 0); prof.ach[G1] = 1; achCheck(); o.o1 = has('omni') && has('over'); o.all = achN();
        prof.ach = A; prof.st.bossW = W; prof.soc.gifts = G; [achQ, prof.title] = pq; for (const k of ['boss1', 'boss2', 'boss3', 'fractal']) delete prof.ach[k]; return o; });
      ok(!h.b0 && h.b1 === 'true,false' && h.b3, 'Boss Slayer, Party Crasher and Inner Circle: one, two and three friends of the developer beaten'); ok(!h.f0 && h.f1, 'Mirror Fractal unlocks when it is given'); ok(h.name === 'Game Over|7' && h.n === '20/21 348/350' && !h.o0 && h.o1 && h.all === 350, `Omnipotent needs every Godly one, Game Over (Divine) all 350 others (${h.n}), and the count stays out of 350`);
      ok(r.first[2] === -1, 'a difficulty played before 1.5 has had its first run (no Prodigy by accident)');
      // the list: tiers folded, Use title on held rows, secrets hidden
      await p.evaluate(() => { openSheet('p'); }); await p.waitForTimeout(700);
      await p.evaluate(() => { document.querySelector('[data-act=ach]').click(); ['0', '2', '8'].forEach(t => document.querySelector(`[data-act=achtier][data-v="${t}"]`).click()); }); await p.waitForTimeout(600);
      const u = await p.evaluate(() => ({ rows: document.querySelectorAll('.achr').length, use: [...document.querySelectorAll('.achr.on .tuse')].map(b => b.textContent), locked: document.querySelectorAll('.achr:not(.on) .tuse').length, secret: [...document.querySelectorAll('.achg.t8 .achr b')].map(b => b.textContent), head: document.querySelector('[data-act=achtier][data-v="2"]').textContent }));
      ok(u.rows === 167, `only the opened tiers are built (${u.rows} rows: Common 112 + Rare 49 + Secret 6, Photon's hidden)`);
      ok(u.use.includes('Using') && u.locked === 0, `held rows have Use title / Using, locked rows none (${u.use.join(',')})`);
      ok(u.secret.every(t => t === 'Secret'), 'Secret achievements stay fully hidden');
      ok(/Rare\s*\d+\/49/.test(u.head), `tier header shows its count (${u.head.trim()})`);
      await p.evaluate(() => { const b = [...document.querySelectorAll('.achr.on .tuse')].find(b => b.textContent === 'Use title'); b.click(); }); await p.waitForTimeout(300);
      const t2 = await p.evaluate(() => ({ title: prof.title, using: document.querySelectorAll('.tuse.on').length }));
      ok(t2.title && t2.title !== 'storm' && t2.using === 1, `Use title wears it, and only one shows Using (${t2.title})`);
      await p.evaluate(() => { const i = document.querySelector('#achq'); i.value = 'money'; i.dispatchEvent(new Event('input', { bubbles: true })); });
      const found = await until(p, () => [...document.querySelectorAll('.achres .achr b')].map(b => b.textContent).join() === 'Money Bags', null, 8000).then(() => true, () => false);
      ok(found, 'search finds Money Bags (' + await p.evaluate(() => [...document.querySelectorAll('.achres .achr b')].map(b => b.textContent).join()) + ')');
      // shards: Money Bags and Richest in the World from the balance held
      await p.evaluate(() => { wal.sh = 1000000; saveWallet(); achCheck(); });
      ok(await p.evaluate(() => !!prof.ach.bags && !!prof.ach.richest), 'holding 1,000,000 shards unlocks Money Bags and Richest in the World');
      ok(await p.evaluate(() => ECON.packs.map(p => p[1]).join() === '15000,22500,45000,75000,135000' && ECON.limit === 1 && ECON.maxLimit === 2 && ECON.vipLimit === 3 && ECON.rankCap[4] === 2 && ECON.rankCap[5] === 1 && SECT_NEED[3] === 0 && HARD_FREE_FOR_ALL), 'a continue costs 15,000, the bundles 22,500 to 135,000; rounds allow 1 / 2 / 3; Insane caps official runs at 2, Impossible at 1; Hard is free');
      // levels: 1 to 75 from every shard ever earned; on the profile and the share cards only
      { const L = await p.evaluate(() => { const st = LV_AT.slice(2).map((v, i) => v - LV_AT[i + 1]); return { rise: st.every((v, i) => !i || v > st[i - 1]), n: st.length, at: [0, 99, 100, 199999, 200000, 5e6].map(lvOf).join() }; });
        ok(L.rise && L.n === 74 && L.at === '1,1,2,74,75,75', `200,000 shards make level 75, and every level asks for more than the one before (${L.at})`);
        const B = await p.evaluate(() => { const st = prof.st, keep = [st.shEarn, st.shSpent, wal.sh, prof.lvx], o = {}; st.shEarn = 22100; o.lv = lvOf(); wal.sh = 50000; wal.sh -= ECON.packs[0][1]; st.shSpent += ECON.packs[0][1]; o.spent = lvOf(); st.shEarn = 99; mode = 'normal'; state = 'play'; reset(); runShards = 5; score = 1; bankRun(); o.run = lvOf(); state = 'menu'; reset(); st.shEarn = 22100; prof.lvx = 22100;
          o.card = cardInfo(10, true).lv; o.tiles = cardInfo(10, true).tiles.concat(cardInfo(10, false).tiles).some(t => t[1] === 'LEVEL'); o.field = socFields().lv; o.menu = [...document.querySelectorAll('#menu, #over, #hud, .plv')].filter(e => !srows.contains(e)).some(e => /\bLevel \d/.test(e.textContent)); o.hero = levelHTML(); st.shEarn = 2e5; o.top = levelHTML(); [st.shEarn, st.shSpent, wal.sh, prof.lvx] = keep; saveBests(); saveWallet(); return o; });
        ok(B.lv === 25 && B.spent === 25 && B.run === 2, `level 25 at 22,100 shards; buying a continue never lowers it; a run's shards raise it (${B.lv}, ${B.spent}, ${B.run})`);
        ok(B.card === 25 && B.field === 25 && !B.tiles && !B.menu && /Level <i>25<\/i>/.test(B.hero) && /to level 26/.test(B.hero) && /Highest level/.test(B.top), 'the level is on the profile, the player card and the share cards, and nowhere on the menu'); }
      // Impossible, past its one official continue: the run plays on as a Practice Score
      await p.evaluate(() => { closeSheet(); }); await p.waitForTimeout(600);
      await p.evaluate(() => { ent = 4; mode = 'normal'; sliderV = 110; diff = SECT_DIFF[5]; wal.cont = 5; startGame(); score = 300; }); await p.waitForTimeout(200);
      for (const sc of [500, 700]) { await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')); await p.evaluate(() => doContinue()); await p.waitForTimeout(200); await p.evaluate(sc => { score = sc; }, sc); }
      await p.evaluate(() => window.__crash()); await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')); await p.waitForTimeout(300);
      const x = await p.evaluate(() => ({ best: bests[bkey()], pb: prof.pb[bkey()], top: board[bkey()][0], card: cardInfo(score, true), note: document.querySelector('#onote').textContent, gc: pendingGc.concat(window.__calls.filter(c => c.method === 'submitScore').map(c => c.opts)).filter(s => /impossible/.test(s.leaderboardId)).map(s => s.score) }));
      ok(x.best === 500 && x.pb === 700, `official best stays at the cap (500), Practice Score 700 (got ${x.best} / ${x.pb})`);
      ok(x.top.s === 500 && x.top.c === 1 && x.top.px === 700, `the board keeps 500 with 1 continue, noting 700 (${JSON.stringify(x.top)})`);
      ok(Math.max(...x.gc) === 500, `Game Center gets only the official 500 (${x.gc.join(',')})`);
      ok(x.card.verified === false && x.card.tiles.some(t => t[1] === 'OFFICIAL SCORE'), 'the share card loses the verified check and shows the official score');
      ok(/Practice Score/.test(x.note), 'the crash screen says it is a Practice Score');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    // ---- the Home Screen widgets: the app hears your level and shards, and a tap on a widget starts a run or opens the profile ----
    console.log('Home Screen widgets');
    { const { p, errs, ctx } = await page(browser); const sent = () => p.evaluate(() => window.__calls.filter(c => c.plugin === 'App' && c.method === 'widget').map(c => c.opts));
      await until(p, () => window.__calls.some(c => c.method === 'widget'), null, 5000); const n0 = (await sent()).length;
      await p.evaluate(() => { prof.st.shEarn = 22100; wal.sh = 12480; for (let i = 0; i < 5; i++) { saveWallet(); saveBests(); } }); await p.waitForTimeout(1500); const a = await sent(), w = a[a.length - 1];
      ok(a.length === n0 + 1 && w.shards === 12480 && w.level === 25 && w.part >= 0 && w.part < 1 && w.left === await p.evaluate(() => LV_AT[26] - 22100), `the widget gets the level and the shards once, however often the game saves (${JSON.stringify(w)})`);
      await p.evaluate(() => saveBests()); await p.waitForTimeout(1500); ok((await sent()).length === a.length, 'and nothing when nothing changed');
      await p.evaluate(() => window.__open('profile')); await p.waitForTimeout(1200); ok(await p.evaluate(() => pSheet._want && sTab === 'p'), 'a tap on the level widget opens the profile');
      await p.evaluate(() => window.__open('play')); await p.waitForTimeout(700); ok(await p.evaluate(() => state === 'menu' && pSheet._want), 'with a sheet open, Play Now leaves the game as it was');
      await p.evaluate(() => closeSheet()); await p.waitForTimeout(700); await p.evaluate(() => window.__open('play')); await p.waitForTimeout(700); ok(await p.evaluate(() => state === 'play'), 'on the menu, Play Now starts a run');
      await p.evaluate(() => { score = 7; window.__open('play'); }); await p.waitForTimeout(700); ok(await p.evaluate(() => state === 'play' && score >= 7), 'during a run, it only comes back to it');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close(); }

    // ---- 5. Photon, the Mythic event: its achievements stay out of sight until it is survived; crashing during or just before it earns real titles ----
    console.log('Photon (the Mythic event) and signature title colours');
    { const { p, errs, ctx } = await page(browser);
      const PX = ['light1', 'lightd', 'fallen', 'hells', 'lastl'];
      const look = () => p.evaluate(PX => { achOpen = true; [0, 1, 2, 3, 4, 5, 6, 7, 8].forEach(t => { achTOpen.add(t); achTSeen.add(t); }); openSheet('p'); renderSheet(true);
        const rows = [...document.querySelectorAll('.achr')].map(r => r.dataset.k), txt = document.querySelector('[data-sec=ach]').textContent;
        return { shown: PX.filter(k => rows.includes(k)), rows: rows.length, photon: /photon|proton/i.test(txt), head: document.querySelector('[data-sec=ach] .ghead small').textContent,
          godly: document.querySelector('[data-act=achtier][data-v="6"] small').textContent, secret: document.querySelector('[data-act=achtier][data-v="8"] small').textContent, epic: document.querySelector('[data-act=achtier][data-v="3"] small').textContent }; }, PX);
      let v = await look();
      ok(v.shown.length === 0 && !v.photon, `before Photon is survived none of its achievements is shown, nor its name (${v.shown.join(',') || 'none'})`);
      ok(v.rows === 346 && /of 350/.test(v.head) && /\/35$/.test(v.epic) && /\/21$/.test(v.godly) && /\/7$/.test(v.secret), `Photon's rows stay hidden but the totals are out of all 350 (${v.rows} rows, "${v.head}", Epic ${v.epic}, Godly ${v.godly}, Secret ${v.secret})`);
      ok(await p.evaluate(() => { achFind = 'light speed'; const h = achListHTML(); achFind = ''; return !/Light Speed/.test(h); }), 'search does not find them either');
      await p.evaluate(() => closeSheet()); await p.waitForTimeout(500);
      // crash while Photon is announced (its warning), then during it
      for (const ph of ['warn', 'on']) { await p.evaluate(() => { mode = 'normal'; sliderV = 50; diff = SECT_DIFF[2]; startGame(); score = 40; }); await p.waitForTimeout(200);
        await p.evaluate(ph => { wx.kind = 'light'; wx.phase = ph; wx.t = ph === 'warn' ? 0 : 12; wx.a = ph === 'warn' ? 0 : 1; window.__crash(); wx.kind = ''; wx.phase = ''; wx.a = 0; }, ph);
        await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')); await p.waitForTimeout(300); }
      const e = await p.evaluate(() => ({ hells: !!prof.ach.hells, fallen: !!prof.ach.fallen, w: prof.st.myW, d: prof.st.myD }));
      ok(e.hells && e.w === 1, 'crashing while Photon is announced earns Equal to the Hells');
      ok(e.fallen && e.d === 1, 'crashing during Photon earns Fallen Angel');
      // its light is still arriving in the first seconds: a crash then counts as just before it, not during it
      await p.evaluate(() => { mode = 'normal'; startGame(); score = 40; }); await p.waitForTimeout(200); await p.evaluate(() => { wx.kind = 'light'; wx.phase = 'on'; wx.t = 3; wx.a = 1; window.__crash(); wx.kind = ''; wx.phase = ''; wx.a = 0; });
      await until(p, () => state === 'dead' && document.querySelector('#over').classList.contains('on')); await p.waitForTimeout(300);
      ok(await p.evaluate(() => prof.st.myW === 2 && prof.st.myD === 1), 'crashing while its light is still arriving counts as just before it');
      await p.evaluate(() => goMenu()); await p.waitForTimeout(300);
      v = await look();
      ok(v.shown.join() === 'fallen,hells' && !v.photon, `once earned they show, still without naming Photon (${v.shown.join()})`);
      ok(v.rows === 348 && /\/21$/.test(v.godly), `and their rows appear (the totals stay out of 350) (${v.rows}, Godly ${v.godly})`);
      await p.evaluate(() => closeSheet()); await p.waitForTimeout(500);
      // survive Photon on Hard: everything about it appears, and the Secret survival title unlocks
      await p.evaluate(() => { mode = 'normal'; sliderV = 70; diff = SECT_DIFF[3]; ent = 3; startGame(); wx.dim = false; evRidden('light'); });
      const k = await p.evaluate(() => ({ lastl: !!prof.ach.lastl, light1: !!prof.ach.light1 })); ok(k.lastl && k.light1, 'surviving Photon on Hard unlocks Last Light (Secret) and Light Speed');
      await p.evaluate(() => { state = 'menu'; goMenu(); }); await p.waitForTimeout(300);
      v = await look();
      ok(v.rows === 351 && v.shown.length === 5 && /of 350/.test(v.head), `after surviving Photon all 350 and Game Over are listed (${v.rows}, ${v.head})`);
      // signature colours: themed titles wear their own, generic ones their tier's
      const c = await p.evaluate(() => { ['slayer', 'bags', 'richest', 'god', 'failure', 'r1', 'myth'].forEach(k => prof.ach[k] = Date.now()); renderSheet(true);
        const cls = k => (document.querySelector(`.achr[data-k="${k}"] .tn`) || {}).className || '';
        return { slayer: cls('slayer'), bags: cls('bags'), r1: cls('r1'), myth: cls('myth'), col: [achCol(ACH.find(a => a[0] === 'bags')), achCol(ACH.find(a => a[0] === 'slayer'))], title: titleHTML(ACH.find(a => a[0] === 'richest')) }; });
      ok(/sg-obsidian/.test(c.slayer) && /sg-money/.test(c.bags) && /sg-diamond/.test(c.title), `Slayer of God obsidian, Money Bags money green, Richest in the World diamond gold (${c.col.join(' ')})`);
      ok(!/\bsg\b/.test(c.r1) && !/\bsg\b/.test(c.myth), 'generic milestones keep their tier colour');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('What an unlocked achievement says');
    { const { ctx, p, errs } = await page(browser, `localStorage.mirrorProfile = localStorage.mirrorProfile || JSON.stringify({ name: 'Note', bests: {}, runs: 0, achSeed: 2 })`);
      const say = () => p.evaluate(() => { const n = document.querySelector('#wxnote'); return n.classList.contains('show') ? (n.querySelector(':scope > .tx b') || {}).textContent + '|' + ((n.querySelector(':scope > .tx small') || {}).textContent || '') : ''; }); // (the note before it fades out inside the same piece of glass)
      const run = ids => p.evaluate(ids => { achQ.length = 0; for (const k of ids) { prof.ach[k] = Date.now(); achQ.push(ACH.find(a => a[0] === k)); } achNext(); }, ids), idle = () => until(p, () => !achNext.busy && !document.querySelector('#wxnote').classList.contains('show'), null, 9000);
      await run(['r1']); await p.waitForTimeout(500); const one = await say(); await idle();
      await run(['r1', 'r5', 'c8', 'clean1k']); await p.waitForTimeout(500); const many = await say(); await idle();
      ok(one === 'Achievement unlocked|' && many === '4 achievements unlocked|', `Common, Uncommon and Rare share one small line, with no names (${one} ${many})`);
      await run(['r1', 'gr100', 'plv50']); const seen = []; for (let i = 0; i < 90 && seen.length < 3; i++) { const s = await say(); if (s && s !== seen[seen.length - 1]) seen.push(s); await p.waitForTimeout(120); }
      ok(seen.length === 3 && /^Half Century\|Legendary achievement/.test(seen[0]) && /^Motherlode\|Epic achievement/.test(seen[1]) && seen[2] === 'Achievement unlocked|', `Epic and rarer are named, the rarest first (${seen.join(', ')})`); await idle();
      await p.evaluate(() => { mode = 'normal'; startGame(); wx.cool = 1e9; }); await run(['r1', 'r5']); await p.waitForTimeout(1500); const quiet = await say(); await p.evaluate(() => goMenu()); const after = await until(p, () => /2 achievements unlocked/.test(document.querySelector('#wxnote').textContent) && document.querySelector('#wxnote').classList.contains('show'), null, 6000).then(() => true, () => false);
      ok(quiet === '' && after, 'the small line never interrupts a run: it waits until the run is over');
      // the new ones: pairs of events, one run's haul, and two the player has to stumble on
      const g = await p.evaluate(() => { const st = prof.st; prof.ach = {}; mode = 'normal'; startGame(); for (const k of ['heat', 'snow', 'fog', 'duck', 'aqua', 'fog', 'fog']) evRidden(k); const a = ['fireice', 'duckdive', 'dejavu', 'evr6', 'evr2', 'midsum', 'coldopen', 'endtimes'].map(k => +!!prof.ach[k]).join('');
        startGame(); runEvL = []; evRidden('bhole'); evRidden('dream'); evRidden('supernova'); const b = ['coldopen', 'endtimes'].map(k => +!!prof.ach[k]).join(''); runGot = 52; state = 'dead'; score = 777; recordRun(777); const c = [st.gemRun, st.s777, st.echo | 0].join(); state = 'play'; runCont = 0; state = 'dead'; recordRun(777); achCheck(); const d = [st.echo, +!!prof.ach.lucky7, +!!prof.ach.echo, +!!prof.ach.gr50].join(); st.shEarn = 2e5; achCheck(); return { a, b, c, d, z: !!prof.ach.plv75, h: st.hrs > 0 || new Date().getHours() >= 7 }; });
      ok(g.a === '11111000' && g.b === '11' && g.c === '52,1,0' && g.d === '1,1,1,1' && g.z && g.h, `lucky pairs, one run's gems, 777, twice the same score and level 75 are all noticed (${JSON.stringify(g)})`);
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close(); }

    console.log('Speed never stops rising');
    { const { ctx, p, errs } = await page(browser);
      const r = await p.evaluate(() => { const was = [mode, diff, level], N = [1, 5, 10, 20, 40, 80, 160], out = { solo: [], gap: [] }; mode = 'normal'; state = 'play'; reset();
        for (const d of [0, 1, 2]) { diff = d; out.solo.push(N.map(n => targetSpeed(n))); }
        diff = was[1]; for (const n of [20, 40, 80, 160]) { level = n; speed = targetSpeed(n); out.gap.push(rowGap() / speed); }
        const T0 = VS.T, k0 = VS.kind; mode = 'duel'; VS.kind = 'duel'; out.vs = [0, 29, 45, 60, 90, 120, 180].map(t => { VS.T = t; return [vsRamp(), vsRowK()]; }); VS.T = T0; VS.kind = k0; mode = 'normal'; out.off = [vsRamp(), vsRowK()]; [mode, diff, level] = was; state = 'menu'; return out; });
      const up = a => a.every((v, i) => !i || v > a[i - 1]);
      ok(r.solo.every(up) && r.solo.every(a => a[6] > a[4] * 1.5), 'in every difficulty each level is faster than the last, for ever');
      ok(up(r.gap.map(v => -v)) && r.gap[3] > 0, 'and the time between rows keeps shrinking, but never to nothing');
      ok(r.vs[0][0] === 1 && r.vs[1][0] === 1 && up(r.vs.slice(1).map(v => v[0])) && up(r.vs.slice(1).map(v => -v[1])), 'a duel starts as any run and speeds up without end from half a minute in');
      ok(r.vs[4][0] - r.vs[3][0] > 2 * (r.vs[3][0] - r.vs[1][0]), 'and much faster from a minute on (sudden death)');
      ok(r.off[0] === 1 && r.off[1] === 1, 'a normal run is not touched by the duel\'s rules');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Achievements: each kind has its own symbol');
    { const { ctx, p, errs } = await page(browser);
      const r = await p.evaluate(() => { const g = a => ACH_GK[a[0]] || 'star', ids = new Set(ACH.map(a => a[0])), up = ACH.filter(a => (a[4] | 0) >= 1); return { lost: Object.keys(ACH_GK).filter(k => !ids.has(k)), stars: up.filter(a => g(a) === 'star').map(a => a[0]), none: ACH.filter(a => { const k = g(a), d = k[0] === '@' ? WXICON[k.slice(1)] : ACH_GL[k]; return !d; }).map(a => a[0]), kinds: new Set(up.map(g)).size, common: ACH.filter(a => !(a[4] | 0) && g(a) === 'star').length, proton: achGlyph(ACH.find(a => a[0] === 'light1')) === `<svg viewBox="0 0 24 24" aria-hidden="true">${ACH_GL.star}</svg>` }; });
      ok(!r.lost.length && !r.none.length && !r.stars.length, 'every achievement above Common has one that exists, and none of them is a plain star ' + JSON.stringify([r.lost, r.none, r.stars])); ok(r.kinds >= 40 && r.common >= 50, `${r.kinds} different ones; most Commons keep the star (${r.common})`); ok(r.proton, 'Photon is not given away by its symbol'); ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close(); }
    console.log('Statistics: the Versus ring');
    { const { ctx, p, errs } = await page(browser);
      const r = await p.evaluate(async () => { const st = prof.st, K = ['duelN', 'duelW', 'duelD', 'svN', 'svW'], was = K.map(k => st[k]), nap = ms => new Promise(r => setTimeout(r, ms)), draw0 = vsDraw, log = []; vsDraw = (c, w, a) => { log.push(w); draw0(c, w, a); };
      try { [st.duelN, st.duelW, st.duelD, st.svN, st.svW] = [20, 12, 2, 0, 0]; statsOpen = false; openSheet('p'); await nap(1500); srows.querySelector('[data-act="stats"]').click(); await nap(1500); const c = srows.querySelector('.vrc'), sweep = log.slice(1); log.length = 0; renderSheet(); renderSheet(); await nap(200); const still = log.length, same = srows.querySelector('.vrc') === c; st.duelN++; st.duelW++; renderSheet(); await nap(900); const on = log.slice(); log.length = 0;
        const g = c.getContext('2d'), px = a => [...g.getImageData(Math.round((47 + 41 * Math.sin(a)) * 3), Math.round((47 - 41 * Math.cos(a)) * 3), 1, 1).data], full = px(Math.PI), rest = px(-.6); draw0(c, .03, 1); const p0 = px(0), p1 = px(.03 * 2 * Math.PI); closeSheet(); await nap(500); statsOpen = false;
        return { sweep, still, same, on, full, rest, gap: Math.max(...p0.slice(0, 3).map((v, i) => Math.abs(v - p1[i]))) }; } finally { vsDraw = draw0; K.forEach((k, i) => { st[k] = was[i]; }); } });
      ok(r.sweep.length > 5 && r.sweep.every((v, i, A) => !i || v >= A[i - 1]) && r.sweep[r.sweep.length - 1] === .6, 'the Versus ring runs round once when Statistics opens, and never backwards'); ok(r.still === 0 && r.same, 'fresh numbers on the page do not touch it'); ok(r.on.length > 2 && r.on[0] >= .6 && Math.abs(r.on[r.on.length - 1] - 13 / 21) < .001, 'and a new result carries it on from where it stands'); ok(r.full[3] === 255 && r.rest[3] < 60 && r.gap < 12, 'it is coloured as far as you have won, and a very short arc is one clean dash'); ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close(); }
    console.log('Statistics: the last twelve runs');
    { const { ctx, p, errs } = await page(browser);
      const r = await p.evaluate(async () => { const out = {}; prof.st.last = undefined; const d = document.createElement('div'); d.innerHTML = stChart(); out.none = d.textContent.includes('Your next run starts this chart') && d.querySelectorAll('button').length === 0;
        mode = 'normal'; state = 'play'; reset(); runCont = 0; runExt = false; for (let i = 1; i <= 15; i++) { runRanked = null; score = i * 10; recordRun(i * 10); } out.n = prof.st.last.length; out.ends = [prof.st.last[0][0], prof.st.last[11][0]];
        runCont = 1; recordRun(400); out.cont = [prof.st.last.length, prof.st.last[11][0], prof.st.last[10][0]]; runCont = 0; mode = 'zen'; recordRun(999); mode = 'practice'; recordRun(999); out.zen = prof.st.last[11][0]; mode = 'normal'; state = 'menu';
        statsOpen = true; openSheet('p'); await new Promise(r => setTimeout(r, 900)); out.first = document.getElementById('stv').textContent; document.querySelector('[data-act=strun][data-i="3"]').click(); out.pick = [document.getElementById('stv').textContent, prof.st.last[3][0].toLocaleString(), document.querySelectorAll('.stb.on').length, document.getElementById('stc').textContent]; return out; });
      ok(r.none, 'before the first run the chart says how it starts'); ok(r.n === 12 && r.ends[0] === 40 && r.ends[1] === 150, 'the last twelve runs are kept, oldest first');
      ok(r.cont[0] === 12 && r.cont[1] === 400 && r.cont[2] === 140, 'a continued run takes the place of its own earlier entry'); ok(r.zen === 400, 'Zen and Practice are not in it');
      ok(r.first === '400' && r.pick[0] === r.pick[1] && r.pick[2] === 1 && r.pick[3] === 'Normal · 8 runs ago', 'it opens on the latest run, and tapping another shows that one');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }
  } finally { await browser.close(); }
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });

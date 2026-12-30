// Player cards, our world leaderboards and crews, run against the real mirror.html in Chromium (Playwright), with the Social bridge
// (CloudKit) emulated in memory by social-mock.js.   node tests/web/social.test.js   (exit code 0 = all passed; SHOTS=dir saves screenshots)
const path = require('path');
const { chromium } = require('playwright');
const { SOCIAL_MOCK } = require('./social-mock');
const FILE = 'file://' + path.resolve(__dirname, '../../mirror.html');
const SHOTS = process.env.SHOTS || '';

let failed = 0, passed = 0;
const ok = (cond, msg) => { if (cond) { passed++; console.log('  ok  ' + msg); } else { failed++; console.log('  FAIL ' + msg); } };
const hex = s => Buffer.from(String(s), 'utf8').toString('hex');
const B = (o = {}) => Object.assign({ b2_0: 0, b2_1: 0, b2_2: 0, b2_3: 0, b2_4: 0, b2_5: 0, b3_0: 0, b3_1: 0, b3_2: 0, b3_3: 0, b3_4: 0, b3_5: 0 }, o);
const all12 = v => B(Object.fromEntries([2, 3].flatMap(p => [0, 1, 2, 3, 4, 5].map(d => ['b' + p + '_' + d, v]))));
const OWLS = 'c_' + hex('nightowls'), FULL = 'c_' + hex('packed');

function seed(extra = {}) {
  const now = Date.now();
  return Object.assign({
    me: { pid: 'T:me', alias: 'tester', user: '_me' },
    friends: [{ alias: 'ava_drops', score: 900, rank: 1, pid: 'T:ava' }, { alias: 'tester', score: 300, rank: 2, pid: 'T:me', me: true }],
    profiles: [
      Object.assign({ pid: 'T:ava', alias: 'ava_drops', name: 'Ava', tier: 3, vip: 1, status: 2, title: 'h500', show: 'hi,rank,combo,ach,sh,crew', shards: 1234, lv: 31, achN: 26, achT: 175, combo: 7, av: '3,1', crew: OWLS, crewName: 'Night Owls', crewAt: now - 5e6, rank: 1, rankK: '2_2', at: now - 1e6 }, B({ b2_2: 900, b2_3: 1000, b2_4: 1000 })),
      Object.assign({ pid: 'T:bo', alias: 'bo.plays', name: 'Bo', tier: 4, vip: 0, status: 5, show: 'hi,ach', achN: 3, achT: 175, crew: OWLS, crewName: 'Night Owls', crewAt: now - 4e6, at: now - 2e6 }, B({ b2_2: 400 })),
      Object.assign({ pid: 'T:cheat', alias: 'cheater', name: 'Cheat', tier: 0, crew: OWLS, crewName: 'Night Owls', crewAt: now - 3e6, at: now }, B({ b2_2: 99999999 })),
      ...Array.from({ length: 30 }, (_, i) => Object.assign({ pid: 'T:f' + i, alias: 'filler' + i, name: 'Filler ' + i, crew: FULL, crewName: 'Packed', crewAt: now - 9e6 + i }, B({ b2_0: 10 })))],
    crews: [{ id: OWLS, name: 'Night Owls', key: 'nightowls', owner: 'T:ava', members: 3, score: 5, at: now - 9e6, user: '_ava' },
      { id: FULL, name: 'Packed', key: 'packed', owner: 'T:f0', members: 30, score: 300, at: now - 8e6, user: '_f0' }],
    admin: { admins: ['_ownerUser', '_momUser'], owner: '_ownerUser', mom: '_momUser', momTitle: '' },
    gifts: [{ to: 'T:me', title: 'fractal', user: '_notTheOwner' }],
  }, extra);
}

async function open(browser, sd, bests) {
  const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: SHOTS ? 2 : 1 });
  await ctx.addInitScript(SOCIAL_MOCK, sd);
  if (bests) await ctx.addInitScript(b => { try { localStorage.mirrorBests = JSON.stringify(b); } catch (e) {} }, bests);
  const p = await ctx.newPage(); const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto(FILE); await p.waitForFunction(() => typeof soc === 'object' && soc.init && gc.ok, null, { timeout: 30000 });
  return { p, ctx, errs };
}
const until = (p, fn, arg, ms = 15000) => p.waitForFunction(fn, arg, { timeout: ms, polling: 50 });
const shot = async (p, name) => { if (SHOTS) await p.screenshot({ path: path.join(SHOTS, name + '.png') }); };

(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=swiftshader', '--enable-unsafe-swiftshader'] });
  try {
    console.log('Crew score: the sum of each member\'s bests over the 12 boards');
    { const { p, ctx, errs } = await open(browser, seed());
      const r = await p.evaluate(([three, twelve]) => ({ three: socTotal(three), twelve: socTotal(twelve), crew: crewTally([Object.assign({ pid: 'a', crew: 'x', crewAt: 1 }, three), Object.assign({ pid: 'b', crew: 'x', crewAt: 2 }, twelve)]).score,
        cats: SOC_CATS.length, cheat: socTotal({ b2_2: 99999999 }) }), [B({ b2_2: 1000, b2_3: 1000, b2_4: 1000 }), all12(1000)]);
      ok(r.cats === 12, '12 categories (6 difficulties × 2 column counts)');
      ok(r.three === 3000, `1,000 on Normal, Hard and Insane only: contributes 3,000 (${r.three})`);
      ok(r.twelve === 12000, `1,000 on every difficulty and both columns: contributes 12,000 (${r.twelve})`);
      ok(r.crew === 15000, `a crew of those two scores 15,000 (${r.crew})`);
      ok(r.cheat === 0, 'an impossible score counts for nothing');
      const cap = await p.evaluate(() => crewTally(Array.from({ length: 32 }, (_, i) => ({ pid: 'p' + i, crew: 'x', crewAt: 100 - i, b2_0: 1 }))));
      ok(cap.n === 30 && cap.score === 30 && !cap.list.some(m => m.pid === 'p0' || m.pid === 'p1'), 'only the first 30 members by join time count');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Reward tiers, credited once a day (the continue once a week)');
    { const { p, ctx } = await open(browser, seed());
      const r = await p.evaluate(() => { wal.sh = 0; wal.cont = 0; prof.soc.rd = ''; prof.soc.rw = ''; const out = [];
        const day = n => new Date(2026, 11, 14 + n, 12); // Monday 14 December 2026 + n days
        const t = (rank, d, counted = true) => { crewRewardTick(rank, counted, day(d)); out.push([wal.sh, wal.cont]); };
        t(1, 0); t(1, 0); t(2, 1); t(3, 2); t(4, 3); t(5, 4); t(6, 5); t(1, 5, false); t(1, 7); t(1, 7);
        return out; });
      ok(r[0][0] === 500 && r[0][1] === 1, `#1: +500 shards and +1 continue (${r[0]})`);
      ok(r[1][0] === 500 && r[1][1] === 1, 'the same day again: nothing more');
      ok(r[2][0] === 800 && r[2][1] === 1, `#2 the next day: +300, no second continue that week (${r[2]})`);
      ok(r[3][0] === 1000, `#3: +200 (${r[3][0]})`); ok(r[4][0] === 1100, `#4: +100 (${r[4][0]})`); ok(r[5][0] === 1200, `#5: +100 (${r[5][0]})`);
      ok(r[6][0] === 1200, '#6: nothing'); ok(r[7][0] === 1200, 'not counted in the crew (31st member): nothing');
      ok(r[8][0] === 1700 && r[8][1] === 2, `a new week: +500 and a new continue (${r[8]})`); ok(r[9][0] === 1700 && r[9][1] === 2, 'and only once');
      const tbl = await p.evaluate(() => CREW_REWARD.map(x => x.join('/')).join(' '));
      ok(tbl === '500/1 300/1 200/1 100/1 100/1', 'the reward table: 1st 500, 2nd 300, 3rd 200, 4th-5th 100; the top 5 all get the weekly continue');
      await ctx.close(); }

    console.log('World leaderboard and the player card');
    { const { p, ctx, errs } = await open(browser, seed(), B({ '2_2': 950 }));
      await p.evaluate(() => { per = 2; openSheet('l'); lbSect = 2; lbPer = 2; renderSheet(true); });
      await until(p, () => document.querySelectorAll('#srows .wrow[data-pid="T:ava"]').length > 0);
      const w = await p.evaluate(() => [...document.querySelectorAll('#srows .wrow')].map(r => r.textContent));
      ok(!w.some(t => /Cheat/.test(t)), 'an impossible score is left off the world board');
      ok(w.length >= 2 && /Bo/.test(w.join('|')), `the world board lists players from our own data (${w.length} rows)`);
      await until(p, () => document.querySelector('#sheet').classList.contains('open')); // (the light starts once the page has come up)
      ok(await p.evaluate(() => { const m = [...document.querySelectorAll('#sheet .row.mt')], first = m.filter(r => r.classList.contains('mt1')); return first.length > 0 && m.length > first.length && m.every(r => /gradient/.test(getComputedStyle(r).backgroundImage)) && getComputedStyle(first[0], '::after').animationName === 'mtfl' && [...first[0].children].every(x => getComputedStyle(x).zIndex === '1'); }), 'the top three are gold, silver and bronze, and the flare of light passes under their names');
      ok(await p.evaluate(() => prof.st.wRank['2_2'] === 1 && prof.st.wPlace[1] === 1 && prof.st.wP1['2_2'] === 1), 'your world rank on our board (950 beats 900): #1, recorded for the achievements');
      await shot(p, 'social_world');
      await p.click('#srows .wrow[data-pid="T:ava"]');
      await until(p, () => document.querySelector('#pcard.on') && !PC.busy);
      await p.waitForTimeout(800);
      const c = await p.evaluate(() => ({ t: document.querySelector('#pcbody').innerText, tier: !!document.querySelector('.pctier.t3'), vip: !!document.querySelector('.pcnr .vst'), mc: getComputedStyle(document.querySelector('.pctier')).getPropertyValue('--mc').trim() }));
      ok(/Ava/.test(c.t) && /@ava_drops/.test(c.t), 'the card shows the display name and the @Game Center username');
      ok(c.tier && /Max/.test(c.t) && c.mc === '#2a7bf2', 'Max membership, by its own mark and name');
      ok(c.vip, 'VIP is a little star'); ok(await p.evaluate(() => { const v = document.querySelector('.pcnr .vst'), n = document.querySelector('.pcn'), a = v.getBoundingClientRect(), b = n.getBoundingClientRect(); return a.height < b.height * .7 && a.left >= b.right && a.top > b.top && a.bottom < b.bottom && v.querySelector('rect').getAttribute('fill') === 'url(#rk_vip)' && getComputedStyle(v.querySelector('path')).stroke === 'rgb(255, 255, 255)' && getComputedStyle(document.querySelector('#rk_vip stop')).stopColor === 'rgb(143, 227, 255)' && !/VIP/.test(document.querySelector('.pchd').innerText); }), 'the icon it is bought under (white star, light blue to indigo), small, right beside the name, and never outweighing it');
      ok(await p.evaluate(() => [...document.querySelectorAll('#pcbody .rkm,#pcbody .pctitle,#pcbody .pcach')].every(e => { const c = getComputedStyle(e); return e.classList.contains('pctitle') ? c.boxShadow === 'none' && c.borderTopWidth === '0px' : c.boxShadow === 'none' && c.borderTopWidth === '0px' && c.backgroundColor === 'rgba(0, 0, 0, 0)' && c.backgroundImage === 'none'; })), 'titles, memberships and showcased achievements stand on their own: no pill or outline round them');
      ok(await p.evaluate(() => { const a = document.querySelector('.pcav.ring'), c = a && a.querySelector('canvas.rb'); return !!c && c.width > 100 && c.getContext('2d').getImageData(0, 0, c.width, c.height).data.some(v => v > 0); }), 'the members\' own ring runs round their picture');
      ok(/my left ball has trust issues/.test(c.t), 'their status line');
      ok(/1,234/.test(c.t) && /26\s*\/\s*175/.test(c.t) && /×7/.test(c.t), 'their showcase: shards, achievements x/total, best combo');
      ok(/Night Owls/.test(c.t), 'their crew');
      ok(await p.evaluate(() => { const w = document.querySelector('.pcw'), g = w.querySelector('.pcgs'), c = getComputedStyle(g), a = g.getBoundingClientRect(), b = w.getBoundingClientRect(); return w.style.getPropertyValue('--t') === tintOf(tintKey(PC.p.av, 3))[2] && /blur/.test(c.backdropFilter || c.webkitBackdropFilter) && !w.querySelector('.pcgs canvas,.pcgs img') && Math.abs(a.width - b.width) < 1 && Math.abs(a.height - b.height) < 1 && !/–/.test(document.querySelector('#pcbody').innerText); }), 'the card is one pane of glass in their colour, and never shows a dash for a number they don\'t have');
      await shot(p, 'social_card');
      await p.click('#pcard .pcx'); await until(p, () => !document.querySelector('#pcard.on'));
      await p.evaluate(() => { const r = document.querySelector('#srows .wrow[data-pid="T:bo"]'); r.click(); });
      await until(p, () => document.querySelector('#pcard.on') && !PC.busy); await p.waitForTimeout(700);
      const c2 = await p.evaluate(() => ({ t: document.querySelector('#pcbody').innerText, sup: !!document.querySelector('.pctier.t4 .supb'), vip: !!document.querySelector('.pcnr .vst') }));
      ok(c2.sup && /Supporter/.test(c2.t) && !c2.vip, 'Supporter in gold with its seal, and no star without VIP');
      ok(!/Mirror Shards/i.test(c2.t), 'shards stay hidden when the player didn\'t choose to show them');
      await shot(p, 'social_card_supporter');
      await p.evaluate(() => pcClose()); await until(p, () => !document.querySelector('#pcard.on'));
      // a friend from Game Center opens the same card
      await p.evaluate(() => loadFriends()); await until(p, () => fr && fr.boards && !frBusy); await p.evaluate(() => renderSheet(true));
      await p.evaluate(() => { const r = document.querySelector('#srows .wrow[data-fr="1"][data-pid="T:ava"]'); if (r) r.click(); });
      await until(p, () => document.querySelector('#pcard.on') && !PC.busy); ok(await p.evaluate(() => /compare/i.test(document.querySelector('#pcbody').innerText)), 'a friend\'s row opens their card, with Compare');
      await p.evaluate(() => pcClose());
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Your own card: status and showcase');
    { const { p, ctx, errs } = await open(browser, seed(), B({ '2_2': 500 }));
      await p.evaluate(() => openSheet('p')); await p.waitForTimeout(700);
      await p.evaluate(() => document.querySelector('#srows [data-act="pic"]').click()); await p.waitForTimeout(300); // 4.1: tapping your picture opens everything about you that can be changed
      await p.evaluate(() => document.querySelector('#srows [data-act="sost"]').click()); await p.waitForTimeout(200);
      await p.evaluate(() => document.querySelector('#srows [data-act="sostset"][data-i="7"]').click());
      ok(await p.evaluate(() => prof.soc.status === 7), 'picking a status line');
      { // who may change what: designs, rings and what shows are Max's and Supporter's; Plus, Pro and VIP show their badge or leave it off
        const R = await p.evaluate(() => { const has = () => { renderSheet(true); const q = x => [...document.querySelectorAll('#srows ' + x)].some(e => !e.closest('.mleave')), P = '[data-sec="pcard"] '; return ['[data-act="sotint"]', '[data-act="soring"]', '[data-act="soshow"]', 'input[data-sup="badge"]', 'input[data-sup="vip"]', '[data-act="unlock"]'].map(x => +q(P + x)).join(''); };
          const o = {}; prof.soc.tint = 'violet'; prof.soc.show = ['hi']; prof.sup.rs = 'ocean'; for (const [k, e, v] of [['free', 0, false], ['plus', 1, false], ['provip', 2, true], ['max', 3, false], ['sup', 4, true]]) { setEnt(e, false); vip = v; o[k] = [has(), socFields().show === 'hi', myTint() === 'violet', myRing(), socFields().av.split(',').length, socFields().tier, socFields().vip].join(); }
          prof.sup.badge = false; prof.sup.vip = false; const f = socFields(); o.off = [f.tier, f.vip, memBadge(), cardRing(f), f.av.length <= 12].join(); prof.sup.badge = prof.sup.vip = true;
          prof.sup.rs = 'gold'; const g4 = myRing(); setEnt(3, false); const g3 = myRing(); prof.sup.ring = false; o.ring = [g4, g3, myRing() === '', cardRing(socFields()) === '', cardRing({ tier: 4, av: '1,2' }), cardRing({ tier: 3 }), cardRing({ tier: 2 }) === ''].join(); prof.sup.ring = true; prof.sup.rs = ''; prof.soc.tint = ''; prof.soc.show = SOC_SHOW_DEF.slice(); vip = false; renderSheet(true); return o; });
        ok(R.free === '000001,false,false,,4,0,0', 'free: picture, name and status; the designs come with Max ' + R.free); ok(R.plus === '000101,false,false,,4,1,0' && R.provip === '000111,false,false,,4,2,1', 'Plus, Pro and VIP: only whether their badge shows ' + R.plus + ' ' + R.provip);
        ok(R.max === '111100,true,true,ocean,4,3,0' && R.sup === '111110,true,true,ocean,4,4,1', 'Max and Supporter: colour, ring, showcase and badges ' + R.max + ' ' + R.sup); ok(R.off === '0,0,,ocean,true', 'a badge that is off is gone from the published card, and the ring stays ' + R.off); ok(R.ring === 'gold,max,true,true,gold,max,true', 'gold is a Supporter\'s ring; none is none; older cards keep theirs ' + R.ring); }
      await p.evaluate(() => { document.querySelector('#srows [data-act="soring"]').click(); }); await p.waitForTimeout(150); await p.evaluate(() => document.querySelector('#srows .sorg[data-v="sunset"]').click()); ok(await p.evaluate(() => myRing() === 'sunset' && document.querySelector('#srows .phero .pav').dataset.ring === 'sunset' && document.querySelector('.sorg.on').dataset.v === 'sunset' && !document.querySelector('.sorg[data-v="gold"]')), 'choosing a ring puts it round your picture at once'); await p.evaluate(() => document.querySelector('#srows [data-act="soring"]').click());
      await p.evaluate(() => document.querySelector('#srows [data-act="sotint"]').click()); await p.waitForTimeout(200);
      ok(await p.evaluate(() => { const L = [...document.querySelectorAll('#srows .soct:not(.sorg)')].map(b => b.dataset.v); return L.length === PTINT.length - 1 && !L.includes('gold'); }), 'the colours for the card: every one but gold, which is a Supporter\'s');
      await p.evaluate(() => document.querySelector('#srows .soct[data-v="violet"]').click()); await p.waitForTimeout(100);
      ok(await p.evaluate(() => prof.soc.tint === 'violet' && myTint() === 'violet' && tintKey(socFields().av, 0) === 'violet' && socFields().av.length <= 12 && document.querySelector('.soct.on:not(.sorg)').dataset.v === 'violet'), 'choosing one keeps it and publishes it with the card');
      await p.evaluate(() => document.querySelector('#srows [data-act="soshow"]').click()); await p.waitForTimeout(200);
      await p.evaluate(() => { const i = document.querySelector('#srows input[data-shw="combo"]'); i.click(); const j = document.querySelector('#srows input[data-shw="sh"]'); j.click(); });
      ok(await p.evaluate(() => !prof.soc.show.includes('combo') && prof.soc.show.includes('sh')), 'showcase switches: best combo off, shards on');
      { const r = await p.evaluate(() => { const n = Date.now(), c = s => document.querySelector('#srows ' + s).click(), k = ['h500', 'r1', 's100', 'h1', 'c5']; k.forEach(i => prof.ach[i] = n); prof.soc.achShow = []; const o = { auto: achThree().length }, was = ent; setEnt(0, false); prof.soc.show = prof.soc.show.filter(x => x !== 'achs'); renderSheet(true); // free players too
          c('[data-act="soslot"][data-i="2"]'); o.rows = document.querySelectorAll('#srows .soach').length === ACH.filter(achGot).length || !!document.querySelector('#srows [data-act="soall"]'); c('[data-act="soach"][data-v="r1"]'); o.a = prof.soc.achShow[2] === 'r1' && prof.soc.achShow.length === 3; o.closed = socPick === -1; o.on = prof.soc.show.includes('achs');
          c('[data-act="soslot"][data-i="0"]'); c('[data-act="soach"][data-v="r1"]'); o.swap = prof.soc.achShow[0] === 'r1' && new Set(prof.soc.achShow).size === 3; o.next = socPick === 1; c('[data-act="soach"][data-v="h500"]'); o.two = prof.soc.achShow.slice(0, 2).join(); o.card = socFields().achShow.startsWith('r1,h500');
          delete prof.ach.r1; o.gone = !achThree().some(a => a[0] === 'r1'); prof.ach.r1 = n; const keep = [...prof.soc.achShow]; c('[data-act="soauto"]'); o.back = !prof.soc.achShow.length && achThree().length === 3; prof.soc.achShow = keep; setEnt(was, false); renderSheet(true); return o; });
        ok(r.auto === 3 && r.rows && r.a && r.closed && r.on, 'anyone can put an achievement of theirs on their card, in the place they tapped'); ok(r.swap && r.next && r.two === 'r1,h500' && r.card, 'one already there changes places, the next place opens, and the card is published with them'); ok(r.gone && r.back, 'only held ones show, and "Show my rarest instead" goes back'); }
      await shot(p, 'social_edit');
      await until(p, () => { const r = window.__soc.DB.Profile['p_' + Array.from(new TextEncoder().encode('T:me'), b => b.toString(16).padStart(2, '0')).join('')]; return r && r.status === 7 && !/combo/.test(r.show) && r.shards >= 0 && /h500/.test(r.achShow); }, null, 15000);
      ok(true, 'your card is published with the new status and showcase');
      await p.evaluate(() => document.querySelector('#srows [data-act="somy"]').click()); await until(p, () => document.querySelector('#pcard.on')); await p.waitForTimeout(700);
      const t = await p.evaluate(() => document.querySelector('#pcbody').innerText);
      ok(/currently arguing with a block/.test(t) && !/Best combo/i.test(t) && /Mirror Shards/i.test(t), 'your card preview follows your choices');
      ok(await p.evaluate(() => { const keep = PC.p, ctx = PC.ctx, d = document.createElement('div'), n = P => { PC.p = Object.assign({ pid: 'T:n', alias: 'new', name: 'New', av: '1,0', tier: 0, title: '', status: -1, show: SOC_SHOW_DEF.join(','), achN: 0, combo: 0, rank: 0 }, P); PC.ctx = { alias: 'new' }; d.innerHTML = pcHTML(); return [...d.querySelectorAll('.pcfk,.pcgrid>div')].map(e => e.innerText || e.textContent); };
        const none = n({}), some = n({ combo: 4, achN: 12 }), few = n({ show: 'ach' }); const big = n({ [SOC_F(SOC_CATS[0])]: 250000, combo: 9, rank: 5, achN: 12 }), alone = n({ [SOC_F(SOC_CATS[0])]: 250000 }), small = d.querySelectorAll('.pcfk.lg').length === 2; PC.p = keep; PC.ctx = ctx; window.__c = JSON.stringify([none, some, few, big, alone]); return none.length === 4 && some.length === 4 && /×4/.test(some[0]) && some.some(x => /^12/.test(x)) && few.length === 1 && !big.slice(0, 2).some(x => /250,000|Achievements/.test(x)) && big.some(x => /^250,000/.test(x)) && alone.some(x => /^250,000/.test(x)) && small && !/–|undefined|NaN/.test(window.__c); }), 'a player card has four numbers from the first day, what they have first; and never one they chose to hide; a high score of 250,000 never runs into their picture ' + await p.evaluate(() => window.__c));
      await shot(p, 'social_mycard');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Crews: create, leave, search and join, full crews, totals and the daily reward');
    { const { p, ctx, errs } = await open(browser, seed(), B({ '2_2': 1000, '2_3': 1000, '2_4': 1000 }));
      await p.evaluate(() => { wal.sh = 0; wal.cont = 0; prof.soc.rd = ''; prof.soc.rw = ''; openCrews(); }); await p.waitForTimeout(600);
      ok(await p.evaluate(() => !!crewNameProblem('ab') && !!crewNameProblem('fuck squad') && !!crewNameProblem('12345') && !crewNameProblem('Duck Squad')), 'crew names are checked: length, letters, nothing rude');
      await p.fill('#crname', 'night  OWLS'); await p.click('[data-cr="create"]'); await p.waitForTimeout(400);
      ok(await p.evaluate(() => /taken/.test(crErr) && !prof.soc.crew), 'a name already taken (ignoring case and spaces) is refused');
      await p.fill('#crname', 'Duck Squad'); await p.click('[data-cr="create"]');
      await until(p, () => prof.soc.crew && soc.mine && soc.mine.id === prof.soc.crew);
      const mine = await p.evaluate(() => ({ id: prof.soc.crew, score: soc.mine.score, db: !!window.__soc.DB.Crew[prof.soc.crew], t: document.querySelector('#crbody').innerText }));
      ok(mine.db && mine.score === 3000 && /3,000/.test(mine.t), `your new crew, scored 3,000 from your three 1,000s (${mine.score})`);
      await until(p, () => soc.crewB && soc.crewB.rank === 2);
      ok(await p.evaluate(() => soc.crewB.list[0].name === 'Night Owls' && soc.crewB.list[0].score === 3300), 'the crew leaderboard recounts Night Owls from its members (3,300: the cheater ignored), not from its cached total');
      await until(p, () => wal.sh === 300 && wal.cont === 1);
      ok(true, 'your crew is #2: today\'s 300 shards and the week\'s continue were added by themselves');
      await shot(p, 'social_crew');
      await p.evaluate(() => { for (const k of SOC_CATS) bests[k] = 1000; crewMine(true); }); await until(p, () => soc.mine && soc.mine.score === 12000 && !soc.mineBusy);
      ok(true, 'after a 1,000 on every board, you contribute 12,000');
      await p.evaluate(() => crewBoard(true)); await until(p, () => soc.crewB && soc.crewB.rank === 1 && !soc.cbBusy);
      ok(await p.evaluate(() => wal.sh === 300), 'now #1, but today\'s reward was already credited: nothing more today');
      ok(await p.evaluate(() => prof.st.crewTop10 === 1 && prof.st.crewTop1Since > 0 && prof.st.crewBest === 1), 'crew placing stats for the achievements: top 10, #1 since…');
      await p.click('[data-cr="leave"]'); await p.click('[data-cr="leave2"]'); await until(p, () => !prof.soc.crew);
      ok(await p.evaluate(() => !Object.keys(window.__soc.DB.Crew).some(id => id === 'c_' + Array.from(new TextEncoder().encode('ducksquad'), b => b.toString(16).padStart(2, '0')).join(''))), 'leaving: the crew, now empty, is removed');
      await p.fill('#crq', 'pack'); await until(p, () => crRes && crRes.length === 1);
      ok(await p.evaluate(() => document.querySelector('[data-cr="join"]').disabled), 'a full crew (30) can\'t be joined');
      await p.evaluate(() => crewJoin('c_' + Array.from(new TextEncoder().encode('packed'), b => b.toString(16).padStart(2, '0')).join('')).catch(e => window.__jf = e.message));
      await until(p, () => window.__jf); ok(await p.evaluate(() => /full/.test(window.__jf) && !prof.soc.crew), 'and the app refuses it too');
      await p.fill('#crq', 'night'); await until(p, () => crRes && crRes.length === 1 && crRes[0].name === 'Night Owls');
      await p.click('[data-cr="join"]'); await until(p, () => prof.soc.crew && soc.mine && soc.mine.n === 4);
      const j = await p.evaluate(() => ({ score: soc.mine.score, me: soc.mine.list.some(m => m.pid === 'T:me') }));
      ok(j.me && j.score === 3300 + 12000, `joined Night Owls: 3,300 + your 12,000 = ${j.score.toLocaleString()}`);
      await p.waitForTimeout(500); await shot(p, 'social_crew_joined');
      ok(await p.evaluate(() => { const r = window.__soc.DB.Profile['p_' + Array.from(new TextEncoder().encode('T:me'), b => b.toString(16).padStart(2, '0')).join('')]; return r.crew === prof.soc.crew && r.total === 12000; }), 'your Profile record carries the crew and your 12,000');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }

    console.log('Admins and gifts: only the server-set creator counts');
    { const { p, ctx } = await open(browser, seed());
      await p.waitForTimeout(800);
      ok(await p.evaluate(() => !prof.soc.gifts.fractal), 'a Mirror Fractal gift written by someone who is not the owner is ignored');
      await ctx.close();
      const s2 = seed(); s2.gifts = [{ to: 'T:me', title: 'fractal', user: '_ownerUser' }];
      const o2 = await open(browser, s2); await o2.p.waitForTimeout(800);
      ok(await o2.p.evaluate(() => !!prof.soc.gifts.fractal), 'one written by the owner\'s iCloud user (AdminConfig) is accepted');
      ok(await o2.p.evaluate(async () => { for (let k = 0; k < 40 && !GIFT.on; k++) await new Promise(r => setTimeout(r, 50)); return GIFT.on > 0; }), 'and it is shown at the menu by itself');
      ok(await o2.p.evaluate(() => { soc.st.user = '_me'; const v = duelVerdict({ a: 'T:me', b: 'T:own' }, [{ pid: 'T:me', score: 900, creator: '_me' }, { pid: 'T:own', score: 800, creator: '_ownerUser' }], 'T:me');
        const fake = duelVerdict({ a: 'T:me', b: 'T:own' }, [{ pid: 'T:me', score: 900, creator: '_me' }, { pid: 'T:own', score: 800, creator: '_someoneElse' }], 'T:me'); const A = soc.admin, fr = A.friends; A.friends = ['_pal']; const pal = u => duelVerdict({ a: 'T:me', b: 'T:own' }, [{ pid: 'T:me', score: 900, creator: '_me' }, { pid: 'T:own', score: 800, creator: u }], 'T:me'), f = pal('_pal'), g = pal('_x'); A.friends = fr; return v.won && v.owner && v.admin && !v.friend && !fake.admin && f.friend && !f.admin && f.who === '_pal' && !g.friend; }), 'duel results: beating an admin counts only when their score was written by their own iCloud user');
      await o2.ctx.close(); }

    console.log('Mirror Fractal by username, and the World Top 5 card');
    { const s3 = seed({ gifts: [] }); s3.admin.owner = '_me'; s3.admin.admins = ['_me']; const { p, ctx, errs } = await open(browser, s3, { '2_2': 700 }); await p.waitForTimeout(800);
      const give = n => p.evaluate(async n => { sTab = 's'; if (!pSheet.classList.contains('on')) openSheet('s'); renderSheet(true); const i = document.querySelector('#gvq'); if (!i) return 'no field'; i.value = n; i.dispatchEvent(new Event('input', { bubbles: true })); document.querySelector('[data-act=gvgo]').click(); for (let k = 0; k < 60 && (GV.busy || !GV.msg); k++) await new Promise(r => setTimeout(r, 30)); return GV.msg; }, n);
      const g1 = await give('@Ava_Drops'), G = await p.evaluate(() => Object.values(__soc.DB.Gift).map(g => g.to + ' ' + g.title + ' ' + g.creator).join());
      ok(/@ava_drops/.test(g1) && G === 'T:ava fractal _me', `the creator types a username in Settings and Mirror Fractal is theirs (${G})`);
      const g2 = await give('ava'), n2 = await p.evaluate(() => Object.keys(__soc.DB.Gift).length); ok(/No player called @ava\b/.test(g2) && n2 === 1, `only the exact username counts ("${g2.slice(0, 30)}")`);
      await give('tester'); await p.waitForTimeout(300); ok(await p.evaluate(() => !!prof.soc.gifts.fractal && !!prof.ach.fractal), 'and their own game unlocks the title');
      { const m = await p.evaluate(async () => { for (let k = 0; k < 300 && !document.querySelector('#gft.bt'); k++) await new Promise(r => setTimeout(r, 50)); const g = document.querySelector('#gft'), o = [!!g && g.querySelector('#gftt b').textContent, prof.soc.giftNew, achQ.some(a => a[0] === 'fractal')]; if (g) g.querySelector('[data-g=use]').click(); o.push(prof.title); if (g) g.querySelector('[data-g=done]').click(); for (let k = 0; k < 100 && (GIFT.on || document.querySelector('#gft')); k++) await new Promise(r => setTimeout(r, 50)); o.push(GIFT.on, !!document.querySelector('#gft')); return o.join(); }); ok(m === 'Mirror Fractal,0,false,fractal,0,false', `the gift has a moment of its own, with the title ready to use, even on a phone that can't draw it; no extra note (${m})`); }
      const both = await p.evaluate(async () => { let n = 0; achQ = [ACH.find(a => a[0] === 'god')]; achNext(); await new Promise(r => setTimeout(r, 500)); socToast('One', 'two'); await new Promise(r => setTimeout(r, 700)); for (let i = 0; i < 10; i++) { if (document.querySelector('#wxnote').classList.contains('show') && document.querySelector('#soctoast').classList.contains('show')) n++; await new Promise(r => setTimeout(r, 40)); } achQ = []; return n; }); ok(both === 0, 'an achievement note and another note are never on top of each other');
      // the card shows the very list the leaderboard shows, on the board where you stand best, with your own best at once
      const card = await p.evaluate(async () => { closeSheet(); await socBoard('2_2', true); await socBoard('3_2', true); const c = shareCards(700, false, cardInfo(700, false), '', '', 0).find(c => c.key === 'top5'), T = topRows(c.k), f = SOC_F(c.k); const a = T.rows.map(r => r.alias + ' ' + r.score + (r.me ? ' me' : '')).join(', '), b = socCleanList(soc.boards[c.k].list, c.k).slice(0, 5).map(q => (q.name || q.alias) + ' ' + socClamp(q[f]) + (q.pid === gc.pid ? ' me' : '')).join(', '); return { k: c.k, a, b, best: socMyRank().k, pic: c.make(1).slice(0, 15) }; });
      ok(card.k === '2_2' && card.k === card.best && /^Ava 900, .*700 me/.test(card.a) && card.pic === 'data:image/jpeg', `World Top 5: the real leaderboard (${card.k}: ${card.a})`);
      const far = await p.evaluate(() => { const B = soc.boards['2_1'] = { src: 'ck', at: 5, list: Array.from({ length: 100 }, (_, i) => ({ pid: 'T:z' + i, name: 'Z' + i, b2_1: 900 - i })) }; bests['2_1'] = 40; const a = topRows('2_1'); bests['2_1'] = 840; const b = topRows('2_1'); delete bests['2_1']; const c = topRows('2_1'); return [a.rows.length, a.mine.far, b.mine.rank, !!c.mine].join(); }); ok(far === '5,100+,62,false', `your own row below it: past the hundred, inside it, and none without a score (${far})`);
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close();
      const o = await open(browser, seed()); ok(await o.p.evaluate(() => { openSheet('s'); renderSheet(true); return !document.querySelector('#gvq') && !document.querySelector('.gvl'); }), 'nobody else has that field'); await o.ctx.close(); }

    console.log('Taking Mirror Fractal back: a list of everyone who has it, and it asks twice');
    { const s4 = seed(); s4.gifts = [{ to: 'T:ava', title: 'fractal', user: '_me', at: 5 }, { to: 'T:bo', title: 'fractal', user: '_me', at: 6 }, { to: 'T:cheat', title: 'fractal', user: '_notTheOwner', at: 7 }]; s4.admin.owner = '_me'; s4.admin.admins = ['_me']; s4.profiles.find(q => q.pid === 'T:ava').gifts = 'fractal'; const { p, ctx, errs } = await open(browser, s4); await p.waitForTimeout(700);
      const W = ms => p.waitForTimeout(ms), list = () => p.evaluate(() => [...document.querySelectorAll('.gvp b')].map(b => b.textContent).join()), db = t => p.evaluate(t => Object.values(__soc.DB.Gift).filter(g => g.to === t).map(g => g.title).join(), t), rm = n => p.evaluate(n => { [...document.querySelectorAll('.gvp')].find(d => d.textContent.includes(n)).querySelector('[data-act=gvrm]').click(); }, n), tap = y => p.evaluate(y => { const b = document.querySelector(`.sure [data-y="${y}"]`); b.click(); return b.disabled; }, y), up = () => p.evaluate(() => !!document.querySelector('.sure.open'));
      await p.evaluate(() => { openSheet('s'); renderSheet(true); }); await W(700); const L = await list(); ok(L === '@bo.plays,@ava_drops', `Settings lists everyone the creator gave it to, the newest first, and nobody a stranger "gave" it to (${L})`);
      await rm('ava'); await W(60); const f = await p.evaluate(() => { const r = document.querySelector('.sure').getBoundingClientRect(), t = document.querySelector('.sure').textContent; return r.width === innerWidth && r.height === innerHeight && /Are you sure\?/.test(t) && /@ava_drops/.test(t) && /No/.test(t) && /Yes/.test(t); }); ok(f && await db('T:ava') === 'fractal', 'Remove takes nothing yet: the whole screen asks "Are you sure?", Yes or No');
      const early = await tap(1); await W(120); ok(early === true && await up() && await db('T:ava') === 'fractal', 'a double tap can\'t answer it: Yes only wakes up after a moment');
      await W(300); await tap(0); await W(420); ok(!await up() && await db('T:ava') === 'fractal' && await list() === L, 'No changes nothing');
      await rm('ava'); await p.waitForFunction(() => { const y = document.querySelector('.sure [data-y="1"]'); return y && !y.disabled; }, null, { timeout: 8000 }); await tap(1); await p.waitForFunction(() => Object.values(__soc.DB.Gift).some(g => g.to === 'T:ava' && g.title === '-fractal') && document.querySelectorAll('.gvp').length === 1, null, { timeout: 8000 }).catch(() => {}); ok(await db('T:ava') === '-fractal' && await list() === '@bo.plays', 'Yes takes it back, and they leave the list');
      await p.evaluate(() => giveList()); await W(300); ok(await list() === '@bo.plays', 'and stay off it when it is loaded again'); await p.evaluate(() => closeSheet()); await W(600);
      const c = await p.evaluate(async () => { const w = ms => new Promise(r => setTimeout(r, ms)); soc.cards = {}; pcOpen({ pid: 'T:bo', alias: 'bo.plays' }); await w(900); PC.p = Object.assign({}, PC.p, { gifts: 'fractal', title: 'fractal' }); pcRender(true); const b = document.querySelector('[data-pc=ungift]'); if (!b) return 'no button'; b.click(); await w(800); document.querySelector('.sure [data-y="1"]').click(); await w(700); return [Object.values(__soc.DB.Gift).filter(g => g.to === 'T:bo').map(g => g.title).join(), !!document.querySelector('[data-pc=ungift]'), !!document.querySelector('[data-pc=gift]')].join(); }); ok(c === '-fractal,false,true', `the same from their card, asked the same way (${c})`);
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : '')); await ctx.close();
      // on the phone that loses it
      const s5 = seed(); s5.gifts = [{ to: 'T:me', title: 'fractal', user: '_ownerUser' }]; const q = await open(browser, s5); await q.p.waitForTimeout(900); const t = await q.p.evaluate(async () => { const G = Object.values(__soc.DB.Gift)[0], has = () => [!!prof.soc.gifts.fractal, !!prof.ach.fractal, prof.title, prof.soc.achShow.join('+')].join(), o = []; if (GIFT.on) { GIFT.close(); await new Promise(r => setTimeout(r, 550)); } prof.title = 'fractal'; prof.soc.achShow = ['fractal']; o.push(has());
        delete __soc.DB.Gift[G.id]; await socGifts(); o.push(has()); /* no answer about it: kept */ __soc.DB.Gift.x = { id: 'x', to: 'T:me', title: '-fractal', at: Date.now() + 9e5, modified: Date.now() + 9e5, creator: '_stranger' }; await socGifts(); o.push(has()); /* a stranger's word: kept */
        __soc.DB.Gift[G.id] = Object.assign({}, G, { title: '-fractal', modified: Date.now() }); await socGifts(); o.push(has()); __soc.DB.Gift.y = { id: 'y', to: 'T:me', title: 'fractal', modified: Date.now() + 50, creator: '_ownerUser' }; await socGifts(); o.push(has().slice(0, 9) + (prof.soc.giftNew > 0)); return o; });
      ok(t[0] === 'true,true,fractal,fractal' && t[1] === t[0] && t[2] === t[0], 'their own game keeps it when the server has nothing to say about it, and whatever a stranger writes'); ok(t[3] === 'false,false,,', `the creator's word takes it away: the gift, the title and its place on the card (${t[3]})`); ok(/^true,true/.test(t[4]), 'and given again, it is back'); ok(!q.errs.length, 'no page errors' + (q.errs.length ? ': ' + q.errs.join(' | ') : '')); await q.ctx.close(); }

    console.log('No CloudKit (no entitlement, simulator): everything says so, nothing breaks');
    { const { p, ctx, errs } = await open(browser, seed({ cloud: false }));
      await p.evaluate(() => openCrews()); await p.waitForTimeout(500);
      const t = await p.evaluate(() => document.querySelector('#crbody').innerText);
      ok(/aren't available/.test(t), 'the Crews panel explains it');
      await p.evaluate(() => { closeFsh($('#crewsh')); openSheet('l'); }); await p.waitForTimeout(800);
      ok(await p.evaluate(() => soc.boards[per + '_' + bucket()] && soc.boards[per + '_' + bucket()].src !== 'ck'), 'the world list falls back to Game Center');
      await shot(p, 'social_nocloud');
      ok(!errs.length, 'no page errors' + (errs.length ? ': ' + errs.join(' | ') : ''));
      await ctx.close(); }
  } catch (e) { failed++; console.log('  FAIL ' + (e && e.stack || e)); }
  await browser.close();
  console.log(`\n${passed} passed, ${failed} failed`); process.exit(failed ? 1 : 0);
})();

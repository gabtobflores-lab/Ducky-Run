// Sample players and crews for the tester pages only (tools/build-testers.sh adds this after tests/web/social-mock.js; the app never contains it).
// Every name is made up. The world boards say "samples", and what you do here stays in the browser.
(() => { try {
  const now = Date.now(), hex = s => Array.from(new TextEncoder().encode(s), b => b.toString(16).padStart(2, '0')).join('');
  const crew = (name, user) => ({ id: 'c_' + hex(name.toLowerCase().replace(/\s+/g, '')), name, key: name.toLowerCase().replace(/\s+/g, ''), user, owner: '', ownerAlias: '', members: 0, score: 0, at: now - 9e8 });
  const C = [crew('Night Owls', '_c0'), crew('Duck Squad', '_c1'), crew('Mirror Makers', '_c2'), crew('Tiny Dodgers', '_c3'), crew('Lava Lovers', '_c4'), crew('Slow Starters', '_c5')];
  // [alias, name, tier, vip, status, title, crew, scores on the 4-column boards, scores on the 6-column boards, achievements, combo, shards]
  const P = [['mirrorqueen', 'Mirror Queen', 3, 1, 2, 'h500', 0, [980, 940, 912, 610, 420, 96], [700, 655, 590, 300, 120, 20], 121, 44, 8420],
    ['dropzone', 'Drop Zone', 4, 0, 5, 'h500', 0, [900, 870, 655, 480, 150, 40], [610, 520, 410, 200, 60, 8], 98, 31, 5130],
    ['kai.taps', 'Kai', 2, 1, 7, 'h500', 1, [860, 700, 590, 370, 210, 22], [480, 420, 360, 90, 30, 4], 84, 27, 2210],
    ['pondlife', 'Pond Life', 1, 0, 9, '', 1, [720, 610, 480, 250, 90, 12], [300, 280, 200, 60, 10, 0], 52, 19, 940],
    ['quiet.storm', 'Quiet Storm', 3, 0, 11, 'h500', 2, [690, 560, 455, 330, 120, 15], [260, 240, 190, 80, 12, 0], 77, 22, 3075],
    ['two.left.feet', 'Two Left Feet', 0, 0, 3, '', 3, [410, 300, 180, 70, 12, 0], [120, 90, 40, 6, 0, 0], 21, 9, 160],
    ['ashfall', 'Ashfall', 2, 0, 4, '', 4, [350, 260, 150, 60, 9, 0], [90, 60, 22, 0, 0, 0], 33, 11, 480],
    ['nearly.there', 'Nearly There', 0, 0, 1, '', 5, [140, 90, 44, 8, 0, 0], [20, 12, 0, 0, 0, 0], 8, 5, 35]];
  const profiles = P.map(([alias, name, tier, vip, status, title, c, b2, b3, achN, combo, shards], i) => { const f = { pid: 'T:s' + i, alias, name, tier, vip, status, title, show: 'hi,rank,combo,ach,sh,crew', shards, runs: 200 + i * 37, achN, achT: 250, lv: [46, 38, 27, 21, 31, 9, 14, 4][i], combo, av: '', crew: C[c].id, crewName: C[c].name, crewAt: now - 8e8 + i * 1e6, rank: i + 1, rankK: '2_2', at: now - 1e6 * (i + 1) };
    b2.forEach((v, d) => { f['b2_' + d] = v; }); b3.forEach((v, d) => { f['b3_' + d] = v; }); C[c].score += b2.concat(b3).reduce((a, v) => a + v, 0); C[c].members++; return f; });
  const EV = 'fog,wind,rain,hail,storm,heat,sun,snow,halo,blossom,firefly,autumn,duck,aurora,meteor,golden,eclipse,prism,alien,skybound,supernova,bhole,crown,light,christmas,shrink,aqua,dream'.split(','), events = []; // sample event boards; you hold a place on two of them, so the Top 5 card can be seen
  EV.forEach((ev, j) => { P.slice(0, 5).forEach((q, i) => events.push({ ev, pid: 'T:s' + ((i + j) % 5), alias: P[(i + j) % 5][0], name: P[(i + j) % 5][1], tier: 0, score: Math.round((ev === 'golden' ? 410 : 212) - i * 23 - (j * 17) % 40), at: now - 1e6 * i })); });
  events.push({ ev: 'supernova', pid: 'T:me', alias: 'you', name: 'You', tier: 4, score: 231, at: now, user: '_me' }, { ev: 'crown', pid: 'T:me', alias: 'you', name: 'You', tier: 4, score: 176, at: now, user: '_me' });
  const runs = []; if (typeof SAMPLE_RUNS === 'object') for (const k in SAMPLE_RUNS) for (const i in SAMPLE_RUNS[k]) { const [score, data] = SAMPLE_RUNS[k][i], p = profiles[i]; p['b' + k] = score; runs.push({ k, pid: p.pid, alias: p.alias, name: p.name, av: '', score, data, at: p.at }); } // their best runs, to watch from the leaderboard (tools/tester-runs.js: played by a bot in the real game)
  const duels = [{ id: 'd_s1', a: 'T:s2', an: 'kai.taps', b: 'T:me', bn: 'you', seed: 4711, cfg: '3_2', at: now - 36e5 }, { id: 'd_s2', a: 'T:me', an: 'you', b: 'T:s0', bn: 'mirrorqueen', seed: 815, cfg: '2_3', at: now - 2e8, user: '_me' }, { id: 'd_s3', a: 'T:s4', an: 'quiet.storm', b: 'T:me', bn: 'you', seed: 99, cfg: '3_1', at: now - 1.5e8 },
    { id: 'd_s4', a: 'T:s1', an: 'dropzone', b: 'T:me', bn: 'you', seed: 2112, cfg: '3_1', at: now - 72e5 }, { id: 'd_s5', a: 'T:s3', an: 'pondlife', b: 'T:me', bn: 'you', seed: 640, cfg: '2_1', at: now - 9e6 }], // Kai, Drop Zone and Pond Life are friends of the developer here: winning theirs unlocks the three Boss secrets
    duelScores = [{ duel: 'd_s1', pid: 'T:s2', score: 48, at: now - 35e5 }, { duel: 'd_s2', pid: 'T:me', score: 212, at: now - 2e8 }, { duel: 'd_s2', pid: 'T:s0', score: 187, at: now - 1e8 }, { duel: 'd_s3', pid: 'T:me', score: 96, at: now - 1.4e8 }, { duel: 'd_s3', pid: 'T:s4', score: 131, at: now - 1.4e8 }, { duel: 'd_s4', pid: 'T:s1', score: 31, at: now - 71e5 }, { duel: 'd_s5', pid: 'T:s3', score: 22, at: now - 88e5 }];
  if (typeof MATCH_MOCK === 'function') MATCH_MOCK({ bots: [['kai.taps', '1,2'], ['pondlife', '5,8']] });
  SOCIAL_MOCK({ demo: 3, admin: { admins: ['_me'], owner: '_me', mom: '', momTitle: '', friends: ['_T:s2', '_T:s1', '_T:s3'] }, duels, duelScores, rivals: 15000, events, runs, me: { pid: 'T:me', alias: 'you', user: '_me' }, profiles, crews: C });
} catch (e) {} })();

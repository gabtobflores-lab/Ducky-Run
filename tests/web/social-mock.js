// A stand-in for the app's native bridge with the Social plugin (CloudKit public database) emulated in memory, for the web tests.
// It follows the contract of swift-app/MirrorDropApp.swift (class Social): the same methods, record fields, errors and rules:
// only the iCloud user who created a record may change it; one Profile per player (recordName p_<hex(teamPlayerID)>);
// one Crew per name (recordName c_<hex(normalized name)>); creatorUserRecordID is set by the "server", never by the caller.
//   const { SOCIAL_MOCK } = require('./social-mock'); await context.addInitScript(SOCIAL_MOCK, seed);
// seed: { me: { pid, alias, user }, profiles: [{ pid, user, ...fields }], crews: [{ name, user, ... }], admin: {...}, gifts: [...], bans: [...], cloud: true, demo: 1 (the tester page: no native bridge) }
function SOCIAL_MOCK(seed) {
  seed = seed || {};
  const me = Object.assign({ pid: 'T:me', alias: 'tester', user: '_me' }, seed.me || {});
  const hex = s => Array.from(new TextEncoder().encode(String(s)), b => b.toString(16).padStart(2, '0')).join('');
  const DB = { Profile: {}, Crew: {}, Gift: {}, Ban: {}, AdminConfig: {}, Duel: {}, DuelScore: {}, Run: {} };
  const put = (type, id, fields, user) => { DB[type][id] = Object.assign({}, fields, { id, creator: user, modified: Date.now() }); return DB[type][id]; };
  for (const p of seed.profiles || []) put('Profile', 'p_' + hex(p.pid), p, p.user || ('_' + p.pid));
  for (const c of seed.crews || []) put('Crew', c.id, c, c.user || '_other');
  if (seed.admin) put('AdminConfig', 'admins', seed.admin, '_developer');
  for (const r of seed.runs || []) put('Run', 'run_' + r.k + '_' + hex(r.pid), r, r.user || ('_' + r.pid));
  for (const d of seed.duels || []) put('Duel', d.id, d, d.user || ('_' + d.a)); for (const x of seed.duelScores || []) put('DuelScore', 'ds_' + String(x.duel).slice(2) + '_' + hex(x.pid), x, x.user || (x.pid === me.pid ? me.user : '_' + x.pid));
  (seed.gifts || []).forEach((g, i) => put('Gift', 'g_' + i, g, g.user));
  (seed.bans || []).forEach((b, i) => put('Ban', 'b_' + i, b, b.user));
  const PROFILE_KEYS = ['alias', 'aliasKey', 'name', 'title', 'tier', 'vip', 'status', 'show', 'shards', 'runs', 'achN', 'achT', 'lv', 'lvp', 'achShow', 'combo', 'av', 'crew', 'crewName', 'crewAt', 'rank', 'rankK', 'gifts', 'total', 'at']
    .concat([2, 3].flatMap(p => [0, 1, 2, 3, 4, 5].map(d => 'b' + p + '_' + d)));
  const clone = x => x ? JSON.parse(JSON.stringify(x)) : x;
  const fail = m => Promise.reject(new Error(m));
  const saveProfile = (pid, fields) => { const id = 'p_' + hex(pid), old = DB.Profile[id];
    if (old && old.creator !== me.user) return null; const f = {}; for (const k of PROFILE_KEYS) if (k in fields) f[k] = fields[k];
    return put('Profile', id, Object.assign({}, old || {}, f, { pid }), me.user); };
  const members = id => Object.values(DB.Profile).filter(p => p.crew === id).sort((a, b) => (a.crewAt || 0) - (b.crewAt || 0));
  window.__soc = { DB, me, calls: [] };
  const social = (m, o) => {
    if (seed.cloud === false && m !== 'status') return fail('unavailable: this build has no iCloud');
    if (window.__socOffline && m !== 'status') return fail('offline');
    switch (m) {
      case 'status': return Promise.resolve(seed.cloud === false ? { available: false, account: 'unknown', user: '', why: 'this build has no iCloud' } : { available: true, account: seed.account || 'available', user: me.user });
      case 'saveProfile': { if (o.pid !== me.pid) return fail('permission'); const r = saveProfile(o.pid, o.fields || {}); return r ? Promise.resolve({ profile: clone(r) }) : fail('permission'); }
      case 'fetchProfile': return Promise.resolve({ profile: clone(DB.Profile['p_' + hex(o.pid)] || null) });
      case 'fetchProfiles': return Promise.resolve({ profiles: (o.pids || []).map(p => DB.Profile['p_' + hex(p)]).filter(Boolean).map(clone) });
      case 'board': { const f = o.field; return Promise.resolve({ entries: Object.values(DB.Profile).filter(p => (p[f] || 0) > 0).sort((a, b) => b[f] - a[f] || (a.at || 0) - (b.at || 0)).slice(0, o.limit || 100).map(clone) }); }
      case 'saveRun': { if (o.pid !== me.pid) return fail('permission'); if (!/^[23]_[0-5]$/.test(o.k) || typeof o.data !== 'string' || o.data.length < 17 || o.data.length > 900000) return fail('bad'); const id = 'run_' + o.k + '_' + hex(o.pid), was = DB.Run[id]; if (was && was.creator !== me.user) return fail('permission');
        const r = clone(put('Run', id, { k: o.k, pid: o.pid, alias: o.alias, name: o.name, av: o.av, score: o.score, data: o.data, at: Date.now() }, me.user)); delete r.data; return Promise.resolve({ run: r }); }
      case 'topRuns': return Promise.resolve({ entries: Object.values(DB.Run).filter(r => r.k === o.k && r.score > 0).sort((a, b) => b.score - a.score).slice(0, o.limit || 20).map(({ id, k, pid, score, at, creator }) => ({ id, k, pid, score, at, creator })) });
      case 'fetchRun': return Promise.resolve({ run: clone(DB.Run['run_' + o.k + '_' + hex(o.pid)] || null) });
      case 'createCrew': { const id = 'c_' + hex(o.key); if (DB.Crew[id]) return fail('exists'); const at = Date.now();
        const c = put('Crew', id, { name: o.name, key: o.key, owner: o.pid, ownerAlias: o.alias, members: 1, score: 0, at }, me.user);
        saveProfile(o.pid, Object.assign({}, o.fields || {}, { crew: id, crewName: o.name, crewAt: at })); return Promise.resolve({ crew: clone(c), crewAt: at }); }
      case 'joinCrew': { const c = DB.Crew[o.id]; if (!c) return fail('notFound'); const L = members(o.id).filter(p => p.pid !== o.pid); if (L.length >= 30) return fail('full'); const at = Date.now();
        saveProfile(o.pid, Object.assign({}, o.fields || {}, { crew: o.id, crewName: c.name, crewAt: at })); return Promise.resolve({ crew: clone(c), crewAt: at, members: L.length + 1 }); }
      case 'leaveCrew': { saveProfile(o.pid, { crew: '', crewName: '', crewAt: 0 }); const c = DB.Crew[o.id]; if (c && c.creator === me.user && !members(o.id).length) delete DB.Crew[o.id]; return Promise.resolve({ ok: true }); }
      case 'fetchCrew': return Promise.resolve({ crew: clone(DB.Crew[o.id] || null) });
      case 'searchCrews': return Promise.resolve({ crews: Object.values(DB.Crew).filter(c => String(c.key).startsWith(o.q)).slice(0, 20).map(clone) });
      case 'findPlayers': return Promise.resolve({ profiles: Object.values(DB.Profile).filter(p => String(p.aliasKey || p.alias || '').toLowerCase().startsWith(o.q)).slice(0, 20).map(clone) });
      case 'crewLeaderboard': return Promise.resolve({ crews: Object.values(DB.Crew).sort((a, b) => (b.score || 0) - (a.score || 0)).slice(0, o.limit || 100).map(clone) });
      case 'crewMembers': return Promise.resolve({ members: members(o.id).slice(0, 60).map(clone) });
      case 'crewMembersMany': return Promise.resolve({ members: Object.values(DB.Profile).filter(p => (o.ids || []).includes(p.crew)).map(clone) });
      case 'updateCrew': { const c = DB.Crew[o.id]; if (!c) return fail('notFound'); if (c.creator !== me.user) return fail('permission'); Object.assign(c, { score: o.score, members: o.members, at: c.at }); return Promise.resolve({ crew: clone(c) }); }
      case 'admin': return Promise.resolve(clone(DB.AdminConfig.admins) || { admins: [], owner: '', mom: '', momTitle: '', friends: [] });
      case 'gifts': return Promise.resolve({ gifts: Object.values(DB.Gift).filter(g => g.to === o.pid).map(clone) });
      case 'givenTitles': return Promise.resolve({ gifts: Object.values(DB.Gift).filter(g => g.title === o.title || g.title === '-' + o.title).map(clone) });
      case 'takeTitle': { const L = Object.values(DB.Gift).filter(g => g.to === o.pid && g.title === o.title && g.creator === me.user), q = DB.Profile['p_' + hex(o.pid)]; for (const g of L) put('Gift', g.id, { to: g.to, title: '-' + o.title, at: Date.now() }, me.user); if (!L.length) put('Gift', 'g_' + Date.now(), { to: o.pid, title: '-' + o.title, at: Date.now() }, me.user); if (seed.demo && q && o.pid !== me.pid) { const no = x => String(x || '').split(',').filter(y => y && y !== o.title).join(','); q.gifts = no(q.gifts); q.achShow = no(q.achShow); if (q.title === o.title) q.title = ''; } return Promise.resolve({ taken: L.length }); }
      case 'giveTitle': { const g = put('Gift', 'g_' + Date.now(), { to: o.pid, title: o.title, at: Date.now() }, me.user), q = DB.Profile['p_' + hex(o.pid)]; if (seed.demo && q && o.pid !== me.pid) { q.gifts = (q.gifts ? q.gifts + ',' : '') + o.title; q.title = o.title; q.achShow = [o.title].concat(String(q.achShow || '').split(',').filter(x => x && x !== o.title)).slice(0, 3).join(','); } /* (on the tester page: what their own phone does with it) */ return Promise.resolve({ gift: clone(g) }); }
      case 'createDuel': { if (!o.a || !o.b) return fail('bad'); const id = 'd_' + (window.crypto && crypto.randomUUID ? crypto.randomUUID() : Date.now() + '-' + Math.random().toString(16).slice(2)); return Promise.resolve({ duel: clone(put('Duel', id, { a: o.a, b: o.b, an: o.an, bn: o.bn, seed: o.seed, cfg: o.cfg, at: Date.now() }, me.user)) }); }
      case 'postDuelScore': { const id = 'ds_' + String(o.duel).slice(2) + '_' + hex(o.pid), was = DB.DuelScore[id]; if (o.pid !== me.pid || (was && was.creator !== me.user)) return fail('permission'); return Promise.resolve({ score: clone(put('DuelScore', id, { duel: o.duel, pid: o.pid, score: o.score, at: Date.now() }, me.user)) }); }
      case 'fetchDuel': return Promise.resolve({ duel: clone(DB.Duel[o.id] || null), scores: Object.values(DB.DuelScore).filter(x => x.duel === o.id).map(clone) });
      case 'duels': { const D = Object.values(DB.Duel).filter(d => d.a === o.pid || d.b === o.pid).sort((a, b) => b.at - a.at).slice(0, 30), all = Object.values(DB.DuelScore);
        if (seed.rivals) for (const d of D) { const mine = all.find(x => x.duel === d.id && x.pid === me.pid), r = d.a === me.pid ? d.b : d.a; if (mine && Date.now() - mine.at > seed.rivals && !all.some(x => x.duel === d.id && x.pid === r)) all.push(put('DuelScore', 'ds_' + d.id.slice(2) + '_' + hex(r), { duel: d.id, pid: r, score: Math.max(3, Math.round(mine.score * (.72 + (d.seed % 60) / 100))), at: Date.now() }, '_' + r)); } // the sample rivals play their half a little later
        return Promise.resolve({ duels: D.map(clone), scores: all.filter(x => D.some(d => d.id === x.duel)).map(clone) }); }
      case 'bans': return Promise.resolve({ bans: Object.values(DB.Ban).map(clone) });
      default: return fail('Social.' + m + ' is not available');
    }
  };
  if (seed.demo) { // the tester page: only the Social calls (mirror.html uses them when it isn't in the app), remembered between visits
    window.__mdAddPlayer = a => clone(put('Profile', 'p_' + hex('T:x_' + a.toLowerCase()), { pid: 'T:x_' + a.toLowerCase(), alias: a, aliasKey: a.toLowerCase(), name: a, title: '', tier: 0, vip: 0, status: 3, show: 'hi,rank,combo,ach,sh,crew,achs', shards: 1250, runs: 64, achN: 41, achT: 350, lv: 8, lvp: 40, combo: 12, av: '', achShow: '', b2_2: 86, total: 86, at: Date.now() }, me.user)); // a username typed on the tester page that isn't one of the samples
    const KEY = 'mdSocDemo' + seed.demo; try { const o = JSON.parse(localStorage[KEY] || 'null'); if (o) for (const k in DB) for (const id in o[k] || {}) if (!DB[k][id] || o[k][id].creator === me.user) DB[k][id] = o[k][id]; } catch (e) {} // what you did; the samples themselves always come fresh
    window.__mdSocial = (m, o) => social(m, JSON.parse(JSON.stringify(o || {}))).then(r => { try { localStorage[KEY] = JSON.stringify(Object.assign({}, DB, { Run: Object.fromEntries(Object.entries(DB.Run).filter(([, r]) => r.creator === me.user)) })); } catch (e) {} return r; }); return; }
  const friends = seed.friends || [];
  window.Capacitor = { isNativePlatform: () => true, getPlatform: () => 'ios', nativePromise: (plugin, method, opts) => {
    opts = JSON.parse(JSON.stringify(opts || {})); window.__soc.calls.push({ plugin, method, opts });
    if (plugin === 'Social') return social(method, opts);
    if (plugin === 'Match' && window.__mdMatch) return window.__mdMatch(method, opts, e => window.onMatch(e));
    if (plugin === 'Preferences' && method === 'get') return Promise.resolve({ value: null });
    if (plugin === 'GameCenter' && (method === 'signIn' || method === 'player')) return Promise.resolve({ authenticated: true, alias: me.alias, displayName: 'Me', playerId: 'G:me', teamPlayerId: me.pid });
    if (plugin === 'GameCenter' && method === 'friends') { const boards = {}; for (const id of opts.leaderboardIds || []) boards[id] = friends; return Promise.resolve({ entries: friends, friends: friends.map(f => f.alias), boards }); }
    if (plugin === 'GameCenter' && method === 'ranks') return Promise.resolve({ boards: {} });
    if (plugin === 'GameCenter' && method === 'top') return Promise.resolve({ entries: friends, total: friends.length });
    if (plugin === 'Glass') return Promise.reject(new Error('Glass is not available'));
    return Promise.resolve({});
  } };
}
module.exports = { SOCIAL_MOCK };

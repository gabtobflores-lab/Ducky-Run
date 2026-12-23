// A stand-in for the app's Match plugin (a live GameKit match), with made-up rivals that vote, get ready, run and fall. For the web tests and the tester pages; the app never contains it.
// It speaks the contract of swift-app/MirrorDropApp.swift (class Match): open, send { d, fast }, leave; events { type: 'found', me, players }, { type: 'msg', from, d }, { type: 'left', id }.
//   MATCH_MOCK({ bots: [[alias, 'colour,symbol'], ...], wait: ms until the match is found, lives: [seconds each rival lasts], boss: true (a rival starts the run instead of you), speed: 1 (how fast the rivals' clock runs), start: ms from the start message to their first row })
function MATCH_MOCK(o) {
  o = Object.assign({ bots: [['kai.taps', '1,2'], ['mirrorqueen', '3,1']], wait: 1400, lives: null, boss: false, speed: 1, start: 5400 }, o || {});
  const ME = o.boss ? 'G:zz' : 'G:00', B = o.bots.map(([alias, av], i) => ({ id: 'G:b' + i, alias, av })); let emit = null, on = false, T = [], runs = [], sent = [];
  const later = (f, ms) => { T.push(setTimeout(() => { if (on) f(); }, ms)); }, say = (b, m) => emit && emit({ type: 'msg', from: b.id, d: JSON.stringify(m) }), rnd = (a, b) => a + Math.random() * (b - a);
  const lobby = first => B.forEach((b, i) => { if (b.gone) return; b.vote = Math.floor(rnd(1, 4.99)); b.rdy = false; if (!first) say(b, { k: 'lob' }); later(() => say(b, { k: 'vote', d: b.vote }), rnd(300, 1500)); if (Math.random() < .5) later(() => { b.vote = Math.floor(rnd(1, 4.99)); say(b, { k: 'vote', d: b.vote }); }, rnd(1800, 3200)); later(() => { b.rdy = true; say(b, { k: 'rdy', on: 1 }); start(); }, rnd(1500, 4200)); });
  let meRdy = false; const start = () => { if (o.boss && meRdy && B.every(b => b.rdy || b.gone)) { const L = B.filter(b => !b.gone), m = { k: 'go', seed: 12345, d: L[0].vote, ids: L.map(b => b.id).concat(ME) }; say(L[0], m); run(m); } };
  const run = m => { runs.forEach(clearInterval); runs = []; meRdy = false; const t0 = Date.now() + o.start; B.forEach((b, i) => { b.rdy = false; if (b.gone || !m.ids.includes(b.id)) return; const life = o.lives ? o.lives[i] : rnd(9, 26) + i * rnd(4, 15), rate = rnd(1.05, 1.5); const h = setInterval(() => { const t = (Date.now() - t0) / 1000 * o.speed; if (t < 0) return; const s = Math.floor(Math.min(t, life) * rate); if (t >= life) { clearInterval(h); say(b, { k: 'dead', s, t: +life.toFixed(2) }); return; } say(b, { k: 's', s, t: +t.toFixed(2) }); }, 400); runs.push(h); }); };
  window.__mdMatch = (m, a, cb) => { if (cb) emit = cb;
    if (m === 'open') { on = true; T.push(setTimeout(() => { if (!on) return; const me = window.gc && gc.alias || 'you'; emit({ type: 'found', me: ME, players: [{ id: ME, alias: me }, ...B.map(b => ({ id: b.id, alias: b.alias, pid: '' }))] }); B.forEach(b => { b.gone = false; say(b, { k: 'hi', n: b.alias, a: b.av, r: 1 }); }); lobby(true); }, o.wait)); return Promise.resolve({}); }
    if (m === 'send') { let q = {}; try { q = JSON.parse(a.d); } catch (e) {} sent.push(q); if (q.k === 'go') run(q); else if (q.k === 'rdy') { meRdy = !!q.on; start(); } else if (q.k === 'lob') lobby(); return Promise.resolve({}); }
    if (m === 'leave') { on = false; T.forEach(clearTimeout); T = []; runs.forEach(clearInterval); runs = []; return Promise.resolve({}); }
    return Promise.reject(new Error('Match.' + m + ' is not available')); };
  window.__match = { bots: B, sent, say, drop: i => { B[i].gone = true; clearInterval(runs[i]); emit({ type: 'left', id: B[i].id }); } };
}
module.exports = { MATCH_MOCK };

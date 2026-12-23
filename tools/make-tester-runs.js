// Sample runs for the tester pages' leaderboards: a bot plays the real game on every board and the runs are saved to tools/tester-runs.js (never part of the app).
//   NODE_PATH=$(npm root -g) node tools/make-tester-runs.js [board board …]      run it again when the saved-run format changes (rcRead refuses old ones)
const { chromium } = require('playwright'), path = require('path'), fs = require('fs'), ROOT = path.join(__dirname, '..');
const T = { // the score each sample player should reach: boards by columns per side _ difficulty, best player first
  '2_0': [980, 900, 860, 720, 690], '2_1': [940, 870, 700, 610, 560], '2_2': [912, 655, 590, 480, 455], '2_3': [610, 480, 370, 330, 250], '2_4': [420, 210, 150, 120, 90], '2_5': [96, 40, 22, 15, 12],
  '3_0': [700, 610, 480, 300, 260], '3_1': [655, 520, 420, 280, 240], '3_2': [590, 410, 360, 200, 190], '3_3': [300, 200, 90, 80, 60], '3_4': [120, 60, 30, 12, 10], '3_5': [20, 8, 4] };
const WHO = [0, 1, 2, 3, 4], out = path.join(ROOT, 'tools/tester-runs.js');
(async () => { const only = process.argv.slice(2), b = await chromium.launch(), R = {};
  if (only.length) try { Object.assign(R, new Function(fs.readFileSync(out, 'utf8') + ';return SAMPLE_RUNS;')()); } catch (e) {}
  const one = async k => { const p = await b.newPage({ viewport: { width: 390, height: 844 } }); await p.goto('file://' + path.join(ROOT, 'mirror.html')); await p.waitForTimeout(900); await p.addScriptTag({ path: path.join(ROOT, 'tests/web/bot.js') });
    const [per, sect] = k.split('_').map(Number); R[k] = {};
    for (let i = 0; i < T[k].length; i++) { const goal = T[k][i], cap = i ? R[k][WHO[i - 1]][0] - 1 : 999; let best = null;
      for (let n = 0; n < 14; n++) { const r = await p.evaluate(o => { BOT.gap = .075; const r = BOT.run(o); state = 'menu'; reset(); return { score: r.score, data: r.data, ev: r.ev }; }, { per, sect, mode: 'normal', noev: false, stop: goal, tmax: 320 }); if (r.data && r.score <= cap && r.score > 0 && (!best || Math.abs(r.score - goal) < Math.abs(best.score - goal))) best = r; if (best && Math.abs(best.score - goal) <= Math.max(3, goal * .04)) break; }
      if (!best) { console.log(k, i, 'none'); break; } R[k][WHO[i]] = [best.score, best.data]; }
    console.log(k, Object.values(R[k]).map(x => x[0] + ':' + x[1].length).join(' ')); await p.close(); };
  const ks = Object.keys(T).filter(k => !only.length || only.includes(k)), pull = async () => { while (ks.length) await one(ks.shift()); }; await Promise.all([pull(), pull(), pull(), pull()]); await b.close();
  fs.writeFileSync(out, '// Made by tools/make-tester-runs.js: runs a bot played in the real game, for the sample players on the tester pages. {board: {sample player: [score, saved run]}}\nconst SAMPLE_RUNS = ' + JSON.stringify(Object.fromEntries(Object.keys(T).map(k => [k, R[k]]))) + ';\n'); console.log('KB', fs.statSync(out).size / 1024 | 0); })();

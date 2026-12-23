#!/bin/bash
# The Apple Watch rules in Swift and the tester page's copy in JavaScript must play exactly the same run.   tests/watch/same.sh   (needs swiftc and node)
cd "$(dirname "$0")/../.."; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
${SWIFTC:-swiftc} -swift-version 5 -parse-as-library watch-app/WatchGame.swift tests/watch/trace.swift -o "$T/t" && "$T/t" > "$T/swift.txt" || exit 1
node -e "
const { Game } = require('./tools/tester-watch.js');
for (const seed of [3, 8, 21, 34]) { let s = seed; const R = () => { s = Number((BigInt(s) * 1103515245n + 12345n) % 2147483648n); return s / 2147483648; }; const g = new Game(1.05, R); let n = 0;
  while (!g.over && n < 5400) { if (seed !== 34 || n < 900) { const b = g.things.filter(o => o.k === 'b' && o.y < g.by + 42).reduce((a, o) => !a || o.y >= a.y ? o : a, null); if (b) g.move(1 - (b.l < 2 ? b.l : 3 - b.l)); }
    g.step(n % 7 === 0 ? .033 : 1 / 60); n++;
    if (n % 60 === 0 || g.over) console.log(seed, n, g.score, g.combo, g.level, g.over, g.speed.toFixed(4), g.x[0].toFixed(4), g.things.reduce((a, o) => a + o.y, 0).toFixed(4), g.things.length); } }" > "$T/js.txt"
if diff "$T/swift.txt" "$T/js.txt" > "$T/d"; then echo "same: $(wc -l < "$T/js.txt") checkpoints in 4 runs"; else head -6 "$T/d"; echo "DIFFERENT"; exit 1; fi

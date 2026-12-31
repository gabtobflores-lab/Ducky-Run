// Prints a run of the Swift rules with a fixed set of dice, for tests/watch/same.sh to compare with the browser copy (tools/tester-watch.js).
import Foundation
struct TraceDice { var s: UInt64; mutating func next() -> Double { s = (s * 1103515245 + 12345) % 2147483648; return Double(s) / 2147483648 } }
@main struct Trace { static func main() {
    for seed in [3, 8, 21, 34] as [UInt64] {
        var d = TraceDice(s: seed); let g = WatchGame(aspect: 1.05, random: { d.next() }); var n = 0
        while !g.over && n < 5400 {
            if seed != 34 || n < 900, let b = g.things.filter({ $0.kind == .block && $0.y < g.ballY + 42 }).max(by: { $0.y < $1.y }) { g.move(to: 1 - (b.lane < 2 ? b.lane : 3 - b.lane)) }
            _ = g.step(n % 7 == 0 ? 0.033 : 1.0 / 60); n += 1
            if n % 60 == 0 || g.over { print(seed, n, g.score, g.combo, g.level, g.over, String(format: "%.4f %.4f %.4f %d", g.speed, g.x[0], g.things.map(\.y).reduce(0, +), g.things.count)) }
        }
    }
} }

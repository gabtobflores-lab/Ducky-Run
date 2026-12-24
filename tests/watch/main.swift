// Plays the Apple Watch game's rules (watch-app/WatchGame.swift, WatchShow.swift) without a watch:   swiftc watch-app/WatchGame.swift watch-app/WatchShow.swift tests/watch/main.swift -o /tmp/w && /tmp/w
import Foundation

var passed = 0, failed = 0
func ok(_ c: Bool, _ m: String) { if c { passed += 1; print("  ok  " + m) } else { failed += 1; print("  FAIL " + m) } }
struct Dice {
    var s: UInt64
    mutating func next() -> Double { s = s &* 6364136223846793005; s = s &+ 1442695040888963407; let n: UInt64 = (s >> 33) % 1_000_000; return Double(n) / 1_000_000 }
}
func game(_ seed: UInt64, aspect: Double = 1.05) -> WatchGame { var d = Dice(s: seed * 7919 + 11); return WatchGame(aspect: aspect, random: { d.next() }) }

/// a careful player: it moves to the open side of the next row, `react` seconds after the last row has gone by
func play(_ g: WatchGame, seconds: Double, dt: Double = 1.0 / 60, react: Double = 0, look: (WatchGame) -> Void = { _ in }) -> [WatchGame.Event] {
    var all: [WatchGame.Event] = [], wait = 0.0
    while g.time < seconds && !g.over {
        let next = g.things.filter { $0.kind == .block && $0.y < g.ballY + 42 }.max { $0.y < $1.y }
        if let n = next {
            let side: Int = n.lane < 2 ? n.lane : 3 - n.lane, want: Int = 1 - side
            if want == g.position { wait = 0 } else { wait += dt; if wait >= react { g.move(to: want); wait = 0 } }
        }
        all += g.step(dt); look(g)
    }
    return all
}

print("Every row leaves exactly one way through, and there is always time to take it")
do {
    var open = true, seen = 0, dead = 0, best = 0
    for s in 1...40 {
        let g = game(UInt64(s)); var rows: [Int: Set<Int>] = [:]
        _ = play(g, seconds: 150) { g in for o in g.things where o.kind == .block { rows[o.row, default: []].insert(o.lane < 2 ? o.lane : 3 - o.lane) } }
        open = open && rows.values.allSatisfy { $0.count == 1 }; seen += rows.count; dead += g.over ? 1 : 0; best = max(best, g.score)
    }
    ok(open, "\(seen) rows in 40 runs, each blocking one of the two positions"); ok(dead == 0, "a player who follows the open side never crashes, for 150 seconds (\(dead) did)"); ok(best > 300, "and scores well (best \(best))")
    var slow = 0; for s in 1...40 { let g = game(UInt64(s)); _ = play(g, seconds: 60, react: 0.2); slow += g.over ? 1 : 0 }
    ok(slow == 0, "even answering a fifth of a second late, for the first minute (\(slow) of 40 crashed)")
}
print("The same on every watch and at every frame rate")
// the field below the clock: from a very short one to the whole screen
let watches: [(name: String, w: Double, h: Double)] = [("the shortest field", 184, 176), ("40 mm", 162, 169), ("41 mm", 176, 181), ("42 mm", 187, 187), ("44 mm", 184, 196), ("45 mm", 198, 207), ("46 mm", 208, 210), ("49 mm", 205, 214), ("the whole screen", 205, 251)]
for (n, w, h) in watches {
    let g = game(5, aspect: h / w); _ = play(g, seconds: 90, dt: 1.0 / 30); ok(!g.over && g.score > 100, "\(n): 90 seconds at 30 frames a second (\(g.score) points)")
}
do { let g = game(9); var clock = FrameClock(); _ = clock.tick(100); ok(clock.tick(100.016) < 0.02 && clock.tick(140) <= 0.05, "a long stop never makes the game jump"); clock.reset(); ok(clock.tick(500) == 0, "and it starts again from nothing"); ok(g.step(0).isEmpty && g.time == 0, "no time, no step") }
print("Points, combo, speed")
do {
    let g = game(3); let ev = play(g, seconds: 60); var combo = 1, sum = 0, right = true, lost = 0
    for e in ev { switch e { case .gem(_, _, let p, _): right = right && p >= 1 && p <= 8 && p <= combo; combo = p + 1; sum += p; case .comboLost: lost += 1; default: break } }
    ok(right, "a gem is worth the combo, up to 8"); ok(g.score > sum, "and every row that goes by is a point (\(g.score) points, \(sum) from gems, \(lost) combos lost)")
    var ups = 0
    for e in ev { if case .level = e { ups += 1 } }
    ok(ups == 5 || ups == 6, "a speed-up every ten seconds")
    let start: Double = WatchGame.targetSpeed(0), v: [Double] = [0, 6, 12, 30, 60, 90].map { WatchGame.targetSpeed($0) }
    ok(g.speed > start + 80, "faster and faster")
    ok(zip(v, v.dropFirst()).allSatisfy { $0 < $1 } && v[2] < 440 && v[4] > 1000, "gently at first, and it never stops, so every run ends")
}
print("Moving and crashing")
do {
    let g = game(4); g.tap(); for _ in 0..<30 { _ = g.step(1.0 / 60) }
    let left: Double = abs(g.x[0] - WatchGame.laneX(1)), right: Double = abs(g.x[1] - WatchGame.laneX(2)), sum: Double = g.x[0] + g.x[1]
    ok(left < 1 && right < 1, "one tap moves both balls"); ok(abs(sum - WatchGame.width) < 0.001, "and they mirror each other exactly")
    let c = game(6); var ev: [WatchGame.Event] = []; while !c.over && c.time < 60 { ev += c.step(1.0 / 60) }
    ok(c.over, "doing nothing ends the run"); if case .crash(let b, let x, _)? = ev.last { ok(abs(c.x[b] - x) < 48, "at the ball that was hit") } else { ok(false, "with a crash") }
    let s = c.score, n = c.things.count; ok(c.step(0.02).isEmpty && c.score == s && c.things.count == n, "and nothing moves after it"); c.tap(); ok(c.target(0) == WatchGame.laneX(0), "not even the balls")
}
print("From Play to the score")
do {
    var d = Dice(s: 77); let s = WatchShow(best: 0, aspect: 1.05, random: { d.next() }); var now = 500.0
    func run(_ seconds: Double, _ each: () -> Void = {}) -> [WatchShow.Feel] { var f: [WatchShow.Feel] = []; let end = now + seconds; while now < end { now += 1.0 / 60; f += s.advance(to: now); each() }; return f }
    func follow() { let g = s.game; if let n = g.things.filter({ $0.kind == .block && $0.y < g.ballY + 42 }).max(by: { $0.y < $1.y }) { s.go(to: 1 - (n.lane < 2 ? n.lane : 3 - n.lane)) } }
    _ = run(1); ok(s.stage == .menu && s.game.time == 0, "the menu waits, with only the balls moving"); ok(abs(s.glide[0] + s.glide[1] - WatchGame.width) < 0.001, "mirrored there too")
    s.tap(); ok(s.game.position == 0, "a tap on the menu moves nothing in the game")
    s.play(); let a = run(20, follow); ok(a.contains(.go) && a.contains(.gem) && a.contains(.faster) && !a.contains(.crash), "Play starts a run, felt on the wrist")
    s.asleep = true; let t0 = s.game.time; _ = run(5); ok(s.game.time == t0 && s.hold == 3, "lowering the wrist stops it")
    s.asleep = false; let c = run(1.2); ok(s.game.time == t0 && c.contains(.count), "raising it counts 3, 2, 1"); let p = s.game.position; s.tap(); ok(s.hold != nil && s.game.position == p, "no move during the count"); let e = run(2, follow)
    ok(s.hold == nil && s.game.time > t0 + 0.4 && c.filter { $0 == .count }.count + e.filter { $0 == .count }.count == 3 && e.contains(.go), "then it goes on where it was, after exactly three beats")
    s.play(); ok(s.game.time > t0, "Play does nothing in the middle of a run")
    let x = run(30); ok(x.filter { $0 == .crash }.count == 1 && s.stage == .over, "not moving ends it, once"); ok(s.newBest && s.best == s.game.score && x.contains(.best), "the first score is a new best (\(s.best))"); ok(s.shows(ball: 0) != s.shows(ball: 1), "only the ball that was hit is gone")
    _ = run(5); ok(s.bits.isEmpty && s.rings.isEmpty && s.notes.isEmpty, "every spark goes out"); let was = s.best
    s.play(); ok(s.stage == .play && s.game.score == 0 && s.shows(ball: 0) && s.shows(ball: 1), "Play again starts from nothing"); _ = run(30); ok(s.stage == .over && s.best == max(was, s.game.score) && s.newBest == (s.game.score > was), "and the best is kept")
    let o = WatchShow(best: 9); o.play(); o.asleep = true; o.asleep = false; o.aspect = 1.2; ok(o.stage == .play && o.game.height == WatchGame.width * 1.05, "a run keeps its own field"); let m = WatchShow(); m.aspect = 1.2; ok(m.game.height == WatchGame.width * 1.2, "the menu takes the screen's")
}
print("\n\(passed) passed, \(failed) failed"); exit(failed == 0 ? 0 : 1)

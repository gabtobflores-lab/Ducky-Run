// Mirror Drop on Apple Watch: the rules, with nothing about drawing (WatchApp.swift draws it, tests/watch/main.swift plays it).
// The same game as on iPhone, on four columns and with no events: two balls that always mirror each other, one tap, rows of blocks that
// always leave one way through, gems that build the combo, and a speed-up every ten seconds. Distances are in the game's own units: the
// screen is always 400 across, whatever the watch.
import Foundation

final class WatchGame {
    static let width = 400.0, columns = 4, perSide = 2, blockW = 70.0, blockH = 44.0, ballR = 20.0, gemR = 15.0
    static let levelTime = 10.0, comboMax = 8

    struct Thing {
        enum Kind { case block, gem }
        let id: Int, kind: Kind, lane: Int, row: Int, phase: Double
        var y: Double
        var got = false, passed = false
    }
    /// what happened in a step, for the drawing, the sounds and the taps on the wrist
    enum Event: Equatable { case gem(x: Double, y: Double, points: Int, ball: Int), comboLost, tens(Int), level(Int), crash(ball: Int, x: Double, y: Double) }

    let height: Double, ballY: Double
    private(set) var position = 0                       // 0: the balls are far apart, 1: side by side
    private(set) var x: [Double], v: [Double] = [0, 0]  // the two balls
    private(set) var things: [Thing] = []
    private(set) var score = 0, combo = 1, level = 0, speed: Double, time = 0.0
    private(set) var over = false, hit = 0
    private var levelT = 0.0, nextY: Double, safe = 0, rows = 0, ids = 0, counted = Set<Int>()
    private var random: () -> Double

    /// aspect: the screen's height divided by its width
    init(aspect: Double, random: @escaping () -> Double = { Double.random(in: 0..<1) }) {
        height = WatchGame.width * aspect
        ballY = height * 0.77
        x = [WatchGame.laneX(0), WatchGame.laneX(3)]
        speed = WatchGame.targetSpeed(0)
        self.random = random
        nextY = -30
        fill()
    }

    static func laneX(_ lane: Int) -> Double { (Double(lane) + 0.5) * width / Double(columns) }
    /// big jumps first, smaller ones later (a small screen shows less of what is coming, so it is slower than on iPhone); there is no top speed: after about
    /// two minutes every step still adds a little more, and brings the rows a little closer, so every run ends
    static func pastTop(_ level: Int) -> Double { max(0, Double(level) - 12) }
    static func targetSpeed(_ level: Int) -> Double {
        let x = pastTop(level)
        return (205 + (440 - 205) * (1 - pow(0.84, Double(level)))) * (1 + 0.012 * x + 0.0005 * x * x)
    }
    /// the room between two rows: the length of the blocks and balls themselves, plus the time a tap needs, which gets shorter with every level but never too short
    var gap: Double {
        let x = WatchGame.pastTop(level)
        return 86 + speed * max(0.32, 0.48 - Double(level) * 0.014) / (1 + 0.010 * x + 0.0003 * x * x)
    }
    func target(_ ball: Int) -> Double { WatchGame.laneX(ball == 0 ? position : WatchGame.columns - 1 - position) }

    func tap() { move(to: 1 - position) }
    func move(to p: Int) { if !over { position = max(0, min(WatchGame.perSide - 1, p)) } }

    private func add(_ kind: Thing.Kind, _ lane: Int, _ y: Double) {
        things.append(Thing(id: ids, kind: kind, lane: lane, row: rows, phase: random() * 6.28, y: y)); ids += 1
    }
    private func addRow() {
        if rows > 0, random() < 0.62 { safe = 1 - safe }
        let blocked = 1 - safe, other = WatchGame.columns - 1 - blocked
        let r = random()   // a block in the way of one ball, or of both
        if r < 0.65 { add(.block, blocked, nextY) }
        if r >= 0.35 { add(.block, other, nextY) }
        if random() < 0.55 { add(.gem, random() < 0.5 ? safe : WatchGame.columns - 1 - safe, nextY - random() * 24) }
        rows += 1
        nextY -= gap
    }
    private func fill() { while nextY > -120 { addRow() } }

    func step(_ dt: Double) -> [Event] {
        guard !over, dt > 0 else { return [] }
        var events: [Event] = []
        time += dt; levelT += dt
        if levelT >= WatchGame.levelTime { levelT -= WatchGame.levelTime; level += 1; events.append(.level(level)) }
        speed += (WatchGame.targetSpeed(level) - speed) * min(1, dt * 2.5)
        // a critically damped spring, in small steps
        var h = dt
        while h > 0 {
            let s = min(0.004, h); h -= s
            for i in 0..<2 { v[i] += (36 * 36 * (target(i) - x[i]) - 72 * v[i]) * s; x[i] += v[i] * s }
        }
        for i in 0..<2 where abs(target(i) - x[i]) < 0.3 && abs(v[i]) < 6 { x[i] = target(i); v[i] = 0 }
        let d = speed * dt
        nextY += d
        for i in things.indices {
            things[i].y += d
            let o = things[i], ox = WatchGame.laneX(o.lane), dy = o.y - ballY
            switch o.kind {
            case .block:
                if dy > 40, counted.insert(o.row).inserted { score += 1; if score % 10 == 0 { events.append(.tens(score)) } }
                if abs(dy) < 38 { for b in 0..<2 where abs(x[b] - ox) < 48 { over = true; hit = b; events.append(.crash(ball: b, x: ox, y: o.y)); return events } }
            case .gem:
                if !o.got, abs(dy) < 40, let b = (0..<2).first(where: { abs(x[$0] - ox) < 36 }) {
                    things[i].got = true
                    score += combo
                    events.append(.gem(x: ox, y: o.y, points: combo, ball: b))
                    combo = min(WatchGame.comboMax, combo + 1)
                } else if !o.got, !o.passed, dy > 62 {
                    things[i].passed = true
                    if combo > 2 { events.append(.comboLost) }
                    combo = 1
                }
            }
        }
        things.removeAll { $0.y > height + 60 || $0.got }
        if counted.count > 64, let low = things.map(\.row).min() { counted = counted.filter { $0 >= low } }
        fill()
        return events
    }
}

/// the time between two pictures, at most a twentieth of a second: after a pause or a stutter the game carries on from where it was, it never jumps ahead
struct FrameClock {
    private var last: Double?
    mutating func tick(_ now: Double) -> Double { defer { last = now }; guard let l = last else { return 0 }; return min(max(0, now - l), 1.0 / 20) }
    mutating func reset() { last = nil }
}

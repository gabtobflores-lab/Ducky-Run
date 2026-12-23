// Mirror Drop on Apple Watch: what surrounds the rules, from Play to the score. The crash, the sparks, the points that float up, the 3-2-1 when you
// lower your wrist and come back. Still nothing about drawing, so it can be tested anywhere; WatchApp.swift draws what is in here.
import Foundation

final class WatchShow {
    enum Stage { case menu, play, over }
    enum Tint { case pink, teal, gold, white }
    /// what is felt on the wrist
    enum Feel: Equatable { case move, gem, comboLost, faster, count, go, crash, best }
    struct Bit { var x: Double, y: Double, vx: Double, vy: Double, life: Double, full: Double, size: Double, tint: Tint, fall: Double }
    struct Ring { var x: Double, y: Double, age: Double, life: Double, from: Double, to: Double, tint: Tint }
    struct Note { var text: String, x: Double, y: Double, age: Double }

    private(set) var stage = Stage.menu, game: WatchGame, best: Int, newBest = false
    private(set) var bits: [Bit] = [], rings: [Ring] = [], notes: [Note] = []
    private(set) var clock = 0.0            // seconds since the app opened, only for gentle movement
    private(set) var crashed: Double?       // seconds since the crash
    private(set) var faster = 0.0           // 1, falling to 0: SPEED UP!
    private(set) var pop = 0.0              // 1, falling to 0: the score has just grown
    private(set) var hold: Double?          // the 3-2-1: seconds left, or waiting for the wrist when `asleep`
    private(set) var moved = false          // the first tap has been made
    private(set) var glide = [0.0, 0.0]     // the menu's two balls
    var asleep = false { didSet { if asleep, stage == .play, crashed == nil { hold = 3 } } }
    var aspect: Double { didSet { if aspect != oldValue, stage != .play { game = make() } } }
    private var frames = FrameClock(), feels: [Feel] = [], dice: () -> Double

    init(best: Int = 0, aspect: Double = 1.05, random: @escaping () -> Double = { Double.random(in: 0..<1) }) {
        self.best = best; self.aspect = aspect; dice = random
        game = WatchGame(aspect: aspect, random: random)
    }
    private func make() -> WatchGame { WatchGame(aspect: aspect, random: dice) }

    func play() {
        guard stage != .play else { return }
        game = make(); stage = .play; crashed = nil; newBest = false; hold = nil; faster = 0; pop = 0
        bits = []; rings = []; notes = []; frames.reset(); feels.append(.go)
    }
    func tap() { go(to: 1 - game.position) }
    func go(to p: Int) {
        guard stage == .play, crashed == nil, hold == nil, p != game.position else { return }
        game.move(to: p); moved = true; feels.append(.move)
    }

    /// moves everything on to `now` and says what should be felt
    func advance(to now: Double) -> [Feel] {
        let dt = frames.tick(now)
        clock += dt
        // the menu's balls glide apart and together, as the game's do
        let k = 0.5 - 0.5 * cos(clock * 1.9), s = k * k * (3 - 2 * k)
        glide = [WatchGame.laneX(0) + 100 * s, WatchGame.laneX(3) - 100 * s]
        if !asleep {
            if let h = hold {
                let left = h - dt * 1.25
                if h == 3 || ceil(left) < ceil(h), left > 0 { feels.append(.count) }
                hold = left > 0 ? left : nil
                if hold == nil { feels.append(.go) }
            } else if stage == .play {
                if let c = crashed {
                    crashed = c + dt
                    if c + dt > 1.05 { finish() }
                } else { for e in game.step(dt) { show(e) } }
            }
            effects(dt)
        }
        defer { feels = [] }
        return feels
    }
    private func finish() {
        stage = .over
        if game.score > best { best = game.score; newBest = true; feels.append(.best) }
    }

    private func show(_ e: WatchGame.Event) {
        switch e {
        case let .gem(x, y, points, _):
            pop = 1; notes.append(Note(text: "+\(points)", x: x, y: y - 26, age: 0))
            burst(x, y, 7, .gold, 170, 0.45); burst(x, y, 3, .white, 120, 0.32); feels.append(.gem)
        case .comboLost: feels.append(.comboLost)
        case .tens(let n): pop = 1; notes.append(Note(text: "\(n)!", x: WatchGame.width / 2, y: game.height * 0.3, age: 0))
        case .level: faster = 1; feels.append(.faster)
        case let .crash(ball, _, _):
            crashed = 0; let x = game.x[ball], y = game.ballY, own: Tint = ball == 0 ? .pink : .teal
            burst(x, y, 20, own, 330, 0.95, big: 1.7); burst(x, y, 8, .white, 260, 0.6)
            rings.append(Ring(x: x, y: y, age: 0, life: 0.55, from: 14, to: 120, tint: own)); feels.append(.crash)
        }
    }
    private func burst(_ x: Double, _ y: Double, _ n: Int, _ tint: Tint, _ speed: Double, _ life: Double, big: Double = 1) {
        for _ in 0..<n {
            let a = Double.random(in: 0..<6.283), v = speed * Double.random(in: 0.25...1), l = life * Double.random(in: 0.5...1)
            bits.append(Bit(x: x, y: y, vx: cos(a) * v, vy: sin(a) * v, life: l, full: life, size: Double.random(in: 2.4...5) * big, tint: tint, fall: 420))
        }
    }
    private func effects(_ dt: Double) {
        faster = max(0, faster - dt / 1.3); pop = max(0, pop - dt * 5)
        for i in bits.indices {
            bits[i].life -= dt; bits[i].vy += bits[i].fall * dt
            bits[i].x += bits[i].vx * dt; bits[i].y += bits[i].vy * dt; bits[i].vx *= 1 - min(1, dt * 1.6)
        }
        for i in rings.indices { rings[i].age += dt }
        for i in notes.indices { notes[i].age += dt; notes[i].y -= 46 * dt }
        bits.removeAll { $0.life <= 0 }; rings.removeAll { $0.age >= $0.life }; notes.removeAll { $0.age >= 0.8 }
    }
    /// one ball is gone after a crash
    func shows(ball: Int) -> Bool { !(ball == game.hit && (crashed != nil || stage == .over)) }
}

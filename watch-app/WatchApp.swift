// Mirror Drop for Apple Watch. One screen: the name, the two balls and Play. No events, just the game, very small.
// Tap anywhere to move both balls, or turn the Digital Crown so the finger never covers them. WatchGame.swift has the rules, WatchShow.swift what happens around them.
import SwiftUI
import Combine
import WatchKit

@main
struct MirrorDropWatchApp: App {
    var body: some Scene { WindowGroup { RootView() } }
}

extension Color {
    init(hex: UInt32, _ alpha: Double = 1) {
        self.init(.sRGB, red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255, opacity: alpha)
    }
    static let ink = Color(hex: 0x2B2D42), ballPink = Color(hex: 0xFF6B81), ballTeal = Color(hex: 0x2EC4D6), gem = Color(hex: 0xFFB340)
}
private func shade(_ top: UInt32, _ middle: UInt32, _ bottom: UInt32) -> LinearGradient {
    LinearGradient(stops: [.init(color: Color(hex: top), location: 0), .init(color: Color(hex: middle), location: 0.55), .init(color: Color(hex: bottom), location: 1)], startPoint: .top, endPoint: .bottom)
}

/// keeps the show on the main thread, tells SwiftUI only when the screen changes, and turns what happens into taps on the wrist
@MainActor
final class Session: ObservableObject {
    @Published private(set) var stage = WatchShow.Stage.menu
    let show = WatchShow(best: UserDefaults.standard.integer(forKey: "best"))

    func play() { show.play(); stage = .play }
    func frame(_ date: Date, aspect: Double) {
        show.aspect = aspect
        #if DEBUG
        demo()
        #endif
        for f in show.advance(to: date.timeIntervalSinceReferenceDate) { feel(f) }
        if show.stage != stage { let s = show.stage, b = show.best; DispatchQueue.main.async { UserDefaults.standard.set(b, forKey: "best"); withAnimation(.spring(duration: 0.45, bounce: 0.25)) { self.stage = s } } }
    }
    private func feel(_ f: WatchShow.Feel) {
        let d = WKInterfaceDevice.current()
        switch f {
        case .move, .comboLost: break          // a tap you made yourself needs no answer; the balls are the answer
        case .gem, .count: d.play(.click)
        case .faster: d.play(.directionUp)
        case .go: d.play(.start)
        case .crash: d.play(.failure)
        case .best: d.play(.success)
        }
    }
    #if DEBUG
    /// for pictures from the simulator:  simctl launch <watch> <app> -demo play   (or: over)
    private lazy var wanted = UserDefaults.standard.string(forKey: "demo")
    /// (the simulator on a build machine has no graphics chip: at 60 pictures a second the drawing falls seconds behind the buttons)
    static let pace = UserDefaults.standard.string(forKey: "demo") == nil ? 1.0 / 60 : 1.0 / 6
    private func demo() {
        guard let w = wanted else { return }
        if show.stage == .menu, show.clock > 1 { show.play() }
        guard show.stage == .play, !(w == "over" && show.game.time > 3) else { return }
        let next = show.game.things.filter { $0.kind == .block && $0.y < show.game.ballY + 42 }.max { $0.y < $1.y }
        if let n = next { show.go(to: 1 - (n.lane < 2 ? n.lane : 3 - n.lane)) }
    }
    #else
    static let pace = 1.0 / 60
    #endif
}

struct RootView: View {
    @StateObject private var session = Session()
    @Environment(\.scenePhase) private var phase
    @Environment(\.isLuminanceReduced) private var dimmed
    @GestureState private var touching = false
    @State private var crown = 0.0

    var body: some View {
        GeometryReader { safe in
            GeometryReader { whole in stage(whole.size, bar: max(safe.safeAreaInsets.top, whole.size.height * 0.1)) }
                .ignoresSafeArea()
        }
        .background(Color.black.ignoresSafeArea())
        .onChange(of: phase) { rest() }
        .onChange(of: dimmed) { rest() }
    }
    private func rest() { session.show.asleep = phase != .active || dimmed }

    private func stage(_ size: CGSize, bar: CGFloat) -> some View {
        let u = size.width / 208, field = CGSize(width: size.width, height: size.height - bar)
        return ZStack(alignment: .top) {
            TimelineView(.animation(minimumInterval: Session.pace, paused: phase != .active || dimmed)) { line in
                let _ = session.frame(line.date, aspect: Double(field.height / field.width))
                Picture(show: session.show, bar: bar, tick: line.date)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).updating($touching) { _, on, _ in on = true })
            .onChange(of: touching) { _, on in if on { session.show.tap(); crown = Double(session.show.game.position) } }
            .focusable()
            .digitalCrownRotation($crown, from: 0, through: 1, sensitivity: .medium, isContinuous: false, isHapticFeedbackEnabled: false)
            .digitalCrownAccessory(.hidden)
            .onChange(of: crown) { _, v in if v > 0.6 { session.show.go(to: 1) } else if v < 0.4 { session.show.go(to: 0) } }
            .accessibilityHidden(session.stage != .play)
            .accessibilityLabel("Tap to move both balls")

            Group {
                switch session.stage {
                case .menu: Home(u: u) { start() }.transition(.opacity)
                case .over: Score(score: session.show.game.score, best: session.show.best, newBest: session.show.newBest, u: u) { start() }.transition(.scale(scale: 0.86).combined(with: .opacity))
                case .play: EmptyView()
                }
            }
            .frame(width: field.width, height: field.height)
            .offset(y: bar)
        }
        .opacity(dimmed ? 0.55 : 1)
    }
    private func start() { crown = 0; withAnimation(.easeOut(duration: 0.18)) { session.play() } }
}

/// the name, room for the two balls, Play
struct Home: View {
    let u: CGFloat, play: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            VStack(spacing: 0) {
                Text("MIRROR").foregroundStyle(shade(0xFF8C9D, 0xFF6B81, 0xEC4F6A)).frame(height: 42 * u)
                Text("DROP").foregroundStyle(shade(0x5FD6E3, 0x2EC4D6, 0x1AA9BC)).frame(height: 42 * u)
            }
            .font(.system(size: 41 * u, weight: .black)).tracking(0.8 * u)
            .shadow(color: .ink.opacity(0.12), radius: 3 * u, y: 1.5 * u)
            .accessibilityElement(children: .ignore).accessibilityLabel("Mirror Drop").accessibilityAddTraits(.isHeader)
            Spacer().frame(height: 50 * u)       // the balls glide through here (Picture draws them)
            PlayButton(u: u, action: play)
            Spacer(minLength: 0)
        }
    }
}

/// after the crash: the score, the best, Play
struct Score: View {
    let score: Int, best: Int, newBest: Bool, u: CGFloat, play: () -> Void
    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            Text("\(score)").font(.system(size: 66 * u, weight: .black)).monospacedDigit().foregroundStyle(Color.ink)
                .minimumScaleFactor(0.5).lineLimit(1).padding(.horizontal, 12 * u).frame(height: 66 * u)
            Text(newBest ? "NEW BEST" : best > 0 ? "BEST \(best)" : " ").font(.system(size: 15 * u, weight: .heavy)).tracking(1.4 * u)
                .foregroundStyle(newBest ? shade(0xF0A22E, 0xDF7F12, 0xC4660A) : shade(0x5B5F7D, 0x5B5F7D, 0x5B5F7D))
            Spacer().frame(height: 16 * u)
            PlayButton(u: u, action: play)
            Spacer(minLength: 0)
        }
    }
}

struct PlayButton: View {
    let u: CGFloat, action: () -> Void
    var body: some View {
        Button(action: action) { Text("PLAY").font(.system(size: 19 * u, weight: .black)).tracking(3 * u).padding(.leading, 3 * u) }
            .buttonStyle(Pill(u: u))
    }
}
/// the game's own Play button: a red capsule lit from above, that dips under the finger
struct Pill: ButtonStyle {
    let u: CGFloat
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(.white)
            .frame(width: 140 * u, height: 46 * u)
            .background(shade(0xFF8C9D, 0xFF6B81, 0xEC4F6A), in: Capsule())
            .overlay(Capsule().strokeBorder(LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0)], startPoint: .top, endPoint: .center), lineWidth: 1))
            .shadow(color: .ballPink.opacity(configuration.isPressed ? 0.25 : 0.42), radius: (configuration.isPressed ? 3 : 8) * u, y: (configuration.isPressed ? 2 : 5) * u)
            .scaleEffect(configuration.isPressed ? 0.93 : 1)
            .animation(.spring(duration: 0.3, bounce: 0.45), value: configuration.isPressed)
    }
}

/// everything that moves, drawn in the game's units (400 across). The balls, the block and the gem are the iPhone game's own (tools/make-watch-art.js).
struct Picture: View {
    let show: WatchShow, bar: CGFloat, tick: Date
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let show = self.show, bar = self.bar, still = self.still
        Canvas { g, size in Picture.draw(&g, size, show, bar, still) }
    }

    static func tint(_ t: WatchShow.Tint) -> Color { switch t { case .pink: return .ballPink; case .teal: return .ballTeal; case .gold: return .gem; case .white: return .white } }

    static func draw(_ g: inout GraphicsContext, _ size: CGSize, _ s: WatchShow, _ bar: CGFloat, _ still: Bool) {
        let W = CGFloat(WatchGame.width), k = size.width / W, game = s.game, H = (size.height - bar) / k, BY = CGFloat(game.ballY)
        // the field: a warm page with rounded shoulders, pink on the left, teal on the right, hung under the black bar that holds the clock
        var f = g, leave = 0.0                      // leave: the run fading into the page, just before the score
        if let c = s.crashed, s.stage == .play { leave = max(0, min(1, (c - 0.7) / 0.35)) }
        f.translateBy(x: 0, y: bar); f.scaleBy(x: k, y: k)
        let page = UnevenRoundedRectangle(topLeadingRadius: 46, bottomLeadingRadius: 0, bottomTrailingRadius: 0, topTrailingRadius: 46, style: .continuous).path(in: CGRect(x: 0, y: 0, width: W, height: H + 2))
        f.clip(to: page)
        f.fill(page, with: .linearGradient(Gradient(colors: [Color(hex: 0xFBF7F2), Color(hex: 0xF2ECE4)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: H)))
        f.fill(Path(CGRect(x: 0, y: 0, width: W / 2, height: H + 2)), with: .linearGradient(Gradient(colors: [Color(hex: 0xFF6B81, 0.17), Color(hex: 0xFF6B81, 0.07)]), startPoint: .zero, endPoint: CGPoint(x: W / 2, y: 0)))
        f.fill(Path(CGRect(x: W / 2, y: 0, width: W / 2, height: H + 2)), with: .linearGradient(Gradient(colors: [Color(hex: 0x2EC4D6, 0.07), Color(hex: 0x2EC4D6, 0.18)]), startPoint: CGPoint(x: W / 2, y: 0), endPoint: CGPoint(x: W, y: 0)))
        f.fill(Path(CGRect(x: W / 2 - 14, y: 0, width: 28, height: H + 2)), with: .linearGradient(Gradient(colors: [.white.opacity(0), .white.opacity(0.4), .white.opacity(0)]), startPoint: CGPoint(x: W / 2 - 14, y: 0), endPoint: CGPoint(x: W / 2 + 14, y: 0)))
        f.fill(Path(CGRect(x: W / 2 - 1, y: 0, width: 2, height: H + 2)), with: .color(.ink.opacity(0.08)))

        let balls = [f.resolve(Image("BallPink")), f.resolve(Image("BallTeal"))]
        func ball(_ i: Int, _ x: CGFloat, _ y: CGFloat, _ grow: CGFloat, _ alpha: Double = 1) {
            var b = f; b.opacity = alpha * (1 - leave); let r = 46 * grow
            b.draw(balls[i], in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
        }
        if s.stage == .menu {           // between the name and Play
            let y = H / 2 + 19 * W / 208
            for i in 0..<2 { ball(i, CGFloat(s.glide[i]), y, 1.3) }
            return
        }

        if s.stage == .over { return }              // the score has the page to itself

        // SPEED UP!, and how to play until the first tap of the very first run: printed on the page, so it never covers a block
        var word: (String, Double)? = nil
        if s.faster > 0 { word = ("SPEED UP!", min(1, s.faster * 5) * min(1, (1 - s.faster) * 9)) }
        else if s.best == 0, !s.moved, s.crashed == nil { word = ("TAP TO MOVE", min(1, game.time * 3)) }
        if let (w, alpha) = word {
            var t = f; t.opacity = alpha
            t.draw(Text(w).font(.system(size: 42, weight: .black)).tracking(1).foregroundColor(.ink.opacity(0.42)), at: CGPoint(x: W / 2, y: H * 0.42))
        }

        var a = f; a.opacity = 1 - leave
        if let c = s.crashed, !still, c < 0.35 { let q = CGFloat(1 - c / 0.35) * 7; a.translateBy(x: sin(CGFloat(c) * 90) * q, y: cos(CGFloat(c) * 74) * q * 0.7) }
        let block = a.resolve(Image("Block")), gem = a.resolve(Image("Gem"))
        for o in game.things {
            let x = CGFloat(WatchGame.laneX(o.lane)), y = CGFloat(o.y)
            if o.kind == .block { a.draw(block, in: CGRect(x: x - 50, y: y - 44, width: 100, height: 88)) }
            else {
                var d = a; d.translateBy(x: x, y: y); d.rotate(by: .degrees(sin(s.clock * 2.4 + o.phase) * 10)); let r = 36 * CGFloat(1 + sin(s.clock * 5 + o.phase) * 0.06)
                d.draw(gem, in: CGRect(x: -r, y: -r, width: r * 2, height: r * 2))
            }
        }
        for i in 0..<2 where s.shows(ball: i) {     // the balls, with a faint trail while they slide
            let x = CGFloat(game.x[i]), v = CGFloat(game.v[i])
            if abs(v) > 60, s.crashed == nil { ball(i, x - v * 0.026, BY, 1, 0.14); ball(i, x - v * 0.013, BY, 1, 0.28) }
            ball(i, x, BY, 1.1)
        }
        for r in s.rings {
            let q = r.age / r.life, e = 1 - pow(1 - q, 3), R = CGFloat(r.from + (r.to - r.from) * e)
            a.stroke(Path(ellipseIn: CGRect(x: CGFloat(r.x) - R, y: CGFloat(r.y) - R, width: R * 2, height: R * 2)), with: .color(tint(r.tint).opacity(0.7 * (1 - q))), lineWidth: 8 * CGFloat(1 - q) + 1)
        }
        for b in s.bits {
            let q = max(0, min(1, b.life / b.full)), R = CGFloat(b.size * (0.5 + 0.5 * q))
            a.fill(Path(ellipseIn: CGRect(x: CGFloat(b.x) - R, y: CGFloat(b.y) - R, width: R * 2, height: R * 2)), with: .color(tint(b.tint).opacity(min(1, q * 2))))
        }
        for n in s.notes {
            var t = a; t.opacity = min(1, (0.8 - n.age) * 4) * (1 - leave)
            t.draw(Text(n.text).font(.system(size: 34, weight: .black)).foregroundColor(Color(hex: 0xD97F12)), at: CGPoint(x: n.x, y: n.y))
        }
        if let h = s.hold, !s.asleep {              // 3, 2, 1 when the wrist comes back up
            f.fill(page, with: .color(Color(hex: 0xFBF7F2, 0.74)))
            let q = h.truncatingRemainder(dividingBy: 1), grow = still ? 1 : 1 + CGFloat(pow(q, 3)) * 0.35
            var t = f; t.translateBy(x: W / 2, y: H * 0.42); t.scaleBy(x: grow, y: grow)
            t.draw(Text("\(max(1, Int(h.rounded(.up))))").font(.system(size: 150, weight: .black)).foregroundColor(.ink), at: .zero)
        }

        // the bar: the score, and the combo once there is one, beside the clock
        let y = bar * 0.56, big = 21 * size.width / 208, left = size.width * 0.105
        var top = g; top.opacity = 1 - leave
        let score = g.resolve(Text("\(game.score)").font(.system(size: big * CGFloat(1 + 0.12 * s.pop), weight: .black)).monospacedDigit().foregroundColor(.white))
        top.draw(score, at: CGPoint(x: left, y: y), anchor: .leading)
        if game.combo > 1 {
            let w = score.measure(in: size).width
            top.draw(Text("×\(game.combo)").font(.system(size: big * 0.72, weight: .black)).foregroundColor(.gem), at: CGPoint(x: left + w + 6 * k * 2, y: y + big * 0.06), anchor: .leading)
        }
    }
}

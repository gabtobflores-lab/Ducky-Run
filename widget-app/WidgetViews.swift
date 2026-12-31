// What the Home Screen widgets look like. Plain SwiftUI, so tests/widget can draw them on a Mac too; WidgetApp.swift puts them on the Home Screen.
import SwiftUI
import WidgetKit

private extension Color {
    init(hex: UInt32) { self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }
    static let coral = Color(hex: 0xff6b81), teal = Color(hex: 0x2ec4d6)
}

/// The game's logo, one word above the other: MIRROR in coral, DROP in teal, each lit from above, as on the menu. MIRROR is `width` wide.
struct Logo: View {
    let width: CGFloat, tinted: Bool
    var body: some View {
        let size = width / 4.26   // (measured on a Mac: tests/widget)
        VStack(spacing: size * 0.24) {
            word("MIRROR", 0xff8c9d, 0xff6b81, 0xec4f6a, size)
            word("DROP", 0x5fd6e3, 0x2ec4d6, 0x1aa9bc, size)
        }
    }
    private func word(_ w: String, _ hi: UInt32, _ mid: UInt32, _ lo: UInt32, _ size: CGFloat) -> some View {
        Text(w).font(.system(size: size, weight: .black)).tracking(size * 0.02).padding(.leading, size * 0.02).lineLimit(1).fixedSize()
            .foregroundStyle(tinted ? LinearGradient(colors: [.white, .white], startPoint: .top, endPoint: .bottom)
                : LinearGradient(stops: [.init(color: Color(hex: hi), location: 0.10), .init(color: Color(hex: mid), location: 0.54), .init(color: Color(hex: lo), location: 0.90)], startPoint: .top, endPoint: .bottom))
            .frame(height: size * 0.72)   // just the capitals, so the two words and the button are spaced by eye
    }
}

/// The watch menu's Play button: a red capsule lit from above, with its own soft glow. `u`: the watch app's unit, 208 to the width.
struct PlayButton: View {
    let u: CGFloat, tinted: Bool
    var body: some View {
        Text("PLAY").font(.system(size: 19 * u, weight: .black)).tracking(3 * u).padding(.leading, 3 * u)
            .lineLimit(1).fixedSize().foregroundStyle(.white)
            .frame(width: 140 * u, height: 46 * u)
            .background {
                if tinted { Capsule().fill(.white.opacity(0.24)) } else {
                    Capsule().fill(LinearGradient(stops: [.init(color: Color(hex: 0xff8c9d), location: 0), .init(color: .coral, location: 0.55), .init(color: Color(hex: 0xec4f6a), location: 1)], startPoint: .top, endPoint: .bottom))
                        .overlay(Capsule().strokeBorder(LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0)], startPoint: .top, endPoint: .center), lineWidth: 1))
                        .shadow(color: .coral.opacity(0.42), radius: 8 * u, y: 5 * u)
                }
            }
    }
}

/// The menu's own background: warm white, coral light from one corner and teal from the other.
struct GameBackground: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        GeometryReader { g in
            let dark = scheme == .dark, r = min(g.size.width, g.size.height) * 0.8
            ZStack {
                dark ? Color(hex: 0x191b2e) : Color(hex: 0xfaf7f3)
                RadialGradient(colors: [.coral.opacity(dark ? 0.42 : 0.34), .coral.opacity(0)], center: .topLeading, startRadius: 0, endRadius: r)
                RadialGradient(colors: [.teal.opacity(dark ? 0.42 : 0.36), .teal.opacity(0)], center: .bottomTrailing, startRadius: 0, endRadius: r)
            }
        }
    }
}

// MARK: Quick Play

/// The watch app's page (WatchApp.swift, Picture): coral on the left, teal on the right, a soft seam where they meet.
struct PlayField: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        GeometryReader { g in
            let dark = scheme == .dark, w = g.size.width, x = { (c: Color, a: Double, b: Double) in LinearGradient(colors: [c.opacity(a), c.opacity(b)], startPoint: .leading, endPoint: .trailing) }
            ZStack {
                LinearGradient(colors: dark ? [Color(hex: 0x20223a), Color(hex: 0x15172a)] : [Color(hex: 0xfbf7f2), Color(hex: 0xf2ece4)], startPoint: .top, endPoint: .bottom)
                HStack(spacing: 0) { x(.coral, dark ? 0.30 : 0.17, dark ? 0.10 : 0.07); x(.teal, dark ? 0.09 : 0.07, dark ? 0.28 : 0.18) }
                LinearGradient(colors: [.white.opacity(0), .white.opacity(dark ? 0.05 : 0.4), .white.opacity(0)], startPoint: .leading, endPoint: .trailing).frame(width: w * 0.07)
                (dark ? Color.white : Color(hex: 0x2b2d42)).opacity(0.08).frame(width: max(1, w * 0.005))
            }
        }
    }
}

/// The watch's menu, the same screen: the name, the two balls, Play.
struct PlayWidgetView: View {
    let size: CGSize
    var tinted = false   // the Home Screen's tinted and clear looks: one colour on glass
    static var art: (String) -> Image = { Image($0) }   // the balls are the watch app's own pictures (tools/add-widget.py brings them); tests/widget reads them from the folder
    var body: some View {
        let u = min(size.width, size.height) / 208
        VStack(spacing: 0) {
            Logo(width: 152 * u, tinted: tinted).shadow(color: Color(hex: 0x2b2d42).opacity(tinted ? 0 : 0.12), radius: 3 * u, y: 1.5 * u)
            HStack(spacing: -10 * u) { ball("BallPink", u); ball("BallTeal", u) }.frame(height: 57 * u)   // as close as they come on the watch: 52 from middle to middle
            PlayButton(u: u, tinted: tinted)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mirror Drop. Play")
    }
    @ViewBuilder private func ball(_ name: String, _ u: CGFloat) -> some View {
        let picture = PlayWidgetView.art(name).resizable()
        Group { if #available(iOS 18, macOS 15, *) { picture.widgetAccentedRenderingMode(.desaturated) } else { picture } }   // (tinted: its light and shade stay)
            .saturation(tinted ? 0 : 1).brightness(tinted ? 0.22 : 0).frame(width: 62 * u, height: 62 * u)   // the picture is the ball and its glow
    }
}

// MARK: Level and shards

struct LevelStats: Equatable {
    var shards = 0, level = 1, part = 0.0, left = 100
    static let sample = LevelStats(shards: 12_480, level: 34, part: 0.42, left: 1_400)
    static let top = 75
}

/// The way to the next level: the same ring as the win rate in the game's statistics, its two ends rounded.
struct LevelRing: View {
    let stats: LevelStats, size: CGFloat, ink: Color
    /// aqua (0), sky, violet, coral (1)
    static func colour(_ k: Double) -> Color {
        let path: [(Double, Double, Double)] = [(95, 224, 228), (125, 188, 255), (214, 133, 241), (255, 90, 114)], x = min(2.9999, max(0, k * 3)), i = Int(x), f = x - Double(i), p = path[i], q = path[i + 1]
        return Color(red: (p.0 + (q.0 - p.0) * f) / 255, green: (p.1 + (q.1 - p.1) * f) / 255, blue: (p.2 + (q.2 - p.2) * f) / 255)
    }
    var body: some View {
        let full = stats.level >= LevelStats.top, line = size * 0.122, r = (size - line) / 2, cap = line / 2 / (2 * .pi * r), p = full ? 1 : min(1, max(0, stats.part))
        let k = min(1, max(0, (p - 0.03) / 0.3)), far = k * k * (3 - 2 * k)   // a short arc has not come far through its colours: one clean dash, not two dots
        let from = full ? Color(hex: 0xffd56a) : LevelRing.colour(0), to = full ? Color(hex: 0xdc9a22) : LevelRing.colour(far), a = min(cap, p / 2), b = max(p - cap, p / 2)
        ZStack {
            Circle().stroke(LinearGradient(colors: [ink.opacity(0.16), ink.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: line).frame(width: 2 * r, height: 2 * r)
            if full {
                Circle().stroke(AngularGradient(colors: [from, to, from], center: .center, angle: .degrees(-90)), lineWidth: line).frame(width: 2 * r, height: 2 * r)
            } else if p > 0.004 {
                Circle().fill(from).frame(width: line, height: line).offset(y: -r)
                Circle().trim(from: 0, to: p)
                    .stroke(AngularGradient(stops: [.init(color: from, location: 0), .init(color: from, location: a), .init(color: LevelRing.colour(far / 3), location: a + (b - a) / 3), .init(color: LevelRing.colour(far * 2 / 3), location: a + (b - a) * 2 / 3), .init(color: to, location: b), .init(color: to, location: 1)], center: .center), style: StrokeStyle(lineWidth: line, lineCap: .butt))
                    .rotationEffect(.degrees(-90)).frame(width: 2 * r, height: 2 * r)
                Circle().fill(to).frame(width: line, height: line).offset(x: r * sin(2 * .pi * p), y: -r * cos(2 * .pi * p))
            }
            VStack(spacing: -size * 0.015) {
                Text("\(stats.level)").font(.system(size: size * 0.35, weight: .heavy)).tracking(-size * 0.014).monospacedDigit()
                Text("Level").font(.system(size: size * 0.115, weight: .semibold)).opacity(0.62)
            }.foregroundStyle(ink)
        }.frame(width: size, height: size)
    }
}

struct ShardMark: View {   // the game's own shard
    let size: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.133, style: .continuous).fill(LinearGradient(stops: [.init(color: Color(hex: 0xffd37a), location: 0), .init(color: Color(hex: 0xffad33), location: 0.55), .init(color: Color(hex: 0xf08f1c), location: 1)], startPoint: .leading, endPoint: .trailing))
                .frame(width: size * 0.567, height: size * 0.567).rotationEffect(.degrees(45))
            RoundedRectangle(cornerRadius: size * 0.046, style: .continuous).fill(.white.opacity(0.6)).frame(width: size * 0.175, height: size * 0.175).rotationEffect(.degrees(45)).offset(x: -size * 0.104, y: -size * 0.012)
        }.frame(width: size, height: size)
    }
}

struct LevelWidgetView: View {
    @Environment(\.colorScheme) private var scheme
    let stats: LevelStats, size: CGSize
    var tinted = false
    var body: some View {
        let ink: Color = tinted || scheme == .dark ? .white : Color(hex: 0x22243c), k = min(1.25, max(0.8, size.height / 170)), full = stats.level >= LevelStats.top
        Group {
            if size.width < 230 {
                VStack(spacing: 7 * k) {
                    LevelRing(stats: stats, size: 106 * k, ink: ink)
                    count(20 * k, 5 * k, room: size.width - 20 * k)
                }.padding(.top, 2)
            } else {
                HStack(spacing: 20 * k) {
                    LevelRing(stats: stats, size: 134 * k, ink: ink)
                    VStack(alignment: .leading, spacing: 3 * k) {
                        Text("Mirror Shards").font(.system(size: 14.5 * k, weight: .semibold)).opacity(0.64)
                        count(33 * k, 6 * k, room: size.width - 190 * k).padding(.leading, -4 * k)   // (what the ring and the margins leave)
                        Text(full ? "Highest level" : "\(stats.left.formatted()) to level \(stats.level + 1)").font(.system(size: 14 * k, weight: .semibold)).opacity(0.6)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }.padding(.horizontal, 18 * k)
            }
        }
        .foregroundStyle(ink).lineLimit(1).minimumScaleFactor(0.55)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Level \(stats.level), \(stats.shards) Mirror Shards" + (full ? "" : ", \(stats.left) more to level \(stats.level + 1)"))
    }
    /// The shards, as large as the room allows: a million has to fit where a hundred stands.
    private func count(_ most: CGFloat, _ gap: CGFloat, room: CGFloat) -> some View {
        let text = stats.shards.formatted(), em = text.reduce(1.02) { $0 + ($1.isNumber ? 0.64 : 0.28) }, z = min(most, (room - gap) / em)
        return HStack(spacing: gap) { ShardMark(size: z * 1.02); Text(text).font(.system(size: z, weight: .heavy)).tracking(-z * 0.028).monospacedDigit().fixedSize() }
    }
}

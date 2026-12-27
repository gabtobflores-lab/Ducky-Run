// What the Home Screen widgets look like. Plain SwiftUI, so tests/widget can draw them on a Mac too; WidgetApp.swift puts them on the Home Screen.
import SwiftUI

private extension Color {
    init(hex: UInt32) { self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }
    static let coral = Color(hex: 0xff6b81), teal = Color(hex: 0x2ec4d6)
}

/// The game's logo, one word above the other: MIRROR in coral, DROP in teal, each lit from above, as on the menu. MIRROR is `width` wide.
struct Logo: View {
    let width: CGFloat, tinted: Bool
    var body: some View {
        let size = width / 4.12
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

/// The game's own PLAY button (.btx in mirror.html): the same colours, light, shadow and lettering.
struct PlayButton: View {
    let height: CGFloat, font: CGFloat, tinted: Bool
    var body: some View {
        let gap = font * 0.15, k = height / 55
        Text("PLAY NOW").font(.system(size: font, weight: .black)).tracking(gap).padding(.leading, gap)
            .lineLimit(1).fixedSize().foregroundStyle(.white)
            .frame(maxWidth: .infinity).frame(height: height)
            .background {
                if tinted { Capsule().fill(.white.opacity(0.24)) } else {
                    Capsule().fill(LinearGradient(colors: [Color(hex: 0xff8c9d), .coral, Color(hex: 0xec4f6a)], startPoint: .top, endPoint: .bottom)
                        .shadow(.inner(color: .white.opacity(0.45), radius: 0, y: 1)).shadow(.inner(color: .black.opacity(0.07), radius: 0, y: -2)))
                        .shadow(color: Color(hex: 0xec4f6a).opacity(0.25), radius: 2 * k, y: 2 * k)
                        .shadow(color: Color(hex: 0x3c1430).opacity(0.22), radius: 8 * k, y: 6 * k)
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

// MARK: Play Now

/// The logo and PLAY NOW, nothing else.
struct PlayWidgetView: View {
    let size: CGSize
    var tinted = false   // the Home Screen's tinted and clear looks: one colour on glass
    var body: some View {
        let k = min(size.width, size.height) / 170, wide = 140 * k   // the logo and the button share one width, as on the menu
        VStack(spacing: 18 * k) {
            Logo(width: wide, tinted: tinted)
            PlayButton(height: 42 * k, font: 15 * k, tinted: tinted).frame(width: wide)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mirror Drop. Play now")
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
    var body: some View {
        let full = stats.level >= LevelStats.top, line = size * 0.122, r = (size - line) / 2, cap = line / 2 / (2 * .pi * r), p = full ? 1 : min(1, max(0, stats.part))
        let from = Color(hex: full ? 0xffd56a : 0x5fe0e4), to = Color(hex: full ? 0xdc9a22 : 0xff5a72), a = min(cap, p / 2), b = max(p - cap, p / 2)
        ZStack {
            Circle().stroke(LinearGradient(colors: [ink.opacity(0.16), ink.opacity(0.08)], startPoint: .top, endPoint: .bottom), lineWidth: line).frame(width: 2 * r, height: 2 * r)
            if full {
                Circle().stroke(AngularGradient(colors: [from, to, from], center: .center, angle: .degrees(-90)), lineWidth: line).frame(width: 2 * r, height: 2 * r)
            } else if p > 0.004 {
                Circle().fill(from).frame(width: line, height: line).offset(y: -r)
                Circle().trim(from: 0, to: p)
                    .stroke(AngularGradient(stops: [.init(color: from, location: 0), .init(color: from, location: a), .init(color: Color(hex: 0x7dbcff), location: a + (b - a) / 3), .init(color: Color(hex: 0xd685f1), location: a + (b - a) * 2 / 3), .init(color: to, location: b), .init(color: to, location: 1)], center: .center), style: StrokeStyle(lineWidth: line, lineCap: .butt))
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

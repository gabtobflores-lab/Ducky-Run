// What the two Home Screen widgets look like. Plain SwiftUI, so tests/widget can draw them on a Mac too; WidgetApp.swift puts them on the Home Screen.
import SwiftUI
import ImageIO

/// One event's picture (tools/evcards, 1080 x 1920), and which part of it each widget size shows: fractions of the picture's width and height.
struct EventScene {
    let key: String, name: String
    let small: (x: CGFloat, y: CGFloat, width: CGFloat), medium: CGFloat, large: CGFloat   // small: centre and width; medium and large: full width, centred at this height

    static let all: [EventScene] = [
        .init(key: "halo", name: "Ice Halo", small: (0.56, 0.60, 0.86), medium: 0.585, large: 0.50),
        .init(key: "skybound", name: "Skybound", small: (0.60, 0.48, 0.92), medium: 0.47, large: 0.50),
        .init(key: "storm", name: "Storm", small: (0.66, 0.35, 0.90), medium: 0.30, large: 0.36),
        .init(key: "blossom", name: "Cherry Blossom", small: (0.52, 0.73, 0.94), medium: 0.72, large: 0.66),
        .init(key: "aurora", name: "Aurora", small: (0.50, 0.56, 0.95), medium: 0.56, large: 0.50),
        .init(key: "golden", name: "Golden Hour", small: (0.50, 0.68, 0.90), medium: 0.69, large: 0.66),
        .init(key: "aqua", name: "Aqua", small: (0.60, 0.55, 0.84), medium: 0.468, large: 0.55),
        .init(key: "meteor", name: "Meteor Shower", small: (0.45, 0.30, 0.85), medium: 0.28, large: 0.34),
        .init(key: "firefly", name: "Fireflies", small: (0.55, 0.72, 0.90), medium: 0.74, large: 0.68),
        .init(key: "christmas", name: "Winter Night", small: (0.42, 0.62, 0.90), medium: 0.60, large: 0.45),
        .init(key: "autumn", name: "Autumn", small: (0.52, 0.45, 0.95), medium: 0.45, large: 0.50),
        .init(key: "eclipse", name: "Eclipse", small: (0.60, 0.25, 0.85), medium: 0.22, large: 0.36),
    ]
    static func named(_ key: String) -> EventScene { all.first { $0.key == key } ?? all[0] }

    /// The part of the picture that fits this widget, no larger than the screen shows (iOS refuses a widget whose pictures are too big).
    func picture(_ size: CGSize, in folder: URL?) -> CGImage? {
        guard size.width > 1, size.height > 1, let url = folder?.appendingPathComponent(key + ".webp"),
              let source = CGImageSourceCreateWithURL(url as CFURL, nil), let whole = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        let w = CGFloat(whole.width), h = CGFloat(whole.height), ratio = size.height / size.width
        let at: (x: CGFloat, y: CGFloat, width: CGFloat) = ratio > 0.9 && size.width < 230 ? small : (0.5, ratio < 0.75 ? medium : large, 1)
        let cw = min(w * at.width, h / ratio), ch = cw * ratio
        let rect = CGRect(x: min(max(w * at.x - cw / 2, 0), w - cw), y: min(max(h * at.y - ch / 2, 0), h - ch), width: cw, height: ch).integral
        guard let part = whole.cropping(to: rect) else { return nil }
        let scale = min(1, 3 * size.width / cw, (900_000 / (cw * ch)).squareRoot()), pw = Int(cw * scale), ph = Int(ch * scale)
        guard let ctx = CGContext(data: nil, width: pw, height: ph, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return part }
        ctx.interpolationQuality = .high
        ctx.draw(part, in: CGRect(x: 0, y: 0, width: pw, height: ph))
        return ctx.makeImage() ?? part
    }
}

private extension Color {
    init(hex: UInt32) { self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255) }
    static let coral = Color(hex: 0xff6b81), teal = Color(hex: 0x2ec4d6)
}

/// The game's logo: MIRROR in coral, DROP in teal, each lit from above, as on the menu.
struct Logo: View {
    let size: CGFloat, tinted: Bool
    var body: some View {
        let ink = { (hi: UInt32, mid: UInt32, lo: UInt32) in tinted ? LinearGradient(colors: [.white, .white], startPoint: .top, endPoint: .bottom)
            : LinearGradient(stops: [.init(color: Color(hex: hi), location: 0.10), .init(color: Color(hex: mid), location: 0.54), .init(color: Color(hex: lo), location: 0.90)], startPoint: .top, endPoint: .bottom) }
        let mirror = Text("MIRROR").foregroundStyle(ink(0xff8c9d, 0xff6b81, 0xec4f6a)), drop = Text("DROP").foregroundStyle(ink(0x5fd6e3, 0x2ec4d6, 0x1aa9bc))
        Text("\(mirror) \(drop)").font(.system(size: size, weight: .black)).tracking(size * 0.02).lineLimit(1).fixedSize()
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
                        .shadow(color: Color(hex: 0x3c1430).opacity(0.30), radius: 9 * k, y: 7 * k)
                }
            }
    }
}

// MARK: Play Now

/// The event's scene, shaded a little where the words stand.
struct PlayBackground: View {
    let scene: EventScene, folder: URL?
    var body: some View {
        GeometryReader { g in
            ZStack {
                Color(hex: 0x28365f)
                if let p = scene.picture(g.size, in: folder) { Image(decorative: p, scale: 1).resizable().scaledToFill().frame(width: g.size.width, height: g.size.height).clipped() }
                if g.size.width > g.size.height * 1.4 {
                    RadialGradient(colors: [Color(hex: 0x080a1c).opacity(0.60), Color(hex: 0x080a1c).opacity(0)], center: .topLeading, startRadius: 0, endRadius: g.size.width * 0.72)
                } else {
                    LinearGradient(stops: [.init(color: Color(hex: 0x080a1c).opacity(0.55), location: 0), .init(color: Color(hex: 0x080a1c).opacity(0), location: 0.50)], startPoint: .top, endPoint: .bottom)
                }
            }
        }
    }
}

struct PlayWidgetView: View {
    let scene: EventScene, size: CGSize
    var tinted = false   // the Home Screen's tinted and clear looks: one colour on glass, no picture
    var body: some View {
        let small = size.width < 230, large = size.height > 230, k = min(1.25, max(0.8, size.width / (small ? 170 : 364)))
        let edge = (small ? 14 : large ? 20 : 18) * k, wide = small || large ? size.width - 2 * edge : 196 * k   // the logo and the button share one width, as on the menu
        VStack(alignment: .leading, spacing: 0) {
            Logo(size: wide / 7.35, tinted: tinted)
                .shadow(color: Color(hex: 0x080a1c).opacity(tinted ? 0 : 0.30), radius: 5 * k, y: 1.5 * k)
            Text(scene.name).font(.system(size: (small ? 12.5 : large ? 17 : 14.5) * k, weight: .semibold)).lineLimit(1).foregroundStyle(.white).opacity(0.95).padding(.leading, 1)
                .shadow(color: Color(hex: 0x080a1c).opacity(tinted ? 0 : 0.35), radius: 3 * k, y: 1)
            Spacer(minLength: 4)
            PlayButton(height: (small ? 38 : large ? 55 : 44) * k, font: (small ? 14 : large ? 19 : 16) * k, tinted: tinted)
        }
        .frame(width: wide)
        .padding(edge)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Mirror Drop, \(scene.name). Play now")
    }
}

// MARK: Level and shards

struct LevelStats: Equatable {
    var shards = 0, level = 1, part = 0.0, left = 100
    static let sample = LevelStats(shards: 12_480, level: 34, part: 0.42, left: 1_400)
    static let top = 75
}

struct LevelBackground: View {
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

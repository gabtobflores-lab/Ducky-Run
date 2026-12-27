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
        .init(key: "aqua", name: "Aqua", small: (0.60, 0.55, 0.84), medium: 0.53, large: 0.55),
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
    static let coral = Color(hex: 0xff6b81), teal = Color(hex: 0x2ec4d6), night = Color(hex: 0x1f2138)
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
                    RadialGradient(colors: [Color(hex: 0x080a1c).opacity(0.44), Color(hex: 0x080a1c).opacity(0)], center: .topLeading, startRadius: 0, endRadius: g.size.width * 0.66)
                } else {
                    LinearGradient(stops: [.init(color: Color(hex: 0x080a1c).opacity(0.42), location: 0), .init(color: Color(hex: 0x080a1c).opacity(0), location: 0.48)], startPoint: .top, endPoint: .bottom)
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
        VStack(alignment: .leading, spacing: 0) {
            Text("Mirror Drop").font(.system(size: (small ? 20 : large ? 33 : 26) * k, weight: .heavy)).tracking((small ? -0.5 : -0.9) * k)
            Text(scene.name).font(.system(size: (small ? 13 : large ? 17 : 15) * k, weight: .semibold)).opacity(0.94).padding(.top, 1)
            Spacer(minLength: 4)
            HStack(spacing: (small ? 6 : 8) * k) {
                Image(systemName: "play.fill").font(.system(size: (small ? 11 : large ? 15 : 13) * k, weight: .semibold))
                Text("Play Now").font(.system(size: (small ? 14.5 : large ? 18 : 16) * k, weight: .bold)).tracking(-0.2)
            }
            .foregroundStyle(tinted ? Color.white : Color.night)
            .padding(.horizontal, (small ? 14 : large ? 21 : 17) * k)
            .frame(height: (small ? 34 : large ? 46 : 39) * k)
            .background(Capsule().fill(tinted ? AnyShapeStyle(Color.white.opacity(0.24)) : AnyShapeStyle(LinearGradient(colors: [.white, Color(hex: 0xf0f0f6)], startPoint: .top, endPoint: .bottom)))
                .shadow(color: Color(hex: 0x080a28).opacity(tinted ? 0 : 0.28), radius: 7 * k, y: 4 * k))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .foregroundStyle(.white)
        .shadow(color: Color(hex: 0x000014).opacity(tinted ? 0 : 0.18), radius: 4 * k, y: 1)
        .padding((small ? 15 : large ? 19 : 17) * k)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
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
            let dark = scheme == .dark, r = max(g.size.width, g.size.height) * 0.72
            ZStack {
                dark ? Color(hex: 0x191b2e) : Color(hex: 0xfaf7f3)
                RadialGradient(colors: [.coral.opacity(dark ? 0.42 : 0.34), .coral.opacity(0)], center: .topLeading, startRadius: 0, endRadius: r)
                RadialGradient(colors: [.teal.opacity(dark ? 0.42 : 0.36), .teal.opacity(0)], center: .bottomTrailing, startRadius: 0, endRadius: r)
            }
        }
    }
}

/// The way to the next level, drawn by the game's two balls: coral where it starts, teal where you are.
struct LevelRing: View {
    let stats: LevelStats, size: CGFloat, balls: CGImage?, ink: Color, tinted: Bool
    var body: some View {
        let full = stats.level >= LevelStats.top, line = size * 0.055, ball = size * 0.125, r = (size - ball) / 2
        let least = ball * 1.02 / (2 * .pi * r), p = full ? 1 : least + (1 - 2 * least) * min(1, max(0, stats.part))   // never so short or so long that the balls overlap
        ZStack {
            Circle().stroke(ink.opacity(0.11), lineWidth: line).frame(width: 2 * r, height: 2 * r)
            Circle().trim(from: 0, to: p)
                .stroke(AngularGradient(colors: full ? [Color(hex: 0xe0a33a), Color(hex: 0xf7d67c), Color(hex: 0xd9942b), Color(hex: 0xe0a33a)] : [.coral, .teal], center: .center, startAngle: .zero, endAngle: .degrees(360 * p)), lineWidth: line)
                .rotationEffect(.degrees(-90)).frame(width: 2 * r, height: 2 * r)
            half(0, ball).offset(x: full ? -ball * 0.55 : 0, y: -r)
            half(1, ball).offset(x: full ? ball * 0.55 : 0).offset(x: full ? 0 : r * sin(2 * .pi * p), y: full ? -r : -r * cos(2 * .pi * p))
            VStack(spacing: -size * 0.02) {
                Text("Level").font(.system(size: size * 0.115, weight: .semibold)).opacity(0.62)
                Text("\(stats.level)").font(.system(size: size * 0.36, weight: .heavy)).tracking(-size * 0.016).monospacedDigit()
            }.foregroundStyle(ink)
        }.frame(width: size, height: size)
    }
    @ViewBuilder private func half(_ n: Int, _ d: CGFloat) -> some View {
        if let b = balls, let one = b.cropping(to: CGRect(x: n == 0 ? 0 : b.width - b.height, y: 0, width: b.height, height: b.height)) {
            Image(decorative: one, scale: 1).resizable().interpolation(.high).frame(width: d, height: d)
        } else { Circle().fill(n == 0 ? Color.coral : Color.teal).frame(width: d, height: d) }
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
    let stats: LevelStats, size: CGSize, balls: CGImage?
    var tinted = false
    var body: some View {
        let ink: Color = tinted || scheme == .dark ? .white : Color(hex: 0x22243c), k = min(1.25, max(0.8, size.height / 170)), full = stats.level >= LevelStats.top
        Group {
            if size.width < 230 {
                VStack(spacing: 7 * k) {
                    LevelRing(stats: stats, size: 106 * k, balls: balls, ink: ink, tinted: tinted)
                    count(20 * k, 5 * k)
                }.padding(.top, 2)
            } else {
                HStack(spacing: 20 * k) {
                    LevelRing(stats: stats, size: 134 * k, balls: balls, ink: ink, tinted: tinted)
                    VStack(alignment: .leading, spacing: 3 * k) {
                        Text("Mirror Shards").font(.system(size: 14.5 * k, weight: .semibold)).opacity(0.64)
                        count(33 * k, 6 * k).padding(.leading, -3 * k)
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
    private func count(_ z: CGFloat, _ gap: CGFloat) -> some View {
        HStack(spacing: gap) { ShardMark(size: z * 1.02); Text(stats.shards.formatted()).font(.system(size: z, weight: .heavy)).tracking(-z * 0.028).monospacedDigit() }.padding(.horizontal, 8)
    }
}

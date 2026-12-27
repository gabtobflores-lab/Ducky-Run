// Draws the widgets' own views on a Mac, in every size and look, into one picture: swiftc widget-app/WidgetViews.swift tests/widget/main.swift -o w && ./w <out.jpg>
import SwiftUI
import AppKit

let out = URL(fileURLWithPath: CommandLine.arguments[1])
let S = CGSize(width: 170, height: 170), M = CGSize(width: 364, height: 170), glass = Color(red: 0.2, green: 0.24, blue: 0.34)
var bad = 0

@MainActor func tile<V: View, B: View>(_ v: V, _ b: B, _ z: CGSize) -> some View { v.frame(width: z.width, height: z.height).background(b).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)) }
@MainActor func play(_ z: CGSize) -> some View { tile(PlayWidgetView(size: z), PlayField(), z) }
@MainActor func level(_ s: LevelStats, _ z: CGSize) -> some View { tile(LevelWidgetView(stats: s, size: z), GameBackground(), z) }

struct Sheet: View {
    var body: some View {
        let rich = LevelStats(shards: 1_214_380, level: 74, part: 0.97, left: 120), done = LevelStats(shards: 88_000, level: 75, part: 1, left: 0), tiny = CGSize(width: 141, height: 141)
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 16) { play(S); level(.sample, S); level(.sample, M) }   // the three
            HStack(spacing: 16) { play(S).environment(\.colorScheme, .dark); level(.sample, S).environment(\.colorScheme, .dark); level(.sample, M).environment(\.colorScheme, .dark) }
            HStack(spacing: 16) { level(LevelStats(shards: 3_110, level: 12, part: 0.05, left: 285), S); level(done, S); level(rich, M) }
            HStack(spacing: 16) { tile(PlayWidgetView(size: S, tinted: true), glass, S); level(LevelStats(shards: 940, level: 9, part: 0.99, left: 6), S); tile(LevelWidgetView(stats: .sample, size: M, tinted: true), glass, M) }   // tinted and clear
            HStack(spacing: 16) { play(tiny); level(rich, tiny); level(rich, CGSize(width: 292, height: 141)) }   // the smallest iPhone
        }.padding(24).background(Color(red: 0.62, green: 0.68, blue: 0.8)).environment(\.colorScheme, .light)
    }
}
MainActor.assumeIsolated {
    PlayWidgetView.art = { n in   // the watch app's own ball pictures, straight from its folder
        guard let i = NSImage(contentsOfFile: "watch-app/Assets.xcassets/\(n).imageset/\(n).png") else { bad += 1; print("FAIL no picture", n); return Image(systemName: "circle.fill") }
        return Image(nsImage: i)
    }
    for w in [116.0, 140, 160] {   // the logo is as wide as the button under it, never wider
        let r = ImageRenderer(content: Logo(width: w, tinted: false)); r.scale = 4
        let got = Double(r.cgImage?.width ?? 0) / 4; if got > w + 0.5 || got < w * 0.94 { bad += 1; print("FAIL the logo is", got, "wide, not", w) } else { print("logo", got, "of", w) }
    }
    let r = ImageRenderer(content: Sheet()); r.scale = 2
    guard let c = r.cgImage, let d = NSBitmapImageRep(cgImage: c).representation(using: .jpeg, properties: [.compressionFactor: 0.9]) else { print("FAIL could not draw"); exit(1) }
    try! d.write(to: out); print("drawn", c.width, c.height)
}
exit(bad == 0 ? 0 : 1)

// Draws the widgets' own views on a Mac, at every size and in every look, into one picture: swiftc widget-app/WidgetViews.swift tests/widget/main.swift -o w && ./w <scenes folder> <out.png>
import SwiftUI
import AppKit

let folder = URL(fileURLWithPath: CommandLine.arguments[1]), out = URL(fileURLWithPath: CommandLine.arguments[2])
let balls = NSImage(contentsOf: folder.appendingPathComponent("balls.png"))?.cgImage(forProposedRect: nil, context: nil, hints: nil)
let S = CGSize(width: 170, height: 170), M = CGSize(width: 364, height: 170), L = CGSize(width: 364, height: 382)
var bad = 0
for s in EventScene.all { for z in [S, M, L] {
    if let p = s.picture(z, in: folder) { if p.width * p.height > 910_000 || abs(CGFloat(p.width) / CGFloat(p.height) - z.width / z.height) > 0.02 { bad += 1; print("FAIL", s.key, z, p.width, p.height) } }
    else { bad += 1; print("FAIL no picture", s.key, z) }
} }

@MainActor func tile<V: View, B: View>(_ v: V, _ b: B, _ z: CGSize) -> some View { v.frame(width: z.width, height: z.height).background(b).clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous)) }
@MainActor func play(_ k: String, _ z: CGSize) -> some View { let s = EventScene.named(k); return tile(PlayWidgetView(scene: s, size: z), PlayBackground(scene: s, folder: folder), z) }
@MainActor func level(_ s: LevelStats, _ z: CGSize) -> some View { tile(LevelWidgetView(stats: s, size: z, balls: balls), LevelBackground(), z) }

struct Sheet: View {
    var body: some View {
        let all = EventScene.all.map(\.key), rich = LevelStats(shards: 1_214_380, level: 74, part: 0.97, left: 120), done = LevelStats(shards: 88_000, level: 75, part: 1, left: 0)
        VStack(alignment: .leading, spacing: 16) {
            ForEach(0..<2, id: \.self) { r in HStack(spacing: 16) { ForEach(all[(r * 6)..<(r * 6 + 6)], id: \.self) { play($0, S) } } }
            ForEach(0..<4, id: \.self) { r in HStack(spacing: 16) { ForEach(all[(r * 3)..<(r * 3 + 3)], id: \.self) { play($0, M) } } }
            HStack(spacing: 16) { ForEach(["halo", "skybound", "storm"], id: \.self) { play($0, L) } }
            HStack(spacing: 16) { level(.sample, S); level(LevelStats(), S); level(.sample, M); level(rich, M) }
            HStack(spacing: 16) { level(done, S); level(LevelStats(shards: 940, level: 9, part: 0.99, left: 6), S); level(done, M).environment(\.colorScheme, .dark); level(.sample, S).environment(\.colorScheme, .dark) }
            HStack(spacing: 16) {   // the tinted and clear looks, and the smallest iPhone's sizes
                tile(PlayWidgetView(scene: .named("halo"), size: S, tinted: true), Color(red: 0.2, green: 0.24, blue: 0.34), S)
                tile(LevelWidgetView(stats: .sample, size: M, balls: balls, tinted: true), Color(red: 0.2, green: 0.24, blue: 0.34), M)
                play("blossom", CGSize(width: 141, height: 141)); level(rich, CGSize(width: 141, height: 141)); level(rich, CGSize(width: 292, height: 141))
            }
        }.padding(24).background(Color(red: 0.62, green: 0.68, blue: 0.8)).environment(\.colorScheme, .light)
    }
}
MainActor.assumeIsolated {
    let r = ImageRenderer(content: Sheet()); r.scale = 1.5
    guard let c = r.cgImage, let d = NSBitmapImageRep(cgImage: c).representation(using: .jpeg, properties: [.compressionFactor: 0.88]) else { print("FAIL could not draw"); exit(1) }
    try! d.write(to: out); print("drawn", c.width, c.height)
}
exit(bad == 0 ? 0 : 1)

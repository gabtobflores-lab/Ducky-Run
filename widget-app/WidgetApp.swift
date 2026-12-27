// Mirror Drop's three Home Screen widgets: Quick Play (small; the watch app's menu; tap to play), and your level with your Mirror Shards (small and medium; tap for your profile).
import WidgetKit
import SwiftUI

@main
struct MirrorDropWidgets: WidgetBundle {
    var body: some Widget { PlayWidget(); LevelWidget() }
}

// MARK: Quick Play

struct PlayEntry: TimelineEntry { let date: Date, size: CGSize }

struct PlayProvider: TimelineProvider {   // always the same picture: it never has to be drawn again
    func placeholder(in context: Context) -> PlayEntry { PlayEntry(date: .now, size: context.displaySize) }
    func getSnapshot(in context: Context, completion: @escaping (PlayEntry) -> Void) { completion(PlayEntry(date: .now, size: context.displaySize)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<PlayEntry>) -> Void) { completion(Timeline(entries: [PlayEntry(date: .now, size: context.displaySize)], policy: .never)) }
}

struct PlayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MirrorDropPlay", provider: PlayProvider()) { PlayFace(entry: $0) }
            .configurationDisplayName("Quick Play")
            .description("Tap to play Mirror Drop.")
            .supportedFamilies([.systemSmall])
            .contentMarginsDisabled()
    }
}

struct PlayFace: View {
    @Environment(\.widgetRenderingMode) private var mode
    let entry: PlayEntry
    var body: some View {
        PlayWidgetView(size: entry.size, tinted: mode != .fullColor)
            .containerBackground(for: .widget) { PlayField() }
            .widgetURL(URL(string: "mirrordrop://play"))
    }
}

// MARK: Level and shards

struct LevelEntry: TimelineEntry { let date: Date, stats: LevelStats, size: CGSize }

struct LevelProvider: TimelineProvider {
    /// what the game last said (MirrorDropApp.swift, HomeWidgets), through the App Group both share: "group." and the app's bundle ID
    private var stats: LevelStats {
        let me = Bundle.main.bundleIdentifier ?? "", app = me.split(separator: ".").dropLast().joined(separator: ".")
        guard let box = UserDefaults(suiteName: "group." + app), box.integer(forKey: "level") > 0 else { return LevelStats() }
        return LevelStats(shards: box.integer(forKey: "shards"), level: min(LevelStats.top, box.integer(forKey: "level")), part: box.double(forKey: "part"), left: box.integer(forKey: "left"))
    }
    func placeholder(in context: Context) -> LevelEntry { LevelEntry(date: .now, stats: .sample, size: context.displaySize) }
    func getSnapshot(in context: Context, completion: @escaping (LevelEntry) -> Void) { completion(LevelEntry(date: .now, stats: context.isPreview ? .sample : stats, size: context.displaySize)) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<LevelEntry>) -> Void) {
        completion(Timeline(entries: [LevelEntry(date: .now, stats: stats, size: context.displaySize)], policy: .never))   // the game asks for a new one whenever something changed
    }
}

struct LevelWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "MirrorDropLevel", provider: LevelProvider()) { LevelFace(entry: $0) }
            .configurationDisplayName("Level and Shards")
            .description("Your level and your Mirror Shards.")
            .supportedFamilies([.systemSmall, .systemMedium])
            .contentMarginsDisabled()
    }
}

struct LevelFace: View {
    @Environment(\.widgetRenderingMode) private var mode
    let entry: LevelEntry
    var body: some View {
        LevelWidgetView(stats: entry.stats, size: entry.size, tinted: mode != .fullColor)
            .containerBackground(for: .widget) { GameBackground() }
            .widgetURL(URL(string: "mirrordrop://profile"))
    }
}

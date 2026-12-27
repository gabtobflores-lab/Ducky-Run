// Mirror Drop's two Home Screen widgets: Play Now (an event's scene; tap to play) and your level with your Mirror Shards (tap for your profile).
import WidgetKit
import SwiftUI
import AppIntents

@main
struct MirrorDropWidgets: WidgetBundle {
    var body: some Widget { PlayWidget(); LevelWidget() }
}

private let scenes = Bundle.main.url(forResource: "scenes", withExtension: nil)
private func ballsPicture() -> CGImage? {
    guard let url = scenes?.appendingPathComponent("balls.png"), let s = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
    return CGImageSourceCreateImageAtIndex(s, 0, nil)
}

// MARK: Play Now

/// Which event the widget shows: a new one every three hours, or always the same one (touch and hold the widget, Edit Widget).
enum SceneChoice: String, AppEnum {
    case surprise, halo, skybound, storm, blossom, aurora, golden, aqua, meteor, firefly, christmas, autumn, eclipse
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Event"
    static var caseDisplayRepresentations: [SceneChoice: DisplayRepresentation] = [
        .surprise: "Surprise Me", .halo: "Ice Halo", .skybound: "Skybound", .storm: "Storm", .blossom: "Cherry Blossom", .aurora: "Aurora", .golden: "Golden Hour",
        .aqua: "Aqua", .meteor: "Meteor Shower", .firefly: "Fireflies", .christmas: "Winter Night", .autumn: "Autumn", .eclipse: "Eclipse",
    ]
}

struct ChooseScene: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "Play Now"
    static var description = IntentDescription("Choose the event shown behind Play Now.")
    @Parameter(title: "Event", default: .surprise) var event: SceneChoice
}

struct PlayEntry: TimelineEntry { let date: Date, scene: EventScene, size: CGSize }

struct PlayProvider: AppIntentTimelineProvider {
    static let step: TimeInterval = 3 * 3600
    private func scene(_ choice: SceneChoice, at date: Date) -> EventScene {
        choice == .surprise ? EventScene.all[Int(date.timeIntervalSince1970 / Self.step) % EventScene.all.count] : .named(choice.rawValue)
    }
    func placeholder(in context: Context) -> PlayEntry { PlayEntry(date: .now, scene: EventScene.all[0], size: context.displaySize) }
    func snapshot(for choice: ChooseScene, in context: Context) async -> PlayEntry {
        PlayEntry(date: .now, scene: context.isPreview && choice.event == .surprise ? EventScene.all[0] : scene(choice.event, at: .now), size: context.displaySize)
    }
    func timeline(for choice: ChooseScene, in context: Context) async -> Timeline<PlayEntry> {
        let now = Date.now
        guard choice.event == .surprise else { return Timeline(entries: [PlayEntry(date: now, scene: scene(choice.event, at: now), size: context.displaySize)], policy: .never) }
        let first = Date(timeIntervalSince1970: (now.timeIntervalSince1970 / Self.step).rounded(.down) * Self.step)
        return Timeline(entries: (0..<4).map { i in let d = first.addingTimeInterval(Double(i) * Self.step); return PlayEntry(date: d, scene: scene(.surprise, at: d), size: context.displaySize) }, policy: .atEnd)
    }
}

struct PlayWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "MirrorDropPlay", intent: ChooseScene.self, provider: PlayProvider()) { PlayFace(entry: $0) }
            .configurationDisplayName("Play Now")
            .description("An event from Mirror Drop. Tap to play.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
            .contentMarginsDisabled()
    }
}

struct PlayFace: View {
    @Environment(\.widgetRenderingMode) private var mode
    let entry: PlayEntry
    var body: some View {
        PlayWidgetView(scene: entry.scene, size: entry.size, tinted: mode != .fullColor)
            .containerBackground(for: .widget) { PlayBackground(scene: entry.scene, folder: scenes) }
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
        LevelWidgetView(stats: entry.stats, size: entry.size, balls: ballsPicture(), tinted: mode != .fullColor)
            .containerBackground(for: .widget) { LevelBackground() }
            .widgetURL(URL(string: "mirrordrop://profile"))
    }
}

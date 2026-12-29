// Mirror Drop: the whole iPhone app in one Swift file.
// It shows the game (index.html, added to the app's resources) full screen in a web view
// and provides the two native features the game asks for: saving (Preferences) and Game Center.
// Works in Swift Playgrounds (iPad or Mac) and in a plain Xcode SwiftUI project. No Capacitor or npm needed.

import SwiftUI
import Combine
import WebKit
import GameKit
import StoreKit
import AVFoundation
import LinkPresentation
import MessageUI
import CloudKit
import WidgetKit

@main
struct MirrorDropApp: App {
    @UIApplicationDelegateAdaptor(OrientationDelegate.self) private var orientation
    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea()
                .statusBarHidden(true)
                .hideHomeIndicator()
                .background(Color(red: 0xf6 / 255, green: 0xf1 / 255, blue: 0xea / 255)) // the cream of the loading screen, so launch never flashes black
                .onAppear { UIApplication.shared.isIdleTimerDisabled = true } // the screen stays on while playing
                .onOpenURL { HomeWidgets.open($0) } // a tap on a Home Screen widget
        }
    }
}

/// 1.2: iPad and iPhone Duo turn freely (the game fits any screen shape: folded, open, sideways, half-folded, Split View);
/// tall phones stay upright, where the game plays best. A screen closer to square than 16:9 counts as wide (Duo ~1.4, iPad ~1.4).
final class OrientationDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .pad { return .all }
        let b = (window?.windowScene?.screen ?? UIScreen.main).nativeBounds
        let ratio = max(b.width, b.height) / max(1, min(b.width, b.height))
        return ratio < 1.7 ? .allButUpsideDown : .portrait
    }
}

/// 2.1 the Home Screen widgets (widget-app/): Play Now, and your level and shards. The game says what to show; a tap on a widget tells the game what to open.
@MainActor
enum HomeWidgets {
    /// the App Group both sides can read. Without it (not switched on for the App ID yet) the widget shows level 1 and no shards; nothing else changes
    static let group = "group." + (Bundle.main.bundleIdentifier ?? "")
    static var link: String?   // tapped before the game was up: handed over with its first "ready"

    static func open(_ url: URL) {
        guard url.scheme == "mirrordrop", let to = url.host, ["play", "profile"].contains(to) else { return }
        if let b = Store.shared.bridge, b.ready { b.tellGame("window.__open && window.__open('\(to)')") } else { link = to }
    }
    static func save(_ o: [String: Any]) {
        guard let box = UserDefaults(suiteName: group) else { return }
        for k in ["shards", "level", "left"] { box.set((o[k] as? NSNumber)?.intValue ?? 0, forKey: k) }
        box.set((o["part"] as? NSNumber)?.doubleValue ?? 0, forKey: "part")
        WidgetCenter.shared.reloadTimelines(ofKind: "MirrorDropLevel")
    }
}

/// Whether someone is playing right now. The game says so.
@MainActor
final class PlayState: ObservableObject {
    static let shared = PlayState()
    @Published var on = false
}

/// During play the first swipe at any edge belongs to the game: a finger sliding along the bottom must never switch apps, and with two players one of them taps
/// right at the top. In the menus only the top edge waits, so one swipe up leaves the app as usual.
private struct EdgeGuard: ViewModifier {
    @ObservedObject private var play = PlayState.shared
    func body(content: Content) -> some View {
        content.persistentSystemOverlays(.hidden).defersSystemGestures(on: play.on ? .all : .top)
    }
}

extension View {
    func hideHomeIndicator() -> some View { modifier(EdgeGuard()) }
}

struct GameView: UIViewRepresentable {
    func makeCoordinator() -> NativeBridge { NativeBridge() }

    func makeUIView(context: Context) -> WKWebView {
        // Ambient audio: the Ring/Silent switch and the volume buttons silence the game, and it mixes with the player's own music
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true                // the aurora video plays inside the game
        config.mediaTypesRequiringUserActionForPlayback = []
        config.websiteDataStore = .default()                   // scores saved by the game survive app restarts

        // The game looks for Capacitor's bridge; this tiny stand-in sends its calls to NativeBridge below.
        let shim = """
        window.Capacitor = {
          isNativePlatform: function () { return true; },
          getPlatform: function () { return 'ios'; },
          nativePromise: function (plugin, method, opts) {
            return window.webkit.messageHandlers.native.postMessage({ plugin: plugin, method: method, opts: opts || {} });
          }
        };
        """
        config.userContentController.addUserScript(WKUserScript(source: shim, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        #if targetEnvironment(simulator)
        // the simulator draws on the Mac, so the game opens at 2x there; iPhones get full 3x
        config.userContentController.addUserScript(WKUserScript(source: "window.__mdSim = true;", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        #endif
        #if compiler(>=6.2)
        // iOS 26: Apple's Liquid Glass is drawn natively over the game's round chrome buttons (see GlassChrome); the page learns it here
        if #available(iOS 26.0, *) {
            config.userContentController.addUserScript(WKUserScript(source: "window.__nativeGlass = 1;", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        #endif
        config.userContentController.addScriptMessageHandler(context.coordinator, contentWorld: .page, name: "native")

        let web = WKWebView(frame: .zero, configuration: config)
        web.isOpaque = false
        let cream = UIColor(red: 0xf6 / 255, green: 0xf1 / 255, blue: 0xea / 255, alpha: 1)
        web.backgroundColor = cream
        web.scrollView.backgroundColor = cream
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        context.coordinator.webView = web
        Store.shared.bridge = context.coordinator
        Store.shared.start()
        web.navigationDelegate = context.coordinator           // if iOS ever stops the game's page, it is reloaded instead of staying blank
        context.coordinator.startWatch()
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { context.coordinator.glassChrome = GlassChrome(webView: web, bridge: context.coordinator) }
        #endif
        #if DEBUG
        if #available(iOS 16.4, *) { web.isInspectable = true } // builds run from Xcode can be inspected in Safari's Develop menu
        // builds run from Xcode show their version for a few seconds, so it's clear the newest one is on the phone
        let tag = UILabel(); tag.text = "  build \(NativeBridge.appBuild)  "; tag.font = .monospacedSystemFont(ofSize: 11, weight: .medium)
        tag.textColor = .white; tag.backgroundColor = UIColor(white: 0, alpha: 0.55); tag.layer.cornerRadius = 8; tag.clipsToBounds = true
        tag.translatesAutoresizingMaskIntoConstraints = false; web.addSubview(tag)
        NSLayoutConstraint.activate([tag.centerXAnchor.constraint(equalTo: web.centerXAnchor), tag.bottomAnchor.constraint(equalTo: web.safeAreaLayoutGuide.bottomAnchor, constant: -6), tag.heightAnchor.constraint(equalToConstant: 20)])
        Task { @MainActor in try? await Task.sleep(nanoseconds: 6_000_000_000); UIView.animate(withDuration: 0.4, animations: { tag.alpha = 0 }) { _ in tag.removeFromSuperview() } }
        #endif
        ProMotion.shared.start()

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
            let kb = ((try? FileManager.default.attributesOfItem(atPath: url.path)[.size]) as? NSNumber)?.intValue ?? 0
            let video = Bundle.main.url(forResource: "aurora", withExtension: "mp4") != nil
            context.coordinator.note("game file \(kb / 1024) KB, aurora video in app: \(video ? "yes" : "no")")
        } else {
            context.coordinator.note("index.html is missing from the app")
            web.loadHTMLString("<body style='background:#000;color:#fff;font:20px -apple-system;padding:80px 24px'>Add the game file <b>index.html</b> to this app's resources.</body>", baseURL: nil)
        }
        return web
    }

    func updateUIView(_ webView: WKWebView, context: Context) {}
}

/// What the game learns about the Game Center player.
struct PlayerInfo: Sendable {
    var authenticated = false
    var alias = ""
    var displayName = ""
    var playerId = ""
    var teamPlayerId = ""   // 3.x the key of the player's card in CloudKit: the same for this player in all of the developer's games
    var underage = false
    var error: String?

    var dictionary: [String: Any] {
        var d: [String: Any] = ["authenticated": authenticated]
        if authenticated { d["alias"] = alias; d["displayName"] = displayName; d["playerId"] = playerId; d["teamPlayerId"] = teamPlayerId; d["underage"] = underage }
        if let error { d["error"] = error }
        return d
    }
}

/// Answers the game's calls. Everything runs on the main thread; Game Center work is awaited.
@MainActor
final class NativeBridge: NSObject, WKScriptMessageHandlerWithReply, WKNavigationDelegate {
    weak var webView: WKWebView?
    /// 3.x the native Liquid Glass buttons over the page (a GlassChrome on iOS 26 and later, nil before); untyped so the bridge needs no iOS 26
    var glassChrome: AnyObject?

    func tellGame(_ js: String) { webView?.evaluateJavaScript(js, completionHandler: nil) }

    /// a native glass button was tapped: the page clicks its HTML button (ids are checked to be plain ASCII letters, digits, - and _)
    func glassTapped(_ id: String) { tellGame("window.__glassTap && window.__glassTap('\(id)')") }

    /// the page is going away (reload, new navigation, process stopped): its glass buttons go with it, at once
    private func glassPageGone() {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) { (glassChrome as? GlassChrome)?.reset(tellPage: false) }
        #endif
    }

    // 1.2 Practice has no screen recording: while a practice run is on, the game hears whenever the screen starts or stops being captured
    private var captureWatch: NSObjectProtocol?
    private func tellCapture() { tellGame("window.onCapture && window.onCapture(\(UIScreen.main.isCaptured))") }
    func watchCapture(_ on: Bool) {
        if let w = captureWatch { NotificationCenter.default.removeObserver(w); captureWatch = nil }
        guard on else { return }
        captureWatch = NotificationCenter.default.addObserver(forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.tellCapture() }
        }
        tellCapture()
    }

    // MARK: start-up check
    // If the game hasn't shown its menu 6 seconds after launch, a small panel says what happened, so a stuck start can be fixed.

    static let appBuild = "680ca9e"   // replaced with the release's version by tools/build-app-update.sh
    private(set) var ready = false
    private var events: [String] = []
    private var panel: UIView?

    func note(_ s: String) { events.append(s); if events.count > 12 { events.removeFirst() } }

    func startWatch() {
        note("app \(NativeBridge.appBuild) started")
        Task { @MainActor [weak self] in try? await Task.sleep(nanoseconds: 6_000_000_000); self?.showPanelIfStuck() }
    }

    private func startWatchAgain() { Task { @MainActor [weak self] in try? await Task.sleep(nanoseconds: 6_000_000_000); self?.showPanelIfStuck() } }

    private func showPanelIfStuck() {
        guard !ready, panel == nil, let web = webView else { return }
        let box = UIView(); box.backgroundColor = UIColor(white: 1, alpha: 0.94); box.layer.cornerRadius = 18
        box.translatesAutoresizingMaskIntoConstraints = false
        let text = UILabel(); text.numberOfLines = 0; text.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        text.textColor = UIColor(white: 0.25, alpha: 1); text.translatesAutoresizingMaskIntoConstraints = false
        text.text = "Mirror Drop didn't finish starting.\nPlease screenshot this.\n\n" + events.joined(separator: "\n")
        let again = UIButton(type: .system); again.setTitle("Reload", for: .normal); again.titleLabel?.font = .boldSystemFont(ofSize: 17)
        again.translatesAutoresizingMaskIntoConstraints = false
        again.addAction(UIAction { [weak self, weak web] _ in self?.panel?.removeFromSuperview(); self?.panel = nil; self?.note("reload tapped"); web?.reload()
            self?.startWatchAgain() }, for: .touchUpInside)
        box.addSubview(text); box.addSubview(again); web.addSubview(box)
        NSLayoutConstraint.activate([
            box.leadingAnchor.constraint(equalTo: web.leadingAnchor, constant: 16), box.trailingAnchor.constraint(equalTo: web.trailingAnchor, constant: -16),
            box.bottomAnchor.constraint(equalTo: web.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            text.topAnchor.constraint(equalTo: box.topAnchor, constant: 16), text.leadingAnchor.constraint(equalTo: box.leadingAnchor, constant: 16),
            text.trailingAnchor.constraint(equalTo: box.trailingAnchor, constant: -16),
            again.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 8), again.centerXAnchor.constraint(equalTo: box.centerXAnchor),
            again.bottomAnchor.constraint(equalTo: box.bottomAnchor, constant: -10)])
        panel = box
    }

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) { note("page loading"); glassPageGone() }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { note("page loaded") }
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { note("page failed: \(error.localizedDescription)") }
    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { note("page failed to open: \(error.localizedDescription)") }

    /// iOS can stop a web page's process (for example under memory pressure); show the game again instead of a blank screen
    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { note("page process stopped, reloading"); glassPageGone(); webView.reload() }
    private var waitingForSignIn: [CheckedContinuation<PlayerInfo, Never>] = []
    private var authHandlerSet = false

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) async -> (Any?, String?) {
        guard let body = message.body as? [String: Any],
              let plugin = body["plugin"] as? String,
              let method = body["method"] as? String else { return (nil, "bad call") }
        let opts = body["opts"] as? [String: Any] ?? [:]
        let store = UserDefaults.standard

        switch (plugin, method) {

        // Saving: a backup of the game's save (wallet, scores, profile) in the app's storage and in the Keychain.
        // The Keychain survives deleting the app (and follows the player to a new iPhone with iCloud Keychain on),
        // so continues, Mirror Shards and bests come back after a reinstall.
        case ("Preferences", "get"):
            let name = opts["key"] as? String ?? ""
            if let value = store.string(forKey: "CapacitorStorage." + name) ?? SaveVault.read(name) { return (["value": value], nil) }
            return (["value": NSNull()], nil)
        case ("Preferences", "set"):
            if let name = opts["key"] as? String {
                let value = opts["value"] as? String
                store.set(value, forKey: "CapacitorStorage." + name)
                SaveVault.write(name, value)
            }
            return ([String: Any](), nil)

        // Game Center
        case ("GameCenter", "signIn"):
            let info = await signIn()
            return (info.dictionary, nil)
        case ("GameCenter", "player"):
            return (currentPlayer().dictionary, nil)
        case ("GameCenter", "photo"):
            guard GKLocalPlayer.local.isAuthenticated,
                  let image = try? await GKLocalPlayer.local.loadPhoto(for: .normal),
                  let data = image.jpegData(compressionQuality: 0.85) else { return ([String: Any](), nil) }
            return (["dataUrl": "data:image/jpeg;base64," + data.base64EncodedString()], nil)
        case ("GameCenter", "submitScore"):
            guard let id = opts["leaderboardId"] as? String, let score = (opts["score"] as? NSNumber)?.intValue else { return (nil, "leaderboardId and score are required") }
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            do {
                let context = (opts["context"] as? NSNumber)?.intValue ?? 0 // 1.2: continues used in the run, so boards can mark them and break ties
                try await GKLeaderboard.submitScore(score, context: context, player: GKLocalPlayer.local, leaderboardIDs: [id])
                return ([String: Any](), nil)
            } catch {
                return (nil, error.localizedDescription)
            }
        case ("GameCenter", "showLeaderboard"):
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            // Apple's own Game Center screen, opened on this leaderboard (worldwide, all time)
            if #available(iOS 18.0, *), let id = opts["leaderboardId"] as? String {
                GKAccessPoint.shared.trigger(leaderboardID: id, playerScope: .global, timeScope: .allTime) {}
            } else {
                GKAccessPoint.shared.trigger(state: .leaderboards) {}
            }
            return ([String: Any](), nil)

        // 1.2 friends, all through Game Center (no server; the game caches the last list so it still shows offline)
        case ("GameCenter", "friends"):
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            var out: [[String: Any]] = []
            if let id = opts["leaderboardId"] as? String,
               let board = try? await GKLeaderboard.loadLeaderboards(IDs: [id]).first,
               let got = try? await board.loadEntries(for: .friendsOnly, timeScope: .allTime, range: NSRange(location: 1, length: 50)) {
                for e in got.1 { out.append(entry(e)) }
            }
            var boards: [String: [[String: Any]]] = [:] // 1.2: every difficulty at once, for friend profiles and the activity feed
            if let ids = opts["leaderboardIds"] as? [String], !ids.isEmpty, let all = try? await GKLeaderboard.loadLeaderboards(IDs: ids) {
                for board in all {
                    guard let got = try? await board.loadEntries(for: .friendsOnly, timeScope: .allTime, range: NSRange(location: 1, length: 50)) else { continue }
                    boards[board.baseLeaderboardID] = got.1.map { entry($0) }
                }
            }
            var names: [String] = []
            if let friends = try? await GKLocalPlayer.local.loadFriends() { names = friends.map { $0.alias } } // asks once (NSGKFriendListUsageDescription)
            return (["entries": out, "friends": names, "boards": boards], nil)
        // 1.2 world placings: your rank on each board (with how many players it has) and its top five, for achievements and the Top 5 card
        case ("GameCenter", "ranks"):
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            var boards: [String: [String: Any]] = [:]
            if let ids = opts["leaderboardIds"] as? [String], !ids.isEmpty, let all = try? await GKLeaderboard.loadLeaderboards(IDs: ids) {
                for board in all {
                    guard let got = try? await board.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: 5)) else { continue }
                    var b: [String: Any] = ["total": got.2, "top": got.1.map { entry($0) }]
                    if let me = got.0 { b["rank"] = me.rank; b["score"] = me.score }
                    boards[board.baseLeaderboardID] = b
                }
            }
            return (["boards": boards], nil)
        // 3.x the world's top players on one board, only when the game's own boards (CloudKit) can't be reached
        case ("GameCenter", "top"):
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            guard let id = opts["leaderboardId"] as? String else { return (nil, "leaderboardId is required") }
            let count = max(1, min(100, (opts["limit"] as? NSNumber)?.intValue ?? 50))
            do {
                guard let board = try await GKLeaderboard.loadLeaderboards(IDs: [id]).first else { return (["entries": [[String: Any]]()], nil) }
                let got = try await board.loadEntries(for: .global, timeScope: .allTime, range: NSRange(location: 1, length: count))
                return (["entries": got.1.map { entry($0) }, "total": got.2], nil)
            } catch {
                return (nil, error.localizedDescription)
            }
        // 3.x a player's Game Center picture for their card (a player met on a leaderboard or friends list this session)
        case ("GameCenter", "photoFor"):
            guard let pid = opts["pid"] as? String, let player = players[pid],
                  let image = try? await player.loadPhoto(for: .normal),
                  let data = image.jpegData(compressionQuality: 0.85) else { return ([String: Any](), nil) }
            return (["dataUrl": "data:image/jpeg;base64," + data.base64EncodedString()], nil)
        case ("GameCenter", "addFriend"):
            guard GKLocalPlayer.local.isAuthenticated, let vc = topViewController() else { return (nil, "not signed in") }
            do { try GKLocalPlayer.local.presentFriendRequestCreator(from: vc); return ([String: Any](), nil) } catch { return (nil, error.localizedDescription) }
        case ("GameCenter", "showFriends"):
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            GKAccessPoint.shared.trigger(state: .localPlayerFriendsList) {}
            return ([String: Any](), nil)

        // The exact safe area (the Dynamic Island and the home indicator), so the score never sits under the island
        // Start-up check: the game reports when its menu is up, and anything that goes wrong on the way
        case ("App", "ready"):
            PlayState.shared.on = false   // a fresh page starts on the menu
            ready = true; panel?.removeFromSuperview(); panel = nil
            var back: [String: Any] = [:]
            if let link = HomeWidgets.link { back["link"] = link; HomeWidgets.link = nil }
            return (back, nil)
        case ("App", "widget"):   // your level and shards, for the Home Screen widget
            HomeWidgets.save(opts)
            return ([String: Any](), nil)
        case ("App", "log"):
            note(String((opts["msg"] as? String ?? "").prefix(220)))
            return ([String: Any](), nil)

        case ("App", "practice"):
            watchCapture(opts["on"] as? Bool ?? false)
            return ([String: Any](), nil)

        case ("App", "playing"):   // a run (or a two-player game) has started or stopped
            PlayState.shared.on = opts["on"] as? Bool ?? false
            return ([String: Any](), nil)

        case ("App", "safeArea"):
            let w = webView?.window
            let ins = w?.safeAreaInsets ?? webView?.safeAreaInsets ?? .zero
            return (["top": Double(ins.top), "bottom": Double(ins.bottom), "left": Double(ins.left), "right": Double(ins.right)], nil) // left and right differ on iPhone Duo

        // The aurora and black hole videos, handed to the game after launch so the game file itself stays small and opens fast
        case ("App", "aurora"), ("App", "blackhole"):
            let name = method
            let data = await Task.detached(priority: .utility) { () -> String? in
                guard let url = Bundle.main.url(forResource: name, withExtension: "mp4"),
                      let bytes = try? Data(contentsOf: url) else { return nil }
                return bytes.base64EncodedString()
            }.value
            guard let data else { return (nil, "\(name).mp4 is not in the app") }
            return (["data": data], nil)

        // Sharing: the iPhone's own share sheet with the score card, a line of text and the App Store link
        case ("App", "share"):
            return await share(opts)
        // The share screen's three actions: Messages with the card and a line of text, the picture on the clipboard, the picture in Photos
        case ("App", "message"):
            return await sendMessage(opts)
        case ("App", "copyImage"):
            guard let data = await cardData(opts["image"] as? String ?? ""), let image = UIImage(data: data) else { return (nil, "no picture") }
            // the confirmation is shown only once the picture is really on the clipboard: read back here, in the app the player is
            // looking at, and written a second time if the first write didn't take (a slow phone or simulator can drop it)
            // the write counts as landed when the clipboard's change count moves (on the iOS 26.5 simulator hasImages can lag or stay
            // false although the picture is there), or when it reads back as an image
            // The second go takes another way in: the picture's own bytes, which need no encoding by the clipboard service (on a slow
            // iOS 26.5 simulator writing the UIImage has been dropped twice in a row)
            for go in 0..<2 {
                let before = UIPasteboard.general.changeCount
                if go == 0 { UIPasteboard.general.image = image }
                else { UIPasteboard.general.setData(data, forPasteboardType: data.first == 0x89 ? "public.png" : "public.jpeg") }
                for _ in 0..<30 where UIPasteboard.general.changeCount == before && !UIPasteboard.general.hasImages { try? await Task.sleep(nanoseconds: 100_000_000) }
                if UIPasteboard.general.changeCount != before || UIPasteboard.general.hasImages { return (["copied": true], nil) }
            }
            return (["copied": false], nil)
        case ("App", "saveImage"):
            return await saveImage(opts)
        // The App Store page for the share card, when the game doesn't carry it yet (see Store.lookUpLink)
        case ("App", "storeLink"):
            return (["url": Store.shared.storeLink ?? ""], nil)

        // Purchases: Plus, Pro, Max and Supporter, bought once through the App Store
        case ("Store", "products"):
            await Store.shared.loadProducts()
            return (["products": Store.shared.products.map { id, product -> [String: Any] in
                var p: [String: Any] = ["id": id, "price": product.displayPrice]
                if let period = product.subscription?.subscriptionPeriod { p["period"] = Store.periodName(period) }
                return p
            }], nil)
        case ("Store", "entitlement"):
            await Store.shared.refresh()
            return (Store.shared.status, nil)
        case ("Store", "buy"):
            let (_, error) = await Store.shared.buy(opts["id"] as? String ?? "")
            var reply = Store.shared.status
            if let error { reply["error"] = error }
            return (reply, nil)
        case ("Store", "restore"):
            let problem = await Store.shared.restore()
            var reply = Store.shared.status
            if let problem { reply["error"] = problem }
            return (reply, nil)
        // Continues bought with money (consumables): the app holds them until the game confirms it has saved them
        case ("Store", "claimContinues"):
            return (["count": Store.shared.pendingContinues], nil)
        case ("Store", "ackContinues"):
            Store.shared.ackContinues((opts["count"] as? NSNumber)?.intValue ?? 0)
            return ([String: Any](), nil)
        // VIP: Apple's own sheet for managing or cancelling the subscription
        case ("Store", "manage"):
            guard let scene = webView?.window?.windowScene else { return (nil, "no window") }
            try? await AppStore.showManageSubscriptions(in: scene)
            await Store.shared.refresh(push: true)
            return ([String: Any](), nil)

        // Links (Terms of Use, Privacy Policy) open in Safari, never inside the game
        case ("App", "open"):
            guard let s = opts["url"] as? String, let url = URL(string: s), url.scheme == "https" else { return (nil, "bad link") }
            await UIApplication.shared.open(url)
            return ([String: Any](), nil)

        // Supporter's app icon: Classic or Gold on the Home Screen
        case ("App", "setIcon"):
            let name = (opts["name"] as? String).flatMap { $0.isEmpty ? nil : $0 }
            guard UIApplication.shared.supportsAlternateIcons else { return (nil, "alternate icons are not available") }
            do { try await UIApplication.shared.setAlternateIconName(name); return ([String: Any](), nil) }
            catch { return (nil, error.localizedDescription) }

        // 3.x Liquid Glass: the page's list of round chrome buttons to draw natively (iOS 26 and later; see GlassChrome)
        case ("Glass", "set"):
            #if compiler(>=6.2)
            if #available(iOS 26.0, *), let glass = glassChrome as? GlassChrome {
                glass.apply(opts["controls"] as? [[String: Any]] ?? [])
                return (["ok": true], nil)
            }
            #endif
            return (nil, "Glass is not available")

        // 3.x player cards, the game's own world leaderboards and crews: the CloudKit public database (see Social below)
        case ("Social", _):
            return await Social.shared.handle(method, opts)

        // 3.x Survival: a live Game Center match between up to five players (see Match below)
        case ("Match", _):
            return Match.shared.handle(method, opts, self)

        // Haptics: the Taptic Engine, at the same moments as the game's sounds
        case ("Haptics", "feedback"):
            feedback(opts["kind"] as? String ?? "light")
            return ([String: Any](), nil)

        default:
            return (nil, "\(plugin).\(method) is not available")
        }
    }

    // MARK: sharing

    private var sharing = false

    /// The share sheet with the score card as a real picture (so Save Image, AirDrop, Messages and WhatsApp get the full card),
    /// a line of text and the App Store link. Answers when the sheet closes: { completed, activity }.
    private func share(_ opts: [String: Any]) async -> (Any?, String?) {
        guard !sharing else { return (nil, "busy") }   // a second tap while the sheet is opening does nothing
        guard let web = webView, topViewController() != nil else { return (nil, "no window") }
        sharing = true
        defer { sharing = false }
        let dataURL = opts["image"] as? String ?? ""
        let text = opts["text"] as? String ?? ""
        let title = opts["title"] as? String ?? "Mirror Drop"
        let link = (opts["url"] as? String).flatMap { URL(string: $0) }.flatMap { $0.scheme == "https" ? $0 : nil }
        let data = await cardData(dataURL)
        var items: [Any] = []
        if let data, let image = UIImage(data: data) { items.append(ShareCard(image: image, title: title, url: link)) }
        if !text.isEmpty || link != nil { items.append(ShareText(text: text, url: link)) }
        if let link { items.append(ShareURL(url: link)) }
        guard !items.isEmpty, let top = topViewController() else { return (nil, "nothing to share") }
        let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        var hidden: [UIActivity.ActivityType] = [.assignToContact, .addToReadingList, .openInIBooks, .markupAsPDF]
        // Save Image needs the Photos text in Info.plist; without it iOS would close the app, so the option is hidden instead
        if Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") == nil { hidden.append(.saveToCameraRoll) }
        sheet.excludedActivityTypes = hidden
        if let pop = sheet.popoverPresentationController { // iPad: the sheet points at the share button that was tapped
            pop.sourceView = web
            let r = opts["rect"] as? [String: Any] ?? [:]
            if let x = (r["x"] as? NSNumber)?.doubleValue, let y = (r["y"] as? NSNumber)?.doubleValue,
               let w = (r["w"] as? NSNumber)?.doubleValue, let h = (r["h"] as? NSNumber)?.doubleValue {
                pop.sourceRect = CGRect(x: x, y: y, width: w, height: h)
            } else {
                pop.sourceRect = CGRect(x: web.bounds.midX, y: web.bounds.maxY - 120, width: 1, height: 1)
            }
        }
        return await withCheckedContinuation { (done: CheckedContinuation<(Any?, String?), Never>) in
            var answered = false
            sheet.completionWithItemsHandler = { activity, completed, _, _ in
                guard !answered else { return }
                answered = true
                done.resume(returning: (["completed": completed, "activity": activity?.rawValue ?? ""], nil))
            }
            top.present(sheet, animated: true)
        }
    }

    /// the card arrives as a data URL of a few hundred KB: unpacked off the main thread, so a tap never stutters
    private func cardData(_ dataURL: String) async -> Data? {
        await Task.detached(priority: .userInitiated) { () -> Data? in
            guard let comma = dataURL.firstIndex(of: ",") else { return nil }
            return Data(base64Encoded: String(dataURL[dataURL.index(after: comma)...]))
        }.value
    }

    private let messageDelegate = MessageDelegate()
    /// Send to Contacts: Apple's Messages sheet with the card attached and the line of text (plus the App Store link) as the
    /// message itself; the player picks who it goes to. "unavailable" where the device can't send messages (the game then
    /// opens the share sheet instead).
    private func sendMessage(_ opts: [String: Any]) async -> (Any?, String?) {
        guard !sharing else { return (nil, "busy") }
        guard MFMessageComposeViewController.canSendText(), let top = topViewController() else { return (nil, "unavailable") }
        sharing = true
        defer { sharing = false }
        let text = opts["text"] as? String ?? ""
        let link = (opts["url"] as? String).flatMap { URL(string: $0) }.flatMap { $0.scheme == "https" ? $0 : nil }
        let data = await cardData(opts["image"] as? String ?? "")
        let sheet = MFMessageComposeViewController()
        sheet.body = link.map { text + " " + $0.absoluteString } ?? text
        if MFMessageComposeViewController.canSendAttachments(), let data { sheet.addAttachmentData(data, typeIdentifier: "public.jpeg", filename: "mirror-drop-score.jpg") }
        sheet.messageComposeDelegate = messageDelegate
        return await withCheckedContinuation { (done: CheckedContinuation<(Any?, String?), Never>) in
            messageDelegate.done = { result in done.resume(returning: (["sent": result == .sent, "cancelled": result == .cancelled], nil)) }
            top.present(sheet, animated: true)
        }
    }

    private var saveDone: CheckedContinuation<(Any?, String?), Never>?
    /// Save Image: straight into Photos (iOS asks once, for add-only access)
    private func saveImage(_ opts: [String: Any]) async -> (Any?, String?) {
        guard Bundle.main.object(forInfoDictionaryKey: "NSPhotoLibraryAddUsageDescription") != nil else { return (nil, "unavailable") }
        guard saveDone == nil else { return (nil, "busy") }
        guard let data = await cardData(opts["image"] as? String ?? ""), let image = UIImage(data: data) else { return (nil, "no picture") }
        return await withCheckedContinuation { (done: CheckedContinuation<(Any?, String?), Never>) in
            saveDone = done
            UIImageWriteToSavedPhotosAlbum(image, self, #selector(savedImage(_:didFinishSavingWithError:contextInfo:)), nil)
        }
    }
    @objc private func savedImage(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeMutableRawPointer?) {
        let done = saveDone
        saveDone = nil
        if let error { done?.resume(returning: (nil, error.localizedDescription)) } else { done?.resume(returning: (["saved": true], nil)) }
    }

    private var impacts: [String: UIImpactFeedbackGenerator] = [:]
    private var selection: UISelectionFeedbackGenerator?
    private var notification: UINotificationFeedbackGenerator?

    /// light / medium / heavy / soft / rigid taps, a selection tick, or success / warning / error. Needs iOS 17.5; older phones simply stay silent.
    private func feedback(_ kind: String) {
        guard #available(iOS 17.5, *), let view = webView else { return }
        let at = CGPoint(x: view.bounds.midX, y: view.bounds.midY)
        switch kind {
        case "selection":
            let g = selection ?? UISelectionFeedbackGenerator(view: view)
            selection = g
            g.selectionChanged(at: at)
        case "success", "warning", "error":
            let g = notification ?? UINotificationFeedbackGenerator(view: view)
            notification = g
            g.notificationOccurred(kind == "success" ? .success : kind == "warning" ? .warning : .error, at: at)
        default:
            let styles: [String: UIImpactFeedbackGenerator.FeedbackStyle] = ["light": .light, "medium": .medium, "heavy": .heavy, "soft": .soft, "rigid": .rigid]
            let g = impacts[kind] ?? UIImpactFeedbackGenerator(style: styles[kind] ?? .light, view: view)
            impacts[kind] = g
            g.impactOccurred(intensity: 1, at: at)
        }
    }

    /// 3.x the players met on leaderboards this session, by teamPlayerID, so their card can show their Game Center picture
    private var players: [String: GKPlayer] = [:]

    /// a player met in a live match: their picture can be asked for like any other
    func met(_ p: GKPlayer) { players[p.teamPlayerID] = p }

    /// one leaderboard entry for the game; "pid" (the teamPlayerID) opens the player's card
    private func entry(_ e: GKLeaderboard.Entry) -> [String: Any] {
        let p = e.player
        if players.count > 600 { players.removeAll() }
        players[p.teamPlayerID] = p
        return ["alias": p.alias, "score": e.score, "rank": e.rank, "context": e.context, "pid": p.teamPlayerID, "me": p.gamePlayerID == GKLocalPlayer.local.gamePlayerID]
    }

    private func currentPlayer(error: String? = nil) -> PlayerInfo {
        let p = GKLocalPlayer.local
        guard p.isAuthenticated else { return PlayerInfo(error: error) }
        return PlayerInfo(authenticated: true, alias: p.alias, displayName: p.displayName, playerId: p.gamePlayerID, teamPlayerId: p.teamPlayerID, underage: p.isUnderage, error: error)
    }

    /// Signs in with the Apple ID's Game Center account. iOS shows its own sign-in sheet only if the player has never signed in.
    private func signIn() async -> PlayerInfo {
        if GKLocalPlayer.local.isAuthenticated { return currentPlayer() }
        return await withCheckedContinuation { (continuation: CheckedContinuation<PlayerInfo, Never>) in
            waitingForSignIn.append(continuation)
            // set the handler again on every attempt: this is what makes iOS try again after a failed or cancelled sign-in
            let bridge = self   // a constant reference: safe to hand to the main-thread task below
            GKLocalPlayer.local.authenticateHandler = { @Sendable viewController, error in
                let message = error?.localizedDescription
                Task { @MainActor in bridge.finishSignIn(viewController, message) }
            }
        }
    }

    private func finishSignIn(_ viewController: UIViewController?, _ error: String?) {
        if let viewController {
            topViewController()?.present(viewController, animated: true)
            return
        }
        let info = currentPlayer(error: error)
        if info.authenticated { Match.shared.listen(self) }   // an accepted invitation to a match can arrive from now on
        // tell the game straight away, also when Game Center signs the player in later on its own (for example from Settings)
        if let data = try? JSONSerialization.data(withJSONObject: info.dictionary), let json = String(data: data, encoding: .utf8) {
            webView?.evaluateJavaScript("window.onGameCenter && window.onGameCenter(\(json))", completionHandler: nil)
        }
        let waiting = waitingForSignIn
        waitingForSignIn.removeAll()
        waiting.forEach { $0.resume(returning: info) }
    }

    func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        var vc = (windows.first { $0.isKeyWindow } ?? windows.first)?.rootViewController
        while let presented = vc?.presentedViewController { vc = presented }
        return vc
    }
}

// MARK: - 3.x Social: player cards, the game's own world leaderboards and crews

/// Does this build carry the iCloud (CloudKit) entitlement? Without it, touching CKContainer ends the app at once (unsigned simulator
/// builds, the UI-test project, a build signed before iCloud was enabled for the App ID), so Social touches nothing until this says yes.
/// The signed entitlements are plain text inside the app's own executable (the code signature on a device, the __entitlements section
/// in the simulator). The key is written backwards here, so this check never finds its own text.
enum CloudCheck {
    static let entitled: Bool = {
        guard let url = Bundle.main.executableURL,
              let data = try? Data(contentsOf: url, options: .alwaysMapped),
              let needle = String("secivres-duolci.repoleved.elppa.moc".reversed()).data(using: .utf8) else { return false }
        return data.range(of: needle) != nil
    }()
}

enum SocialError: Error {
    case unavailable
    case bad(String)
    case full
    case notFound
}

/// Other players' cards, scores and crews live in the CloudKit public database of the container iCloud.<bundle id> (no server of ours).
/// Record types (deploy them to Production in the CloudKit Console; see the report): Profile, Crew, AdminConfig, Gift, Ban, Duel, DuelScore.
/// Each player writes only their own Profile (recordName p_<hex of the Game Center teamPlayerID>); CloudKit lets only the iCloud user who
/// created a record change it. Crew membership is the crew field of the member's own Profile, so one player is in one crew at most.
/// Who wrote a record (creatorUserRecordID) is set by Apple's servers, never by the app, and is what admin checks rely on.
@MainActor
final class Social {
    static let shared = Social()
    static let crewMax = 30
    static let runMax = 900_000   // characters of a saved run (a CloudKit record holds 1 MB)
    static let boards: [String] = [2, 3].flatMap { p in (0..<6).map { "b\(p)_\($0)" } }
    static let texts: [String: Int] = ["alias": 40, "aliasKey": 40, "name": 24, "title": 24, "show": 80, "achShow": 120, "av": 12, "crew": 200, "crewName": 24, "rankK": 8, "gifts": 80]
    static let numbers: Set<String> = Set(["tier", "vip", "status", "shards", "runs", "achN", "achT", "lv", "lvp", "combo", "crewAt", "rank", "total", "at"] + Social.boards)

    private var container: CKContainer?
    private var user: String?   // this iCloud user's record name, to tell records you wrote from other players'

    private func db() throws -> CKDatabase {
        guard CloudCheck.entitled else { throw SocialError.unavailable }
        let c = container ?? CKContainer.default()
        container = c
        return c.publicCloudDatabase
    }

    func handle(_ method: String, _ opts: [String: Any]) async -> (Any?, String?) {
        guard CloudCheck.entitled else {
            if method == "status" { return (["available": false, "account": "unknown", "user": "", "why": "this build has no iCloud"], nil) }
            return (nil, "unavailable: this build has no iCloud")
        }
        do {
            switch method {
            case "status":
                return (try await status(), nil)
            case "saveProfile":
                guard let pid = Social.pid(opts["pid"]), let fields = opts["fields"] as? [String: Any] else { throw SocialError.bad("pid and fields are required") }
                return (["profile": dict(try await saveProfile(pid, fields))], nil)
            case "fetchProfile":
                guard let pid = Social.pid(opts["pid"]) else { throw SocialError.bad("pid is required") }
                let rec = try await fetch(Social.profileID(pid))
                return (["profile": rec.map { dict($0) as Any } ?? NSNull()], nil)
            case "fetchProfiles":
                let pids = (opts["pids"] as? [String] ?? []).compactMap { Social.pid($0) }.prefix(100)
                return (["profiles": try await fetchMany(pids.map { Social.profileID($0) }).map { dict($0) }], nil)
            case "board":
                guard let field = opts["field"] as? String, Social.boards.contains(field) else { throw SocialError.bad("unknown board") }
                let limit = max(1, min(200, (opts["limit"] as? NSNumber)?.intValue ?? 100))
                let recs = try await query("Profile", NSPredicate(format: "%K > 0", field), sort: [NSSortDescriptor(key: field, ascending: false)], limit: limit)
                return (["entries": recs.map { dict($0) }], nil)
            // saved runs: one record per player and board (run_<board>_<player>), sent only for a best among the world's ten best, so anyone can watch it.
            // The run itself is a few kilobytes the page wrote and checks again before it plays one; here it is only bytes
            case "saveRun":
                guard let pid = Social.pid(opts["pid"]), let k = opts["k"] as? String, Social.boards.contains("b" + k),
                      let text = opts["data"] as? String, text.count <= Social.runMax, let data = Data(base64Encoded: text), data.count > 12 else { throw SocialError.bad("pid, k and data are required") }
                let run = CKRecord(recordType: "Run", recordID: Social.runID(k, pid))
                run["k"] = k
                run["pid"] = pid
                run["alias"] = String((opts["alias"] as? String ?? "").prefix(40))
                run["name"] = String((opts["name"] as? String ?? "").prefix(24))
                run["av"] = String((opts["av"] as? String ?? "").prefix(12))
                run["score"] = max(0, (opts["score"] as? NSNumber)?.int64Value ?? 0)
                run["data"] = data
                run["at"] = Social.now()
                return (["run": dict(try await save(run, policy: .changedKeys))], nil)
            case "topRuns":   // who has a run to watch on this board (without the runs themselves)
                guard let k = opts["k"] as? String, Social.boards.contains("b" + k) else { throw SocialError.bad("unknown board") }
                let limit = max(1, min(50, (opts["limit"] as? NSNumber)?.intValue ?? 20))
                let recs = try await query("Run", NSPredicate(format: "k == %@ AND score > 0", k), sort: [NSSortDescriptor(key: "score", ascending: false)], limit: limit, keys: ["k", "pid", "score", "at"])
                return (["entries": recs.map { dict($0) }], nil)
            case "fetchRun":
                guard let pid = Social.pid(opts["pid"]), let k = opts["k"] as? String, Social.boards.contains("b" + k) else { throw SocialError.bad("pid and k are required") }
                guard let rec = try await fetch(Social.runID(k, pid)), let data = rec["data"] as? Data else { return (["run": NSNull()], nil) }
                var run = dict(rec)
                run["data"] = data.base64EncodedString()
                return (["run": run], nil)
            case "createCrew":
                return try await createCrew(opts)
            case "joinCrew":
                return try await joinCrew(opts)
            case "leaveCrew":
                return try await leaveCrew(opts)
            case "fetchCrew":
                guard let id = Social.crewID(opts["id"]) else { throw SocialError.bad("crew id is required") }
                let rec = try await fetch(id)
                return (["crew": rec.map { dict($0) as Any } ?? NSNull()], nil)
            case "searchCrews":
                let q = String((opts["q"] as? String ?? "").prefix(40))
                guard q.count >= 2 else { return (["crews": [[String: Any]]()], nil) }
                let recs = try await query("Crew", NSPredicate(format: "key BEGINSWITH %@", q), limit: 20)
                return (["crews": recs.map { dict($0) }], nil)
            case "findPlayers":   // Add a friend: players whose username starts with what was typed (aliasKey is the username in lower case)
                let q = String((opts["q"] as? String ?? "").lowercased().prefix(40))
                guard q.count >= 2 else { return (["profiles": [[String: Any]]()], nil) }
                let exact = try await query("Profile", NSPredicate(format: "aliasKey == %@", q), limit: 5)   // the very name first: a short one can be the start of hundreds of others
                let recs = try await query("Profile", NSPredicate(format: "aliasKey BEGINSWITH %@", q), limit: 20)
                return (["profiles": (exact + recs.filter { r in !exact.contains { $0.recordID == r.recordID } }).map { dict($0) }], nil)
            case "crewLeaderboard":
                let limit = max(1, min(200, (opts["limit"] as? NSNumber)?.intValue ?? 100))
                let recs = try await query("Crew", NSPredicate(format: "score >= 0"), sort: [NSSortDescriptor(key: "score", ascending: false)], limit: limit)
                return (["crews": recs.map { dict($0) }], nil)
            case "crewMembers":
                guard let id = Social.crewID(opts["id"]) else { throw SocialError.bad("crew id is required") }
                let recs = try await query("Profile", NSPredicate(format: "crew == %@", id.recordName), sort: [NSSortDescriptor(key: "crewAt", ascending: true)], limit: Social.crewMax * 2)
                return (["members": recs.map { dict($0) }], nil)
            case "crewMembersMany":
                let ids = (opts["ids"] as? [String] ?? []).compactMap { Social.crewID($0)?.recordName }.prefix(200)
                var all: [CKRecord] = []
                var i = ids.startIndex
                while i < ids.endIndex {   // a few crews per query, so one query never holds too many values
                    let part = Array(ids[i..<min(i + 20, ids.endIndex)])
                    all += try await query("Profile", NSPredicate(format: "crew IN %@", argumentArray: [part]), limit: part.count * (Social.crewMax + 5))
                    i += 20
                }
                return (["members": all.map { dict($0) }], nil)
            case "updateCrew":   // the crew's cached total, written by its founder (CloudKit refuses anyone else)
                guard let id = Social.crewID(opts["id"]), let crew = try await fetch(id) else { throw SocialError.notFound }
                crew["score"] = (opts["score"] as? NSNumber)?.int64Value ?? 0
                crew["members"] = (opts["members"] as? NSNumber)?.int64Value ?? 0
                return (["crew": dict(try await save(crew, policy: .ifServerRecordUnchanged))], nil)
            case "admin":   // made by hand in the CloudKit Console; players can't create or change it (see the security roles in the report)
                guard let r = try await fetch(CKRecord.ID(recordName: "admins")) else { return (["admins": [String](), "owner": "", "mom": "", "momTitle": "", "friends": [String]()], nil) }
                return (["admins": r["admins"] as? [String] ?? [], "owner": r["owner"] as? String ?? "", "mom": r["mom"] as? String ?? "", "momTitle": r["momTitle"] as? String ?? "", "friends": r["friends"] as? [String] ?? []], nil)   // friends: the developer's friends (Boss Slayer and the two after it)
            case "gifts":
                guard let pid = Social.pid(opts["pid"]) else { throw SocialError.bad("pid is required") }
                let recs = try await query("Gift", NSPredicate(format: "to == %@", pid), limit: 100)
                return (["gifts": recs.map { dict($0) }], nil)
            case "giveTitle":   // only an admin's gift counts: every phone checks the gift's server-set creator against AdminConfig
                guard let pid = Social.pid(opts["pid"]), let title = opts["title"] as? String, Social.plain(title, 24) else { throw SocialError.bad("pid and title are required") }
                let g = CKRecord(recordType: "Gift", recordID: CKRecord.ID(recordName: "g_" + UUID().uuidString))
                g["to"] = pid
                g["title"] = title
                g["at"] = Social.now()
                return (["gift": dict(try await save(g, policy: .ifServerRecordUnchanged))], nil)
            case "givenTitles":   // everyone who was given a title, and everyone it was taken back from ("-" in front of it); the game goes by the newest word
                guard let title = opts["title"] as? String, Social.plain(title, 23) else { throw SocialError.bad("title is required") }
                let recs = try await query("Gift", NSPredicate(format: "title IN %@", [title, "-" + title]), limit: 1000)
                return (["gifts": recs.map { dict($0) }], nil)
            case "takeTitle":   // takes your own gift back: its record is marked, never deleted, so the player's phone can tell "taken back" from "no answer"
                guard let pid = Social.pid(opts["pid"]), let title = opts["title"] as? String, Social.plain(title, 23) else { throw SocialError.bad("pid and title are required") }
                let mine = try await query("Gift", NSPredicate(format: "to == %@", pid), limit: 100).filter { isMine($0) && ($0["title"] as? String) == title }
                for g in mine {
                    g["title"] = "-" + title
                    g["at"] = Social.now()
                    _ = try await save(g, policy: .changedKeys)
                }
                if mine.isEmpty {   // given a moment ago and not in the index yet: a newer record says so instead
                    let g = CKRecord(recordType: "Gift", recordID: CKRecord.ID(recordName: "g_" + UUID().uuidString))
                    g["to"] = pid
                    g["title"] = "-" + title
                    g["at"] = Social.now()
                    _ = try await save(g, policy: .ifServerRecordUnchanged)
                }
                return (["taken": mine.count], nil)
            case "bans":
                let recs = try await query("Ban", NSPredicate(format: "at > 0"), limit: 200)
                return (["bans": recs.map { dict($0) }], nil)
            // duels: two players, one shared seed, and a score each (an and bn: their usernames when it was sent)
            case "createDuel":
                guard let a = Social.pid(opts["a"]), let b = Social.pid(opts["b"]) else { throw SocialError.bad("a and b are required") }
                let d = CKRecord(recordType: "Duel", recordID: CKRecord.ID(recordName: "d_" + UUID().uuidString))
                d["a"] = a
                d["b"] = b
                d["an"] = String((opts["an"] as? String ?? "").prefix(40))
                d["bn"] = String((opts["bn"] as? String ?? "").prefix(40))
                d["seed"] = (opts["seed"] as? NSNumber)?.int64Value ?? Int64.random(in: 1...Int64(Int32.max))
                d["cfg"] = String((opts["cfg"] as? String ?? "").prefix(40))
                d["at"] = Social.now()
                return (["duel": dict(try await save(d, policy: .ifServerRecordUnchanged))], nil)
            case "postDuelScore":
                guard let duel = opts["duel"] as? String, duel.hasPrefix("d_"), Social.plain(duel, 60), let pid = Social.pid(opts["pid"]) else { throw SocialError.bad("duel and pid are required") }
                let s = CKRecord(recordType: "DuelScore", recordID: CKRecord.ID(recordName: "ds_" + String(duel.dropFirst(2)) + "_" + Social.hex(pid)))
                s["duel"] = duel
                s["pid"] = pid
                s["score"] = (opts["score"] as? NSNumber)?.int64Value ?? 0
                s["at"] = Social.now()
                return (["score": dict(try await save(s, policy: .changedKeys))], nil)
            case "fetchDuel":
                guard let id = opts["id"] as? String, id.hasPrefix("d_"), Social.plain(id, 60) else { throw SocialError.bad("duel id is required") }
                let duel = try await fetch(CKRecord.ID(recordName: id))
                let scores = try await query("DuelScore", NSPredicate(format: "duel == %@", id), limit: 4)
                return (["duel": duel.map { dict($0) as Any } ?? NSNull(), "scores": scores.map { dict($0) }], nil)
            // every duel you sent or were sent, newest first, and the scores posted for them
            case "duels":
                guard let pid = Social.pid(opts["pid"]) else { throw SocialError.bad("pid is required") }
                let newest = [NSSortDescriptor(key: "at", ascending: false)]
                let sent = try await query("Duel", NSPredicate(format: "a == %@", pid), sort: newest, limit: 30)
                let got = try await query("Duel", NSPredicate(format: "b == %@", pid), sort: newest, limit: 30)
                let duels = sent + got
                let ids = duels.map { $0.recordID.recordName }
                let scores = ids.isEmpty ? [] : try await query("DuelScore", NSPredicate(format: "duel IN %@", ids), limit: 120)
                return (["duels": duels.map { dict($0) }, "scores": scores.map { dict($0) }], nil)
            default:
                return (nil, "Social.\(method) is not available")
            }
        } catch {
            return (nil, Social.describe(error))
        }
    }

    private func status() async throws -> [String: Any] {
        _ = try db()
        guard let c = container else { throw SocialError.unavailable }
        let st = try await c.accountStatus()
        if st == .available, user == nil { user = try? await c.userRecordID().recordName }
        return ["available": true, "account": Social.accountName(st), "user": user ?? ""]
    }

    // MARK: crews

    private func createCrew(_ opts: [String: Any]) async throws -> (Any?, String?) {
        guard let pid = Social.pid(opts["pid"]),
              let name = (opts["name"] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines), (3...20).contains(name.count),
              let key = opts["key"] as? String, (2...40).contains(key.count) else { throw SocialError.bad("name and key are required") }
        let id = CKRecord.ID(recordName: "c_" + Social.hex(key))   // one crew per name: the name is the record's name
        let crew = CKRecord(recordType: "Crew", recordID: id)
        let now = Social.now()
        crew["name"] = name
        crew["key"] = key
        crew["owner"] = pid
        crew["ownerAlias"] = String((opts["alias"] as? String ?? "").prefix(40))
        crew["members"] = Int64(1)
        crew["score"] = Int64(0)
        crew["at"] = now
        let saved = try await save(crew, policy: .ifServerRecordUnchanged)   // a name already taken fails here ("exists")
        var fields = opts["fields"] as? [String: Any] ?? [:]
        fields["crew"] = id.recordName
        fields["crewName"] = name
        fields["crewAt"] = NSNumber(value: now)
        _ = try await saveProfile(pid, fields)
        return (["crew": dict(saved), "crewAt": now], nil)
    }

    private func joinCrew(_ opts: [String: Any]) async throws -> (Any?, String?) {
        guard let pid = Social.pid(opts["pid"]), let id = Social.crewID(opts["id"]) else { throw SocialError.bad("pid and crew id are required") }
        guard let crew = try await fetch(id) else { throw SocialError.notFound }
        // no transactions without a server: two players can take the 30th place at once; every phone then counts only the first 30 by join time
        let members = try await query("Profile", NSPredicate(format: "crew == %@", id.recordName), limit: Social.crewMax + 1)
        let others = members.filter { ($0["pid"] as? String) != pid }.count
        if others >= Social.crewMax { throw SocialError.full }
        let now = Social.now()
        var fields = opts["fields"] as? [String: Any] ?? [:]
        fields["crew"] = id.recordName
        fields["crewName"] = crew["name"] as? String ?? ""
        fields["crewAt"] = NSNumber(value: now)
        _ = try await saveProfile(pid, fields)
        return (["crew": dict(crew), "crewAt": now, "members": others + 1], nil)
    }

    private func leaveCrew(_ opts: [String: Any]) async throws -> (Any?, String?) {
        guard let pid = Social.pid(opts["pid"]) else { throw SocialError.bad("pid is required") }
        _ = try await saveProfile(pid, ["crew": "", "crewName": "", "crewAt": NSNumber(value: 0)])
        // the founder leaving the last seat removes the crew (queries can lag a few seconds behind writes: an empty crew left behind is
        // simply never shown, since every phone counts the members itself)
        if let id = Social.crewID(opts["id"]), let crew = try await fetch(id), isMine(crew) {
            let left = try await query("Profile", NSPredicate(format: "crew == %@", id.recordName), limit: 2)
            if left.allSatisfy({ ($0["pid"] as? String) == pid }) {
                _ = try await db().modifyRecords(saving: [], deleting: [id], savePolicy: .ifServerRecordUnchanged, atomically: true)
            }
        }
        return (["ok": true], nil)
    }

    // MARK: records

    private func saveProfile(_ pid: String, _ fields: [String: Any]) async throws -> CKRecord {
        let rec = CKRecord(recordType: "Profile", recordID: Social.profileID(pid))
        for (k, v) in fields {
            if let max = Social.texts[k] { rec[k] = String((v as? String ?? "").prefix(max)) }
            else if Social.numbers.contains(k), let n = v as? NSNumber { rec[k] = n.int64Value }
        }
        rec["pid"] = pid
        // changed keys only, no change tag: creates your record the first time and updates it after; CloudKit refuses it if another
        // iCloud user created a record under this name
        return try await save(rec, policy: .changedKeys)
    }

    private func save(_ rec: CKRecord, policy: CKModifyRecordsOperation.RecordSavePolicy) async throws -> CKRecord {
        let result = try await db().modifyRecords(saving: [rec], deleting: [], savePolicy: policy, atomically: true)
        guard let saved = result.saveResults[rec.recordID] else { throw SocialError.notFound }
        return try saved.get()
    }

    private func fetch(_ id: CKRecord.ID) async throws -> CKRecord? {
        do {
            return try await db().record(for: id)
        } catch let e as CKError where e.code == .unknownItem {
            return nil
        }
    }

    private func fetchMany(_ ids: [CKRecord.ID]) async throws -> [CKRecord] {
        guard !ids.isEmpty else { return [] }
        let got = try await db().records(for: ids, desiredKeys: nil)
        var out: [CKRecord] = []
        for id in ids {
            if let result = got[id], case .success(let rec) = result { out.append(rec) }
        }
        return out
    }

    private func query(_ type: String, _ predicate: NSPredicate, sort: [NSSortDescriptor] = [], limit: Int, keys: [CKRecord.FieldKey]? = nil) async throws -> [CKRecord] {
        let q = CKQuery(recordType: type, predicate: predicate)
        q.sortDescriptors = sort
        let database = try db()
        var out: [CKRecord] = []
        var page = try await database.records(matching: q, inZoneWith: nil, desiredKeys: keys, resultsLimit: min(limit, 200))
        while true {
            for (_, result) in page.matchResults {
                if case .success(let rec) = result { out.append(rec) }
            }
            guard out.count < limit, let cursor = page.queryCursor else { break }
            page = try await database.records(continuingMatchFrom: cursor, desiredKeys: keys, resultsLimit: min(limit - out.count, 200))
        }
        return Array(out.prefix(limit))
    }

    private func isMine(_ rec: CKRecord) -> Bool {
        guard let c = rec.creatorUserRecordID?.recordName else { return false }
        return c == CKCurrentUserDefaultName || (user != nil && c == user)
    }

    /// a record for the game: its fields, its name ("id"), who created it ("creator": set by Apple's servers) and when it last changed
    private func dict(_ r: CKRecord) -> [String: Any] {
        var d: [String: Any] = ["id": r.recordID.recordName]
        for k in r.allKeys() {
            let v = r.object(forKey: k)
            if let s = v as? String { d[k] = s }
            else if let n = v as? Int64 { d[k] = n }
            else if let x = v as? Double { d[k] = x }
            else if let a = v as? [String] { d[k] = a }
        }
        if let c = r.creatorUserRecordID?.recordName { d["creator"] = c == CKCurrentUserDefaultName ? (user ?? c) : c }
        if let m = r.modificationDate { d["modified"] = m.timeIntervalSince1970 * 1000 }
        return d
    }

    // MARK: helpers

    static func now() -> Int64 { Int64(Date().timeIntervalSince1970 * 1000) }
    static func hex(_ s: String) -> String { s.utf8.map { String(format: "%02x", $0) }.joined() }
    static func profileID(_ pid: String) -> CKRecord.ID { CKRecord.ID(recordName: "p_" + hex(pid)) }
    static func runID(_ k: String, _ pid: String) -> CKRecord.ID { CKRecord.ID(recordName: "run_" + k + "_" + hex(pid)) }
    static func pid(_ v: Any?) -> String? {
        guard let s = v as? String, !s.isEmpty, s.count <= 100 else { return nil }
        return s
    }
    /// ASCII letters, digits, _ and - only, and not too long (record names and ids made from what the page sends)
    static func plain(_ s: String, _ max: Int) -> Bool {
        !s.isEmpty && s.count <= max && s.unicodeScalars.allSatisfy { $0.isASCII && (CharacterSet.alphanumerics.contains($0) || $0 == "_" || $0 == "-") }
    }
    static func crewID(_ v: Any?) -> CKRecord.ID? {
        guard let s = v as? String, s.hasPrefix("c_"), plain(s, 200) else { return nil }
        return CKRecord.ID(recordName: s)
    }
    static func accountName(_ s: CKAccountStatus) -> String {
        switch s {
        case .available: return "available"
        case .noAccount: return "noAccount"
        case .restricted: return "restricted"
        case .couldNotDetermine: return "couldNotDetermine"
        case .temporarilyUnavailable: return "temporarilyUnavailable"
        @unknown default: return "unknown"
        }
    }
    /// short codes the game understands: offline, noAccount, permission, exists, notFound, full, unavailable: ...
    static func describe(_ error: Error) -> String {
        if let e = error as? SocialError {
            switch e {
            case .unavailable: return "unavailable: this build has no iCloud"
            case .bad(let m): return m
            case .full: return "full"
            case .notFound: return "notFound"
            }
        }
        guard let ck = error as? CKError else { return error.localizedDescription }
        if ck.code == .partialFailure, let first = ck.partialErrorsByItemID?.values.first { return describe(first) }
        switch ck.code {
        case .networkUnavailable, .networkFailure, .serviceUnavailable, .requestRateLimited, .zoneBusy: return "offline"
        case .notAuthenticated: return "noAccount"
        case .permissionFailure: return "permission"
        case .serverRecordChanged: return "exists"
        case .unknownItem: return "notFound"
        case .badContainer, .missingEntitlement, .badDatabase: return "unavailable: iCloud is not set up for this app yet"
        default: return ck.localizedDescription
        }
    }
}

/// The Keychain copy of the save. Unlike the app's own storage it is kept when the app is deleted, and it syncs through
/// iCloud Keychain when the player has that on. No capability or sign-in is needed.
enum SaveVault {
    private static let service = "mirrordrop.save"
    private static func query(_ key: String) -> [String: Any] {
        [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: service, kSecAttrAccount as String: key,
         kSecAttrSynchronizable as String: kSecAttrSynchronizableAny]
    }
    static func read(_ key: String) -> String? {
        var q = query(key)
        q[kSecReturnData as String] = true
        q[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        guard SecItemCopyMatching(q as CFDictionary, &out) == errSecSuccess, let data = out as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }
    static func write(_ key: String, _ value: String?) {
        guard let value, let data = value.data(using: .utf8) else { SecItemDelete(query(key) as CFDictionary); return }
        if SecItemUpdate(query(key) as CFDictionary, [kSecValueData as String: data] as CFDictionary) == errSecItemNotFound {
            var add = query(key)
            add[kSecAttrSynchronizable as String] = true
            add[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlock
            add[kSecValueData as String] = data
            SecItemAdd(add as CFDictionary, nil)
        }
    }
}

/// Asks the screen to run at its full ProMotion rate (120 Hz) while the app is open,
/// for everything iOS lets run that fast (system animations, scrolling, the game's sliding and fading menus).
@MainActor
final class ProMotion: NSObject {
    static let shared = ProMotion()
    private var link: CADisplayLink?

    func start() {
        guard link == nil else { return }
        let l = CADisplayLink(target: self, selector: #selector(tick(_:)))
        l.preferredFrameRateRange = CAFrameRateRange(minimum: 80, maximum: 120, preferred: 120)
        l.add(to: .main, forMode: .common)
        link = l
    }

    @objc private func tick(_ link: CADisplayLink) {}
}

/// The score card in the share sheet: a rich preview at the top of the sheet (the card and its title),
/// and the full-size picture for Messages, AirDrop, Save Image and every other app. Mail uses the title as the subject.
final class ShareCard: NSObject, UIActivityItemSource {
    let image: UIImage
    let title: String
    let url: URL?

    init(image: UIImage, title: String, url: URL?) { self.image = image; self.title = title; self.url = url }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any { image }
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? { image }
    func activityViewController(_ activityViewController: UIActivityViewController, subjectForActivityType activityType: UIActivity.ActivityType?) -> String { title }
    func activityViewControllerLinkMetadata(_ activityViewController: UIActivityViewController) -> LPLinkMetadata? {
        let meta = LPLinkMetadata()
        meta.title = title
        if let url { meta.originalURL = url; meta.url = url }
        meta.imageProvider = NSItemProvider(object: image)
        meta.iconProvider = NSItemProvider(object: image)
        return meta
    }
}

// MARK: - 3.x Survival: a live match

/// Apple's matchmaking screen (invite friends, or let Game Center find players) and the messages between the phones in the match.
/// GameKit carries them; there is no server of ours. The game itself (vote, seed, scores, who is left) is all in the page.
/// Page -> app: open {min, max} (Apple's screen), find {max} (look in the background), stop, send {d, fast}, leave.
/// App -> page, window.onMatch(event): found {via, me, players}, join {player}, msg {from, d}, left {id}, cancel, error, nofind.
@MainActor
final class Match: NSObject, GKMatchmakerViewControllerDelegate, GKMatchDelegate, GKLocalPlayerListener {
    static let shared = Match()
    private weak var bridge: NativeBridge?
    private var match: GKMatch?
    private var started = false                      // the page has been told who is in the match
    private var early: [[String: Any]] = []          // messages that came before that
    private var listening = false
    private var via = "screen"                       // how the match came about: "screen" (an invitation or Apple's own screen) or "find"
    private var searching = false                    // looking for players in the background, while the page shows its lobby

    /// after sign-in: from now on GameKit hands over invitations the player accepts
    func listen(_ b: NativeBridge) {
        bridge = b
        guard !listening else { return }
        listening = true
        GKLocalPlayer.local.register(self)
    }

    func handle(_ method: String, _ opts: [String: Any], _ b: NativeBridge) -> (Any?, String?) {
        bridge = b
        switch method {
        case "open":
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            guard !GKLocalPlayer.local.isMultiplayerGamingRestricted else { return (nil, "restricted") }
            let request = GKMatchRequest()
            request.minPlayers = 2
            request.maxPlayers = max(2, min(5, (opts["max"] as? NSNumber)?.intValue ?? 5))
            request.inviteMessage = "Last one left wins. Join my Mirror Drop match!"
            return present(GKMatchmakerViewController(matchRequest: request)) ? ([String: Any](), nil) : (nil, "unavailable")
        case "find":                                 // look for players without any screen; the page fills the seats nobody takes
            guard GKLocalPlayer.local.isAuthenticated else { return (nil, "not signed in") }
            guard !GKLocalPlayer.local.isMultiplayerGamingRestricted else { return (nil, "restricted") }
            find(max(2, min(5, (opts["max"] as? NSNumber)?.intValue ?? 5)))
            return ([String: Any](), nil)
        case "stop":
            stopSearch()
            return ([String: Any](), nil)
        case "send":
            guard let m = match, let text = opts["d"] as? String, text.utf8.count <= 1500, let data = text.data(using: .utf8) else { return (nil, "no match") }
            do {
                try m.sendData(toAllPlayers: data, with: (opts["fast"] as? Bool ?? false) ? .unreliable : .reliable)
                return ([String: Any](), nil)
            } catch { return (nil, error.localizedDescription) }
        case "leave":
            leave()
            return ([String: Any](), nil)
        default:
            return (nil, "Match.\(method) is not available")
        }
    }

    private func request(_ most: Int) -> GKMatchRequest {
        let r = GKMatchRequest()
        r.minPlayers = 2
        r.maxPlayers = most
        return r
    }

    /// alone: ask Game Center for a match; already in one with seats left: ask it to add players to that match
    private func find(_ most: Int) {
        stopSearch()
        searching = true
        if let m = match, started {
            guard m.players.count + 1 < most else { searching = false; return }
            GKMatchmaker.shared().addPlayers(to: m, matchRequest: request(most)) { @Sendable [weak self] _ in
                self?.main { self?.searching = false }
            }
            return
        }
        leave()
        searching = true
        GKMatchmaker.shared().findMatch(for: request(most)) { @Sendable [weak self] found, _ in
            self?.main {
                guard let self, self.searching else { found?.disconnect(); return }   // the page stopped looking in the meantime
                self.searching = false
                guard let found else { self.tell(["type": "nofind"]); return }
                self.via = "find"
                self.adopt(found)
            }
        }
    }

    private func stopSearch() {
        guard searching else { return }
        searching = false
        GKMatchmaker.shared().cancel()
        if let m = match { GKMatchmaker.shared().finishMatchmaking(for: m) }
    }

    private func present(_ screen: GKMatchmakerViewController?) -> Bool {
        guard let screen, let top = bridge?.topViewController(), !(top is GKMatchmakerViewController) else { return false }
        stopSearch()
        leave()
        via = "screen"
        screen.matchmakerDelegate = self
        screen.canStartWithMinimumPlayers = true     // two are enough; nobody has to wait for all five
        top.present(screen, animated: true)
        return true
    }

    private func leave() {
        stopSearch()
        match?.delegate = nil
        match?.disconnect()
        match = nil
        started = false
        early.removeAll()
    }

    private func tell(_ event: [String: Any]) {
        guard let data = try? JSONSerialization.data(withJSONObject: event), let json = String(data: data, encoding: .utf8) else { return }
        bridge?.tellGame("window.onMatch && window.onMatch(\(json))")
    }

    /// everyone who was expected is connected (or ten seconds have passed): the page gets the list of players
    private func begin(_ m: GKMatch, force: Bool = false) {
        guard m === match, !started, !m.players.isEmpty, force || m.expectedPlayerCount == 0 else { return }
        started = true
        let me = GKLocalPlayer.local
        var list: [[String: Any]] = [["id": me.teamPlayerID, "pid": me.teamPlayerID, "alias": me.alias]]
        for p in m.players { bridge?.met(p); list.append(["id": p.teamPlayerID, "pid": p.teamPlayerID, "alias": p.alias]) }
        tell(["type": "found", "via": via, "me": me.teamPlayerID, "players": list])
        early.forEach { tell($0) }
        early.removeAll()
    }

    /// GameKit's callbacks can come on any thread: each one is handled on the main thread, in the order it came
    nonisolated private func main(_ work: @escaping @MainActor () -> Void) {
        DispatchQueue.main.async { MainActor.assumeIsolated { work() } }
    }

    // MARK: the matchmaking screen

    nonisolated func matchmakerViewControllerWasCancelled(_ viewController: GKMatchmakerViewController) {
        main { viewController.dismiss(animated: true); self.tell(["type": "cancel"]) }
    }

    nonisolated func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFailWithError error: Error) {
        main { viewController.dismiss(animated: true); self.tell(["type": "error"]) }
    }

    nonisolated func matchmakerViewController(_ viewController: GKMatchmakerViewController, didFind match: GKMatch) {
        main {
            viewController.dismiss(animated: true)
            self.via = "screen"
            self.adopt(match)
        }
    }

    /// a match has been made: wait for its players to connect, then hand it to the page
    private func adopt(_ m: GKMatch) {
        match = m
        started = false
        early.removeAll()
        m.delegate = self
        begin(m)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 10_000_000_000)
            self.begin(m, force: true)
            if m === self.match, !self.started { let quiet = self.via == "find"; self.leave(); self.tell(["type": quiet ? "nofind" : "error"]) }   // nobody ever connected
        }
    }

    // MARK: the match

    nonisolated func match(_ match: GKMatch, didReceive data: Data, fromRemotePlayer player: GKPlayer) {
        main {
            guard match === self.match, data.count <= 1500, let text = String(data: data, encoding: .utf8) else { return }
            let event: [String: Any] = ["type": "msg", "from": player.teamPlayerID, "d": text]
            if self.started { self.tell(event) } else if self.early.count < 60 { self.early.append(event) }
        }
    }

    nonisolated func match(_ match: GKMatch, player: GKPlayer, didChange state: GKPlayerConnectionState) {
        main {
            guard match === self.match else { return }
            if state == .connected, self.started {        // the match began with fewer than five and somebody else arrived
                self.bridge?.met(player)
                self.tell(["type": "join", "player": ["id": player.teamPlayerID, "pid": player.teamPlayerID, "alias": player.alias]])
            } else if state == .connected { self.begin(match) } else if state == .disconnected, self.started { self.tell(["type": "left", "id": player.teamPlayerID]) }
        }
    }

    nonisolated func match(_ match: GKMatch, didFailWithError error: Error?) {
        main {
            guard match === self.match else { return }
            let gone = match.players.map { $0.teamPlayerID }, was = self.started
            self.leave()
            if was { gone.forEach { self.tell(["type": "left", "id": $0]) } } else { self.tell(["type": "error"]) }
        }
    }

    // MARK: invitations

    nonisolated func player(_ player: GKPlayer, didAccept invite: GKInvite) {
        main { _ = self.present(GKMatchmakerViewController(invite: invite)) }
    }

    nonisolated func player(_ player: GKPlayer, didRequestMatchWithRecipients recipientPlayers: [GKPlayer]) {
        main {
            let request = GKMatchRequest()
            request.minPlayers = 2
            request.maxPlayers = 5
            request.recipients = recipientPlayers
            _ = self.present(GKMatchmakerViewController(matchRequest: request))
        }
    }
}

/// Closes Apple's Messages sheet and reports how it ended.
final class MessageDelegate: NSObject, MFMessageComposeViewControllerDelegate {
    var done: ((MessageComposeResult) -> Void)?
    func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        controller.dismiss(animated: true)
        done?(result)
        done = nil
    }
}

/// The line of text. Messages and Mail get the App Store link as its own item (a tappable preview), so there it is left out
/// of the text; everywhere else (WhatsApp, Notes, Copy...) the link is written into the text, so it always arrives exactly once.
final class ShareText: NSObject, UIActivityItemSource {
    let text: String
    let url: URL?

    init(text: String, url: URL?) { self.text = text; self.url = url }

    static func linkTravelsApart(_ type: UIActivity.ActivityType?) -> Bool { type == .message || type == .mail }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any { text }
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        guard let url, !ShareText.linkTravelsApart(activityType) else { return text }
        return text.isEmpty ? url.absoluteString : text + " " + url.absoluteString
    }
}

/// The App Store link as its own item, for Messages and Mail only (see ShareText).
final class ShareURL: NSObject, UIActivityItemSource {
    let url: URL

    init(url: URL) { self.url = url }

    func activityViewControllerPlaceholderItem(_ activityViewController: UIActivityViewController) -> Any { url }
    func activityViewController(_ activityViewController: UIActivityViewController, itemForActivityType activityType: UIActivity.ActivityType?) -> Any? {
        ShareText.linkTravelsApart(activityType) ? url : nil
    }
}

/// The App Store side of the packs. Tiers: 0 free, 1 Plus, 2 Pro, 3 Max, 4 Supporter. Each pack is a one-time purchase
/// (non-consumable); upgrades are their own products priced at the difference. Owning any product gives at least its tier.
/// Mirror Drop VIP is separate: an auto-renewing subscription. It counts only while the App Store reports it active
/// (verified, not revoked, not expired); the packs and Supporter stay owned whatever happens to VIP.
@MainActor
final class Store {
    static let shared = Store()
    weak var bridge: NativeBridge?
    private(set) var products: [String: Product] = [:]
    private(set) var tier = 0
    private(set) var founding = false
    private(set) var vip = false
    private(set) var vipUntil: Date?
    private(set) var vipRenews = false
    private var started = false
    /// VIP's product IDs (one subscription group in App Store Connect). Its price is set there, not here.
    static let vipIds = ["mirrordrop.vip.monthly"]
    /// Continues sold for money: consumables, each adds that many continues. Prices are set in App Store Connect.
    static let continueIds: [String: Int] = ["mirrordrop.continues.1": 1, "mirrordrop.continues.2": 2, "mirrordrop.continues.5": 5, "mirrordrop.continues.10": 10, "mirrordrop.continues.20": 20]
    private static let pendingKey = "md.continues.pending", seenKey = "md.continues.seen"
    /// continues paid for but not yet saved by the game; kept in the app's storage and the Keychain, so a crash, a restart
    /// or even deleting the app in between never loses them
    var pendingContinues: Int {
        if UserDefaults.standard.object(forKey: Store.pendingKey) != nil { return UserDefaults.standard.integer(forKey: Store.pendingKey) }
        return Int(SaveVault.read(Store.pendingKey) ?? "") ?? 0
    }
    private func setPending(_ n: Int) { UserDefaults.standard.set(n, forKey: Store.pendingKey); SaveVault.write(Store.pendingKey, String(n)) }
    func ackContinues(_ n: Int) { setPending(max(0, pendingContinues - max(0, n))) }
    private var seenIds: Set<String> {
        get { Set(UserDefaults.standard.stringArray(forKey: Store.seenKey) ?? SaveVault.read(Store.seenKey)?.split(separator: ",").map(String.init) ?? []) }
        set { let list = Array(newValue.suffix(500)); UserDefaults.standard.set(list, forKey: Store.seenKey); SaveVault.write(Store.seenKey, list.joined(separator: ",")) }
    }
    /// a transaction that finished outside the purchase sheet: continues are credited, everything else simply finished
    func handle(_ transaction: StoreKit.Transaction) async {
        if Store.continueIds[transaction.productID] != nil { await credit(transaction) } else { await transaction.finish() }
    }
    /// credits a verified consumable exactly once (by transaction ID), then finishes it. A refunded one is finished without
    /// credit, so it never comes back at every launch.
    func credit(_ transaction: StoreKit.Transaction) async {
        guard let n = Store.continueIds[transaction.productID] else { await transaction.finish(); return }
        if transaction.revocationDate == nil {
            var seen = seenIds
            let id = String(transaction.id)
            if !seen.contains(id) {
                seen.insert(id)
                seenIds = seen
                setPending(pendingContinues + n)
            }
        }
        await transaction.finish()
        bridge?.tellGame("window.onContinues && window.onContinues()")
    }
    /// transactions the App Store still holds open (the app closed or crashed before finishing them): continues are
    /// credited, everything else finished. The packs and VIP don't depend on this; they come from current entitlements.
    func finishUnfinished() async {
        for await result in Transaction.unfinished { if case .verified(let t) = result { await handle(t) } }
    }

    /// What the game shows when the App Store says no. "cancelled" means the player closed Apple's sheet themselves:
    /// the game then shows nothing at all.
    static func message(for error: Error) -> String {
        let offline = "You're offline. Connect to the internet and try again."
        if let e = error as? StoreKitError {
            switch e {
            case .userCancelled: return "cancelled"
            case .networkError: return offline
            case .notAvailableInStorefront: return "This isn't available in your country's App Store."
            default: break
            }
        }
        if let e = error as? Product.PurchaseError {
            switch e {
            case .purchaseNotAllowed: return Store.notAllowed
            case .productUnavailable: return "This isn't available right now. Try again in a moment."
            default: break
            }
        }
        if let e = error as? SKError { // the older StoreKit errors can still surface underneath
            switch e.code {
            case .paymentCancelled: return "cancelled"
            case .paymentNotAllowed: return Store.notAllowed
            case .cloudServiceNetworkConnectionFailed: return offline
            default: break
            }
        }
        if (error as NSError).domain == NSURLErrorDomain { return offline }
        return "The App Store couldn't finish this. Please try again."
    }
    static let notAllowed = "Purchases are turned off on this iPhone (Settings → Screen Time → Content & Privacy Restrictions)."

    /// The game's App Store page for the share card. upload-app.sh writes the app's ID into the game itself; this is the
    /// fallback: Apple's public lookup, asked at most once a week and remembered, so sharing has the link even offline.
    var storeLink: String? { UserDefaults.standard.string(forKey: Store.linkKey) }
    private static let linkKey = "md.store.link", linkAtKey = "md.store.link.at"
    func lookUpLink() {
        let defaults = UserDefaults.standard
        guard let bundle = Bundle.main.bundleIdentifier,
              storeLink == nil || Date().timeIntervalSince1970 - defaults.double(forKey: Store.linkAtKey) > 7 * 86_400 else { return }
        defaults.set(Date().timeIntervalSince1970, forKey: Store.linkAtKey)
        let key = Store.linkKey
        Task.detached(priority: .utility) {
            guard let url = URL(string: "https://itunes.apple.com/lookup?bundleId=\(bundle)"),
                  let reply = try? await URLSession.shared.data(for: URLRequest(url: url, timeoutInterval: 8)),
                  (reply.1 as? HTTPURLResponse)?.statusCode == 200,
                  let json = (try? JSONSerialization.jsonObject(with: reply.0)) as? [String: Any],
                  let id = ((json["results"] as? [[String: Any]])?.first?["trackId"] as? NSNumber)?.int64Value else { return } // offline or not live yet: tried again next week
            UserDefaults.standard.set("https://apps.apple.com/app/id\(id)", forKey: key)
        }
    }

    var status: [String: Any] {
        var d: [String: Any] = ["tier": tier, "founding": founding, "vip": vip, "vipRenews": vipRenews]
        if let vipUntil { d["vipUntil"] = vipUntil.timeIntervalSince1970 * 1000 }
        return d
    }

    static func periodName(_ p: Product.SubscriptionPeriod) -> String {
        let unit: String
        switch p.unit { case .day: unit = "day"; case .week: unit = "week"; case .month: unit = "month"; case .year: unit = "year"; @unknown default: unit = "period" }
        return p.value == 1 ? unit : "\(p.value) \(unit)s"
    }
    /// Supporters who buy before this date get the Founding Supporter badge (set it to one year after launch)
    static let foundingUntil = DateComponents(calendar: Calendar(identifier: .gregorian), year: 2027, month: 12, day: 31).date ?? .distantFuture

    static let baseIds = ["mirrordrop.plus", "mirrordrop.pro", "mirrordrop.max", "mirrordrop.supporter",
                          "mirrordrop.upgrade.pro.from.plus", "mirrordrop.upgrade.max.from.plus", "mirrordrop.upgrade.max.from.pro",
                          "mirrordrop.upgrade.supporter.from.plus", "mirrordrop.upgrade.supporter.from.pro", "mirrordrop.upgrade.supporter.from.max"]
    /// a pack recreated in App Store Connect gets ".v2" on its ID (Apple never reuses a deleted ID); either one works
    static let ids = baseIds + baseIds.map { $0 + ".v2" }
    static func base(_ id: String) -> String { id.hasSuffix(".v2") ? String(id.dropLast(3)) : id }

    static func tier(of rawId: String) -> Int {
        let id = base(rawId)
        let target = id.hasPrefix("mirrordrop.upgrade.") ? String(id.dropFirst("mirrordrop.upgrade.".count).prefix { $0 != "." }) : String(id.dropFirst("mirrordrop.".count))
        switch target { case "plus": return 1; case "pro": return 2; case "max": return 3; case "supporter": return 4; default: return 0 }
    }

    func start() {
        guard !started else { return }
        started = true
        // purchases that finish outside the purchase sheet: Ask to Buy approvals, Family Sharing, refunds
        Task.detached(priority: .background) {
            for await update in Transaction.updates {
                if case .verified(let transaction) = update { await Store.shared.handle(transaction) }
                await Store.shared.refresh(push: true)
            }
        }
        Task {
            await loadProducts(); await refresh(push: true)
            await finishUnfinished()   // paid continues whose purchase finished while the app was closed
        }
        lookUpLink()
    }

    func loadProducts() async {
        guard products.isEmpty, let list = try? await Product.products(for: Store.ids + Store.vipIds + Array(Store.continueIds.keys)) else { return }
        for product in list where products[Store.base(product.id)] == nil || product.id.hasSuffix(".v2") { products[Store.base(product.id)] = product } // the ".v2" pack wins when both exist
        // VIP's IDs are kept as they are
    }

    func refresh(push: Bool = false) async {
        var best = 0, firstSupporter: Date?, vipNow = false, vipEnd: Date?, vipProduct: String?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result, transaction.revocationDate == nil else { continue }
            if Store.vipIds.contains(transaction.productID) {
                if let end = transaction.expirationDate, end > Date() { vipNow = true; vipEnd = max(vipEnd ?? end, end); vipProduct = transaction.productID }
                continue
            }
            let t = Store.tier(of: transaction.productID)
            best = max(best, t)
            if t == 4 { firstSupporter = min(firstSupporter ?? transaction.purchaseDate, transaction.purchaseDate) }
        }
        var renews = false
        if vipNow, let id = vipProduct {
            var product = products[id]
            if product == nil { product = (try? await Product.products(for: [id]))?.first }
            if let statuses = try? await product?.subscription?.status {
                for st in statuses { if case .verified(let info) = st.renewalInfo, info.willAutoRenew { renews = true } }
            }
        }
        let changed = best != tier || vipNow != vip
        tier = best
        vip = vipNow; vipUntil = vipEnd; vipRenews = renews
        founding = firstSupporter.map { $0 < Store.foundingUntil } ?? false
        if push && changed {
            let until = vipEnd.map { String(Int($0.timeIntervalSince1970 * 1000)) } ?? "0"
            bridge?.tellGame("window.onStore && window.onStore({tier: \(best), vip: \(vipNow), vipUntil: \(until), vipRenews: \(renews)})")
        }
    }

    /// Buys one product. The reply's message is nil on success, "cancelled" when the player closed Apple's sheet
    /// (the game stays quiet), or a short sentence the game shows.
    func buy(_ id: String) async -> (Int, String?) {
        guard AppStore.canMakePayments else { return (tier, Store.notAllowed) }
        await loadProducts()
        guard let product = products[Store.base(id)] ?? products[id] else { return (tier, "This isn't available right now. Check your connection and try again.") }
        do {
            let result: Product.PurchaseResult
            if #available(iOS 17.0, *), let scene = bridge?.webView?.window?.windowScene { result = try await product.purchase(confirmIn: scene) } // Apple's sheet over the game's own window
            else { result = try await product.purchase() }
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else { return (tier, "The App Store couldn't confirm this purchase.") }
                if Store.continueIds[transaction.productID] != nil { await credit(transaction); return (tier, nil) }
                await transaction.finish()
                await refresh()
                return (tier, nil)
            case .userCancelled: return (tier, "cancelled")
            case .pending: return (tier, "Waiting for approval. It unlocks as soon as it's approved.")
            @unknown default: return (tier, nil)
            }
        } catch {
            return (tier, Store.message(for: error))
        }
    }

    /// Restore Purchases: the App Store re-syncs (it may ask for the Apple Account password), then what's owned is read again.
    /// Returns nil, "cancelled" when the player closed the sign-in, or a message to show.
    func restore() async -> String? {
        var problem: String?
        do { try await AppStore.sync() } catch { problem = Store.message(for: error) }
        await refresh()
        await finishUnfinished()
        return problem
    }
}

#if compiler(>=6.2)
// MARK: Liquid Glass chrome (iOS 26 and later)
// A web page can't draw Apple's Liquid Glass, so the app draws it: real glass buttons laid over the web view, exactly where the
// game's round chrome buttons are (pause, share, close, the Home Screen's calendar and profile picture, the share screen's icons).
// The page sends one list of them (plugin "Glass", method "set"): each button's place in CSS px (the same as points here),
// shape, slight tint, SF Symbol, badge and whether it is shown. A tap is handed back to the page (window.__glassTap), which clicks
// its HTML button, so every action stays in the game. The overlay is invisible to accessibility and lets every touch outside a
// shown button through to the page, so VoiceOver and the UI tests keep using the page's own buttons.
// Built only by Xcode 26 or later (Swift 6.2), used only on iOS 26 or later; older systems keep the page's own look.

/// A colour from the page: [red, green, blue] 0-255 and an optional alpha 0-1.
@available(iOS 26.0, *)
struct GlassRGBA: Equatable {
    var r: Double, g: Double, b: Double, a: Double

    init?(_ any: Any?) {
        guard let v = any as? [NSNumber], v.count >= 3 else { return nil }
        r = v[0].doubleValue / 255; g = v[1].doubleValue / 255; b = v[2].doubleValue / 255
        a = v.count > 3 ? v[3].doubleValue : 1
    }

    var color: Color { Color(.sRGB, red: r, green: g, blue: b, opacity: a) }
    /// the same colour mixed halfway to white, for the avatar's soft top light
    var light: Color { Color(.sRGB, red: (r + 1) / 2, green: (g + 1) / 2, blue: (b + 1) / 2, opacity: a) }
}

/// A small round badge in a button's bottom corner (the Daily's lock or tick, the profile's trophy).
@available(iOS 26.0, *)
struct GlassBadge: Equatable {
    var symbol: String
    var fg: GlassRGBA
    var leading: Bool
}

/// One button as the page describes it.
@available(iOS 26.0, *)
struct GlassControl: Equatable {
    var id: String
    var frame: CGRect
    var shape: String          // "circle", "capsule" or "rect" (rounded by radius)
    var radius: CGFloat
    var tint: GlassRGBA?
    var fg: GlassRGBA?
    var symbol: String
    var size: CGFloat
    var weight: Font.Weight
    var dy: CGFloat
    var inset: CGFloat
    var avText: String
    var avColor: GlassRGBA?
    var title: String          // a short label beside the symbol ("Works offline"); empty for the round buttons
    var titleSize: CGFloat
    var badge: GlassBadge?
    var shown: Bool
    var fade: Double
    var imageRev: Int = 0

    /// only plain ASCII ids are taken, so a tap can be handed back to the page as a JavaScript string safely
    static func validId(_ s: String) -> Bool {
        !s.isEmpty && s.count <= 40 && s.allSatisfy { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "_" || $0 == "-") }
    }

    static func fontWeight(_ w: Double) -> Font.Weight {
        if w < 150 { return .ultraLight }
        if w < 250 { return .thin }
        if w < 350 { return .light }
        if w < 450 { return .regular }
        if w < 550 { return .medium }
        if w < 650 { return .semibold }
        if w < 750 { return .bold }
        if w < 850 { return .heavy }
        return .black
    }

    static func parse(_ d: [String: Any]) -> GlassControl? {
        guard let id = d["id"] as? String, validId(id) else { return nil }
        func num(_ key: String, _ fallback: Double = 0) -> Double {
            guard let n = (d[key] as? NSNumber)?.doubleValue, n.isFinite else { return fallback }
            return n
        }
        let frame = CGRect(x: num("x"), y: num("y"), width: max(0, num("w")), height: max(0, num("h")))
        var badge: GlassBadge?
        if let b = d["badge"] as? [String: Any], let sym = b["sym"] as? String, let fg = GlassRGBA(b["fg"]) {
            badge = GlassBadge(symbol: sym, fg: fg, leading: (b["at"] as? String) == "bl")
        }
        let av = d["av"] as? [String: Any]
        return GlassControl(id: id, frame: frame, shape: d["shape"] as? String ?? "circle", radius: CGFloat(num("r")),
                            tint: GlassRGBA(d["tint"]), fg: GlassRGBA(d["fg"]), symbol: d["sym"] as? String ?? "",
                            size: CGFloat(num("size", 17)), weight: fontWeight(num("weight", 600)), dy: CGFloat(num("dy")),
                            inset: CGFloat(num("inset")), avText: av?["text"] as? String ?? "", avColor: GlassRGBA(av?["bg"]),
                            title: String((d["title"] as? String ?? "").prefix(40)), titleSize: CGFloat(min(40, max(6, num("ts", 12)))),
                            badge: badge, shown: (d["shown"] as? Bool) ?? false, fade: min(1, max(0, num("fade"))))
    }

    var shapeValue: AnyShape {
        switch shape {
        case "circle": return AnyShape(Circle())
        case "capsule": return AnyShape(Capsule())
        default: return AnyShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
        }
    }

    /// Apple's regular glass, slightly tinted as the page asks, reacting to the finger like the system's own buttons
    var glass: Glass {
        var g = Glass.regular
        if let tint { g = g.tint(tint.color) }
        return g.interactive()
    }
}

/// What the overlay draws for one button: the button, whether it is visible right now, and its picture (the profile photo).
@available(iOS 26.0, *)
struct GlassItem: Identifiable {
    var control: GlassControl
    var visible: Bool
    var image: UIImage?
    var id: String { control.id }
}

/// Keeps the system's press feedback to the glass itself (no dimming of the symbol).
@available(iOS 26.0, *)
struct GlassPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label }
}

@available(iOS 26.0, *)
struct GlassBadgeView: View {
    let badge: GlassBadge
    var body: some View {
        Image(systemName: badge.symbol)
            .font(.system(size: 9.5, weight: .bold))
            .foregroundStyle(badge.fg.color)
            .frame(width: 19, height: 19)
            .background { Circle().fill(Color.white).shadow(color: Color.black.opacity(0.2), radius: 1.5, x: 0, y: 1) }
            .allowsHitTesting(false)
    }
}

/// The inside of a button: its SF Symbol, a symbol with a short label beside it, or (the profile) the player's picture or initial on their colour, inset in a rim of glass.
@available(iOS 26.0, *)
struct GlassFace: View {
    let item: GlassItem
    var body: some View {
        let c = item.control
        let d = max(0, min(c.frame.width, c.frame.height) - 2 * c.inset)
        if let image = item.image {
            Image(uiImage: image).resizable().scaledToFill().frame(width: d, height: d).clipShape(Circle())
        } else if let col = c.avColor {
            ZStack {
                Circle().fill(LinearGradient(colors: [col.light, col.color], startPoint: .top, endPoint: .bottom))
                Text(c.avText).font(.system(size: d * 0.47, weight: .heavy)).foregroundStyle(Color.white)
                    .lineLimit(1).minimumScaleFactor(0.5).padding(2)
            }
            .frame(width: d, height: d)
        } else if !c.title.isEmpty {
            HStack(spacing: 4) {
                if !c.symbol.isEmpty { Image(systemName: c.symbol).font(.system(size: c.size, weight: c.weight)) }
                Text(c.title).font(.system(size: c.titleSize, weight: .bold)).lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(c.fg?.color ?? Color.primary)
            .padding(.horizontal, 6)
        } else if !c.symbol.isEmpty {
            Image(systemName: c.symbol)
                .font(.system(size: c.size, weight: c.weight))
                .foregroundStyle(c.fg?.color ?? Color.primary)
                .offset(y: c.dy)
        }
    }
}

@available(iOS 26.0, *)
struct GlassButtonView: View {
    let item: GlassItem
    let tap: @MainActor (String) -> Void
    var body: some View {
        let c = item.control
        let fade: Animation? = item.visible ? Animation.easeOut(duration: 0.18) : (c.fade > 0 ? Animation.easeOut(duration: c.fade) : nil)
        Button { tap(c.id) } label: {
            GlassFace(item: item)
                .frame(width: c.frame.width, height: c.frame.height)
                .contentShape(c.shapeValue)
        }
        .buttonStyle(GlassPressStyle())
        .glassEffect(c.glass, in: c.shapeValue)
        .overlay(alignment: (c.badge?.leading ?? false) ? .bottomLeading : .bottomTrailing) {
            if let b = c.badge { GlassBadgeView(badge: b).offset(x: b.leading ? -4 : 4, y: 4) }
        }
        .opacity(item.visible ? 1 : 0)
        .animation(fade, value: item.visible)
        .allowsHitTesting(item.visible)
        .position(x: c.frame.midX, y: c.frame.midY)   // after the animation: a new place is taken at once, never slid to
        .accessibilityHidden(true)
    }
}

@available(iOS 26.0, *)
struct GlassOverlay: View {
    let items: [GlassItem]
    let tap: @MainActor (String) -> Void
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            ForEach(items) { item in GlassButtonView(item: item, tap: tap) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }
}

/// The overlay's own view: it takes a touch only inside a shown glass button (and only a real finger's touch; accessibility
/// hit tests, which come without a touch event, always fall through to the page), so the game under it plays as before.
@available(iOS 26.0, *)
final class GlassPassView: UIView {
    var hitFrames: [CGRect] = []
    var onResize: (@MainActor () -> Void)?
    private var lastSize = CGSize.zero

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard let event, event.type == .touches, hitFrames.contains(where: { $0.insetBy(dx: -2, dy: -2).contains(point) }) else { return nil }
        let hit = super.hitTest(point, with: event)
        return hit === self ? nil : hit
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard bounds.size != lastSize else { return }
        let first = lastSize == .zero
        lastSize = bounds.size
        if !first { onResize?() }   // the window turned or resized: the page sends the new places
    }
}

/// Owns the overlay: takes the page's lists, draws them, and hands taps back.
@available(iOS 26.0, *)
@MainActor
final class GlassChrome {
    private let pass: GlassPassView
    private let host: UIHostingController<GlassOverlay>
    private weak var webView: WKWebView?
    private var tap: @MainActor (String) -> Void = { _ in }
    private var controls: [GlassControl] = []
    private var present: Set<String> = []          // drawn right now (shown, or still fading out)
    private var images: [String: UIImage] = [:]
    private var imageRevs: [String: Int] = [:]
    private var removal: [String: Int] = [:]

    init(webView: WKWebView, bridge: NativeBridge) {
        self.webView = webView
        pass = GlassPassView(frame: webView.bounds)
        host = UIHostingController(rootView: GlassOverlay(items: [], tap: { _ in }))
        tap = { [weak bridge] id in bridge?.glassTapped(id) }
        pass.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        pass.backgroundColor = .clear
        pass.isOpaque = false
        pass.accessibilityElementsHidden = true
        host.safeAreaRegions = []
        host.view.backgroundColor = .clear
        host.view.isOpaque = false
        host.view.frame = pass.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.view.accessibilityElementsHidden = true
        pass.addSubview(host.view)
        webView.addSubview(pass)
        pass.onResize = { [weak self] in self?.reset(tellPage: true) }
        render()
    }

    /// The page's whole list. Buttons missing from it are gone; "img" comes only when the picture changed ("" removes it).
    func apply(_ list: [[String: Any]]) {
        var next: [GlassControl] = []
        var pictures = false
        // the page's CSS px are this view's points; only a page scrolled by the keyboard shifts them
        let offset = webView?.scrollView.contentOffset ?? .zero
        for d in list {
            guard var c = GlassControl.parse(d), !next.contains(where: { $0.id == c.id }) else { continue }
            if let s = d["img"] as? String {
                images[c.id] = s.isEmpty ? nil : GlassChrome.picture(s)
                imageRevs[c.id, default: 0] += 1
                pictures = true
            }
            c.imageRev = imageRevs[c.id] ?? 0
            c.frame = c.frame.offsetBy(dx: -offset.x, dy: -offset.y)
            next.append(c)
        }
        guard next != controls || pictures else { return }
        let ids = Set(next.map { $0.id })
        present = present.intersection(ids)
        var arriving: Set<String> = []
        for c in next {
            if c.shown {
                removal[c.id] = nil
                if !present.contains(c.id) { arriving.insert(c.id); present.insert(c.id) }
            } else if present.contains(c.id), controls.first(where: { $0.id == c.id })?.shown ?? false {
                scheduleRemoval(c.id, after: c.fade)
            }
        }
        controls = next
        pass.hitFrames = next.filter { $0.shown }.map { $0.frame }
        if arriving.isEmpty { render(); return }
        // a button that wasn't drawn starts transparent and fades in on the next frame
        render(holding: arriving)
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: 16_000_000)
            self?.render()
        }
    }

    /// Hides every button at once. With tellPage the page shows its own buttons again and sends a fresh list.
    func reset(tellPage: Bool) {
        controls = []
        present = []
        removal = [:]
        if !tellPage { images = [:]; imageRevs = [:] }
        pass.hitFrames = []
        render()
        if tellPage, let web = webView { web.evaluateJavaScript("window.__glassReset && window.__glassReset()", completionHandler: nil) }
    }

    private func scheduleRemoval(_ id: String, after fade: Double) {
        let token = (removal[id] ?? 0) + 1
        removal[id] = token
        let wait = UInt64((max(0, fade) + 0.1) * 1_000_000_000)
        Task { @MainActor [weak self] in
            try? await Task.sleep(nanoseconds: wait)
            guard let self, self.removal[id] == token else { return }
            self.removal[id] = nil
            if !(self.controls.first(where: { $0.id == id })?.shown ?? false) { self.present.remove(id); self.render() }
        }
    }

    private func render(holding held: Set<String> = []) {
        let items = controls.filter { present.contains($0.id) }.map {
            GlassItem(control: $0, visible: $0.shown && !held.contains($0.id), image: images[$0.id])
        }
        host.rootView = GlassOverlay(items: items, tap: tap)
    }

    /// a data: URL picture (the profile photo), decoded here; anything else is ignored
    static func picture(_ dataURL: String) -> UIImage? {
        guard dataURL.hasPrefix("data:image/"), let comma = dataURL.firstIndex(of: ",") else { return nil }
        guard let data = Data(base64Encoded: String(dataURL[dataURL.index(after: comma)...]), options: .ignoreUnknownCharacters) else { return nil }
        return UIImage(data: data)
    }
}
#endif

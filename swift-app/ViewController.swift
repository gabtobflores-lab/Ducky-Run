// Mirror Drop for an Xcode project made with the Storyboard (UIKit) template.
// Replace everything in ViewController.swift with this file. Keep AppDelegate.swift and SceneDelegate.swift as they are.
// Add the game file index.html to the project (Copy items if needed + your app target).
// This screen shows the game full screen and provides the two native features the game asks for: saving and Game Center.

import UIKit
import WebKit
import GameKit

class ViewController: UIViewController {
    private let bridge = NativeBridge()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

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
        config.userContentController.addScriptMessageHandler(bridge, contentWorld: .page, name: "native")

        let web = WKWebView(frame: view.bounds, configuration: config)
        web.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        web.isOpaque = false
        web.backgroundColor = .black
        web.scrollView.backgroundColor = .black
        web.scrollView.isScrollEnabled = false
        web.scrollView.bounces = false
        web.scrollView.contentInsetAdjustmentBehavior = .never
        web.allowsLinkPreview = false
        view.addSubview(web)
        bridge.webView = web
        ProMotion.shared.start()

        if let url = Bundle.main.url(forResource: "index", withExtension: "html") {
            web.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            web.loadHTMLString("<body style='background:#000;color:#fff;font:20px -apple-system;padding:80px 24px'>Add the game file <b>index.html</b> to this app's resources.</body>", baseURL: nil)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        UIApplication.shared.isIdleTimerDisabled = true        // the screen stays on while playing
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
}

/// What the game learns about the Game Center player.
struct PlayerInfo: Sendable {
    var authenticated = false
    var alias = ""
    var displayName = ""
    var playerId = ""
    var underage = false
    var error: String?

    var dictionary: [String: Any] {
        var d: [String: Any] = ["authenticated": authenticated]
        if authenticated { d["alias"] = alias; d["displayName"] = displayName; d["playerId"] = playerId; d["underage"] = underage }
        if let error { d["error"] = error }
        return d
    }
}

/// Answers the game's calls. Everything runs on the main thread; Game Center work is awaited.
@MainActor
final class NativeBridge: NSObject, WKScriptMessageHandlerWithReply {
    weak var webView: WKWebView?
    private var waitingForSignIn: [CheckedContinuation<PlayerInfo, Never>] = []
    private var authHandlerSet = false

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) async -> (Any?, String?) {
        guard let body = message.body as? [String: Any],
              let plugin = body["plugin"] as? String,
              let method = body["method"] as? String else { return (nil, "bad call") }
        let opts = body["opts"] as? [String: Any] ?? [:]
        let store = UserDefaults.standard

        switch (plugin, method) {

        // Saving: a backup of the scores and profile in the app's own storage
        case ("Preferences", "get"):
            let key = "CapacitorStorage." + (opts["key"] as? String ?? "")
            if let value = store.string(forKey: key) { return (["value": value], nil) }
            return (["value": NSNull()], nil)
        case ("Preferences", "set"):
            if let key = opts["key"] as? String { store.set(opts["value"] as? String, forKey: "CapacitorStorage." + key) }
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

        // The exact safe area (the Dynamic Island and the home indicator), so the score never sits under the island
        case ("App", "safeArea"):
            let w = webView?.window
            let ins = w?.safeAreaInsets ?? webView?.safeAreaInsets ?? .zero
            return (["top": Double(ins.top), "bottom": Double(ins.bottom)], nil)

        // Haptics: the Taptic Engine, at the same moments as the game's sounds
        case ("Haptics", "feedback"):
            feedback(opts["kind"] as? String ?? "light")
            return ([String: Any](), nil)

        default:
            return (nil, "\(plugin).\(method) is not available")
        }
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

    private func currentPlayer(error: String? = nil) -> PlayerInfo {
        let p = GKLocalPlayer.local
        guard p.isAuthenticated else { return PlayerInfo(error: error) }
        return PlayerInfo(authenticated: true, alias: p.alias, displayName: p.displayName, playerId: p.gamePlayerID, underage: p.isUnderage, error: error)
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
        let waiting = waitingForSignIn
        waitingForSignIn.removeAll()
        waiting.forEach { $0.resume(returning: info) }
    }

    private func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.flatMap { $0.windows }
        var vc = (windows.first { $0.isKeyWindow } ?? windows.first)?.rootViewController
        while let presented = vc?.presentedViewController { vc = presented }
        return vc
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

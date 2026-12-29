// What is left of the game after the phone has stopped the process that draws for it (iOS does that to apps in the background when memory is short)?
// Runs the game in the web view the app uses, stops that process on purpose while an event is on, and lets the page say what it still has.
// swift tools/gone/gone.swift mirror.html tools/gone/gone.js out
import Cocoa
import WebKit

let args = CommandLine.arguments, page = URL(fileURLWithPath: args[1]).standardizedFileURL.absoluteURL, out = args[3], test = try! String(contentsOfFile: args[2], encoding: .utf8)
// every canvas the game makes is remembered, so that each can be looked at afterwards; how long ago the page last heard that something was lost
let pre = """
window.__C = []; { const f = document.createElement; document.createElement = function (n, ...a) { const e = f.call(this, n, ...a); if (/^canvas$/i.test(n)) __C.push([e, (new Error().stack || '').split('\\n').slice(1, 4).map(x => x.replace(/@.*/, '')).join('<')]); return e; }; }
window.__H = []; for (const n of ['contextlost', 'contextrestored', 'webglcontextlost', 'webglcontextrestored']) { const f = HTMLCanvasElement.prototype.getContext; HTMLCanvasElement.prototype.getContext = function (...a) { const c = f.apply(this, a); if (c && !this['__' + n]) { this['__' + n] = 1; this.addEventListener(n, () => __H.push(n)); } return c; }; }
"""
func say(_ s: String) { print(s); fflush(stdout) }
final class Runner: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKScriptMessageHandler {
  var window: NSWindow!, view: WKWebView!
  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) {
    let s = "\(m.body)"
    if s == "STOP" { let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/pkill"); p.arguments = ["-9", "-f", "com.apple.WebKit.GPU"]; try? p.run(); p.waitUntilExit(); say("the drawing process was stopped (\(p.terminationStatus == 0 ? "it was there" : "none found"))") }
    else if s.hasPrefix("SHOT ") { let n = String(s.dropFirst(5)); view.takeSnapshot(with: nil) { i, e in if let t = i?.tiffRepresentation, let b = NSBitmapImageRep(data: t), let d = b.representation(using: .png, properties: [:]) { try? d.write(to: URL(fileURLWithPath: "\(out)/\(n).png")) } else { say("no picture: \(String(describing: e))") } } }
    else { say(s) }
  }
  func applicationDidFinishLaunching(_ n: Notification) {
    try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
    window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 844), styleMask: [.borderless], backing: .buffered, defer: false); window.orderFrontRegardless()
    let c = WKWebViewConfiguration(); c.userContentController.add(self, name: "say"); c.userContentController.addUserScript(WKUserScript(source: pre, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    view = WKWebView(frame: NSRect(x: 0, y: 0, width: 390, height: 844), configuration: c); view.navigationDelegate = self; window.contentView = view; view.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
  }
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) { v.callAsyncJavaScript(test, arguments: [:], in: nil, in: .page) { r in if case .failure(let e) = r { say("error \(e) \((e as NSError).userInfo)") }; DispatchQueue.main.asyncAfter(deadline: .now() + 2) { exit(0) } } }
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { say("the page itself was stopped"); exit(1) }
}
setvbuf(stdout, nil, _IOLBF, 0); DispatchQueue.global().asyncAfter(deadline: .now() + 240) { say("took too long"); exit(1) }
let awake = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical], reason: "testing"), app = NSApplication.shared, runner = Runner(); app.delegate = runner; app.setActivationPolicy(.regular); app.run()

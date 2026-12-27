// Runs the game in the same web view the iPhone app uses and prints what a frame of every event costs on this Mac's Apple graphics chip.
// swift tools/bench/speed.swift mirror.html tools/bench/speed.js [event,event]
import Cocoa
import WebKit

let args = CommandLine.arguments, page = URL(fileURLWithPath: args[1]).standardizedFileURL.absoluteURL, only = args.count > 3 ? args[3] : ""
let bench = "const ONLY = '\(only)';\n" + (try! String(contentsOfFile: args[2], encoding: .utf8))
// an iPhone's sharpness; the game's own clock stands still so only the measured frames are drawn; "old" puts back the noise as it was worked out before the table
let pre = """
Object.defineProperty(window, 'devicePixelRatio', { value: 3 });
{ const raf = window.requestAnimationFrame; window.requestAnimationFrame = f => window.__stop ? 0 : raf.call(window, f); }
if (location.hash === '#old') { const P = WebGLRenderingContext.prototype, s = P.shaderSource; P.shaderSource = function (o, x) { return s.call(this, o, x.replace('vec4 k=texture2D(nzT,(i+256.5)/512.);', 'vec4 k=vec4(hs(i),hs(i+vec2(1.,0.)),hs(i+vec2(0.,1.)),hs(i+vec2(1.,1.)));')); }; }
"""
func say(_ s: String) { print(s); fflush(stdout) }
// if the run gets stuck: where this program's own threads are, then the end. On a thread of its own, so nothing can hold it up
func watchdog(_ s: Double) { DispatchQueue.global(qos: .userInteractive).asyncAfter(deadline: .now() + s) {
  say("took too long; this is where it stands:"); let p = Process(); p.executableURL = URL(fileURLWithPath: "/usr/bin/sample"); p.arguments = ["\(getpid())", "1", "-file", "/tmp/stuck.txt"]; try? p.run(); p.waitUntilExit()
  say(((try? String(contentsOfFile: "/tmp/stuck.txt", encoding: .utf8)) ?? "").split(separator: "\n").prefix(70).joined(separator: "\n")); exit(1) } }
final class Runner: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKScriptMessageHandler {
  func userContentController(_ c: WKUserContentController, didReceive m: WKScriptMessage) { say("\(m.body)") } // each result as it comes
  var window: NSWindow!, view: WKWebView!, left = args.count > 4 ? [args[4]] : ["new", "old"] // (the two kinds of noise, or just one of them)
  func applicationDidFinishLaunching(_ n: Notification) {
    window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 844), styleMask: [.borderless], backing: .buffered, defer: false); window.orderFrontRegardless(); say("window up"); next()
  }
  func next() {
    guard !left.isEmpty else { exit(0) }
    let how = left.removeFirst(), c = WKWebViewConfiguration(); say("== noise: \(how)"); c.userContentController.add(self, name: "say"); c.userContentController.addUserScript(WKUserScript(source: pre, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    view = WKWebView(frame: NSRect(x: 0, y: 0, width: 390, height: 844), configuration: c); view.navigationDelegate = self; window.contentView = view; say("view up")
    let u = URL(string: page.absoluteString + "#" + how)!; say(u.isFileURL ? "loading" : "not a file address: \(u)"); view.loadFileURL(u, allowingReadAccessTo: page.deletingLastPathComponent())
  }
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) {
    say("page loaded")
    v.callAsyncJavaScript(bench, arguments: [:], in: nil, in: .page) { r in
      switch r { case .success: break; case .failure(let e): print("error", e, (e as NSError).userInfo) }
      fflush(stdout); self.next()
    }
  }
  func webView(_ v: WKWebView, didFail n: WKNavigation!, withError e: Error) { print("load failed", e); exit(1) }
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { print("the page was stopped"); exit(1) }
}
setvbuf(stdout, nil, _IOLBF, 0); watchdog(780); let awake = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .latencyCritical], reason: "measuring") // (never put to sleep for being in the background)
let app = NSApplication.shared, runner = Runner(); app.delegate = runner; app.setActivationPolicy(.regular); app.run()

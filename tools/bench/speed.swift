// Runs the game in the same web view the iPhone app uses and prints what a frame of every event costs on this Mac's Apple graphics chip.
// swift tools/bench/speed.swift mirror.html tools/bench/speed.js [event,event]
import Cocoa
import WebKit

let args = CommandLine.arguments, page = URL(fileURLWithPath: args[1]), only = args.count > 3 ? args[3] : ""
let bench = "const ONLY = '\(only)';\n" + (try! String(contentsOfFile: args[2], encoding: .utf8))
// an iPhone's sharpness; the game's own clock stands still so only the measured frames are drawn; "old" puts back the noise as it was worked out before the table
let pre = """
Object.defineProperty(window, 'devicePixelRatio', { value: 3 });
{ const raf = window.requestAnimationFrame; window.requestAnimationFrame = f => window.__stop ? 0 : raf.call(window, f); }
if (location.hash === '#old') { const P = WebGLRenderingContext.prototype, s = P.shaderSource; P.shaderSource = function (o, x) { return s.call(this, o, x.replace('vec4 k=texture2D(nzT,(i+256.5)/512.);', 'vec4 k=vec4(hs(i),hs(i+vec2(1.,0.)),hs(i+vec2(0.,1.)),hs(i+vec2(1.,1.)));')); }; }
"""
final class Runner: NSObject, NSApplicationDelegate, WKNavigationDelegate {
  var window: NSWindow!, view: WKWebView!, left = ["new", "old"]
  func applicationDidFinishLaunching(_ n: Notification) {
    window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 390, height: 844), styleMask: [.borderless], backing: .buffered, defer: false); window.orderFrontRegardless(); next()
    DispatchQueue.main.asyncAfter(deadline: .now() + 600) { print("took too long"); exit(1) }
  }
  func next() {
    guard !left.isEmpty else { exit(0) }
    let how = left.removeFirst(), c = WKWebViewConfiguration(); print("== noise: \(how)"); c.userContentController.addUserScript(WKUserScript(source: pre, injectionTime: .atDocumentStart, forMainFrameOnly: true))
    view = WKWebView(frame: NSRect(x: 0, y: 0, width: 390, height: 844), configuration: c); view.navigationDelegate = self; window.contentView = view
    var u = URLComponents(url: page, resolvingAgainstBaseURL: false)!; u.fragment = how; view.loadFileURL(u.url!, allowingReadAccessTo: page.deletingLastPathComponent())
  }
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) {
    v.callAsyncJavaScript(bench, arguments: [:], in: nil, in: .page) { r in
      switch r { case .success(let x): print(x as? String ?? "nothing came back"); case .failure(let e): print("error", e, (e as NSError).userInfo) }
      fflush(stdout); self.next()
    }
  }
  func webView(_ v: WKWebView, didFail n: WKNavigation!, withError e: Error) { print("load failed", e); exit(1) }
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { print("the page was stopped"); exit(1) }
}
setvbuf(stdout, nil, _IOLBF, 0)
let app = NSApplication.shared, runner = Runner(); app.delegate = runner; app.setActivationPolicy(.regular); app.run()

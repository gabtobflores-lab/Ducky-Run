// Pictures of the game as Apple's own web engine paints it: swiftc shots.swift -o shots && ./shots mirror.html script.js out.jpg [columns]
// The script runs in the page; `await shot(x, y, w, h)` takes that part of the 390 x 844 screen. All of them end up on one sheet, in order.
import Cocoa
import WebKit

let args = CommandLine.arguments, page = URL(fileURLWithPath: args[1]).standardizedFileURL.absoluteURL, script = try! String(contentsOfFile: args[2], encoding: .utf8), across = args.count > 4 ? Int(args[4])! : 6
var taken: [NSImage] = []
final class Camera: NSObject, NSApplicationDelegate, WKNavigationDelegate, WKScriptMessageHandlerWithReply {
  var window: NSWindow!, view: WKWebView!
  func applicationDidFinishLaunching(_ n: Notification) {
    let box = NSRect(x: 0, y: 0, width: 390, height: 844), c = WKWebViewConfiguration(); c.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "shot")
    window = NSWindow(contentRect: box, styleMask: [.borderless], backing: .buffered, defer: false); view = WKWebView(frame: box, configuration: c); view.navigationDelegate = self; window.contentView = view; window.orderFrontRegardless()
    view.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
  }
  func userContentController(_ u: WKUserContentController, didReceive m: WKScriptMessage, replyHandler: @escaping (Any?, String?) -> Void) {
    let r = (m.body as? [Double]) ?? [0, 0, 390, 844], s = WKSnapshotConfiguration(); s.rect = CGRect(x: r[0], y: r[1], width: r[2], height: r[3]); s.snapshotWidth = NSNumber(value: r[2] * 2)
    view.takeSnapshot(with: s) { i, e in if let i { taken.append(i) }; replyHandler(taken.count, e?.localizedDescription) }
  }
  func webView(_ v: WKWebView, didFinish n: WKNavigation!) {
    let ask = "const shot = (...r) => webkit.messageHandlers.shot.postMessage(r), wait = ms => new Promise(r => setTimeout(r, ms));\n"
    v.callAsyncJavaScript(ask + script, arguments: [:], in: nil, in: .page) { r in
      switch r { case .success(let x): print(x); case .failure(let e): print("error", e, (e as NSError).userInfo); exit(1) }
      self.sheet()
    }
  }
  func sheet() {
    guard let first = taken.first else { print("no pictures"); exit(1) }
    let w = first.size.width, h = first.size.height, rows = (taken.count + across - 1) / across, all = NSImage(size: NSSize(width: w * Double(across), height: h * Double(rows)))
    all.lockFocus(); NSColor.white.setFill(); NSRect(origin: .zero, size: all.size).fill()
    for (i, p) in taken.enumerated() { p.draw(in: NSRect(x: Double(i % across) * w, y: Double(rows - 1 - i / across) * h, width: w, height: h)) }
    all.unlockFocus()
    guard let t = all.tiffRepresentation, let d = NSBitmapImageRep(data: t)?.representation(using: .jpeg, properties: [.compressionFactor: 0.85]) else { print("could not save"); exit(1) }
    try! d.write(to: URL(fileURLWithPath: args[3])); print(taken.count, "pictures"); exit(0)
  }
  func webView(_ v: WKWebView, didFail n: WKNavigation!, withError e: Error) { print("load failed", e); exit(1) }
  func webViewWebContentProcessDidTerminate(_ v: WKWebView) { print("the page was stopped"); exit(1) }
}
setvbuf(stdout, nil, _IOLBF, 0); DispatchQueue.global().asyncAfter(deadline: .now() + 120) { print("took too long"); exit(1) }
let app = NSApplication.shared, camera = Camera(); app.delegate = camera; app.setActivationPolicy(.regular); app.run()

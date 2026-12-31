import AppKit
import SwiftUI
import WebKit

/// Holds the web view, answers what the page asks of the Mac, and sends the menus' choices to the page.
@MainActor
final class WebModel: NSObject, ObservableObject, WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler, WKScriptMessageHandlerWithReply {
    /// The page's own background (theme-color in web/index.html), until it says otherwise.
    static let ink = NSColor(srgbRed: 0.102, green: 0.094, blue: 0.086, alpha: 1)

    @Published var failed = false
    @Published var sky = WebModel.ink
    let web: WKWebView
    private let location = LocationFinder()
    private let reminders = Reminders()

    override init() {
        let config = WKWebViewConfiguration()
        web = WKWebView(frame: .zero, configuration: config)
        super.init()
        let content = web.configuration.userContentController
        content.add(self, name: "goldenHour")
        content.addScriptMessageHandler(self, contentWorld: .page, name: "goldenHourLocation")
        if let url = Bundle.main.url(forResource: "bridge", withExtension: "js"), let script = try? String(contentsOf: url, encoding: .utf8) {
            content.addUserScript(WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        }
        web.underPageBackgroundColor = Self.ink
        web.allowsLinkPreview = false
        web.allowsBackForwardNavigationGestures = true
        web.navigationDelegate = self
        web.uiDelegate = self
        web.load(URLRequest(url: Site.home))
        #if SELFTEST
        SelfTest.start(self)
        #endif
    }

    func reload() {
        failed = false
        web.load(URLRequest(url: Site.home))
    }

    /// Does what the page's own button for this action does (ACT in web/app.js).
    func act(_ action: String) {
        web.callAsyncJavaScript("return window.__goldenHourMac ? window.__goldenHourMac(action) : false", arguments: ["action": action], in: nil, in: .page)
    }

    private func openOutside(_ url: URL) {
        if Site.opensOutside(url) { NSWorkspace.shared.open(url) }
    }

    private func isOurs(_ message: WKScriptMessage) -> Bool {
        message.frameInfo.isMainFrame && message.frameInfo.securityOrigin.host == Site.host
    }

    // MARK: Navigation

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        guard let url = navigationAction.request.url else { decisionHandler(.cancel); return }
        if Site.isOurs(url) { decisionHandler(.allow); return }
        openOutside(url)
        decisionHandler(.cancel)
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = navigationAction.request.url { openOutside(url) }
        return nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        let code = (error as NSError).code
        // Cancelled, or a link handed to another app (WebKit's "frame load interrupted").
        if code == NSURLErrorCancelled || code == 102 { return }
        failed = true
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) { failed = false }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { reload() }

    // MARK: What the page asks for

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard isOurs(message), let body = message.body as? [String: Any] else { return }
        switch body["type"] as? String {
        case "calendar":
            if let event = CalendarFile(message: body), let file = try? Self.write(event) { NSWorkspace.shared.open(file) } else { NSSound.beep() }
        case "remind":
            reminders.set(body) { [weak self] id, ok in
                self?.web.callAsyncJavaScript("window.goldenHourApp && window.goldenHourApp.answer && window.goldenHourApp.answer(id, ok)",
                                              arguments: ["id": id, "ok": ok], in: nil, in: .page)
            }
        case "bar":
            if let c = (body["top"] as? String).flatMap(Site.colour) {
                sky = NSColor(srgbRed: c.red, green: c.green, blue: c.blue, alpha: 1)
                web.underPageBackgroundColor = sky
            }
        default:
            break
        }
    }

    static func write(_ event: CalendarFile) throws -> URL {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("Golden Hour.ics")
        try Data(event.text().utf8).write(to: file)
        return file
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler: @escaping (Any?, String?) -> Void) {
        guard isOurs(message), message.name == "goldenHourLocation" else { replyHandler(nil, "not allowed"); return }
        location.find { result in
            switch result {
            case .success(let place):
                replyHandler(["latitude": place.coordinate.latitude, "longitude": place.coordinate.longitude, "accuracy": place.horizontalAccuracy], nil)
            case .failure(let failure):
                replyHandler(["code": failure.code], nil)
            }
        }
    }

    // MARK: Dialogs

    private func ask(_ alert: NSAlert, _ answer: @escaping (NSApplication.ModalResponse) -> Void) {
        if let window = web.window { alert.beginSheetModal(for: window, completionHandler: answer) } else { answer(alert.runModal()) }
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        ask(alert) { _ in completionHandler() }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Cancel")
        ask(alert) { completionHandler($0 == .alertFirstButtonReturn) }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                 initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
        let alert = NSAlert(), field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.stringValue = defaultText ?? ""
        alert.messageText = prompt
        alert.accessoryView = field
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Cancel")
        ask(alert) { completionHandler($0 == .alertFirstButtonReturn ? field.stringValue : nil) }
    }
}

struct WebScreen: NSViewRepresentable {
    let model: WebModel

    func makeNSView(context: Context) -> WKWebView { model.web }
    func updateNSView(_ view: WKWebView, context: Context) {}
}

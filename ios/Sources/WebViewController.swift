import UIKit
import WebKit

/// Hosts the KirkyTV web app in a full-screen WKWebView and enforces the same
/// popup/redirect policy as the desktop and Android shells:
///  - every popup / new window is denied (createWebViewWith -> nil)
///  - cross-origin MAIN-frame navigations (ad redirect hijacks) are cancelled,
///    while iframes (the players) navigate freely.
/// The web app detects the "KirkyTViOS" UA tag and drops the iframe sandbox.
final class WebViewController: UIViewController, WKUIDelegate, WKNavigationDelegate {

    private var webView: WKWebView!
    private let appURL = URL(string: "https://kirkytv.vercel.app")!
    private var appOrigin: String { "\(appURL.scheme ?? "https")://\(appURL.host ?? "")" }

    override func loadView() {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.javaScriptCanOpenWindowsAutomatically = false
        // Appends to the default WebKit UA (rather than replacing it), so the web
        // app sees "... KirkyTViOS/1.0" and treats this as a native shell.
        config.applicationNameForUserAgent = "KirkyTViOS/1.0"

        webView = WKWebView(frame: .zero, configuration: config)
        webView.uiDelegate = self
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        webView.isOpaque = false
        webView.backgroundColor = .black
        view = webView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        webView.load(URLRequest(url: appURL))
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }

    // MARK: WKUIDelegate — deny every popup / new window.
    // Returning nil makes window.open() yield null without throwing, so embed
    // ad-gates still proceed to play.
    func webView(_ webView: WKWebView,
                 createWebViewWith configuration: WKWebViewConfiguration,
                 for navigationAction: WKNavigationAction,
                 windowFeatures: WKWindowFeatures) -> WKWebView? {
        return nil
    }

    // MARK: WKNavigationDelegate — block cross-origin top-frame hijacks.
    func webView(_ webView: WKWebView,
                 decidePolicyFor navigationAction: WKNavigationAction,
                 decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
        let isMainFrame = navigationAction.targetFrame?.isMainFrame ?? true
        let urlStr = navigationAction.request.url?.absoluteString ?? ""
        if isMainFrame, !urlStr.isEmpty, !urlStr.hasPrefix(appOrigin), !urlStr.hasPrefix("about:") {
            decisionHandler(.cancel)
            return
        }
        decisionHandler(.allow)
    }
}

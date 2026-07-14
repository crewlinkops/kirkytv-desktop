import UIKit

// KirkyTV iOS shell — a WKWebView wrapper (see WebViewController) that blocks
// popups and cross-origin top-frame hijacks natively, so the web app runs
// un-sandboxed and unlocks the sources that refuse to play sandboxed.
@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = WebViewController()
        window?.makeKeyAndVisible()
        return true
    }
}

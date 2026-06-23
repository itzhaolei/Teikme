import UIKit

@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        Theme.registerFonts()
        if ProcessInfo.processInfo.arguments.contains("--reset-login")
            || ProcessInfo.processInfo.arguments.contains("-clear-login") {
            AppState.shared.clearAccountData()
        }
        let window = UIWindow(frame: UIScreen.main.bounds)
        let rootController = AppState.shared.isLoggedIn
            ? UINavigationController(rootViewController: MainTabBarController())
            : UINavigationController(rootViewController: OnboardingViewController())
        window.rootViewController = rootController
        window.tintColor = Theme.orange
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

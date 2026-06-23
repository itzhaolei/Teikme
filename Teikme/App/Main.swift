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
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = AppState.shared.isLoggedIn
            ? MainTabBarController()
            : UINavigationController(rootViewController: OnboardingViewController())
        window.tintColor = Theme.orange
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

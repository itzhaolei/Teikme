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
        _ = AppDatabase.shared
        let window = UIWindow(frame: UIScreen.main.bounds)
        let rootController = AppState.shared.isLoggedIn
            ? createMainRootController()
            : createAuthRootController()
        window.rootViewController = rootController
        window.tintColor = Theme.orange
        window.makeKeyAndVisible()
        self.window = window
        return true
    }

    private func createAuthRootController() -> UIViewController {
        UINavigationController(rootViewController: OnboardingViewController())
    }

    private func createMainRootController() -> UIViewController {
        UINavigationController(rootViewController: MainTabBarController())
    }
}

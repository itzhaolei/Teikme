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
        CreditStore.shared.start()
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    static func makeRootController() -> UIViewController {
        AppState.shared.isLoggedIn
            ? createMainRootController()
            : createAuthRootController()
    }

    private static func createAuthRootController() -> UIViewController {
        UINavigationController(rootViewController: OnboardingViewController())
    }

    private static func createMainRootController() -> UIViewController {
        UINavigationController(rootViewController: MainTabBarController())
    }
}

@MainActor
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = AppDelegate.makeRootController()
        window.tintColor = Theme.orange
        window.makeKeyAndVisible()
        self.window = window
    }
}

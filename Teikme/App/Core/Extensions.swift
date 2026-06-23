import UIKit

extension UIViewController {
    @MainActor
    func presentInfo(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension UIApplication {
    @MainActor
    var topNavigationController: UINavigationController? {
        let root = connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController
        if let tab = root as? UITabBarController {
            return tab.selectedViewController as? UINavigationController
        }
        return root as? UINavigationController
    }
}

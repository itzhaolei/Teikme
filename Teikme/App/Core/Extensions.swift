import UIKit

extension UIViewController {
    @MainActor
    func presentInfo(title _: String, message: String) {
        let toastTag = 9_001
        view.viewWithTag(toastTag)?.removeFromSuperview()

        let toast = UIView()
        toast.tag = toastTag
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.88)
        toast.layer.cornerRadius = 12
        toast.alpha = 0

        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = .white
        messageLabel.font = Theme.bodyFont(14)
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center

        view.addSubview(toast)
        toast.addSubview(messageLabel)
        toast.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            messageLabel.leadingAnchor.constraint(equalTo: toast.leadingAnchor, constant: 22),
            messageLabel.trailingAnchor.constraint(equalTo: toast.trailingAnchor, constant: -22),
            messageLabel.topAnchor.constraint(equalTo: toast.topAnchor, constant: 18),
            messageLabel.bottomAnchor.constraint(equalTo: toast.bottomAnchor, constant: -18)
        ])

        UIView.animate(withDuration: 0.2) {
            toast.alpha = 1
        }
        UIView.animate(withDuration: 0.2, delay: 2.0) {
            toast.alpha = 0
        } completion: { _ in
            toast.removeFromSuperview()
        }
    }
}

extension UIApplication {
    @MainActor
    var topNavigationController: UINavigationController? {
        let root = connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController
        if let nav = root as? UINavigationController {
            return nav
        }
        if let tab = root as? UITabBarController {
            if let selected = tab.selectedViewController {
                return selected.navigationController
            }
            return nil
        }
        return (root?.presentedViewController as? UINavigationController) ?? root?.navigationController
    }
}

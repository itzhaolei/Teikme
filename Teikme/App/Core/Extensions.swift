import UIKit

extension UIViewController {
    @MainActor
    func presentInfo(title: String, message: String) {
        let toastTag = 9_001
        view.viewWithTag(toastTag)?.removeFromSuperview()

        let toast = UIView()
        toast.tag = toastTag
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.88)
        toast.layer.cornerRadius = 12
        toast.alpha = 0

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.textColor = .white
        titleLabel.font = Theme.bodyFont(15, weight: .bold)
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = UIColor.white.withAlphaComponent(0.86)
        messageLabel.font = Theme.bodyFont(13)
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center

        let content = UIStackView(arrangedSubviews: [titleLabel, messageLabel])
        content.axis = .vertical
        content.spacing = 8
        view.addSubview(toast)
        toast.addSubview(content)
        toast.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            content.leadingAnchor.constraint(equalTo: toast.leadingAnchor, constant: 22),
            content.trailingAnchor.constraint(equalTo: toast.trailingAnchor, constant: -22),
            content.topAnchor.constraint(equalTo: toast.topAnchor, constant: 18),
            content.bottomAnchor.constraint(equalTo: toast.bottomAnchor, constant: -18)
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
        if let tab = root as? UITabBarController {
            return tab.selectedViewController as? UINavigationController
        }
        return root as? UINavigationController
    }
}

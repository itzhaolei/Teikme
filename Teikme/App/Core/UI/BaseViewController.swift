import UIKit

class BaseViewController: UIViewController {
    private let backgroundView = GradientBackgroundView()
    private var customBackButton: UIButton?
    private weak var topNavigationBar: TopNavigationBar?
    private let legacyCustomBackButtonIdentifier = "legacyCustomBackButton"
    private let keyboardDismissDelegate = KeyboardDismissGestureDelegate()
    private lazy var keyboardDismissTapGesture: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(dismissActiveKeyboard))
        recognizer.cancelsTouchesInView = false
        recognizer.delegate = keyboardDismissDelegate
        return recognizer
    }()
    var customBackButtonTopOffset: CGFloat { 10 }
    var customBackButtonLeadingOffset: CGFloat { 18 }
    var showsCustomBackButton: Bool { false }
    var customBackButtonBackgroundColor: UIColor { UIColor.black.withAlphaComponent(0.28) }
    var customBackButtonImage: UIImage? { UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal) }
    var customBackButtonSize: CGFloat { 34 }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        view.backgroundColor = Theme.greenTop
        view.insertSubview(backgroundView, at: 0)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        configureNavigationBar()
        view.addGestureRecognizer(keyboardDismissTapGesture)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        configureBackButton()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let topNavigationBar {
            removeLegacyCustomBackButton()
            view.bringSubviewToFront(topNavigationBar)
        }
    }

    func configureNavigationBar() {
        guard let navigationBar = navigationController?.navigationBar else { return }
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor.white,
            .font: Theme.titleFont(18)
        ]
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = .white
        navigationBar.backIndicatorImage = nil
        navigationBar.backIndicatorTransitionMaskImage = nil
    }

    private func configureBackButton() {
        guard showsCustomBackButton, topNavigationBar == nil else {
            removeLegacyCustomBackButton()
            return
        }
        let isSecondaryPage = (navigationController?.viewControllers.count ?? 0) > 1
        if isSecondaryPage {
            if customBackButton == nil {
                let button = UIButton(type: .system)
                button.setImage(customBackButtonImage, for: .normal)
                button.tintColor = .white
                button.backgroundColor = customBackButtonBackgroundColor
                button.layer.cornerRadius = customBackButtonSize / 2
                button.accessibilityIdentifier = legacyCustomBackButtonIdentifier
                button.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
                view.addSubview(button)
                button.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: customBackButtonLeadingOffset),
                    button.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: customBackButtonTopOffset),
                    button.widthAnchor.constraint(equalToConstant: customBackButtonSize),
                    button.heightAnchor.constraint(equalToConstant: customBackButtonSize)
                ])
                customBackButton = button
            }
            view.bringSubviewToFront(customBackButton!)
        } else {
            removeLegacyCustomBackButton()
        }
    }

    private func removeLegacyCustomBackButton() {
        customBackButton?.removeFromSuperview()
        customBackButton = nil
        view.subviews
            .compactMap { $0 as? UIButton }
            .filter { $0.accessibilityIdentifier == legacyCustomBackButtonIdentifier }
            .forEach { $0.removeFromSuperview() }
    }

    @objc private func backTapped() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
    }

    @objc private func dismissActiveKeyboard() {
        view.endEditing(true)
    }

    @discardableResult
    func addLogo(atTop top: CGFloat = 58) -> LogoFlagView {
        let logo = LogoFlagView()
        view.addSubview(logo)
        logo.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            logo.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            logo.topAnchor.constraint(equalTo: view.topAnchor, constant: top),
            logo.widthAnchor.constraint(equalToConstant: 40),
            logo.heightAnchor.constraint(equalToConstant: 32)
        ])
        return logo
    }

    func titleLabel(_ text: String, size: CGFloat = 24, lines: Int = 0) -> UILabel {
        let label = UILabel()
        label.attributedText = Theme.attributedTitle(text, size: size)
        label.numberOfLines = lines
        return label
    }

    func bodyLabel(_ text: String, size: CGFloat = 14, color: UIColor = .white, lines: Int = 0) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = Theme.bodyFont(size)
        label.numberOfLines = lines
        return label
    }

    @discardableResult
    func addTopNavigationBar(
        title: String? = nil,
        leftImage: UIImage? = nil,
        rightImage: UIImage? = nil,
        onLeftTap: (() -> Void)? = nil,
        onRightTap: (() -> Void)? = nil
    ) -> TopNavigationBar {
        let bar = TopNavigationBar(
            title: title,
            leftImage: leftImage,
            rightImage: rightImage,
            onLeftTap: onLeftTap,
            onRightTap: onRightTap
        )
        view.addSubview(bar)
        topNavigationBar = bar
        removeLegacyCustomBackButton()
        bar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bar.topAnchor.constraint(equalTo: view.topAnchor),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 44)
        ])
        return bar
    }

    func resetRoot(to controller: UIViewController) {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first else { return }
        UIView.transition(with: window, duration: 0.28, options: .transitionCrossDissolve) {
            window.rootViewController = controller
        }
    }
}

private final class KeyboardDismissGestureDelegate: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl || currentView is UITextField || currentView is UITextView {
                return false
            }
            touchedView = currentView.superview
        }
        return true
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }
}

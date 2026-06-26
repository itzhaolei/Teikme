import UIKit

final class LoginViewController: BaseViewController, UIGestureRecognizerDelegate {
    override var showsCustomBackButton: Bool { true }
    override var customBackButtonBackgroundColor: UIColor { .clear }

    private let agreementButton = UIButton(type: .system)
    private var hasAgreed = false
    private lazy var emailInput = inputField("Enter email address")
    private lazy var passwordInput = inputField("Enter password")
    private let visitorButton = UIButton(type: .system)

    override func viewDidLoad() {
        edgesForExtendedLayout = .all
        extendedLayoutIncludesOpaqueBars = true
        super.viewDidLoad()

        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)

        let title = titleLabel("Welcome to Teikme", size: 23)
        let email = label("Email")
        let password = label("Password")
        passwordInput.isSecureTextEntry = true

        let form = UIStackView(arrangedSubviews: [title, email, emailInput, password, passwordInput])
        form.axis = .vertical
        form.spacing = 15
        view.addSubview(form)
        form.translatesAutoresizingMaskIntoConstraints = false

        visitorButton.setTitle("Guest Mode", for: .normal)
        visitorButton.setTitleColor(.white, for: .normal)
        visitorButton.titleLabel?.font = Theme.titleFont(13)
        visitorButton.contentHorizontalAlignment = .right
        visitorButton.addTarget(self, action: #selector(visitorTapped), for: .touchUpInside)
        view.addSubview(visitorButton)
        visitorButton.translatesAutoresizingMaskIntoConstraints = false

        agreementButton.setImage(UIImage(systemName: "circle"), for: .normal)
        agreementButton.tintColor = .white
        agreementButton.addTarget(self, action: #selector(toggleAgreement), for: .touchUpInside)

        let agreement = bodyLabel("By continuing you agree to our Terms of Service and\nPrivacy Policy", size: 12, color: .white, lines: 2)
        agreement.isUserInteractionEnabled = true
        agreement.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(toggleAgreement)))
        let agreementRow = UIStackView(arrangedSubviews: [agreementButton, agreement])
        agreementRow.alignment = .top
        agreementRow.spacing = 6
        view.addSubview(agreementRow)
        agreementRow.translatesAutoresizingMaskIntoConstraints = false

        let login = SlantButton(title: "LOGIN")
        login.slant = 0
        login.showsInnerLine = true
        login.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        view.addSubview(login)
        login.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            form.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            form.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            form.topAnchor.constraint(equalTo: view.topAnchor, constant: 140),
            emailInput.heightAnchor.constraint(equalToConstant: 50),
            passwordInput.heightAnchor.constraint(equalToConstant: 50),
            visitorButton.trailingAnchor.constraint(equalTo: form.trailingAnchor),
            visitorButton.topAnchor.constraint(equalTo: passwordInput.bottomAnchor, constant: 8),
            visitorButton.heightAnchor.constraint(equalToConstant: 28),
            visitorButton.widthAnchor.constraint(greaterThanOrEqualToConstant: 88),
            agreementButton.widthAnchor.constraint(equalToConstant: 16),
            agreementButton.heightAnchor.constraint(equalToConstant: 16),
            agreementRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 27),
            agreementRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -27),
            agreementRow.bottomAnchor.constraint(equalTo: login.topAnchor, constant: -30),
            login.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            login.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            login.heightAnchor.constraint(equalToConstant: 50),
            login.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
    }

    private func label(_ text: String) -> UILabel {
        let label = titleLabel(text, size: 15)
        return label
    }

    private func inputField(_ placeholder: String) -> UITextField {
        let field = UITextField()
        field.borderStyle = .none
        field.autocorrectionType = .no
        field.spellCheckingType = .no
        field.smartQuotesType = .no
        field.smartDashesType = .no
        field.smartInsertDeleteType = .no
        field.textColor = .white
        field.font = Theme.bodyFont(13)
        field.backgroundColor = UIColor.white.withAlphaComponent(0.22)
        field.layer.cornerRadius = 4
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        field.leftViewMode = .always
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.42)]
        )
        return field
    }

    @objc private func toggleAgreement() {
        guard hasAgreed else {
            present(EULAConsentViewController { [weak self] in
                self?.setAgreement(true)
            }, animated: false)
            return
        }
        setAgreement(false)
    }

    private func setAgreement(_ agreed: Bool) {
        hasAgreed = agreed
        agreementButton.setImage(UIImage(systemName: agreed ? "record.circle" : "circle"), for: .normal)
        agreementButton.tintColor = agreed ? Theme.orange : .white
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        var touchedView: UIView? = touch.view
        while let currentView = touchedView {
            if currentView is UIControl || currentView is UITextField {
                return false
            }
            touchedView = currentView.superview
        }
        return true
    }

    @objc private func loginTapped() {
        let email = emailInput.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let password = passwordInput.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if email.isEmpty {
            presentInfo(title: "Missing Email", copy: "Please enter your email address.")
            return
        }
        if password.isEmpty {
            presentInfo(title: "Missing Password", copy: "Please enter your password.")
            return
        }
        guard hasAgreed else {
            presentInfo(title: "Agreement Required", copy: "Please agree to the Terms of Service and Privacy Policy before login.")
            return
        }
        enterMainFlow {
            AppState.shared.activateEmailSession(address: email, secret: password)
        }
    }

    @objc private func visitorTapped() {
        guard hasAgreed else {
            presentInfo(title: "Agreement Required", copy: "Please agree to the Terms of Service and Privacy Policy before login.")
            return
        }
        enterMainFlow {
            AppState.shared.activateVisitorSession()
            return true
        }
    }

    private func enterMainFlow(activation: @escaping () -> Bool) {
        view.endEditing(true)
        runAfterCenterLoading { [weak self] in
            guard activation() else {
                self?.presentInfo(title: "", copy: "Invalid email or password.")
                return
            }
            self?.resetRoot(to: UINavigationController(rootViewController: MainTabBarController()))
        }
    }
}

private final class EULAConsentViewController: UIViewController {
    private let onAgree: () -> Void

    init(onAgree: @escaping () -> Void) {
        self.onAgree = onAgree
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemChromeMaterialDark))
        blur.alpha = 0.8
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(cancelTapped)))
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false

        let sheet = GradientBackgroundView()
        sheet.layer.cornerRadius = 4
        sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheet.clipsToBounds = true
        view.addSubview(sheet)
        sheet.translatesAutoresizingMaskIntoConstraints = false

        let grabber = UIView()
        grabber.backgroundColor = UIColor.white.withAlphaComponent(0.35)
        grabber.layer.cornerRadius = 2
        grabber.isUserInteractionEnabled = false

        let topDismissArea = UIButton(type: .custom)
        topDismissArea.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        let title = UILabel()
        title.attributedText = Theme.attributedTitle("EULA", size: 20)
        title.textAlignment = .center

        let scrollView = UIScrollView()
        scrollView.alwaysBounceVertical = true

        let noticeCopy = UILabel()
        noticeCopy.text = """
        Welcome to Teikme! To make a better place, the following content is not allowed in the app in particular.

        1. Any content about child harm, pornography related detrimental to children.

        2. Fake and harmful messages about recent or current events.

        3. Any violence, bullying content, publicly promotes pornography and other content.

        If we find any content including and not limited to the above violations, your content will be deleted and account will be banned.

        By clicking the above button, you agree to the Terms of Use and Privacy Policy.
        """
        noticeCopy.textColor = .white
        noticeCopy.font = Theme.bodyFont(13)
        noticeCopy.numberOfLines = 0
        noticeCopy.textAlignment = .center

        let close = UIButton(type: .system)
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.tintColor = .white
        close.backgroundColor = .black
        close.layer.cornerRadius = 4
        close.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)

        let agree = UIButton(type: .system)
        agree.setTitle("I agree", for: .normal)
        agree.setTitleColor(.black, for: .normal)
        agree.titleLabel?.font = Theme.titleFont(13)
        agree.backgroundColor = .white
        agree.layer.cornerRadius = 3
        agree.addTarget(self, action: #selector(agreeTapped), for: .touchUpInside)

        let actionRow = UIStackView(arrangedSubviews: [close, agree])
        actionRow.axis = .horizontal
        actionRow.alignment = .center
        actionRow.spacing = 16

        [topDismissArea, grabber, title, scrollView, actionRow].forEach {
            sheet.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        scrollView.addSubview(noticeCopy)
        noticeCopy.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sheet.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sheet.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.heightAnchor.constraint(equalToConstant: 482),
            topDismissArea.leadingAnchor.constraint(equalTo: sheet.leadingAnchor),
            topDismissArea.trailingAnchor.constraint(equalTo: sheet.trailingAnchor),
            topDismissArea.topAnchor.constraint(equalTo: sheet.topAnchor),
            topDismissArea.heightAnchor.constraint(equalToConstant: 30),
            grabber.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            grabber.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 8),
            grabber.widthAnchor.constraint(equalToConstant: 48),
            grabber.heightAnchor.constraint(equalToConstant: 4),
            title.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            title.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 27),
            scrollView.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 28),
            scrollView.trailingAnchor.constraint(equalTo: sheet.trailingAnchor, constant: -28),
            scrollView.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 18),
            scrollView.bottomAnchor.constraint(equalTo: close.topAnchor, constant: -18),
            noticeCopy.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            noticeCopy.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            noticeCopy.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            noticeCopy.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            noticeCopy.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            actionRow.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            actionRow.bottomAnchor.constraint(equalTo: sheet.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            close.widthAnchor.constraint(equalToConstant: 40),
            close.heightAnchor.constraint(equalToConstant: 40),
            agree.widthAnchor.constraint(equalToConstant: 90),
            agree.heightAnchor.constraint(equalToConstant: 40)
        ])
    }

    @objc private func cancelTapped() {
        dismiss(animated: false)
    }

    @objc private func agreeTapped() {
        dismiss(animated: false, completion: onAgree)
    }
}

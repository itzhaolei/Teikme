import UIKit

final class SettingsViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Setting", size: 18)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        ["User Agreement", "Privacy Agreement", "Blocklist"].forEach { text in
            let button = UIButton(type: .system)
            button.backgroundColor = .black
            button.layer.cornerRadius = 4
            button.setTitle("  \(text)", for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = Theme.bodyFont(16)
            button.contentHorizontalAlignment = .left
            if text == "Blocklist" {
                button.addTarget(self, action: #selector(blocklist), for: .touchUpInside)
            } else if text == "User Agreement" {
                button.addTarget(self, action: #selector(userAgreement), for: .touchUpInside)
            } else {
                button.addTarget(self, action: #selector(privacyAgreement), for: .touchUpInside)
            }
            stack.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 58).isActive = true
        }
        let logoutButton = SlantButton(title: "Log Out")
        logoutButton.addTarget(self, action: #selector(logout), for: .touchUpInside)
        let deleteButton = SlantButton(title: "Delete Account")
        deleteButton.addTarget(self, action: #selector(deleteAccount), for: .touchUpInside)
        let resetButton = UIButton(type: .system)
        resetButton.setTitle("Reset Login (Debug)", for: .normal)
        resetButton.setTitleColor(.white.withAlphaComponent(0.6), for: .normal)
        resetButton.titleLabel?.font = Theme.bodyFont(12)
        resetButton.addTarget(self, action: #selector(resetLogin), for: .touchUpInside)
        [title, stack, logoutButton, deleteButton, resetButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 126),
            logoutButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            logoutButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            logoutButton.heightAnchor.constraint(equalToConstant: 50),
            logoutButton.bottomAnchor.constraint(equalTo: deleteButton.topAnchor, constant: -14),
            deleteButton.leadingAnchor.constraint(equalTo: logoutButton.leadingAnchor),
            deleteButton.trailingAnchor.constraint(equalTo: logoutButton.trailingAnchor),
            deleteButton.heightAnchor.constraint(equalToConstant: 50),
            deleteButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -66),
            resetButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            resetButton.topAnchor.constraint(equalTo: deleteButton.bottomAnchor, constant: 8)
        ])
    }

    @objc private func blocklist() {
        UIApplication.shared.topNavigationController?.pushViewController(BlocklistViewController(), animated: true)
    }

    @objc private func userAgreement() {
        UIApplication.shared.topNavigationController?.pushViewController(AgreementViewController(kind: "User Agreement"), animated: true)
    }

    @objc private func privacyAgreement() {
        UIApplication.shared.topNavigationController?.pushViewController(AgreementViewController(kind: "Privacy Agreement"), animated: true)
    }

    @objc private func logout() {
        present(ConfirmSheetViewController(
            title: "Log Out",
            message: "Are you sure you want to log out?",
            confirmTitle: "Log Out",
            onConfirm: { [weak self] in
                AppState.shared.clearAccountData()
                guard let window = UIApplication.shared.connectedScenes
                    .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
                    .first,
                    let nav = window.rootViewController as? UINavigationController else { return }
                nav.setViewControllers([OnboardingViewController()], animated: true)
            }
        ), animated: false)
    }

    @objc private func deleteAccount() {
        present(ConfirmSheetViewController(
            title: "Delete Account",
            message: "Deleting will clear local profile data on this device.",
            confirmTitle: "Confirm",
            onConfirm: { [weak self] in
                AppState.shared.clearAccountData()
                AppState.shared.walletBalance = 7890
                AppState.shared.blockedUsers = []
                guard let window = UIApplication.shared.connectedScenes
                    .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
                    .first,
                    let nav = window.rootViewController as? UINavigationController else { return }
                nav.setViewControllers([OnboardingViewController()], animated: true)
            }
        ), animated: false)
    }

    @objc private func resetLogin() {
        AppState.shared.clearAccountData()
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first,
            let nav = window.rootViewController as? UINavigationController else { return }
        nav.setViewControllers([OnboardingViewController()], animated: true)
    }
}

final class AgreementViewController: BaseViewController {
    private let kind: String

    init(kind: String) {
        self.kind = kind
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel(kind, size: 20)
        let body = bodyLabel("""
        Welcome to Teikme.

        This local prototype stores login state, wallet balance, posts, messages and moderation records on this device only. No backend, payment platform, AI provider, IM provider or RTC provider is connected in this build.

        Please use the app responsibly and respect other riders.
        """, size: 15, color: .white, lines: 0)
        body.backgroundColor = UIColor.black.withAlphaComponent(0.82)
        body.layer.cornerRadius = 4
        body.clipsToBounds = true
        [title, body].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            body.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            body.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 34),
            body.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30)
        ])
    }
}

final class BlocklistViewController: BasicListViewController {
    init() {
        super.init(title: "Blocklist", rows: AppState.shared.blockedUsers.isEmpty ? ["No blocked users"] : AppState.shared.blockedUsers)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
final class ConfirmSheetViewController: UIViewController {
    private let sheetTitle: String
    private let message: String
    private let confirmTitle: String
    private let onConfirm: () -> Void

    init(title: String, message: String, confirmTitle: String, onConfirm: @escaping () -> Void) {
        sheetTitle = title
        self.message = message
        self.confirmTitle = confirmTitle
        self.onConfirm = onConfirm
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.45)
        let card = UIView()
        card.backgroundColor = Theme.greenTop
        card.layer.cornerRadius = 14
        let title = UILabel()
        title.attributedText = Theme.attributedTitle(sheetTitle, size: 20)
        title.textAlignment = .center
        let body = UILabel()
        body.text = message
        body.textColor = .white
        body.font = Theme.bodyFont(14)
        body.numberOfLines = 0
        body.textAlignment = .center
        let cancel = SlantButton(title: "Cancel")
        cancel.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        let confirm = SlantButton(title: confirmTitle)
        confirm.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)
        [card].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [title, body, cancel, confirm].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.heightAnchor.constraint(equalToConstant: 210),
            title.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            body.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            body.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
            body.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 18),
            cancel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 24),
            cancel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),
            cancel.widthAnchor.constraint(equalToConstant: 120),
            cancel.heightAnchor.constraint(equalToConstant: 44),
            confirm.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -24),
            confirm.bottomAnchor.constraint(equalTo: cancel.bottomAnchor),
            confirm.widthAnchor.constraint(equalToConstant: 120),
            confirm.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @objc private func cancelTapped() {
        dismiss(animated: false)
    }

    @objc private func confirmTapped() {
        dismiss(animated: false, completion: onConfirm)
    }
}

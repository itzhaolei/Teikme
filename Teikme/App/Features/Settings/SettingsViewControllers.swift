import UIKit
import WebKit

final class SettingsViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "Setting",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        ["User Agreement", "Privacy Agreement", "Blocklist"].forEach { text in
            let button = UIButton(type: .system)
            button.backgroundColor = .black
            button.layer.cornerRadius = 4
            button.setTitle("  \(text)", for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = Theme.titleFont(16)
            button.contentHorizontalAlignment = .left
            if text == "Blocklist" {
                button.addTarget(self, action: #selector(restrictedRoster), for: .touchUpInside)
            } else if text == "User Agreement" {
                button.addTarget(self, action: #selector(userAgreement), for: .touchUpInside)
            } else {
                button.addTarget(self, action: #selector(privacyAgreement), for: .touchUpInside)
            }
            stack.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 58).isActive = true
        }
        let logoutButton = OutlineRectangleButton(title: "Log Out")
        logoutButton.addTarget(self, action: #selector(logout), for: .touchUpInside)
        let deleteButton = OutlineRectangleButton(title: "Delete Account")
        deleteButton.addTarget(self, action: #selector(deleteAccount), for: .touchUpInside)
        [stack, logoutButton, deleteButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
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
            deleteButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -38)
        ])
    }

    @objc private func restrictedRoster() {
        UIApplication.shared.topNavigationController?.pushViewController(RestrictedRosterViewController(), animated: true)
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
            copy: "Are you sure you want to log out?",
            confirmTitle: "Confirm",
            onConfirm: { [weak self] in
                AppState.shared.endSession()
                self?.resetRoot(to: UINavigationController(rootViewController: OnboardingViewController()))
            }
        ), animated: false)
    }

    @objc private func deleteAccount() {
        present(ConfirmSheetViewController(
            title: "Delete Account",
            copy: "Are you sure to delete?",
            detailMessage: "Deleting the account will clear\nthe account data.",
            confirmTitle: "Confirm",
            onConfirm: { [weak self] in
                AppState.shared.clearAccountData()
                self?.resetRoot(to: UINavigationController(rootViewController: OnboardingViewController()))
            }
        ), animated: false)
    }
}

final class AgreementViewController: BaseViewController, WKNavigationDelegate {
    private let kind: String
    private let webView = WKWebView(frame: .zero)
    private let loader = CenterLoadingView()
    override var showsCustomBackButton: Bool { false }

    init(kind: String) {
        self.kind = kind
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: kind,
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.showsVerticalScrollIndicator = false
        webView.scrollView.showsHorizontalScrollIndicator = false
        webView.scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 24, right: 0)
        webView.navigationDelegate = self
        webView.alpha = 0
        [webView, loader].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        loader.startAnimating()
        NSLayoutConstraint.activate([
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            webView.topAnchor.constraint(equalTo: view.topAnchor, constant: 110),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            loader.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loader.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            loader.widthAnchor.constraint(equalToConstant: 48),
            loader.heightAnchor.constraint(equalToConstant: 48)
        ])
        webView.loadHTMLString(agreementHTML(), baseURL: Bundle.main.resourceURL)
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        showLoadedContent()
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        showLoadedContent()
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        showLoadedContent()
    }

    private func showLoadedContent() {
        guard loader.superview != nil else { return }
        UIView.animate(withDuration: 0.18) {
            self.webView.alpha = 1
            self.loader.alpha = 0
        } completion: { _ in
            self.loader.stopAnimating()
            self.loader.removeFromSuperview()
        }
    }

    private func agreementHTML() -> String {
        let title = kind
        let body: String
        if kind == "Privacy Agreement" {
            body = """
            <p>Welcome to Teikme.</p>
            <p>This privacy agreement explains how this local prototype handles data on this device.</p>
            <p>Login state, wallet balance, posts, messages, blocked users and moderation records are stored locally for prototype use only.</p>
            <p>No backend, payment platform, AI provider, IM provider or RTC provider is connected in this build.</p>
            <p>Please use the app responsibly and respect other riders.</p>
            """
        } else {
            body = """
            <p>Welcome to Teikme.</p>
            <p>This user agreement describes the basic rules for using this local prototype.</p>
            <p>Please do not post child harm, pornography, harmful misinformation, violent, bullying, or other prohibited content.</p>
            <p>If content violates these rules, it may be deleted and the account may be banned.</p>
            <p>Please use the app responsibly and respect other riders.</p>
            """
        }
        return """
        <!doctype html>
        <html>
        <head>
            <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0">
            <style>
                html, body {
                    margin: 0;
                    padding: 0;
                    background: transparent;
                    color: rgba(255, 255, 255, 0.94);
                    font-family: -apple-system, BlinkMacSystemFont, "Helvetica Neue", Arial, sans-serif;
                    font-size: 15px;
                    line-height: 1.55;
                }
                h1 {
                    margin: 0 0 20px;
                    color: #FFFFFF;
                    font-size: 22px;
                    line-height: 1.2;
                }
                p {
                    margin: 0 0 16px;
                }
            </style>
        </head>
        <body>
            <h1>\(title)</h1>
            \(body)
        </body>
        </html>
        """
    }
}

final class RestrictedRosterViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }
    private let stack = UIStackView()

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "Blocklist",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        stack.axis = .vertical
        stack.spacing = 10
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 126)
        ])
        reloadRoster()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadRoster()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func reloadRoster() {
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let members = AppState.shared.restrictedMembers
        guard !members.isEmpty else {
            let emptyView = RestrictedRosterEmptyView()
            stack.addArrangedSubview(emptyView)
            emptyView.heightAnchor.constraint(equalToConstant: 220).isActive = true
            return
        }

        members.forEach { member in
            let cell = RestrictedRosterCell(name: member)
            cell.onRelease = { [weak self] name in
                AppState.shared.releaseRestriction(member: name)
                self?.reloadRoster()
            }
            stack.addArrangedSubview(cell)
            cell.heightAnchor.constraint(equalToConstant: 64).isActive = true
        }
    }
}

private final class RestrictedRosterCell: UIView {
    let name: String
    var onRelease: ((String) -> Void)?

    init(name: String) {
        self.name = name
        super.init(frame: .zero)
        backgroundColor = .black
        layer.cornerRadius = 4
        clipsToBounds = true

        let avatar = UIImageView(image: UIImage(named: "restricted_roster_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 19
        avatar.clipsToBounds = true

        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.textColor = .white
        nameLabel.font = Theme.adventorFont(15)

        let actionButton = UIButton(type: .custom)
        actionButton.backgroundColor = Theme.orange
        actionButton.layer.cornerRadius = 4
        actionButton.setTitle("Revocate", for: .normal)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.titleLabel?.font = Theme.adventorFont(12)
        actionButton.addTarget(self, action: #selector(releaseTapped), for: .touchUpInside)

        [avatar, nameLabel, actionButton].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            avatar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            avatar.centerYAnchor.constraint(equalTo: centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 38),
            avatar.heightAnchor.constraint(equalToConstant: 38),
            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
            nameLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: actionButton.leadingAnchor, constant: -12),
            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            actionButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            actionButton.widthAnchor.constraint(equalToConstant: 82),
            actionButton.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func releaseTapped() {
        onRelease?(name)
    }
}

private final class RestrictedRosterEmptyView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.black.withAlphaComponent(0.16)
        layer.cornerRadius = 4

        let icon = UIImageView(image: UIImage(systemName: "person.crop.circle.badge.checkmark"))
        icon.tintColor = UIColor.white.withAlphaComponent(0.45)
        icon.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = "No restricted riders yet."
        label.textColor = UIColor.white.withAlphaComponent(0.72)
        label.font = Theme.adventorFont(15)
        label.textAlignment = .center

        let content = UIStackView(arrangedSubviews: [icon, label])
        content.axis = .vertical
        content.alignment = .center
        content.spacing = 14

        addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 44),
            icon.heightAnchor.constraint(equalToConstant: 44),
            content.centerXAnchor.constraint(equalTo: centerXAnchor),
            content.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class ConfirmSheetViewController: UIViewController {
    private let copy: String
    private let detailMessage: String?
    private let confirmTitle: String
    private let onConfirm: () -> Void
    private let card = ConfirmDialogCardView()

    init(title: String, copy: String, detailMessage: String? = nil, confirmTitle: String, onConfirm: @escaping () -> Void) {
        _ = title
        self.copy = copy
        self.detailMessage = detailMessage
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
        view.backgroundColor = UIColor.black.withAlphaComponent(0.72)
        let body = UILabel()
        body.text = copy
        body.textColor = .black
        body.font = Theme.titleFont(16)
        body.numberOfLines = 0
        body.textAlignment = .center
        let detail = UILabel()
        detail.text = detailMessage
        detail.textColor = UIColor.black.withAlphaComponent(0.72)
        detail.font = Theme.adventorFont(12)
        detail.numberOfLines = 0
        detail.textAlignment = .center
        detail.isHidden = detailMessage == nil
        let cancel = CloseSquareButton()
        cancel.addTarget(self, action: #selector(cancelTapped), for: .touchUpInside)
        let confirm = UIButton(type: .custom)
        confirm.backgroundColor = .white
        confirm.layer.cornerRadius = 4
        confirm.setTitle(confirmTitle, for: .normal)
        confirm.setTitleColor(.black, for: .normal)
        confirm.titleLabel?.font = Theme.titleFont(15)
        confirm.addTarget(self, action: #selector(confirmTapped), for: .touchUpInside)
        [card].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [body, detail, cancel, confirm].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        let hasDetail = detailMessage != nil
        NSLayoutConstraint.activate([
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 218),
            card.heightAnchor.constraint(equalToConstant: hasDetail ? 218 : 185),
            body.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: hasDetail ? 22 : 40),
            body.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: hasDetail ? -22 : -40),
            body.topAnchor.constraint(equalTo: card.topAnchor, constant: hasDetail ? 48 : 44),
            detail.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 26),
            detail.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -26),
            detail.topAnchor.constraint(equalTo: body.bottomAnchor, constant: 15),
            cancel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 18),
            cancel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -18),
            cancel.widthAnchor.constraint(equalToConstant: 52),
            cancel.heightAnchor.constraint(equalToConstant: 52),
            confirm.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            confirm.bottomAnchor.constraint(equalTo: cancel.bottomAnchor),
            confirm.widthAnchor.constraint(equalToConstant: 114),
            confirm.heightAnchor.constraint(equalToConstant: 52)
        ])
    }

    @objc private func cancelTapped() {
        dismiss(animated: false)
    }

    @objc private func confirmTapped() {
        dismiss(animated: false, completion: onConfirm)
    }
}

private final class ConfirmDialogCardView: UIView {
    private let innerLineLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.orange
        layer.cornerRadius = 4
        layer.borderColor = Theme.orangeDark.cgColor
        layer.borderWidth = 2
        layer.addSublayer(innerLineLayer)
        innerLineLayer.fillColor = UIColor.clear.cgColor
        innerLineLayer.strokeColor = UIColor.black.cgColor
        innerLineLayer.lineWidth = 1.3
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        innerLineLayer.frame = bounds
        innerLineLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: 7, dy: 7), cornerRadius: 2).cgPath
    }
}

private final class CloseSquareButton: UIButton {
    private let firstLine = CAShapeLayer()
    private let secondLine = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        layer.cornerRadius = 4
        [firstLine, secondLine].forEach {
            $0.strokeColor = UIColor.white.cgColor
            $0.lineWidth = 2.4
            $0.lineCap = .round
            layer.addSublayer($0)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset: CGFloat = 18.5
        let firstPath = UIBezierPath()
        firstPath.move(to: CGPoint(x: inset, y: inset))
        firstPath.addLine(to: CGPoint(x: bounds.width - inset, y: bounds.height - inset))
        firstLine.frame = bounds
        firstLine.path = firstPath.cgPath

        let secondPath = UIBezierPath()
        secondPath.move(to: CGPoint(x: bounds.width - inset, y: inset))
        secondPath.addLine(to: CGPoint(x: inset, y: bounds.height - inset))
        secondLine.frame = bounds
        secondLine.path = secondPath.cgPath
    }
}

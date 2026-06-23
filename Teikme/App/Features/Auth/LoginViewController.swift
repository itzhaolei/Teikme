import UIKit

final class LoginViewController: BaseViewController {
    override var customBackButtonBackgroundColor: UIColor { .clear }
    override var customBackButtonImage: UIImage? { UIImage(named: "画板 2")?.withRenderingMode(.alwaysOriginal) }
    override var customBackButtonSize: CGFloat { 40 }

    private let agreementButton = UIButton(type: .system)
    private var hasAgreed = false

    override func viewDidLoad() {
        super.viewDidLoad()

        let title = titleLabel("Welcome to Teikme", size: 23)
        let email = label("Email")
        let emailInput = inputField("Enter email address")
        let password = label("Password")
        let passwordInput = inputField("Enter password")
        passwordInput.isSecureTextEntry = true

        let form = UIStackView(arrangedSubviews: [title, email, emailInput, password, passwordInput])
        form.axis = .vertical
        form.spacing = 15
        view.addSubview(form)
        form.translatesAutoresizingMaskIntoConstraints = false

        agreementButton.setImage(UIImage(systemName: "circle"), for: .normal)
        agreementButton.tintColor = .white
        agreementButton.addTarget(self, action: #selector(toggleAgreement), for: .touchUpInside)

        let agreement = bodyLabel("By continuing you agree to our Terms of Service and\nPrivacy Policy", size: 12, color: .white, lines: 2)
        let agreementRow = UIStackView(arrangedSubviews: [agreementButton, agreement])
        agreementRow.alignment = .top
        agreementRow.spacing = 6
        view.addSubview(agreementRow)
        agreementRow.translatesAutoresizingMaskIntoConstraints = false

        let login = SlantButton(title: "LOGIN")
        login.addTarget(self, action: #selector(loginTapped), for: .touchUpInside)
        view.addSubview(login)
        login.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            form.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            form.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            form.topAnchor.constraint(equalTo: view.topAnchor, constant: 140),
            emailInput.heightAnchor.constraint(equalToConstant: 50),
            passwordInput.heightAnchor.constraint(equalToConstant: 50),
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
        hasAgreed.toggle()
        agreementButton.setImage(UIImage(systemName: hasAgreed ? "record.circle" : "circle"), for: .normal)
        agreementButton.tintColor = hasAgreed ? Theme.orange : .white
    }

    @objc private func loginTapped() {
        guard hasAgreed else {
            presentInfo(title: "Agreement Required", message: "Please agree to the terms before login.")
            return
        }
        AppState.shared.isLoggedIn = true
        resetRoot(to: MainTabBarController())
    }
}

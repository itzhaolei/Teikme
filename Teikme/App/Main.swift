import UIKit
import CoreText

@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        Theme.registerFonts()
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.rootViewController = SplashViewController()
        window.tintColor = Theme.orange
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}

enum Theme {
    static let orange = UIColor(red: 0.96, green: 0.34, blue: 0.24, alpha: 1)
    static let orangeDark = UIColor(red: 0.66, green: 0.13, blue: 0.07, alpha: 1)
    static let greenTop = UIColor(red: 0.42, green: 0.48, blue: 0.44, alpha: 1)
    static let sandMid = UIColor(red: 0.63, green: 0.56, blue: 0.47, alpha: 1)
    static let sandBottom = UIColor(red: 0.81, green: 0.58, blue: 0.43, alpha: 1)
    static let ink = UIColor.black
    static let white70 = UIColor.white.withAlphaComponent(0.7)

    static func registerFonts() {
        ["Inter-Wght", "SourceHanSansCN-Normal", "pangMenZhengDaoBiaoTiTi"].forEach { name in
            ["ttf", "otf", "woff"].forEach { ext in
                guard let url = Bundle.main.url(forResource: name, withExtension: ext) else { return }
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
        }
    }

    static func titleFont(_ size: CGFloat) -> UIFont {
        UIFont(name: "PangMenZhengDaoBiaoTiTi", size: size)
            ?? UIFont(name: "SourceHanSansCN-Normal", size: size)
            ?? .systemFont(ofSize: size, weight: .heavy)
    }

    static func bodyFont(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        UIFont(name: "Inter", size: size)
            ?? UIFont(name: "Inter-Regular", size: size)
            ?? UIFont(name: "SourceHanSansCN-Normal", size: size)
            ?? .systemFont(ofSize: size, weight: weight)
    }

    static func attributedTitle(_ text: String, size: CGFloat, kern: CGFloat = -0.4) -> NSAttributedString {
        NSAttributedString(
            string: text,
            attributes: [
                .font: titleFont(size),
                .foregroundColor: UIColor.white,
                .kern: kern
            ]
        )
    }
}

@MainActor
final class AppState {
    static let shared = AppState()

    private let defaults = UserDefaults.standard

    var walletBalance: Int {
        get { defaults.object(forKey: "walletBalance") as? Int ?? 7890 }
        set { defaults.set(newValue, forKey: "walletBalance") }
    }

    var isLoggedIn: Bool {
        get { defaults.bool(forKey: "isLoggedIn") }
        set { defaults.set(newValue, forKey: "isLoggedIn") }
    }

    var blockedUsers: [String] {
        get { defaults.stringArray(forKey: "blockedUsers") ?? [] }
        set { defaults.set(newValue, forKey: "blockedUsers") }
    }

    private init() {}
}

struct ChatMessage {
    let text: String
    let isMine: Bool
}

final class GradientBackgroundView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [Theme.greenTop.cgColor, Theme.sandMid.cgColor, Theme.sandBottom.cgColor]
        gradient.locations = [0, 0.56, 1]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class SlantButton: UIButton {
    var slant: CGFloat = 18
    private let maskLayer = CAShapeLayer()

    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        setTitleColor(.black, for: .normal)
        titleLabel?.font = Theme.bodyFont(14, weight: .bold)
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.minimumScaleFactor = 0.75
        backgroundColor = Theme.orange
        layer.borderColor = Theme.orangeDark.cgColor
        layer.borderWidth = 2
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: slant, y: 0))
        path.addLine(to: CGPoint(x: bounds.width, y: 0))
        path.addLine(to: CGPoint(x: bounds.width - slant, y: bounds.height))
        path.addLine(to: CGPoint(x: 0, y: bounds.height))
        path.close()
        maskLayer.path = path.cgPath
        layer.mask = maskLayer
    }
}

final class LogoFlagView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        UIColor.black.setFill()
        let black = UIBezierPath()
        black.move(to: CGPoint(x: rect.width * 0.23, y: 0))
        black.addLine(to: CGPoint(x: rect.width, y: 0))
        black.addLine(to: CGPoint(x: rect.width * 0.74, y: rect.height))
        black.addLine(to: CGPoint(x: 0, y: rect.height))
        black.close()
        black.fill()

        Theme.orange.setFill()
        let orange = UIBezierPath()
        orange.move(to: CGPoint(x: rect.width * 0.22, y: rect.height * 0.5))
        orange.addLine(to: CGPoint(x: rect.width * 0.82, y: rect.height * 0.27))
        orange.addLine(to: CGPoint(x: rect.width * 0.63, y: rect.height * 0.72))
        orange.close()
        orange.fill()
    }
}

final class CheckeredArrowView: UIView {
    override func draw(_ rect: CGRect) {
        let square: CGFloat = 8
        for row in 0..<3 {
            for col in 0..<4 where (row + col).isMultiple(of: 2) {
                UIColor.black.setFill()
                UIBezierPath(rect: CGRect(x: CGFloat(col) * square, y: CGFloat(row) * square, width: square, height: square)).fill()
            }
        }
        Theme.orange.setFill()
        let triangle = UIBezierPath()
        triangle.move(to: CGPoint(x: 39, y: 2))
        triangle.addLine(to: CGPoint(x: rect.width, y: 13))
        triangle.addLine(to: CGPoint(x: 39, y: 27))
        triangle.close()
        triangle.fill()
    }
}

class BaseViewController: UIViewController {
    private let backgroundView = GradientBackgroundView()
    private var customBackButton: UIButton?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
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
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        configureBackButton()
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
    }

    private func configureBackButton() {
        let isSecondaryPage = (navigationController?.viewControllers.count ?? 0) > 1
        if isSecondaryPage {
            if customBackButton == nil {
                let button = UIButton(type: .system)
                button.setImage(UIImage(systemName: "chevron.left"), for: .normal)
                button.tintColor = .white
                button.backgroundColor = UIColor.black.withAlphaComponent(0.28)
                button.layer.cornerRadius = 18
                button.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
                view.addSubview(button)
                button.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 18),
                    button.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
                    button.widthAnchor.constraint(equalToConstant: 36),
                    button.heightAnchor.constraint(equalToConstant: 36)
                ])
                customBackButton = button
            }
            view.bringSubviewToFront(customBackButton!)
        } else {
            customBackButton?.removeFromSuperview()
            customBackButton = nil
        }
    }

    @objc private func backTapped() {
        if let navigationController, navigationController.viewControllers.count > 1 {
            navigationController.popViewController(animated: true)
        } else {
            dismiss(animated: true)
        }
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

    func resetRoot(to controller: UIViewController) {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first else { return }
        UIView.transition(with: window, duration: 0.28, options: .transitionCrossDissolve) {
            window.rootViewController = controller
        }
    }
}

final class SplashViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let appIcon = UIImageView(image: UIImage(named: "app_icon"))
        appIcon.contentMode = .scaleAspectFill
        appIcon.layer.cornerRadius = 24
        appIcon.clipsToBounds = true

        let title = titleLabel("TEIKME", size: 24)
        title.textAlignment = .center

        [appIcon, title].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            appIcon.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appIcon.topAnchor.constraint(equalTo: view.topAnchor, constant: 165),
            appIcon.widthAnchor.constraint(equalToConstant: 100),
            appIcon.heightAnchor.constraint(equalToConstant: 100),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: appIcon.bottomAnchor, constant: 21)
        ])
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            self?.resetRoot(to: AppState.shared.isLoggedIn ? MainTabBarController() : OnboardingViewController())
        }
    }
}

final class OnboardingViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let hero = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        hero.contentMode = .scaleAspectFill
        view.addSubview(hero)
        hero.translatesAutoresizingMaskIntoConstraints = false

        let shade = GradientOverlayView()
        view.addSubview(shade)
        shade.translatesAutoresizingMaskIntoConstraints = false

        let logo = addLogo()

        let appMark = UIImageView(image: UIImage(named: "app_icon_source_image"))
        appMark.contentMode = .scaleAspectFill
        appMark.layer.cornerRadius = 18
        appMark.clipsToBounds = true
        view.addSubview(appMark)
        appMark.translatesAutoresizingMaskIntoConstraints = false

        let headline = titleLabel("FOR THOSE WHO\nDRIVE DIFFERENT", size: 23, lines: 2)
        view.addSubview(headline)
        headline.translatesAutoresizingMaskIntoConstraints = false

        let button = SlantButton(title: "Get Started")
        button.addTarget(self, action: #selector(start), for: .touchUpInside)
        view.addSubview(button)
        button.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            hero.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hero.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            hero.topAnchor.constraint(equalTo: view.topAnchor),
            hero.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            shade.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            shade.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            shade.topAnchor.constraint(equalTo: view.topAnchor),
            shade.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            appMark.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appMark.bottomAnchor.constraint(equalTo: headline.topAnchor, constant: -22),
            appMark.widthAnchor.constraint(equalToConstant: 100),
            appMark.heightAnchor.constraint(equalToConstant: 100),
            headline.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            headline.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -42),
            headline.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -26),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            logo.widthAnchor.constraint(equalToConstant: 40)
        ])
    }

    @objc private func start() {
        let nav = UINavigationController(rootViewController: LoginViewController())
        nav.modalPresentationStyle = .fullScreen
        present(nav, animated: true)
    }
}

final class LoginViewController: BaseViewController {
    private let agreementButton = UIButton(type: .system)
    private var hasAgreed = false

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()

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
            agreementRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 2),
            agreementRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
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

final class MainTabBarController: UITabBarController, UINavigationControllerDelegate {
    private let pill = UIView()
    private let homeButton = UIButton(type: .system)
    private let messageButton = UIButton(type: .system)
    private let plusButton = UIButton(type: .system)

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        viewControllers = [
            navigation(HomeViewController()),
            navigation(MessagesViewController()),
            navigation(ProfileViewController())
        ]
        tabBar.isHidden = true
        setupCustomTab()
        selectTab(0)
    }

    override var selectedIndex: Int {
        didSet { updateSelection() }
    }

    private func navigation(_ controller: UIViewController) -> UINavigationController {
        let nav = UINavigationController(rootViewController: controller)
        nav.setNavigationBarHidden(true, animated: false)
        nav.delegate = self
        return nav
    }

    private func setupCustomTab() {
        pill.backgroundColor = .white
        pill.layer.cornerRadius = 30
        pill.layer.shadowColor = UIColor.black.cgColor
        pill.layer.shadowOpacity = 0.18
        pill.layer.shadowRadius = 14
        pill.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.addSubview(pill)
        pill.translatesAutoresizingMaskIntoConstraints = false

        configureTabButton(homeButton, symbol: "house.fill", tag: 0)
        configureTabButton(messageButton, symbol: "ellipsis.message.fill", tag: 1)

        plusButton.backgroundColor = Theme.orange
        plusButton.tintColor = .black
        plusButton.setImage(UIImage(systemName: "plus"), for: .normal)
        plusButton.layer.cornerRadius = 31
        plusButton.layer.borderWidth = 4
        plusButton.layer.borderColor = UIColor.white.cgColor
        plusButton.layer.shadowColor = UIColor.black.cgColor
        plusButton.layer.shadowOpacity = 0.18
        plusButton.layer.shadowRadius = 8
        plusButton.layer.shadowOffset = CGSize(width: 0, height: 3)
        plusButton.addTarget(self, action: #selector(openCreate), for: .touchUpInside)

        [homeButton, messageButton, plusButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.bringSubviewToFront(plusButton)

        NSLayoutConstraint.activate([
            pill.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pill.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -5),
            pill.widthAnchor.constraint(equalToConstant: 260),
            pill.heightAnchor.constraint(equalToConstant: 60),
            plusButton.centerXAnchor.constraint(equalTo: pill.centerXAnchor),
            plusButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor, constant: -16),
            plusButton.widthAnchor.constraint(equalToConstant: 62),
            plusButton.heightAnchor.constraint(equalToConstant: 62),
            homeButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            homeButton.leadingAnchor.constraint(equalTo: pill.leadingAnchor, constant: 36),
            homeButton.widthAnchor.constraint(equalToConstant: 44),
            homeButton.heightAnchor.constraint(equalToConstant: 44),
            messageButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            messageButton.trailingAnchor.constraint(equalTo: pill.trailingAnchor, constant: -36),
            messageButton.widthAnchor.constraint(equalToConstant: 44),
            messageButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func configureTabButton(_ button: UIButton, symbol: String, tag: Int) {
        button.tag = tag
        button.setImage(UIImage(systemName: symbol), for: .normal)
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
    }

    @objc private func tabTapped(_ sender: UIButton) {
        selectTab(sender.tag)
    }

    private func selectTab(_ index: Int) {
        selectedIndex = index
        updateSelection()
    }

    private func updateSelection() {
        homeButton.tintColor = selectedIndex == 0 ? Theme.orange : UIColor(white: 0.7, alpha: 1)
        messageButton.tintColor = selectedIndex == 1 ? Theme.orange : UIColor(white: 0.7, alpha: 1)
        updateTabVisibility(animated: false)
    }

    @objc private func openCreate() {
        let sheet = CreateSheetViewController()
        sheet.modalPresentationStyle = .overFullScreen
        present(sheet, animated: false)
    }

    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool) {
        updateTabVisibility(animated: animated)
    }

    private func updateTabVisibility(animated: Bool) {
        guard let navigation = selectedViewController as? UINavigationController else { return }
        let shouldHide = navigation.viewControllers.count > 1
        let tabViews = [pill, homeButton, messageButton, plusButton]
        let changes = {
            tabViews.forEach {
                $0.alpha = shouldHide ? 0 : 1
                $0.isUserInteractionEnabled = !shouldHide
            }
        }
        if animated {
            UIView.animate(withDuration: 0.22, animations: changes)
        } else {
            changes()
        }
    }
}

final class HomeViewController: BaseViewController {
    private let scroll = UIScrollView()
    private let content = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        build()
    }

    private func build() {
        view.addSubview(scroll)
        scroll.addSubview(content)
        scroll.showsVerticalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false

        let hero = heroHeader()
        let roomTitle = titleLabel("RideChat\nRooms", size: 35, lines: 2)
        let arrow = CheckeredArrowView()
        let rooms = horizontalRooms()
        let categories = categoryTabs()
        let post = postCard(imageName: "rider_scene_clean", author: "Nolly", caption: "When performance meets luxury - the ultimate car upgrade. 🔧✨", likes: 123)

        [hero, roomTitle, arrow, rooms, categories, post].forEach {
            content.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: view.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            content.topAnchor.constraint(equalTo: scroll.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            content.widthAnchor.constraint(equalTo: scroll.widthAnchor),
            hero.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            hero.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            hero.topAnchor.constraint(equalTo: content.topAnchor),
            hero.heightAnchor.constraint(equalToConstant: 232),
            roomTitle.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            roomTitle.topAnchor.constraint(equalTo: hero.bottomAnchor, constant: 18),
            arrow.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            arrow.centerYAnchor.constraint(equalTo: roomTitle.centerYAnchor),
            arrow.widthAnchor.constraint(equalToConstant: 72),
            arrow.heightAnchor.constraint(equalToConstant: 30),
            rooms.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            rooms.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            rooms.topAnchor.constraint(equalTo: roomTitle.bottomAnchor, constant: 14),
            rooms.heightAnchor.constraint(equalToConstant: 132),
            categories.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            categories.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            categories.topAnchor.constraint(equalTo: rooms.bottomAnchor, constant: 24),
            categories.heightAnchor.constraint(equalToConstant: 34),
            post.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            post.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            post.topAnchor.constraint(equalTo: categories.bottomAnchor, constant: 12),
            post.heightAnchor.constraint(equalToConstant: 326),
            post.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -102)
        ])
    }

    private func heroHeader() -> UIView {
        let header = UIView()
        header.backgroundColor = .black
        header.clipsToBounds = true

        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.28
        let texture = UIImageView(image: UIImage(named: "bike_detail"))
        texture.contentMode = .scaleAspectFill
        texture.alpha = 0.55
        let logo = LogoFlagView()
        let name = titleLabel("TEIKME", size: 24)
        let sub = bodyLabel("Sculpted Bodies, Tuned Engines.", size: 16, color: Theme.white70)
        let ai = titleLabel("AI CarFit", size: 21)
        let go = SlantButton(title: "GO")
        go.addTarget(self, action: #selector(openAI), for: .touchUpInside)
        let bell = UIButton(type: .system)
        bell.setImage(UIImage(systemName: "bell.fill"), for: .normal)
        bell.tintColor = .white
        bell.addTarget(self, action: #selector(openMessages), for: .touchUpInside)
        let rider = UIImageView(image: UIImage(named: "motor_garage_scene_clean"))
        rider.contentMode = .scaleAspectFit

        [bg, texture, logo, name, sub, ai, go, rider, bell].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            bg.topAnchor.constraint(equalTo: header.topAnchor),
            bg.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            texture.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 24),
            texture.topAnchor.constraint(equalTo: header.topAnchor, constant: 92),
            texture.widthAnchor.constraint(equalToConstant: 160),
            texture.heightAnchor.constraint(equalToConstant: 120),
            logo.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
            logo.topAnchor.constraint(equalTo: header.topAnchor, constant: 58),
            logo.widthAnchor.constraint(equalToConstant: 0),
            logo.heightAnchor.constraint(equalToConstant: 0),
            name.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
            name.topAnchor.constraint(equalTo: header.topAnchor, constant: 66),
            sub.leadingAnchor.constraint(equalTo: name.leadingAnchor),
            sub.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 8),
            ai.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 42),
            ai.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 26),
            go.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 46),
            go.topAnchor.constraint(equalTo: ai.bottomAnchor, constant: 12),
            go.widthAnchor.constraint(equalToConstant: 80),
            go.heightAnchor.constraint(equalToConstant: 34),
            rider.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: 34),
            rider.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: 18),
            rider.widthAnchor.constraint(equalToConstant: 196),
            rider.heightAnchor.constraint(equalToConstant: 206),
            bell.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -24),
            bell.topAnchor.constraint(equalTo: header.topAnchor, constant: 82),
            bell.widthAnchor.constraint(equalToConstant: 34),
            bell.heightAnchor.constraint(equalToConstant: 34)
        ])
        return header
    }

    private func horizontalRooms() -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        scrollView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        ["Luxury Ride Modders", "Luxury Riders"].forEach { title in
            let card = roomCard(title)
            stack.addArrangedSubview(card)
            card.widthAnchor.constraint(equalToConstant: 222).isActive = true
            card.heightAnchor.constraint(equalToConstant: 132).isActive = true
        }
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])
        return scrollView
    }

    private func roomCard(_ title: String) -> UIView {
        let button = UIButton(type: .system)
        button.backgroundColor = .black
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(openVoiceRoom), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        image.contentMode = .scaleAspectFill
        image.alpha = 0.55
        let titleLabel = bodyLabel(title, size: 16, color: .white)
        let join = SlantButton(title: "Join")
        join.isUserInteractionEnabled = false

        [image, titleLabel, join].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            image.topAnchor.constraint(equalTo: button.topAnchor),
            image.bottomAnchor.constraint(equalTo: button.bottomAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: -4),
            join.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -20),
            join.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -16),
            join.widthAnchor.constraint(equalToConstant: 92),
            join.heightAnchor.constraint(equalToConstant: 34)
        ])
        return button
    }

    private func categoryTabs() -> UIStackView {
        let stack = UIStackView()
        stack.distribution = .fillEqually
        ["Trends", "Appearance", "Interior"].enumerated().forEach { index, title in
            let label = titleLabel(title, size: index == 0 ? 15 : 17)
            label.textColor = .white
            stack.addArrangedSubview(label)
        }
        return stack
    }

    private func postCard(imageName: String, author: String, caption: String, likes: Int) -> UIView {
        let card = UIControl()
        card.backgroundColor = .black
        card.layer.cornerRadius = 0
        card.clipsToBounds = true
        card.addTarget(self, action: #selector(openPostDetail), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let text = bodyLabel("\(caption)\n\n\(author)                                      \(likes)", size: 15, color: .white, lines: 4)
        let like = UIImageView(image: UIImage(systemName: "hand.thumbsup.fill"))
        like.tintColor = Theme.orange

        [image, text, like].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            image.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            image.heightAnchor.constraint(equalToConstant: 205),
            text.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            text.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            text.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 12),
            like.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -62),
            like.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),
            like.widthAnchor.constraint(equalToConstant: 22),
            like.heightAnchor.constraint(equalToConstant: 22)
        ])
        return card
    }

    @objc private func openAI() { navigationController?.pushViewController(AIIntroViewController(), animated: true) }
    @objc private func openMessages() { tabBarController?.selectedIndex = 1 }
    @objc private func openVoiceRoom() { navigationController?.pushViewController(VoiceRoomViewController(), animated: true) }
    @objc private func openPostDetail() { navigationController?.pushViewController(PostDetailViewController(), animated: true) }
}

final class CreateSheetViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.62)
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.45
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false

        let post = publishOption(title: "", symbol: "paperplane.fill", filled: false)
        let create = publishOption(title: "Create", symbol: "plus", filled: true)
        post.addTarget(self, action: #selector(openPost), for: .touchUpInside)
        create.addTarget(self, action: #selector(openAI), for: .touchUpInside)
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        let price = UILabel()
        price.text = "*100"
        price.textColor = .white
        price.font = Theme.bodyFont(15, weight: .bold)
        let priceStack = UIStackView(arrangedSubviews: [diamond, price])
        priceStack.spacing = 2
        priceStack.alignment = .center
        create.addSubview(priceStack)
        priceStack.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [post, create])
        stack.spacing = 20
        stack.alignment = .bottom
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 42),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -42),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -86),
            post.widthAnchor.constraint(equalToConstant: 136),
            post.heightAnchor.constraint(equalToConstant: 136),
            create.widthAnchor.constraint(equalToConstant: 136),
            create.heightAnchor.constraint(equalToConstant: 136),
            diamond.widthAnchor.constraint(equalToConstant: 30),
            diamond.heightAnchor.constraint(equalToConstant: 34),
            priceStack.topAnchor.constraint(equalTo: create.topAnchor, constant: -20),
            priceStack.trailingAnchor.constraint(equalTo: create.trailingAnchor, constant: 8)
        ])
    }

    private func publishOption(title: String, symbol: String, filled: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = filled ? Theme.orange : .white
        button.tintColor = .black
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 2
        button.layer.borderColor = filled ? Theme.orangeDark.cgColor : Theme.orange.cgColor

        let icon = UIImageView(image: UIImage(systemName: symbol))
        icon.tintColor = .black
        icon.contentMode = .scaleAspectFit
        let label = UILabel()
        label.text = title
        label.textColor = .black
        label.font = Theme.bodyFont(17, weight: .bold)
        label.textAlignment = .center
        let underline = CheckeredArrowView()
        [icon, label, underline].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: title.isEmpty ? -4 : -18),
            icon.widthAnchor.constraint(equalToConstant: filled ? 42 : 46),
            icon.heightAnchor.constraint(equalToConstant: filled ? 42 : 46),
            label.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            label.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 18),
            underline.centerXAnchor.constraint(equalTo: button.centerXAnchor, constant: 18),
            underline.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
            underline.widthAnchor.constraint(equalToConstant: 44),
            underline.heightAnchor.constraint(equalToConstant: 14)
        ])
        return button
    }

    @objc private func openPost() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(CreatePostViewController(), animated: true)
        }
    }

    @objc private func openAI() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(CreatePostViewController(), animated: true)
        }
    }
}

final class AIIntroViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()

        let header = UIView()
        header.backgroundColor = .black
        header.clipsToBounds = true
        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.25
        let title = titleLabel("AI CarFit", size: 22)
        let rider = UIImageView(image: UIImage(named: "motor_garage_scene_clean"))
        rider.contentMode = .scaleAspectFit
        [bg, title, rider].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(header)
        header.translatesAutoresizingMaskIntoConstraints = false

        let text = bodyLabel("I’m AI CarFit, here to help\nyou visualize your car\nmodifications. Simply\ndescribe your desired\nchanges - from wheels\nand rims to lighting and\nbody kits - and I’ll\ngenerate a realistic image\nof your customized ride. Let\nme bring your car vision to\nlife with ease!", size: 18, color: .white, lines: 0)
        text.textAlignment = .center
        view.addSubview(text)
        text.translatesAutoresizingMaskIntoConstraints = false

        let button = SlantButton(title: "      300")
        button.addTarget(self, action: #selector(openForm), for: .touchUpInside)
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        diamond.clipsToBounds = true
        view.addSubview(button)
        view.addSubview(diamond)
        button.translatesAutoresizingMaskIntoConstraints = false
        diamond.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            header.topAnchor.constraint(equalTo: view.topAnchor),
            header.heightAnchor.constraint(equalToConstant: 232),
            bg.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            bg.topAnchor.constraint(equalTo: header.topAnchor),
            bg.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            title.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 42),
            title.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -56),
            rider.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: 34),
            rider.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: 28),
            rider.widthAnchor.constraint(equalToConstant: 210),
            rider.heightAnchor.constraint(equalToConstant: 210),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            text.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 106),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            diamond.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 18),
            diamond.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            diamond.widthAnchor.constraint(equalToConstant: 54),
            diamond.heightAnchor.constraint(equalToConstant: 68)
        ])
    }

    @objc private func openForm() { navigationController?.pushViewController(AIFormViewController(), animated: true) }
}

final class AIFormViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "AI CarFit"
        addLogo()
        let form = UIStackView()
        form.axis = .vertical
        form.spacing = 16
        form.addArrangedSubview(section("Car Model", input("Enter your preferred luxury car brand and model."), height: 86))
        form.addArrangedSubview(chips(title: "Body Kits", values: ["Sporty", "Classic", "Aggressive", "Elegant"]))
        form.addArrangedSubview(section("Customize Your RideCar Model", input("Enter your preferred modifications for Wheels & Rims, Lighting and body kits."), height: 110))
        let ok = SlantButton(title: "OK")
        ok.addTarget(self, action: #selector(generate), for: .touchUpInside)
        form.addArrangedSubview(ok)
        view.addSubview(form)
        form.translatesAutoresizingMaskIntoConstraints = false
        ok.heightAnchor.constraint(equalToConstant: 50).isActive = true

        NSLayoutConstraint.activate([
            form.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            form.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            form.topAnchor.constraint(equalTo: view.topAnchor, constant: 132)
        ])
    }

    private func section(_ title: String, _ input: UIView, height: CGFloat) -> UIView {
        let label = titleLabel(title, size: 15)
        let stack = UIStackView(arrangedSubviews: [label, input])
        stack.axis = .vertical
        stack.spacing = 8
        input.heightAnchor.constraint(equalToConstant: height).isActive = true
        return stack
    }

    private func input(_ placeholder: String) -> UITextView {
        let view = UITextView()
        view.text = placeholder
        view.textColor = UIColor.white.withAlphaComponent(0.48)
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.font = Theme.bodyFont(14)
        view.layer.cornerRadius = 4
        return view
    }

    private func chips(title: String, values: [String]) -> UIView {
        let label = titleLabel(title, size: 15)
        let stack = UIStackView()
        stack.spacing = 8
        values.forEach {
            let chip = PaddingLabel()
            chip.text = $0
            chip.textColor = .black
            chip.backgroundColor = .white
            chip.font = Theme.bodyFont(13, weight: .semibold)
            chip.layer.cornerRadius = 4
            chip.clipsToBounds = true
            stack.addArrangedSubview(chip)
        }
        let wrapper = UIStackView(arrangedSubviews: [label, stack])
        wrapper.axis = .vertical
        wrapper.spacing = 8
        return wrapper
    }

    @objc private func generate() {
        if AppState.shared.walletBalance < 300 {
            navigationController?.pushViewController(InsufficientBalanceViewController(), animated: true)
        } else {
            AppState.shared.walletBalance -= 300
            navigationController?.pushViewController(AIResultViewController(), animated: true)
        }
    }
}

final class AIResultViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Result", size: 24)
        let text = bodyLabel("Here is the generated preview of your luxury car modification", size: 17, color: .white, lines: 2)
        text.textAlignment = .center
        let image = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 16
        image.clipsToBounds = true
        let done = SlantButton(title: "Done")
        done.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        [title, text, image, done].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 48),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -48),
            text.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 56),
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            image.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 32),
            image.heightAnchor.constraint(equalToConstant: 330),
            done.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            done.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            done.heightAnchor.constraint(equalToConstant: 50),
            done.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
    }

    @objc private func doneTapped() { navigationController?.popToRootViewController(animated: true) }
}

final class InsufficientBalanceViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 8
        let title = titleLabel("Balance Insufficient", size: 24)
        let text = bodyLabel("Recharge diamonds locally to continue creating your custom ride.", size: 16, color: .white, lines: 0)
        let button = SlantButton(title: "Go Wallet")
        button.addTarget(self, action: #selector(wallet), for: .touchUpInside)
        [title, text, button].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            card.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.heightAnchor.constraint(equalToConstant: 210),
            title.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 24),
            text.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            text.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -20),
            text.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 16),
            button.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 48),
            button.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -48),
            button.heightAnchor.constraint(equalToConstant: 48),
            button.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -20)
        ])
    }

    @objc private func wallet() { navigationController?.pushViewController(WalletViewController(), animated: true) }
}

final class WalletViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("My Wallet", size: 18)
        title.textAlignment = .center
        view.addSubview(title)
        title.translatesAutoresizingMaskIntoConstraints = false

        let walletCard = walletHeader()
        let grid = packageGrid()
        view.addSubview(walletCard)
        view.addSubview(grid)
        walletCard.translatesAutoresizingMaskIntoConstraints = false
        grid.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            walletCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            walletCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            walletCard.topAnchor.constraint(equalTo: view.topAnchor, constant: 112),
            walletCard.heightAnchor.constraint(equalToConstant: 100),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            grid.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16)
        ])
    }

    private func walletHeader() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        card.clipsToBounds = true
        let label = titleLabel("Wallet\n\(AppState.shared.walletBalance)", size: 20, lines: 2)
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        [label, diamond].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            diamond.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: 24),
            diamond.centerYAnchor.constraint(equalTo: card.centerYAnchor, constant: 8),
            diamond.widthAnchor.constraint(equalToConstant: 160),
            diamond.heightAnchor.constraint(equalToConstant: 112)
        ])
        return card
    }

    private func packageGrid() -> UIStackView {
        let all = UIStackView()
        all.axis = .vertical
        all.spacing = 8
        let rows = [
            [(400, "$0.99"), (800, "$1.99"), (2450, "$4.99")],
            [(2940, "$5.99"), (4900, "$9.99"), (8330, "$16.99")],
            [(9800, "$19.99"), (24500, "$49.99"), (44100, "$89.99")],
            [(49000, "$99.99")]
        ]
        rows.forEach { items in
            let row = UIStackView()
            row.spacing = 8
            row.distribution = .fillEqually
            items.forEach { item in row.addArrangedSubview(packageButton(amount: item.0, price: item.1)) }
            if items.count < 3 {
                (0..<(3 - items.count)).forEach { _ in row.addArrangedSubview(UIView()) }
            }
            all.addArrangedSubview(row)
            row.heightAnchor.constraint(equalToConstant: 84).isActive = true
        }
        return all
    }

    private func packageButton(amount: Int, price: String) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 4
        button.layer.borderWidth = 1.5
        button.layer.borderColor = Theme.orange.cgColor
        button.tag = amount
        button.setAttributedTitle(
            NSAttributedString(
                string: "+\(amount)\n\(price)",
                attributes: [
                    .font: Theme.titleFont(17),
                    .foregroundColor: UIColor.black
                ]
            ),
            for: .normal
        )
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        button.addTarget(self, action: #selector(recharge(_:)), for: .touchUpInside)
        return button
    }

    @objc private func recharge(_ sender: UIButton) {
        AppState.shared.walletBalance += sender.tag
        presentInfo(title: "Recharge Simulated", message: "Wallet balance updated locally.")
    }
}

final class MessagesViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Message", size: 18)
        let active = titleLabel("Active", size: 17)
        view.addSubview(title)
        view.addSubview(active)
        title.translatesAutoresizingMaskIntoConstraints = false
        active.translatesAutoresizingMaskIntoConstraints = false

        let avatars = activeRow()
        let list = UIStackView()
        list.axis = .vertical
        list.spacing = 10
        list.addArrangedSubview(messageRow(name: "Pyrlen", message: "Could you give me some suggestions.", imageName: "rider_scene_clean"))
        list.addArrangedSubview(messageRow(name: "Tom", message: "Clean and classy! Those rims are perfect.", imageName: "onboarding_hero_clean"))
        view.addSubview(avatars)
        view.addSubview(list)
        avatars.translatesAutoresizingMaskIntoConstraints = false
        list.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            active.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            active.topAnchor.constraint(equalTo: view.topAnchor, constant: 130),
            avatars.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            avatars.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            avatars.topAnchor.constraint(equalTo: active.bottomAnchor, constant: 16),
            avatars.heightAnchor.constraint(equalToConstant: 72),
            list.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            list.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            list.topAnchor.constraint(equalTo: avatars.bottomAnchor, constant: 12)
        ])
    }

    private func activeRow() -> UIScrollView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        let stack = UIStackView()
        stack.spacing = 18
        ["Josiri", "Nolly", "Zara", "Jax", "Lyra", "Ofis"].enumerated().forEach { index, name in
            stack.addArrangedSubview(activeAvatar(name: name, imageName: index.isMultiple(of: 2) ? "rider_scene_clean" : "onboarding_hero_clean"))
        }
        scroll.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor)
        ])
        return scroll
    }

    private func activeAvatar(name: String, imageName: String) -> UIView {
        let wrapper = UIView()
        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 22
        image.clipsToBounds = true
        let label = bodyLabel(name, size: 14, color: .white)
        label.textAlignment = .center
        [image, label].forEach {
            wrapper.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            wrapper.widthAnchor.constraint(equalToConstant: 48),
            image.topAnchor.constraint(equalTo: wrapper.topAnchor),
            image.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            image.widthAnchor.constraint(equalToConstant: 44),
            image.heightAnchor.constraint(equalToConstant: 44),
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor)
        ])
        return wrapper
    }

    private func messageRow(name: String, message: String, imageName: String) -> UIButton {
        let row = UIButton(type: .system)
        row.backgroundColor = .black
        row.layer.cornerRadius = 4
        row.addTarget(self, action: #selector(openChat), for: .touchUpInside)
        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 20
        image.clipsToBounds = true
        let title = bodyLabel(name, size: 16, color: .white)
        let sub = bodyLabel(message, size: 13, color: .white)
        let badge = PaddingLabel()
        badge.text = "1"
        badge.textColor = .white
        badge.font = Theme.bodyFont(10)
        badge.backgroundColor = Theme.orange
        badge.layer.cornerRadius = 8
        badge.clipsToBounds = true
        badge.insets = UIEdgeInsets(top: 2, left: 5, bottom: 2, right: 5)
        [image, title, sub, badge].forEach {
            row.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            row.heightAnchor.constraint(equalToConstant: 72),
            image.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            image.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            image.widthAnchor.constraint(equalToConstant: 40),
            image.heightAnchor.constraint(equalToConstant: 40),
            title.leadingAnchor.constraint(equalTo: image.trailingAnchor, constant: 10),
            title.topAnchor.constraint(equalTo: row.topAnchor, constant: 16),
            sub.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            badge.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -8),
            badge.topAnchor.constraint(equalTo: row.topAnchor, constant: 8)
        ])
        return row
    }

    @objc private func openChat() { navigationController?.pushViewController(ChatViewController(), animated: true) }
}

final class ChatViewController: BaseViewController {
    private var messages = [
        ChatMessage(text: "Ugh, my legs are so sore from practice yesterday!", isMine: true),
        ChatMessage(text: "Same! Those jumps were no joke.", isMine: false)
    ]
    private let stack = UIStackView()
    private let input = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Pyrlen", size: 18)
        let video = UIButton(type: .system)
        video.setImage(UIImage(systemName: "video.fill"), for: .normal)
        video.tintColor = .white
        video.addTarget(self, action: #selector(openVideo), for: .touchUpInside)
        let more = UIButton(type: .system)
        more.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        more.tintColor = .white
        more.addTarget(self, action: #selector(openReport), for: .touchUpInside)
        view.addSubview(title)
        view.addSubview(video)
        view.addSubview(more)
        title.translatesAutoresizingMaskIntoConstraints = false
        video.translatesAutoresizingMaskIntoConstraints = false
        more.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        stack.axis = .vertical
        stack.spacing = 14
        scroll.addSubview(stack)
        view.addSubview(scroll)
        let bar = inputBar()
        view.addSubview(bar)
        [scroll, stack, bar].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            more.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            more.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            more.widthAnchor.constraint(equalToConstant: 34),
            more.heightAnchor.constraint(equalToConstant: 34),
            video.trailingAnchor.constraint(equalTo: more.leadingAnchor, constant: -8),
            video.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            video.widthAnchor.constraint(equalToConstant: 34),
            video.heightAnchor.constraint(equalToConstant: 34),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 34),
            scroll.bottomAnchor.constraint(equalTo: bar.topAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            bar.heightAnchor.constraint(equalToConstant: 46)
        ])
        reload()
    }

    private func inputBar() -> UIView {
        let row = UIStackView()
        row.spacing = 8
        input.placeholder = "Type a message"
        input.textColor = .white
        input.backgroundColor = .black
        input.layer.cornerRadius = 4
        input.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        input.leftViewMode = .always
        let sendButton = SlantButton(title: "➤")
        sendButton.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        row.addArrangedSubview(input)
        row.addArrangedSubview(sendButton)
        sendButton.widthAnchor.constraint(equalToConstant: 58).isActive = true
        return row
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        messages.forEach { item in
            let bubble = PaddingLabel()
            bubble.text = item.text
            bubble.textColor = item.isMine ? .black : .white
            bubble.backgroundColor = item.isMine ? .white : .black
            bubble.font = Theme.bodyFont(14)
            bubble.numberOfLines = 0
            bubble.layer.cornerRadius = 5
            bubble.clipsToBounds = true
            let wrapper = UIStackView(arrangedSubviews: [bubble])
            wrapper.alignment = item.isMine ? .trailing : .leading
            stack.addArrangedSubview(wrapper)
        }
    }

    @objc private func sendMessage() {
        messages.append(ChatMessage(text: input.text?.isEmpty == false ? input.text! : "Looks clean!", isMine: true))
        input.text = nil
        reload()
    }

    @objc private func openVideo() {
        navigationController?.pushViewController(VideoCallViewController(), animated: true)
    }

    @objc private func openReport() {
        navigationController?.pushViewController(ReportBlockViewController(), animated: true)
    }
}

final class VoiceRoomViewController: BaseViewController {
    private var recording = false
    private let mic = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("RideChat Rooms", size: 22)
        let more = UIButton(type: .system)
        more.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        more.tintColor = .white
        more.addTarget(self, action: #selector(openMore), for: .touchUpInside)
        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.18
        view.insertSubview(bg, aboveSubview: view.subviews.first!)
        bg.translatesAutoresizingMaskIntoConstraints = false

        let messages = UIStackView()
        messages.axis = .vertical
        messages.spacing = 14
        ["Yokura  12''", "Kolly  Thinking about swapping out my stock exhaust.", "Lucas  Definitely go for a titanium exhaust."].forEach {
            let bubble = PaddingLabel()
            bubble.text = $0
            bubble.textColor = .white
            bubble.backgroundColor = .black
            bubble.font = Theme.bodyFont(14)
            bubble.layer.cornerRadius = 5
            bubble.clipsToBounds = true
            messages.addArrangedSubview(bubble)
        }
        mic.setImage(UIImage(systemName: "mic.fill"), for: .normal)
        mic.tintColor = .black
        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 28
        mic.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        [title, more, messages, mic].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            more.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            more.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            more.widthAnchor.constraint(equalToConstant: 34),
            more.heightAnchor.constraint(equalToConstant: 34),
            messages.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            messages.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            messages.topAnchor.constraint(equalTo: view.topAnchor, constant: 170),
            mic.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            mic.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            mic.widthAnchor.constraint(equalToConstant: 56),
            mic.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    @objc private func toggle() {
        recording.toggle()
        mic.backgroundColor = recording ? .systemGreen : Theme.orange
        mic.setImage(UIImage(systemName: recording ? "waveform" : "mic.fill"), for: .normal)
    }

    @objc private func openMore() {
        navigationController?.pushViewController(GroupMoreViewController(), animated: true)
    }
}

final class ProfileViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let header = UIImageView(image: UIImage(named: "rider_scene_clean"))
        header.contentMode = .scaleAspectFill
        header.alpha = 0.68
        view.addSubview(header)
        header.translatesAutoresizingMaskIntoConstraints = false
        addLogo()
        let settings = UIButton(type: .system)
        settings.backgroundColor = .black
        settings.tintColor = .white
        settings.setImage(UIImage(systemName: "gearshape.fill"), for: .normal)
        settings.addTarget(self, action: #selector(openSettings), for: .touchUpInside)
        view.addSubview(settings)
        settings.translatesAutoresizingMaskIntoConstraints = false

        let avatar = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 44
        avatar.clipsToBounds = true
        let name = titleLabel("Cylith", size: 24)
        let stats = UIButton(type: .system)
        stats.setTitle("12 Following        123 Followers", for: .normal)
        stats.setTitleColor(.white, for: .normal)
        stats.titleLabel?.font = Theme.bodyFont(16)
        stats.contentHorizontalAlignment = .left
        stats.addTarget(self, action: #selector(openFans), for: .touchUpInside)
        let bio = bodyLabel("Dedicated to turning stock rides into\nhigh-performance, custom creations.", size: 16, color: .white, lines: 2)
        let edit = SlantButton(title: "Edit")
        edit.addTarget(self, action: #selector(openEditProfile), for: .touchUpInside)
        let wallet = walletCard()
        let works = titleLabel("Works", size: 16)
        let post = HomeViewController().postCardForProfile()

        [avatar, name, stats, edit, bio, wallet, works, post].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            header.topAnchor.constraint(equalTo: view.topAnchor),
            header.heightAnchor.constraint(equalToConstant: 305),
            settings.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            settings.topAnchor.constraint(equalTo: view.topAnchor, constant: 56),
            settings.widthAnchor.constraint(equalToConstant: 32),
            settings.heightAnchor.constraint(equalToConstant: 32),
            avatar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            avatar.topAnchor.constraint(equalTo: view.topAnchor, constant: 224),
            avatar.widthAnchor.constraint(equalToConstant: 88),
            avatar.heightAnchor.constraint(equalToConstant: 88),
            name.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 18),
            name.centerYAnchor.constraint(equalTo: avatar.centerYAnchor, constant: -2),
            edit.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            edit.centerYAnchor.constraint(equalTo: name.centerYAnchor),
            edit.widthAnchor.constraint(equalToConstant: 72),
            edit.heightAnchor.constraint(equalToConstant: 34),
            stats.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stats.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 20),
            bio.leadingAnchor.constraint(equalTo: stats.leadingAnchor),
            bio.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bio.topAnchor.constraint(equalTo: stats.bottomAnchor, constant: 18),
            wallet.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            wallet.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            wallet.topAnchor.constraint(equalTo: bio.bottomAnchor, constant: 18),
            wallet.heightAnchor.constraint(equalToConstant: 98),
            works.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            works.topAnchor.constraint(equalTo: wallet.bottomAnchor, constant: 26),
            post.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            post.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            post.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 20),
            post.heightAnchor.constraint(equalToConstant: 250)
        ])
        wallet.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWallet)))
    }

    private func walletCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        card.clipsToBounds = true
        let label = titleLabel("Wallet\n\(AppState.shared.walletBalance)", size: 20, lines: 2)
        let arrow = CheckeredArrowView()
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        [label, arrow, diamond].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            arrow.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: 22),
            arrow.bottomAnchor.constraint(equalTo: label.bottomAnchor, constant: -8),
            arrow.widthAnchor.constraint(equalToConstant: 70),
            arrow.heightAnchor.constraint(equalToConstant: 28),
            diamond.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: 26),
            diamond.centerYAnchor.constraint(equalTo: card.centerYAnchor, constant: 8),
            diamond.widthAnchor.constraint(equalToConstant: 160),
            diamond.heightAnchor.constraint(equalToConstant: 110)
        ])
        return card
    }

    @objc private func openWallet() { navigationController?.pushViewController(WalletViewController(), animated: true) }
    @objc private func openSettings() { navigationController?.pushViewController(SettingsViewController(), animated: true) }
    @objc private func openFans() { navigationController?.pushViewController(FansViewController(), animated: true) }
    @objc private func openEditProfile() { navigationController?.pushViewController(EditProfileViewController(), animated: true) }
}

private extension HomeViewController {
    func postCardForProfile() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.clipsToBounds = true
        let image = UIImageView(image: UIImage(named: "rider_scene_clean"))
        image.contentMode = .scaleAspectFill
        let caption = bodyLabel("When performance meets luxury - the\nultimate car upgrade.", size: 15, color: .white, lines: 2)
        [image, caption].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            image.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            image.heightAnchor.constraint(equalToConstant: 152),
            caption.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            caption.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            caption.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 14)
        ])
        return card
    }
}

final class CreatePostViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderColor = Theme.orangeDark.cgColor
        upload.layer.borderWidth = 2
        upload.layer.cornerRadius = 6
        let plus = UIImageView(image: UIImage(systemName: "plus"))
        plus.tintColor = .black
        upload.addSubview(plus)
        plus.translatesAutoresizingMaskIntoConstraints = false

        let copyTitle = bodyLabel("copywriter", size: 15, color: .white)
        copyTitle.font = Theme.bodyFont(15, weight: .bold)
        let text = UITextView()
        text.text = "Enter your preferred luxury car brand and model (e.g.,\nFerrari, Lamborghini, BMW)."
        text.textColor = UIColor.white.withAlphaComponent(0.55)
        text.backgroundColor = UIColor.white.withAlphaComponent(0.22)
        text.font = Theme.bodyFont(13)
        text.layer.cornerRadius = 4
        text.textContainerInset = UIEdgeInsets(top: 14, left: 6, bottom: 12, right: 6)
        let typeTitle = bodyLabel("Modification Types", size: 15, color: .white)
        typeTitle.font = Theme.bodyFont(15, weight: .bold)
        let appearance = typeChip("Appearance", selected: true)
        let performance = typeChip("Performance", selected: false)
        let interior = typeChip("Interior", selected: false)
        let post = SlantButton(title: "POST")
        post.addTarget(self, action: #selector(done), for: .touchUpInside)
        [upload, copyTitle, text, typeTitle, appearance, performance, interior, post].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            upload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            upload.topAnchor.constraint(equalTo: view.topAnchor, constant: 120),
            upload.widthAnchor.constraint(equalToConstant: 136),
            upload.heightAnchor.constraint(equalToConstant: 136),
            plus.centerXAnchor.constraint(equalTo: upload.centerXAnchor),
            plus.centerYAnchor.constraint(equalTo: upload.centerYAnchor),
            plus.widthAnchor.constraint(equalToConstant: 44),
            plus.heightAnchor.constraint(equalToConstant: 44),
            copyTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            copyTitle.topAnchor.constraint(equalTo: upload.bottomAnchor, constant: 28),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            text.topAnchor.constraint(equalTo: copyTitle.bottomAnchor, constant: 12),
            text.heightAnchor.constraint(equalToConstant: 111),
            typeTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            typeTitle.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 26),
            appearance.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            appearance.topAnchor.constraint(equalTo: typeTitle.bottomAnchor, constant: 12),
            appearance.widthAnchor.constraint(equalToConstant: 126),
            appearance.heightAnchor.constraint(equalToConstant: 42),
            performance.leadingAnchor.constraint(equalTo: appearance.trailingAnchor, constant: 14),
            performance.topAnchor.constraint(equalTo: appearance.topAnchor),
            performance.widthAnchor.constraint(equalToConstant: 142),
            performance.heightAnchor.constraint(equalToConstant: 42),
            interior.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            interior.topAnchor.constraint(equalTo: appearance.bottomAnchor, constant: 16),
            interior.widthAnchor.constraint(equalToConstant: 88),
            interior.heightAnchor.constraint(equalToConstant: 42),
            post.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            post.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            post.heightAnchor.constraint(equalToConstant: 50),
            post.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -42)
        ])
    }

    private func typeChip(_ title: String, selected: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = selected ? .white : .clear
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 1
        button.layer.borderColor = UIColor.white.cgColor
        button.setTitle(title, for: .normal)
        button.setTitleColor(selected ? .black : .white, for: .normal)
        button.titleLabel?.font = Theme.bodyFont(16)
        return button
    }

    @objc private func done() { navigationController?.popViewController(animated: true) }
}

final class PostDetailViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let image = UIImageView(image: UIImage(named: "rider_scene_clean"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let caption = bodyLabel("Nolly\nWhen performance meets luxury - the ultimate car upgrade. 🔧✨\n#CustomCars #CarEnthusiast", size: 16, color: .white, lines: 0)
        let follow = SlantButton(title: "+ Follow")
        follow.addTarget(self, action: #selector(openOtherProfile), for: .touchUpInside)
        let comment = SlantButton(title: "Comment")
        comment.addTarget(self, action: #selector(comments), for: .touchUpInside)
        let report = UIButton(type: .system)
        report.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        report.tintColor = .white
        report.addTarget(self, action: #selector(reportTapped), for: .touchUpInside)
        [image, caption, follow, comment, report].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.heightAnchor.constraint(equalToConstant: 520),
            report.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            report.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            report.widthAnchor.constraint(equalToConstant: 36),
            report.heightAnchor.constraint(equalToConstant: 36),
            caption.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            caption.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            caption.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 18),
            follow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            follow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            follow.widthAnchor.constraint(equalToConstant: 120),
            follow.heightAnchor.constraint(equalToConstant: 46),
            comment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            comment.bottomAnchor.constraint(equalTo: follow.bottomAnchor),
            comment.widthAnchor.constraint(equalToConstant: 120),
            comment.heightAnchor.constraint(equalToConstant: 46)
        ])
    }

    @objc private func comments() {
        navigationController?.pushViewController(CommentsViewController(), animated: true)
    }

    @objc private func reportTapped() {
        navigationController?.pushViewController(ReportBlockViewController(), animated: true)
    }

    @objc private func openOtherProfile() {
        navigationController?.pushViewController(OtherProfileViewController(), animated: true)
    }
}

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
        [title, stack, logoutButton, deleteButton].forEach {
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
            deleteButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -38)
        ])
    }

    @objc private func blocklist() {
        navigationController?.pushViewController(BlocklistViewController(), animated: true)
    }

    @objc private func userAgreement() {
        navigationController?.pushViewController(AgreementViewController(kind: "User Agreement"), animated: true)
    }

    @objc private func privacyAgreement() {
        navigationController?.pushViewController(AgreementViewController(kind: "Privacy Agreement"), animated: true)
    }

    @objc private func logout() {
        present(ConfirmSheetViewController(
            title: "Log Out",
            message: "Are you sure you want to log out?",
            confirmTitle: "Log Out",
            onConfirm: { [weak self] in
                AppState.shared.isLoggedIn = false
                self?.resetRoot(to: OnboardingViewController())
            }
        ), animated: false)
    }

    @objc private func deleteAccount() {
        present(ConfirmSheetViewController(
            title: "Delete Account",
            message: "Deleting will clear local profile data on this device.",
            confirmTitle: "Confirm",
            onConfirm: { [weak self] in
                AppState.shared.isLoggedIn = false
                AppState.shared.walletBalance = 7890
                AppState.shared.blockedUsers = []
                self?.resetRoot(to: OnboardingViewController())
            }
        ), animated: false)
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

final class CommentsViewController: BasicListViewController {
    init() {
        super.init(title: "Comments", rows: ["Clean and classy!", "Those rims are perfect.", "The orange detail is wild."])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class FansViewController: BasicListViewController {
    init() {
        super.init(title: "Followers", rows: ["Nolly", "Zara", "Jax", "Lyra", "Ofis"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class EditProfileViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Edit Profile", size: 20)
        let avatar = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 48
        avatar.clipsToBounds = true
        let name = textField("Cylith")
        let bio = textView("Dedicated to turning stock rides into high-performance, custom creations.")
        let save = SlantButton(title: "Save")
        save.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)
        [title, avatar, name, bio, save].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            avatar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatar.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 36),
            avatar.widthAnchor.constraint(equalToConstant: 96),
            avatar.heightAnchor.constraint(equalToConstant: 96),
            name.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            name.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            name.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 34),
            name.heightAnchor.constraint(equalToConstant: 52),
            bio.leadingAnchor.constraint(equalTo: name.leadingAnchor),
            bio.trailingAnchor.constraint(equalTo: name.trailingAnchor),
            bio.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 16),
            bio.heightAnchor.constraint(equalToConstant: 120),
            save.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            save.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            save.heightAnchor.constraint(equalToConstant: 50),
            save.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
    }

    private func textField(_ text: String) -> UITextField {
        let field = UITextField()
        field.text = text
        field.textColor = .white
        field.font = Theme.bodyFont(15)
        field.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        field.layer.cornerRadius = 4
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        field.leftViewMode = .always
        return field
    }

    private func textView(_ text: String) -> UITextView {
        let view = UITextView()
        view.text = text
        view.textColor = .white
        view.font = Theme.bodyFont(15)
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.layer.cornerRadius = 4
        return view
    }

    @objc private func saveTapped() {
        navigationController?.popViewController(animated: true)
    }
}

final class OtherProfileViewController: ProfileLikeViewController {
    init() {
        super.init(screenTitle: "Nolly", showEdit: false)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

class ProfileLikeViewController: BaseViewController {
    private let screenTitle: String
    private let showEdit: Bool

    init(screenTitle: String, showEdit: Bool) {
        self.screenTitle = screenTitle
        self.showEdit = showEdit
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let bg = UIImageView(image: UIImage(named: "rider_scene_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.58
        view.insertSubview(bg, at: 1)
        bg.translatesAutoresizingMaskIntoConstraints = false
        let avatar = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 44
        avatar.clipsToBounds = true
        let name = titleLabel(screenTitle, size: 24)
        let follow = SlantButton(title: showEdit ? "Edit" : "+ Follow")
        follow.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        let bio = bodyLabel("12 Following        123 Followers\nDedicated to turning stock rides into high-performance, custom creations.", size: 16, color: .white, lines: 3)
        [avatar, name, follow, bio].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.heightAnchor.constraint(equalToConstant: 305),
            avatar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            avatar.topAnchor.constraint(equalTo: view.topAnchor, constant: 224),
            avatar.widthAnchor.constraint(equalToConstant: 88),
            avatar.heightAnchor.constraint(equalToConstant: 88),
            name.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 18),
            name.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            follow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            follow.centerYAnchor.constraint(equalTo: name.centerYAnchor),
            follow.widthAnchor.constraint(equalToConstant: 96),
            follow.heightAnchor.constraint(equalToConstant: 36),
            bio.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bio.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bio.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 22)
        ])
    }

    @objc private func actionTapped() {
        if showEdit {
            navigationController?.pushViewController(EditProfileViewController(), animated: true)
        } else {
            presentInfo(title: "Followed", message: "Follow state updated locally.")
        }
    }
}

final class ReportBlockViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Report / Block", size: 20)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        ["Political sensitivity", "Violent pornography", "Advertising harassment", "Other", "Block User"].forEach { text in
            let button = UIButton(type: .system)
            button.backgroundColor = .black
            button.layer.cornerRadius = 4
            button.setTitle(text, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.titleLabel?.font = Theme.bodyFont(15)
            if text == "Block User" { button.addTarget(self, action: #selector(block), for: .touchUpInside) }
            stack.addArrangedSubview(button)
            button.heightAnchor.constraint(equalToConstant: 56).isActive = true
        }
        view.addSubview(title)
        view.addSubview(stack)
        title.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 34)
        ])
    }

    @objc private func block() {
        var blocked = AppState.shared.blockedUsers
        if !blocked.contains("Nolly") { blocked.append("Nolly") }
        AppState.shared.blockedUsers = blocked
        presentInfo(title: "Blocked", message: "This user has been added to the local blocklist.")
    }
}

final class GroupMoreViewController: BasicListViewController {
    init() {
        super.init(title: "Ride Group", rows: ["Members 128", "Create Group Chat", "Mute Notifications", "Leave Room"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CreateGroupChatViewController: BasicListViewController {
    init() {
        super.init(title: "Create Group Chat", rows: ["Nolly", "Zara", "Jax", "Lyra", "Create"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class VideoCallViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let image = UIImageView(image: UIImage(named: "rider_scene_clean"))
        image.contentMode = .scaleAspectFill
        image.alpha = 0.74
        let title = titleLabel("Video Call", size: 28)
        let subtitle = bodyLabel("Local preview placeholder", size: 16, color: .white)
        let hangup = UIButton(type: .system)
        hangup.backgroundColor = Theme.orange
        hangup.tintColor = .black
        hangup.setImage(UIImage(systemName: "phone.down.fill"), for: .normal)
        hangup.layer.cornerRadius = 28
        hangup.addTarget(self, action: #selector(endCall), for: .touchUpInside)
        [image, title, subtitle, hangup].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 110),
            subtitle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            hangup.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hangup.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            hangup.widthAnchor.constraint(equalToConstant: 56),
            hangup.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    @objc private func endCall() {
        navigationController?.popViewController(animated: true)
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

class BasicListViewController: BaseViewController {
    private let screenTitle: String
    private let rows: [String]

    init(title: String, rows: [String]) {
        screenTitle = title
        self.rows = rows
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let title = titleLabel(screenTitle, size: 20)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        rows.forEach {
            let label = PaddingLabel()
            label.text = $0
            label.textColor = .white
            label.backgroundColor = .black
            label.font = Theme.bodyFont(15)
            label.layer.cornerRadius = 4
            label.clipsToBounds = true
            stack.addArrangedSubview(label)
            label.heightAnchor.constraint(equalToConstant: 54).isActive = true
        }
        [title, stack].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 58),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 34)
        ])
    }
}

final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }
}

final class GradientOverlayView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [
            UIColor.black.withAlphaComponent(0.05).cgColor,
            UIColor.black.withAlphaComponent(0.18).cgColor,
            UIColor.black.withAlphaComponent(0.72).cgColor
        ]
        gradient.locations = [0, 0.6, 1]
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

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

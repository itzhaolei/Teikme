import UIKit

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


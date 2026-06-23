import UIKit

final class OnboardingViewController: BaseViewController {
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let hero = UIImageView(image: UIImage(named: "guide_page_bg"))
        hero.contentMode = .scaleAspectFit
        view.addSubview(hero)
        hero.translatesAutoresizingMaskIntoConstraints = false

        let shade = GradientOverlayView()
        view.addSubview(shade)
        shade.translatesAutoresizingMaskIntoConstraints = false

        let appMark = UIImageView(image: UIImage(named: "Icon"))
        appMark.contentMode = .scaleAspectFill
        appMark.layer.cornerRadius = 18
        appMark.clipsToBounds = true
        view.addSubview(appMark)
        appMark.translatesAutoresizingMaskIntoConstraints = false

        let headline = titleLabel("FOR THOSE WHO\nDRIVE DIFFERENT", size: 23, lines: 2)
        view.addSubview(headline)
        headline.translatesAutoresizingMaskIntoConstraints = false

        let button = SlantButton(title: "Get Started")
        button.slant = 0
        button.showsInnerLine = true
        button.addTarget(self, action: #selector(start), for: .touchUpInside)
        view.addSubview(button)
        button.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            // The design frame uses x: 90, y: -79, size: 1086 × 1086.
            hero.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: -200),
            hero.topAnchor.constraint(equalTo: view.topAnchor, constant: 0),
            hero.widthAnchor.constraint(equalToConstant: 1086),
            hero.heightAnchor.constraint(equalTo: hero.widthAnchor),
            shade.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            shade.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            shade.topAnchor.constraint(equalTo: view.topAnchor),
            shade.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            appMark.leadingAnchor.constraint(equalTo: headline.leadingAnchor),
            appMark.bottomAnchor.constraint(equalTo: headline.topAnchor, constant: -22),
            appMark.widthAnchor.constraint(equalToConstant: 100),
            appMark.heightAnchor.constraint(equalToConstant: 100),
            headline.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            headline.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -42),
            headline.bottomAnchor.constraint(equalTo: button.topAnchor, constant: -26),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
    }

    @objc private func start() {
        UIApplication.shared.topNavigationController?.pushViewController(LoginViewController(), animated: true)
    }
}

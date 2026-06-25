import UIKit

final class MainTabBarController: UITabBarController, UINavigationControllerDelegate {
    private let pill = UIView()
    private let homeButton = CustomTabButton(kind: .home)
    private let profileButton = CustomTabButton(kind: .inbox)
    private let plusButton = UIButton(type: .custom)
    private let centerIcon = UIImageView()

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        viewControllers = [
            HomeViewController(),
            ProfileViewController()
        ]
        tabBar.isHidden = true
        navigationController?.delegate = self
        setupCustomTab()
        selectTab(0)
        viewControllers?.forEach { $0.view.backgroundColor = .clear }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
        navigationController?.delegate = self
        updateTabVisibility(animated: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        updateTabVisibility(animated: false)
    }

    override var selectedIndex: Int {
        didSet { updateSelection() }
    }

    private func setupCustomTab() {
        pill.backgroundColor = .white
        pill.layer.cornerRadius = 28
        pill.layer.shadowColor = UIColor.black.cgColor
        pill.layer.shadowOpacity = 0.18
        pill.layer.shadowRadius = 14
        pill.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.addSubview(pill)
        pill.translatesAutoresizingMaskIntoConstraints = false

        configureTabButton(homeButton, tag: 0)
        configureTabButton(profileButton, tag: 1)
        configurePlusButton()

        [homeButton, profileButton, plusButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            pill.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pill.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -5),
            pill.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 41),
            pill.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -41),
            pill.heightAnchor.constraint(equalToConstant: 56),
            plusButton.centerXAnchor.constraint(equalTo: pill.centerXAnchor),
            plusButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor, constant: -16),
            plusButton.widthAnchor.constraint(equalToConstant: 50),
            plusButton.heightAnchor.constraint(equalToConstant: 50),
            homeButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            homeButton.leadingAnchor.constraint(equalTo: pill.leadingAnchor, constant: 36),
            homeButton.widthAnchor.constraint(equalToConstant: 44),
            homeButton.heightAnchor.constraint(equalToConstant: 44),
            profileButton.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            profileButton.trailingAnchor.constraint(equalTo: pill.trailingAnchor, constant: -36),
            profileButton.widthAnchor.constraint(equalToConstant: 44),
            profileButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func configureTabButton(_ button: CustomTabButton, tag: Int) {
        button.tag = tag
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
    }

    private func configurePlusButton() {
        plusButton.backgroundColor = Theme.orange
        plusButton.layer.cornerRadius = 25
        plusButton.layer.borderWidth = 3
        plusButton.layer.borderColor = UIColor.white.cgColor
        plusButton.clipsToBounds = false
        plusButton.addTarget(self, action: #selector(openCreate), for: .touchUpInside)

        centerIcon.image = UIImage(systemName: "plus")
        centerIcon.tintColor = .black
        centerIcon.contentMode = .scaleAspectFit
        centerIcon.isUserInteractionEnabled = false
        plusButton.addSubview(centerIcon)
        centerIcon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            centerIcon.centerXAnchor.constraint(equalTo: plusButton.centerXAnchor),
            centerIcon.centerYAnchor.constraint(equalTo: plusButton.centerYAnchor),
            centerIcon.widthAnchor.constraint(equalToConstant: 20),
            centerIcon.heightAnchor.constraint(equalToConstant: 20)
        ])
    }

    @objc private func tabTapped(_ sender: UIControl) {
        selectTab(sender.tag)
    }

    func showProfileTab() {
        selectTab(1)
    }

    private func selectTab(_ index: Int) {
        selectedIndex = index
        updateSelection()
    }

    private func updateSelection() {
        homeButton.isTabSelected = selectedIndex == 0
        profileButton.isTabSelected = selectedIndex == 1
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
        let shouldHide = (navigationController?.viewControllers.count ?? 1) > 1
        let tabViews = [pill, homeButton, profileButton, plusButton]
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

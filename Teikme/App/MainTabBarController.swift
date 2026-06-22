import UIKit

final class MainTabBarController: UITabBarController, UINavigationControllerDelegate {
    private let pill = UIView()
    private let plusHalo = TabPlusHaloView()
    private let centerCutout = UIView()
    private let homeButton = CustomTabButton(kind: .home)
    private let messageButton = CustomTabButton(kind: .message)
    private let plusButton = UIControl()
    private let plusMark = PlusMarkView()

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

        configureTabButton(homeButton, tag: 0)
        configureTabButton(messageButton, tag: 1)
        configurePlusButton()

        [homeButton, messageButton, centerCutout, plusHalo, plusButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.bringSubviewToFront(centerCutout)
        view.bringSubviewToFront(plusHalo)
        view.bringSubviewToFront(plusButton)

        NSLayoutConstraint.activate([
            pill.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pill.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -5),
            pill.widthAnchor.constraint(equalToConstant: 256),
            pill.heightAnchor.constraint(equalToConstant: 60),
            centerCutout.centerXAnchor.constraint(equalTo: pill.centerXAnchor),
            centerCutout.centerYAnchor.constraint(equalTo: pill.centerYAnchor, constant: -16),
            centerCutout.widthAnchor.constraint(equalToConstant: 78),
            centerCutout.heightAnchor.constraint(equalToConstant: 78),
            plusHalo.centerXAnchor.constraint(equalTo: pill.centerXAnchor),
            plusHalo.centerYAnchor.constraint(equalTo: pill.centerYAnchor, constant: -16),
            plusHalo.widthAnchor.constraint(equalToConstant: 76),
            plusHalo.heightAnchor.constraint(equalToConstant: 76),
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

    private func configureTabButton(_ button: CustomTabButton, tag: Int) {
        button.tag = tag
        button.addTarget(self, action: #selector(tabTapped(_:)), for: .touchUpInside)
    }

    private func configurePlusButton() {
        centerCutout.backgroundColor = .white
        centerCutout.layer.cornerRadius = 39
        centerCutout.isUserInteractionEnabled = false

        plusButton.backgroundColor = Theme.orange
        plusButton.layer.cornerRadius = 31
        plusButton.layer.shadowColor = UIColor.black.cgColor
        plusButton.layer.shadowOpacity = 0.11
        plusButton.layer.shadowRadius = 5
        plusButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        plusButton.addTarget(self, action: #selector(openCreate), for: .touchUpInside)
        plusMark.backgroundColor = .clear
        plusMark.strokeColor = .black
        plusMark.lineWidth = 2.8
        plusButton.addSubview(plusMark)
        plusMark.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            plusMark.centerXAnchor.constraint(equalTo: plusButton.centerXAnchor),
            plusMark.centerYAnchor.constraint(equalTo: plusButton.centerYAnchor),
            plusMark.widthAnchor.constraint(equalToConstant: 30),
            plusMark.heightAnchor.constraint(equalToConstant: 30)
        ])
    }

    @objc private func tabTapped(_ sender: UIControl) {
        selectTab(sender.tag)
    }

    private func selectTab(_ index: Int) {
        selectedIndex = index
        updateSelection()
    }

    private func updateSelection() {
        homeButton.isTabSelected = selectedIndex == 0
        messageButton.isTabSelected = selectedIndex == 1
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
        let tabViews = [pill, centerCutout, plusHalo, homeButton, messageButton, plusButton]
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

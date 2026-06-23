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
            HomeViewController(),
            MessagesViewController(),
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
            pill.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 41),
            pill.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -41),
            pill.heightAnchor.constraint(equalToConstant: 56),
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
        centerCutout.backgroundColor = .clear
        centerCutout.layer.cornerRadius = 39
        centerCutout.isUserInteractionEnabled = false

        plusHalo.backgroundColor = .clear
        plusButton.backgroundColor = Theme.orange
        plusButton.layer.cornerRadius = 31
        plusButton.layer.borderColor = UIColor.white.cgColor
        plusButton.layer.borderWidth = 3
        plusButton.layer.shadowOpacity = 0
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
        let shouldHide = (navigationController?.viewControllers.count ?? 1) > 1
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

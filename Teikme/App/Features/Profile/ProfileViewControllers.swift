import UIKit

final class ProfileViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            rightImage: UIImage(named: "profile_settings_icon")?.withRenderingMode(.alwaysOriginal),
            onRightTap: { [weak self] in self?.openSettings() }
        )

        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 120, right: 0)
        view.addSubview(scrollView)
        scrollView.translatesAutoresizingMaskIntoConstraints = false

        let contentView = UIView()
        scrollView.addSubview(contentView)
        contentView.translatesAutoresizingMaskIntoConstraints = false

        let avatar = UIImageView(image: UIImage(named: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 44
        avatar.clipsToBounds = true
        let name = titleLabel("Cylith", size: 24)
        let stats = statsLabel()
        stats.isUserInteractionEnabled = true
        stats.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openFans)))
        let bio = bodyLabel("Dedicated to turning stock rides into\nhigh-performance, custom creations.", size: 16, color: .white, lines: 2)
        let wallet = walletCard()
        let works = titleLabel("Works", size: 16)
        let worksIndicator = UIImageView(image: UIImage(named: "category_indicator"))
        worksIndicator.contentMode = .scaleAspectFit
        let post = HomeViewController().postCardForProfile()

        [avatar, name, stats, bio, wallet, works, worksIndicator, post].forEach {
            contentView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            avatar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            avatar.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 224),
            avatar.widthAnchor.constraint(equalToConstant: 88),
            avatar.heightAnchor.constraint(equalToConstant: 88),
            name.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 18),
            name.centerYAnchor.constraint(equalTo: avatar.centerYAnchor, constant: -2),
            stats.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stats.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 17),
            stats.heightAnchor.constraint(equalToConstant: 20),
            bio.leadingAnchor.constraint(equalTo: stats.leadingAnchor),
            bio.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            bio.topAnchor.constraint(equalTo: stats.bottomAnchor, constant: 18),
            wallet.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            wallet.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            wallet.topAnchor.constraint(equalTo: bio.bottomAnchor, constant: 18),
            wallet.heightAnchor.constraint(equalToConstant: 98),
            works.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            works.topAnchor.constraint(equalTo: wallet.bottomAnchor, constant: 26),
            worksIndicator.leadingAnchor.constraint(equalTo: works.leadingAnchor),
            worksIndicator.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 4),
            worksIndicator.widthAnchor.constraint(equalToConstant: 78),
            worksIndicator.heightAnchor.constraint(equalToConstant: 9),
            post.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            post.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            post.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 20),
            post.heightAnchor.constraint(equalToConstant: 292),
            post.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        wallet.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWallet)))
    }

    private func statsLabel() -> UILabel {
        let label = UILabel()
        let text = NSMutableAttributedString(
            string: "12 Following        123 Followers",
            attributes: [
                .font: Theme.bodyFont(16),
                .foregroundColor: UIColor.white
            ]
        )
        text.addAttributes([.font: Theme.titleFont(16)], range: NSRange(location: 0, length: 2))
        if let range = text.string.range(of: "123") {
            text.addAttributes([.font: Theme.titleFont(16)], range: NSRange(range, in: text.string))
        }
        label.attributedText = text
        return label
    }

    private func walletCard() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        card.clipsToBounds = true
        let label = titleLabel("Wallet\n\(AppState.shared.walletBalance)", size: 20, lines: 2)
        let arrow = CheckeredArrowView()
        let orangeCircle = UIView()
        orangeCircle.backgroundColor = Theme.orange
        orangeCircle.layer.cornerRadius = 73
        orangeCircle.layer.borderWidth = 1.2
        orangeCircle.layer.borderColor = Theme.orange.cgColor
        let diamond = FacetedDiamondView()
        [label, arrow, orangeCircle, diamond].forEach {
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
            orangeCircle.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: 54),
            orangeCircle.topAnchor.constraint(equalTo: card.topAnchor, constant: 7),
            orangeCircle.widthAnchor.constraint(equalToConstant: 146),
            orangeCircle.heightAnchor.constraint(equalToConstant: 146),
            diamond.centerXAnchor.constraint(equalTo: orangeCircle.centerXAnchor, constant: -18),
            diamond.topAnchor.constraint(equalTo: card.topAnchor, constant: 7),
            diamond.widthAnchor.constraint(equalToConstant: 64),
            diamond.heightAnchor.constraint(equalToConstant: 82)
        ])
        return card
    }

    @objc private func openWallet() { UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true) }
    @objc private func openSettings() { UIApplication.shared.topNavigationController?.pushViewController(SettingsViewController(), animated: true) }
    @objc private func openFans() { UIApplication.shared.topNavigationController?.pushViewController(FansViewController(), animated: true) }
    @objc private func openEditProfile() { UIApplication.shared.topNavigationController?.pushViewController(EditProfileViewController(), animated: true) }
}

private extension HomeViewController {
    func postCardForProfile() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.clipsToBounds = true
        let image = UIImageView(image: UIImage(named: "room_modders_background"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let moreButton = UIButton(type: .custom)
        moreButton.backgroundColor = .black
        moreButton.layer.cornerRadius = 16
        moreButton.clipsToBounds = true
        let pause = UIView()
        pause.backgroundColor = Theme.orange
        let pause2 = UIView()
        pause2.backgroundColor = Theme.orange
        let caption = bodyLabel("When performance meets luxury – the\nultimate car upgrade.", size: 15, color: .white, lines: 2)
        [image, caption, moreButton].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [pause, pause2].forEach {
            moreButton.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            image.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            image.heightAnchor.constraint(equalToConstant: 160),
            moreButton.trailingAnchor.constraint(equalTo: image.trailingAnchor, constant: -34),
            moreButton.bottomAnchor.constraint(equalTo: image.bottomAnchor, constant: 16),
            moreButton.widthAnchor.constraint(equalToConstant: 32),
            moreButton.heightAnchor.constraint(equalToConstant: 32),
            pause.trailingAnchor.constraint(equalTo: moreButton.centerXAnchor, constant: -2),
            pause.centerYAnchor.constraint(equalTo: moreButton.centerYAnchor),
            pause.widthAnchor.constraint(equalToConstant: 3),
            pause.heightAnchor.constraint(equalToConstant: 8),
            pause2.leadingAnchor.constraint(equalTo: moreButton.centerXAnchor, constant: 2),
            pause2.centerYAnchor.constraint(equalTo: moreButton.centerYAnchor),
            pause2.widthAnchor.constraint(equalToConstant: 3),
            pause2.heightAnchor.constraint(equalToConstant: 8),
            caption.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            caption.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            caption.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 16)
        ])
        return card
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
        UIApplication.shared.topNavigationController?.popViewController(animated: true)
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
            UIApplication.shared.topNavigationController?.pushViewController(EditProfileViewController(), animated: true)
        } else {
            presentInfo(title: "Followed", message: "Follow state updated locally.")
        }
    }
}

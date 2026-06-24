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

        let headerBackground = UIImageView(image: UIImage(named: "profile_header_background"))
        headerBackground.contentMode = .scaleAspectFill
        headerBackground.clipsToBounds = true
        let headerGradient = ProfileHeaderGradientView()
        let profileIdentityView = UIView()
        let avatar = UIImageView(image: UIImage(named: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 44
        avatar.clipsToBounds = true
        let name = titleLabel("Cylith", size: 24)
        let stats = makeStatsView()
        let bio = bodyLabel("Dedicated to turning stock rides into\nhigh-performance, custom creations.", size: 16, color: .white, lines: 2)
        let wallet = walletCard()
        let works = titleLabel("Works", size: 16)
        let worksIndicator = UIImageView(image: UIImage(named: "category_indicator"))
        worksIndicator.contentMode = .scaleAspectFit
        let post = FeedPostCardView(
            imageName: "works_first_cover",
            author: "Nolly",
            caption: "When performance meets luxury – the ultimate car upgrade. 🔧✨",
            likes: 123
        ) { [weak self] in
            self?.openPostDetail()
        }

        [headerBackground, headerGradient, profileIdentityView, stats, bio, wallet, works, worksIndicator, post].forEach {
            contentView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [avatar, name].forEach {
            profileIdentityView.addSubview($0)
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
            headerBackground.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            headerBackground.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            headerBackground.topAnchor.constraint(equalTo: contentView.topAnchor),
            headerBackground.heightAnchor.constraint(equalToConstant: 279),
            headerGradient.leadingAnchor.constraint(equalTo: headerBackground.leadingAnchor),
            headerGradient.trailingAnchor.constraint(equalTo: headerBackground.trailingAnchor),
            headerGradient.topAnchor.constraint(equalTo: headerBackground.topAnchor),
            headerGradient.bottomAnchor.constraint(equalTo: headerBackground.bottomAnchor),
            profileIdentityView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            profileIdentityView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            profileIdentityView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 224),
            profileIdentityView.heightAnchor.constraint(equalToConstant: 88),
            avatar.leadingAnchor.constraint(equalTo: profileIdentityView.leadingAnchor),
            avatar.topAnchor.constraint(equalTo: profileIdentityView.topAnchor),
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
            post.heightAnchor.constraint(equalToConstant: 326),
            post.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        profileIdentityView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openEditProfile)))
        wallet.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWallet)))
    }

    private func makeStatsView() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 28
        stack.alignment = .center

        let following = statsButton(count: "12", label: "Following")
        following.addTarget(self, action: #selector(openFollowing), for: .touchUpInside)

        let followers = statsButton(count: "123", label: "Followers")
        followers.addTarget(self, action: #selector(openFollowers), for: .touchUpInside)

        [following, followers].forEach { stack.addArrangedSubview($0) }
        return stack
    }

    private func statsButton(count: String, label: String) -> UIButton {
        let button = UIButton(type: .custom)
        let text = NSMutableAttributedString(
            string: "\(count) \(label)",
            attributes: [
                .font: Theme.bodyFont(16),
                .foregroundColor: UIColor.white
            ]
        )
        text.addAttributes([.font: Theme.titleFont(16)], range: NSRange(location: 0, length: count.count))
        button.setAttributedTitle(text, for: .normal)
        return button
    }

    private func walletCard() -> UIView {
        WalletBalanceBannerView(description: "Wallet", amount: AppState.shared.walletBalance)
    }

    @objc private func openWallet() { UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true) }
    @objc private func openSettings() { UIApplication.shared.topNavigationController?.pushViewController(SettingsViewController(), animated: true) }
    @objc private func openFollowing() { UIApplication.shared.topNavigationController?.pushViewController(FollowingViewController(), animated: true) }
    @objc private func openFollowers() { UIApplication.shared.topNavigationController?.pushViewController(FollowersViewController(), animated: true) }
    @objc private func openEditProfile() { UIApplication.shared.topNavigationController?.pushViewController(EditProfileViewController(), animated: true) }

    @objc private func openPostDetail() {
        UIApplication.shared.topNavigationController?.pushViewController(PostDetailViewController(), animated: true)
    }
}

final class FollowingViewController: UserActionListViewController {
    init() {
        super.init(title: "Following", users: ["Pyrlen", "Nolly", "Zara", "Jax", "Lyra"], actionTitle: "Unfollow")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class FollowersViewController: UserActionListViewController {
    init() {
        super.init(title: "Followers", users: ["Pyrlen", "Nolly", "Zara", "Jax", "Lyra"], actionTitle: "Chat")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class EditProfileViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "Edit",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let avatar = ProfilePhotoUploadView()
        let uploadLabel = bodyLabel("Upload profile photo", size: 15, color: .white)
        uploadLabel.font = Theme.titleFont(15)
        uploadLabel.textAlignment = .center

        let nameTitle = sectionLabel("name")
        let name = editField(placeholder: "Input your nick name")
        let bioTitle = sectionLabel("about me")
        let bio = editField(placeholder: "Input your nick name")
        let backgroundTitle = sectionLabel("Background image")
        let backgroundUpload = backgroundUploadView()

        let confirm = OutlineRectangleButton(title: "Confirm")
        confirm.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        [avatar, uploadLabel, nameTitle, name, bioTitle, bio, backgroundTitle, backgroundUpload, confirm].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            avatar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            avatar.topAnchor.constraint(equalTo: view.topAnchor, constant: 156),
            avatar.widthAnchor.constraint(equalToConstant: 92),
            avatar.heightAnchor.constraint(equalToConstant: 92),
            uploadLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            uploadLabel.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 13),

            nameTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameTitle.topAnchor.constraint(equalTo: view.topAnchor, constant: 310),
            name.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            name.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            name.topAnchor.constraint(equalTo: nameTitle.bottomAnchor, constant: 11),
            name.heightAnchor.constraint(equalToConstant: 50),

            bioTitle.leadingAnchor.constraint(equalTo: nameTitle.leadingAnchor),
            bioTitle.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 21),
            bio.leadingAnchor.constraint(equalTo: name.leadingAnchor),
            bio.trailingAnchor.constraint(equalTo: name.trailingAnchor),
            bio.topAnchor.constraint(equalTo: bioTitle.bottomAnchor, constant: 11),
            bio.heightAnchor.constraint(equalToConstant: 50),

            backgroundTitle.leadingAnchor.constraint(equalTo: nameTitle.leadingAnchor),
            backgroundTitle.topAnchor.constraint(equalTo: bio.bottomAnchor, constant: 21),
            backgroundUpload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            backgroundUpload.topAnchor.constraint(equalTo: backgroundTitle.bottomAnchor, constant: 10),
            backgroundUpload.widthAnchor.constraint(equalToConstant: 136),
            backgroundUpload.heightAnchor.constraint(equalToConstant: 136),

            confirm.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            confirm.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            confirm.heightAnchor.constraint(equalToConstant: 50),
            confirm.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -39)
        ])
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let label = bodyLabel(text, size: 15, color: .white)
        label.font = Theme.titleFont(15)
        return label
    }

    private func editField(placeholder: String) -> UITextField {
        let field = UITextField()
        field.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [
                .foregroundColor: UIColor.white.withAlphaComponent(0.38),
                .font: Theme.bodyFont(12)
            ]
        )
        field.textColor = .white
        field.font = Theme.bodyFont(12)
        field.backgroundColor = UIColor.white.withAlphaComponent(0.26)
        field.layer.cornerRadius = 4
        field.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 1))
        field.leftViewMode = .always
        return field
    }

    private func backgroundUploadView() -> UIView {
        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.cornerRadius = 4
        upload.layer.borderWidth = 2
        upload.layer.borderColor = Theme.orangeDark.cgColor
        upload.clipsToBounds = true

        let plus = PlusMarkView()
        plus.lineWidth = 3
        upload.addSubview(plus)
        plus.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            plus.centerXAnchor.constraint(equalTo: upload.centerXAnchor),
            plus.centerYAnchor.constraint(equalTo: upload.centerYAnchor),
            plus.widthAnchor.constraint(equalToConstant: 38),
            plus.heightAnchor.constraint(equalToConstant: 38)
        ])
        return upload
    }

    @objc private func saveTapped() {
        UIApplication.shared.topNavigationController?.popViewController(animated: true)
    }
}

private final class ProfilePhotoUploadView: UIView {
    private let badge = RefreshBadgeView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        addSubview(badge)
        badge.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            badge.widthAnchor.constraint(equalToConstant: 30),
            badge.heightAnchor.constraint(equalToConstant: 30),
            badge.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 3),
            badge.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 1)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        let circleRect = CGRect(x: 2, y: 0, width: 88, height: 88)
        Theme.orange.setFill()
        UIBezierPath(ovalIn: circleRect).fill()

        UIColor.white.setFill()
        UIBezierPath(ovalIn: CGRect(x: 35, y: 22, width: 22, height: 22)).fill()

        let body = UIBezierPath()
        body.move(to: CGPoint(x: 24, y: 66))
        body.addCurve(to: CGPoint(x: 68, y: 66), controlPoint1: CGPoint(x: 27, y: 48), controlPoint2: CGPoint(x: 65, y: 48))
        body.addLine(to: CGPoint(x: 70, y: 68))
        body.addLine(to: CGPoint(x: 22, y: 68))
        body.close()
        body.fill()

        UIColor.black.setFill()
        let shadowHead = UIBezierPath(arcCenter: CGPoint(x: 48, y: 33), radius: 12, startAngle: -.pi / 2, endAngle: .pi / 2, clockwise: true)
        shadowHead.addLine(to: CGPoint(x: 48, y: 45))
        shadowHead.close()
        shadowHead.fill()

        let shadowBody = UIBezierPath()
        shadowBody.move(to: CGPoint(x: 46, y: 45))
        shadowBody.addCurve(to: CGPoint(x: 70, y: 68), controlPoint1: CGPoint(x: 61, y: 47), controlPoint2: CGPoint(x: 69, y: 56))
        shadowBody.addLine(to: CGPoint(x: 50, y: 68))
        shadowBody.addCurve(to: CGPoint(x: 54, y: 48), controlPoint1: CGPoint(x: 50, y: 60), controlPoint2: CGPoint(x: 51, y: 52))
        shadowBody.close()
        shadowBody.fill()
    }
}

private final class RefreshBadgeView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.cornerRadius = 5
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        UIColor.black.setStroke()
        let path = UIBezierPath(arcCenter: CGPoint(x: rect.midX, y: rect.midY), radius: 7, startAngle: -.pi * 0.15, endAngle: .pi * 1.35, clockwise: true)
        path.lineWidth = 1.7
        path.lineCapStyle = .round
        path.stroke()

        UIColor.black.setFill()
        let arrow = UIBezierPath()
        arrow.move(to: CGPoint(x: rect.midX + 8, y: rect.midY - 3))
        arrow.addLine(to: CGPoint(x: rect.midX + 3, y: rect.midY - 5))
        arrow.addLine(to: CGPoint(x: rect.midX + 5, y: rect.midY))
        arrow.close()
        arrow.fill()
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

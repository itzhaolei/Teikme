import UIKit

private let defaultRiderBio = "Dedicated to turning stock rides into\nhigh-performance, custom creations."
private let riderMediaFolderName = "rider_media"

private func riderVisualImage(reference: String?, fallback: String) -> UIImage? {
    guard let reference, !reference.isEmpty else {
        return UIImage(named: fallback)
    }

    if reference.hasPrefix("\(riderMediaFolderName)/"),
       let supportURL = try? FileManager.default.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
       ) {
        let fileURL = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(reference)
        if let image = UIImage(contentsOfFile: fileURL.path) {
            return image
        }
    }

    return UIImage(named: reference) ?? UIImage(named: fallback)
}

private func storeRiderVisual(_ image: UIImage, prefix: String) -> String? {
    let maximumSide: CGFloat = 1_400
    let sourceSize = image.size
    let scale = min(1, maximumSide / max(sourceSize.width, sourceSize.height))
    let outputImage: UIImage

    if scale < 1 {
        let targetSize = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        outputImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    } else {
        outputImage = image
    }

    guard let data = outputImage.jpegData(compressionQuality: 0.86),
          let supportURL = try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
          ) else {
        return nil
    }

    do {
        let folderURL = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(riderMediaFolderName, isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        let fileName = "\(prefix)_\(UUID().uuidString).jpg"
        try data.write(to: folderURL.appendingPathComponent(fileName), options: .atomic)
        return "\(riderMediaFolderName)/\(fileName)"
    } catch {
        return nil
    }
}

final class ProfileViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }
    private let headerBackground = UIImageView()
    private let avatar = UIImageView()
    private let name = UILabel()
    private let bio = UILabel()
    private let connectionsButton = UIButton(type: .custom)
    private let audienceButton = UIButton(type: .custom)
    private let creationsStack = UIStackView()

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

        headerBackground.contentMode = .scaleAspectFill
        headerBackground.clipsToBounds = true
        let headerGradient = ProfileHeaderGradientView()
        let profileIdentityView = UIView()
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 44
        avatar.clipsToBounds = true
        let stats = makeStatsView()
        name.numberOfLines = 1
        bio.textColor = .white
        bio.font = Theme.bodyFont(16)
        bio.numberOfLines = 2
        let wallet = walletCard()
        let works = titleLabel("Works", size: 16)
        let worksIndicator = UIImageView(image: UIImage(named: "category_indicator"))
        worksIndicator.contentMode = .scaleAspectFit
        creationsStack.axis = .vertical
        creationsStack.spacing = 16

        [headerBackground, headerGradient, profileIdentityView, stats, bio, wallet, works, worksIndicator, creationsStack].forEach {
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
            creationsStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            creationsStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            creationsStack.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 20),
            creationsStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
        profileIdentityView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openEditProfile)))
        wallet.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openWallet)))
        observeCreationChanges()
        reloadRiderIdentity()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadRiderIdentity()
    }

    private func reloadRiderIdentity() {
        let identity = AppState.shared.riderIdentity
        headerBackground.image = riderVisualImage(reference: identity.backgroundAsset, fallback: "profile_header_background")
        avatar.image = riderVisualImage(reference: identity.avatarAsset, fallback: "nolly_avatar")
        name.attributedText = Theme.attributedTitle(identity.displayAlias, size: 24)
        bio.text = identity.bioText.isEmpty ? defaultRiderBio : identity.bioText
        let stats = AppState.shared.riderStats
        configureStatsButton(connectionsButton, count: stats.outboundConnectionCount, label: "Following")
        configureStatsButton(audienceButton, count: stats.inboundConnectionCount, label: "Followers")
        reloadCreations()
    }

    private func reloadCreations() {
        creationsStack.arrangedSubviews.forEach {
            creationsStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let creations = AppState.shared.riderCreations
        guard !creations.isEmpty else {
            let emptyView = ProfileCreationsEmptyView()
            creationsStack.addArrangedSubview(emptyView)
            emptyView.heightAnchor.constraint(equalToConstant: 180).isActive = true
            return
        }

        creations.forEach { creation in
            let card = FeedEntryCardView(
                imageName: creation.imageResource,
                author: creation.displayAlias,
                caption: creation.copyText,
                acclaimCount: creation.acclaimCount
            ) { [weak self] in
                self?.openEntryDetail()
            }
            creationsStack.addArrangedSubview(card)
            card.heightAnchor.constraint(equalToConstant: 326).isActive = true
        }
    }

    private func observeCreationChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(creationsDidChange),
            name: .riderCreationsDidChange,
            object: nil
        )
    }

    @objc private func creationsDidChange() {
        reloadCreations()
    }

    private func makeStatsView() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 28
        stack.alignment = .center

        connectionsButton.addTarget(self, action: #selector(openConnections), for: .touchUpInside)

        audienceButton.addTarget(self, action: #selector(openAudience), for: .touchUpInside)

        [connectionsButton, audienceButton].forEach { stack.addArrangedSubview($0) }
        return stack
    }

    private func configureStatsButton(_ button: UIButton, count: Int, label: String) {
        let countText = "\(count)"
        let text = NSMutableAttributedString(
            string: "\(countText) \(label)",
            attributes: [
                .font: Theme.bodyFont(16),
                .foregroundColor: UIColor.white
            ]
        )
        text.addAttributes([.font: Theme.titleFont(16)], range: NSRange(location: 0, length: countText.count))
        button.setAttributedTitle(text, for: .normal)
    }

    private func walletCard() -> UIView {
        WalletBalanceBannerView(description: "Wallet", amount: AppState.shared.walletBalance)
    }

    @objc private func openWallet() { UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true) }
    @objc private func openSettings() { UIApplication.shared.topNavigationController?.pushViewController(SettingsViewController(), animated: true) }
    @objc private func openConnections() { UIApplication.shared.topNavigationController?.pushViewController(ConnectionsViewController(), animated: true) }
    @objc private func openAudience() { UIApplication.shared.topNavigationController?.pushViewController(AudienceViewController(), animated: true) }
    @objc private func openEditProfile() {
        let editor = EditProfileViewController()
        editor.onSaved = { [weak self] in
            self?.reloadRiderIdentity()
        }
        UIApplication.shared.topNavigationController?.pushViewController(editor, animated: true)
    }

    @objc private func openEntryDetail() {
        UIApplication.shared.topNavigationController?.pushViewController(EntryDetailViewController(), animated: true)
    }
}

private final class ProfileCreationsEmptyView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.black.withAlphaComponent(0.18)
        layer.cornerRadius = 4

        let icon = UIImageView(image: UIImage(systemName: "sparkles.rectangle.stack"))
        icon.tintColor = UIColor.white.withAlphaComponent(0.45)
        icon.contentMode = .scaleAspectFit

        let text = UILabel()
        text.text = "Create with AI CarFit and your works will appear here."
        text.textColor = UIColor.white.withAlphaComponent(0.72)
        text.font = Theme.bodyFont(14)
        text.textAlignment = .center
        text.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [icon, text])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 14

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 42),
            icon.heightAnchor.constraint(equalToConstant: 42),
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 28),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -28),
            text.widthAnchor.constraint(lessThanOrEqualToConstant: 260)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class ConnectionsViewController: MemberActionListViewController {
    init() {
        super.init(title: "Following", members: AppState.shared.outboundConnectionAliases, actionTitle: "Unfollow")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class AudienceViewController: MemberActionListViewController {
    init() {
        super.init(title: "Followers", members: AppState.shared.inboundConnectionAliases, actionTitle: "Chat")
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class EditProfileViewController: BaseViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    override var showsCustomBackButton: Bool { false }
    private enum VisualTarget {
        case avatar
        case background
    }

    private let avatar = ProfilePhotoUploadView()
    private let name = UITextField()
    private let bio = UITextField()
    private let backgroundUpload = ProfileBackgroundUploadView()
    private var selectedTarget: VisualTarget = .avatar
    private var selectedAvatarImage: UIImage?
    private var selectedBackgroundImage: UIImage?
    private var avatarReference: String?
    private var backgroundReference: String?
    var onSaved: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "Edit",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let uploadLabel = bodyLabel("Upload profile photo", size: 15, color: .white)
        uploadLabel.font = Theme.titleFont(15)
        uploadLabel.textAlignment = .center

        let nameTitle = sectionLabel("name")
        configureEditField(name, placeholder: "Input your nick name")
        let bioTitle = sectionLabel("about me")
        configureEditField(bio, placeholder: "Input your nick name")
        let backgroundTitle = sectionLabel("Background image")

        let confirm = OutlineRectangleButton(title: "Confirm")
        confirm.layer.borderWidth = 0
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
        avatar.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(avatarTapped)))
        backgroundUpload.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(backgroundTapped)))
        loadCurrentIdentity()
    }

    private func loadCurrentIdentity() {
        let identity = AppState.shared.riderIdentity
        name.text = identity.displayAlias
        bio.text = identity.bioText.isEmpty ? defaultRiderBio : identity.bioText
        avatarReference = identity.avatarAsset
        backgroundReference = identity.backgroundAsset
        avatar.setPhoto(riderVisualImage(reference: identity.avatarAsset, fallback: "nolly_avatar"))
        backgroundUpload.setPhoto(riderVisualImage(reference: identity.backgroundAsset, fallback: "profile_header_background"))
    }

    private func sectionLabel(_ text: String) -> UILabel {
        let label = bodyLabel(text, size: 15, color: .white)
        label.font = Theme.titleFont(15)
        return label
    }

    private func configureEditField(_ field: UITextField, placeholder: String) {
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
    }

    @objc private func avatarTapped() {
        selectedTarget = .avatar
        presentVisualSourceSheet()
    }

    @objc private func backgroundTapped() {
        selectedTarget = .background
        presentVisualSourceSheet()
    }

    private func presentVisualSourceSheet() {
        view.endEditing(true)
        let sheet = ProfileImageSourceSheetViewController(
            onLibrary: { [weak self] in self?.presentPicker(sourceType: .photoLibrary) },
            onCamera: { [weak self] in self?.presentPicker(sourceType: .camera) }
        )
        sheet.modalPresentationStyle = .overFullScreen
        present(sheet, animated: false)
    }

    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else {
            presentInfo(title: "", copy: "Camera is not available.")
            return
        }
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = true
        picker.delegate = self
        present(picker, animated: true)
    }

    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        let image = (info[.editedImage] as? UIImage) ?? (info[.originalImage] as? UIImage)
        picker.dismiss(animated: true) { [weak self] in
            guard let self, let image else { return }
            switch self.selectedTarget {
            case .avatar:
                self.selectedAvatarImage = image
                self.avatar.setPhoto(image)
            case .background:
                self.selectedBackgroundImage = image
                self.backgroundUpload.setPhoto(image)
            }
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }

    @objc private func saveTapped() {
        let displayAlias = (name.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !displayAlias.isEmpty else {
            presentInfo(title: "", copy: "Please enter your name.")
            return
        }

        runAfterCenterLoading { [weak self] in
            guard let self else { return }
            if let selectedAvatarImage = self.selectedAvatarImage {
                self.avatarReference = storeRiderVisual(selectedAvatarImage, prefix: "avatar") ?? self.avatarReference
            }
            if let selectedBackgroundImage = self.selectedBackgroundImage {
                self.backgroundReference = storeRiderVisual(selectedBackgroundImage, prefix: "background") ?? self.backgroundReference
            }

            let saved = AppState.shared.updateRiderIdentity(
                displayAlias: displayAlias,
                bioText: (self.bio.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines),
                avatarAsset: self.avatarReference,
                backgroundAsset: self.backgroundReference
            )
            guard saved else {
                self.presentInfo(title: "", copy: "Save failed. Please try another name.")
                return
            }

            self.onSaved?()
            self.navigationController?.popViewController(animated: true)
        }
    }
}

private final class ProfileImageSourceSheetViewController: UIViewController {
    private let onLibrary: () -> Void
    private let onCamera: () -> Void
    private let dimmingView = UIView()
    private let panel = UIView()

    init(onLibrary: @escaping () -> Void, onCamera: @escaping () -> Void) {
        self.onLibrary = onLibrary
        self.onCamera = onCamera
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .overFullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(cancelTapped))
        dimmingView.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        dimmingView.addGestureRecognizer(dismissTap)

        panel.backgroundColor = UIColor(red: 0.68, green: 0.54, blue: 0.43, alpha: 1)
        panel.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        panel.layer.cornerRadius = 10
        panel.clipsToBounds = true

        let library = optionButton("相册", action: #selector(libraryTapped))
        let camera = optionButton("相机", action: #selector(cameraTapped))
        let cancel = optionButton("取消", action: #selector(cancelTapped))

        let stack = UIStackView(arrangedSubviews: [library, camera, cancel])
        stack.axis = .vertical
        stack.spacing = 1

        view.addSubview(dimmingView)
        view.addSubview(panel)
        panel.addSubview(stack)
        dimmingView.translatesAutoresizingMaskIntoConstraints = false
        panel.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            dimmingView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            dimmingView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            dimmingView.topAnchor.constraint(equalTo: view.topAnchor),
            dimmingView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            panel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            panel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            panel.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: panel.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: panel.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: panel.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -14),
            library.heightAnchor.constraint(equalToConstant: 50),
            camera.heightAnchor.constraint(equalToConstant: 50),
            cancel.heightAnchor.constraint(equalToConstant: 50)
        ])

        dimmingView.alpha = 0
        panel.transform = CGAffineTransform(translationX: 0, y: 260)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseOut]) {
            self.dimmingView.alpha = 1
            self.panel.transform = .identity
        }
    }

    private func optionButton(_ title: String, action: Selector) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.layer.cornerRadius = 4
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = Theme.titleFont(16)
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func libraryTapped() {
        dismissSheet(completion: onLibrary)
    }

    @objc private func cameraTapped() {
        dismissSheet(completion: onCamera)
    }

    @objc private func cancelTapped() {
        dismissSheet()
    }

    private func dismissSheet(completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn]) {
            self.dimmingView.alpha = 0
            self.panel.transform = CGAffineTransform(
                translationX: 0,
                y: self.panel.bounds.height + self.view.safeAreaInsets.bottom + 20
            )
        } completion: { _ in
            self.dismiss(animated: false, completion: completion)
        }
    }
}

private final class ProfilePhotoUploadView: UIView {
    private let photoView = UIImageView()
    private let avatarIcon = UIImageView(image: UIImage(named: "edit_profile_avatar_icon"))
    private let refreshBadge = UIView()
    private let refreshIcon = UIImageView(image: UIImage(named: "edit_profile_refresh_icon"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        layer.cornerRadius = 44

        photoView.contentMode = .scaleAspectFill
        photoView.layer.cornerRadius = 44
        photoView.clipsToBounds = true
        photoView.isHidden = true
        avatarIcon.contentMode = .scaleAspectFit

        refreshBadge.backgroundColor = .white
        refreshBadge.layer.cornerRadius = 4
        refreshBadge.clipsToBounds = true

        refreshIcon.contentMode = .scaleAspectFit

        addSubview(photoView)
        addSubview(avatarIcon)
        addSubview(refreshBadge)
        refreshBadge.addSubview(refreshIcon)
        photoView.translatesAutoresizingMaskIntoConstraints = false
        avatarIcon.translatesAutoresizingMaskIntoConstraints = false
        refreshBadge.translatesAutoresizingMaskIntoConstraints = false
        refreshIcon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            photoView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 2),
            photoView.topAnchor.constraint(equalTo: topAnchor),
            photoView.widthAnchor.constraint(equalToConstant: 88),
            photoView.heightAnchor.constraint(equalToConstant: 88),

            avatarIcon.centerXAnchor.constraint(equalTo: centerXAnchor),
            avatarIcon.centerYAnchor.constraint(equalTo: centerYAnchor, constant: 1),
            avatarIcon.widthAnchor.constraint(equalToConstant: 46),
            avatarIcon.heightAnchor.constraint(equalToConstant: 46),

            refreshBadge.widthAnchor.constraint(equalToConstant: 30),
            refreshBadge.heightAnchor.constraint(equalToConstant: 30),
            refreshBadge.trailingAnchor.constraint(equalTo: trailingAnchor, constant: 3),
            refreshBadge.bottomAnchor.constraint(equalTo: bottomAnchor, constant: 1),

            refreshIcon.centerXAnchor.constraint(equalTo: refreshBadge.centerXAnchor),
            refreshIcon.centerYAnchor.constraint(equalTo: refreshBadge.centerYAnchor),
            refreshIcon.widthAnchor.constraint(equalToConstant: 21),
            refreshIcon.heightAnchor.constraint(equalToConstant: 21)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setPhoto(_ image: UIImage?) {
        photoView.image = image
        photoView.isHidden = image == nil
        avatarIcon.isHidden = image != nil
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard photoView.isHidden else { return }
        let circleRect = CGRect(x: 2, y: 0, width: 88, height: 88)
        Theme.orange.setFill()
        UIBezierPath(ovalIn: circleRect).fill()
    }
}

private final class ProfileBackgroundUploadView: UIView {
    private let photoView = UIImageView()
    private let innerBorder = UIView()
    private let plus = UIImageView(image: UIImage(named: "edit_profile_add_icon"))

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.orange
        layer.cornerRadius = 4
        clipsToBounds = true

        photoView.contentMode = .scaleAspectFill
        photoView.clipsToBounds = true
        photoView.isHidden = true

        innerBorder.isUserInteractionEnabled = false
        innerBorder.backgroundColor = .clear
        innerBorder.layer.cornerRadius = 4
        innerBorder.layer.borderWidth = 1
        innerBorder.layer.borderColor = UIColor.black.cgColor

        plus.contentMode = .scaleAspectFit
        [photoView, innerBorder, plus].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            photoView.leadingAnchor.constraint(equalTo: leadingAnchor),
            photoView.trailingAnchor.constraint(equalTo: trailingAnchor),
            photoView.topAnchor.constraint(equalTo: topAnchor),
            photoView.bottomAnchor.constraint(equalTo: bottomAnchor),

            innerBorder.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 5),
            innerBorder.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -5),
            innerBorder.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            innerBorder.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -5),

            plus.centerXAnchor.constraint(equalTo: centerXAnchor),
            plus.centerYAnchor.constraint(equalTo: centerYAnchor),
            plus.widthAnchor.constraint(equalToConstant: 36),
            plus.heightAnchor.constraint(equalToConstant: 36)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setPhoto(_ image: UIImage?) {
        photoView.image = image
        photoView.isHidden = image == nil
        plus.isHidden = image != nil
    }
}

final class OtherProfileViewController: BaseViewController {
    init() {
        super.init(nibName: nil, bundle: nil)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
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
        let name = titleLabel("Nolly", size: 24)
        let stats = makeStatsView()
        let bio = bodyLabel("Dedicated to turning stock rides into\nhigh-performance, custom creations.", size: 16, color: .white, lines: 2)
        let actionBar = otherProfileActionBar()
        let works = titleLabel("Works", size: 16)
        let worksIndicator = UIImageView(image: UIImage(named: "category_indicator"))
        worksIndicator.contentMode = .scaleAspectFit
        let entry = FeedEntryCardView(
            imageName: "works_first_cover",
            author: "Nolly",
            caption: "When performance meets luxury – the ultimate car upgrade. 🔧✨",
            acclaimCount: 123
        ) { [weak self] in
            self?.openEntryDetail()
        }

        [headerBackground, headerGradient, profileIdentityView, stats, bio, actionBar, works, worksIndicator, entry].forEach {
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
            actionBar.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            actionBar.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            actionBar.topAnchor.constraint(equalTo: bio.bottomAnchor, constant: 18),
            actionBar.heightAnchor.constraint(equalToConstant: 54),
            works.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            works.topAnchor.constraint(equalTo: actionBar.bottomAnchor, constant: 26),
            worksIndicator.leadingAnchor.constraint(equalTo: works.leadingAnchor),
            worksIndicator.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 4),
            worksIndicator.widthAnchor.constraint(equalToConstant: 78),
            worksIndicator.heightAnchor.constraint(equalToConstant: 9),
            entry.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            entry.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            entry.topAnchor.constraint(equalTo: works.bottomAnchor, constant: 20),
            entry.heightAnchor.constraint(equalToConstant: 326),
            entry.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func makeStatsView() -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 28
        stack.alignment = .center

        let connections = statsButton(count: "12", label: "Following")
        let audience = statsButton(count: "123", label: "Followers")

        [connections, audience].forEach { stack.addArrangedSubview($0) }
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

    private func otherProfileActionBar() -> UIView {
        let bar = UIView()
        let connect = OtherProfileConnectButton()
        connect.addTarget(self, action: #selector(connectTapped(_:)), for: .touchUpInside)

        let remark = UIButton(type: .custom)
        remark.backgroundColor = .white
        remark.layer.cornerRadius = 4
        remark.setImage(UIImage(named: "entry_detail_remark_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        remark.imageView?.contentMode = .scaleAspectFit
        remark.addTarget(self, action: #selector(openDialog), for: .touchUpInside)

        [connect, remark].forEach {
            bar.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            connect.leadingAnchor.constraint(equalTo: bar.leadingAnchor),
            connect.topAnchor.constraint(equalTo: bar.topAnchor),
            connect.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            connect.trailingAnchor.constraint(equalTo: remark.leadingAnchor, constant: -8),
            remark.trailingAnchor.constraint(equalTo: bar.trailingAnchor),
            remark.topAnchor.constraint(equalTo: bar.topAnchor),
            remark.bottomAnchor.constraint(equalTo: bar.bottomAnchor),
            remark.widthAnchor.constraint(equalToConstant: 54)
        ])
        return bar
    }

    @objc private func openEntryDetail() {
        UIApplication.shared.topNavigationController?.pushViewController(EntryDetailViewController(), animated: true)
    }

    @objc private func connectTapped(_ sender: OtherProfileConnectButton) {
        sender.isSelected.toggle()
    }

    @objc private func openDialog() {
        UIApplication.shared.topNavigationController?.pushViewController(DialogViewController(), animated: true)
    }
}

private final class OtherProfileConnectButton: UIControl {
    private let innerStroke = UIView()
    private let plus = PlusMarkView()
    private let title = UILabel()

    override var isSelected: Bool {
        didSet { updateState() }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        layer.cornerRadius = 4
        clipsToBounds = true

        innerStroke.isUserInteractionEnabled = false
        innerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.65).cgColor
        innerStroke.layer.borderWidth = 1

        plus.backgroundColor = .clear
        plus.lineWidth = 2
        plus.isUserInteractionEnabled = false

        title.font = Theme.titleFont(16)
        title.isUserInteractionEnabled = false

        [innerStroke, plus, title].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            innerStroke.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 8),
            innerStroke.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            innerStroke.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            innerStroke.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -8),
            plus.centerYAnchor.constraint(equalTo: centerYAnchor),
            plus.trailingAnchor.constraint(equalTo: title.leadingAnchor, constant: -8),
            plus.widthAnchor.constraint(equalToConstant: 22),
            plus.heightAnchor.constraint(equalToConstant: 22),
            title.centerXAnchor.constraint(equalTo: centerXAnchor, constant: 12),
            title.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        updateState()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateState() {
        backgroundColor = isSelected ? .white : Theme.orange
        title.text = isSelected ? "Unfollow" : "Follow"
        title.textColor = isSelected ? Theme.orange : .black
        innerStroke.isHidden = isSelected
        plus.isHidden = isSelected
        plus.strokeColor = .black
    }
}

class ProfilePeerViewController: BaseViewController {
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
        let connect = SlantButton(title: showEdit ? "Edit" : "+ Follow")
        connect.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)
        let bio = bodyLabel("12 Following        123 Followers\nDedicated to turning stock rides into high-performance, custom creations.", size: 16, color: .white, lines: 3)
        [avatar, name, connect, bio].forEach {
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
            connect.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            connect.centerYAnchor.constraint(equalTo: name.centerYAnchor),
            connect.widthAnchor.constraint(equalToConstant: 96),
            connect.heightAnchor.constraint(equalToConstant: 36),
            bio.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bio.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bio.topAnchor.constraint(equalTo: avatar.bottomAnchor, constant: 22)
        ])
    }

    @objc private func actionTapped() {
        if showEdit {
            UIApplication.shared.topNavigationController?.pushViewController(EditProfileViewController(), animated: true)
        } else {
            presentInfo(title: "Followed", copy: "Follow state updated locally.")
        }
    }
}

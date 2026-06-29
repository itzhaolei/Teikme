import AVKit
import UIKit

private struct EntryDetailPresentation {
    let entryToken: String?
    let accountToken: String?
    let imageResource: String?
    let movieResource: String?
    let mediaKind: String
    let displayAlias: String
    let avatarAsset: String?
    let copyText: String
}

final class EntryDetailViewController: BaseViewController {
    private let presentation: EntryDetailPresentation?
    private var acclaimButton: SquareIconActionButton?
    private var connectButton: ConnectActionButton?

    init(entry: RiderEntrySnapshot? = nil) {
        presentation = entry.map {
            EntryDetailPresentation(
                entryToken: $0.entryToken,
                accountToken: $0.accountToken,
                imageResource: $0.imageResource,
                movieResource: $0.movieResource,
                mediaKind: $0.mediaKind,
                displayAlias: $0.displayAlias,
                avatarAsset: $0.avatarAsset,
                copyText: $0.copyText
            )
        }
        super.init(nibName: nil, bundle: nil)
    }

    init(creation: RiderCreationSnapshot) {
        presentation = EntryDetailPresentation(
            entryToken: nil,
            accountToken: creation.accountToken,
            imageResource: creation.imageResource,
            movieResource: nil,
            mediaKind: "image",
            displayAlias: creation.displayAlias,
            avatarAsset: creation.avatarAsset,
            copyText: creation.copyText
        )
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.reportTapped() }
        )
        let image = UIImageView(image: appVisualImage(reference: presentation?.imageResource, fallback: "entry_detail_hero_visual"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        image.isUserInteractionEnabled = true
        image.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openMoviePreview)))
        let imageMask = VerticalEdgeFadeView()
        image.addSubview(imageMask)
        imageMask.translatesAutoresizingMaskIntoConstraints = false
        let playBadge = UIImageView(image: UIImage(systemName: "play.circle.fill"))
        playBadge.tintColor = .white
        playBadge.contentMode = .scaleAspectFit
        playBadge.isHidden = presentation?.mediaKind != "video"
        image.addSubview(playBadge)
        playBadge.translatesAutoresizingMaskIntoConstraints = false
        let authorView = UIView()
        let avatar = UIImageView(image: appVisualImage(reference: presentation?.avatarAsset, fallback: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 32.5
        avatar.clipsToBounds = true
        let name = UILabel()
        name.text = presentation?.displayAlias ?? "Nolly"
        name.textColor = .white
        name.font = Theme.titleFont(20)
        image.addSubview(authorView)
        authorView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(openOtherProfile)))
        authorView.isUserInteractionEnabled = true
        [avatar, name].forEach {
            authorView.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        authorView.translatesAutoresizingMaskIntoConstraints = false
        let caption = bodyLabel(
            presentation?.copyText ?? "When performance meets luxury – the ultimate car upgrade. 🔧✨ #CustomCars #CarEnthusiast",
            size: 16,
            color: .white,
            lines: 0
        )
        let acclaim = SquareIconActionButton(imageName: "entry_detail_acclaim_icon", tintable: true)
        acclaim.addTarget(self, action: #selector(acclaimTapped(_:)), for: .touchUpInside)
        let connect = ConnectActionButton()
        connect.addTarget(self, action: #selector(connectTapped(_:)), for: .touchUpInside)
        let remark = SquareIconActionButton(imageName: "entry_detail_remark_icon")
        remark.addTarget(self, action: #selector(showRemarks), for: .touchUpInside)
        acclaimButton = acclaim
        connectButton = connect
        if let presentation {
            if let entryToken = presentation.entryToken {
                acclaim.isSelected = AppState.shared.hasAcclaimedEntry(entryToken)
            }
            if let accountToken = presentation.accountToken {
                connect.isSelected = AppState.shared.hasOutboundPeer(accountToken: accountToken)
            }
        }
        [image, caption, acclaim, connect, remark].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.heightAnchor.constraint(equalTo: image.widthAnchor, multiplier: 1182.0 / 750.0),
            imageMask.leadingAnchor.constraint(equalTo: image.leadingAnchor),
            imageMask.trailingAnchor.constraint(equalTo: image.trailingAnchor),
            imageMask.topAnchor.constraint(equalTo: image.topAnchor),
            imageMask.bottomAnchor.constraint(equalTo: image.bottomAnchor),
            playBadge.trailingAnchor.constraint(equalTo: image.trailingAnchor, constant: -20),
            playBadge.bottomAnchor.constraint(equalTo: authorView.topAnchor, constant: -20),
            playBadge.widthAnchor.constraint(equalToConstant: 48),
            playBadge.heightAnchor.constraint(equalToConstant: 48),
            authorView.leadingAnchor.constraint(equalTo: image.leadingAnchor, constant: 20),
            authorView.trailingAnchor.constraint(equalTo: image.trailingAnchor, constant: -20),
            authorView.bottomAnchor.constraint(equalTo: image.bottomAnchor, constant: -10),
            authorView.heightAnchor.constraint(equalToConstant: 65),
            avatar.leadingAnchor.constraint(equalTo: authorView.leadingAnchor),
            avatar.topAnchor.constraint(equalTo: authorView.topAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 65),
            avatar.heightAnchor.constraint(equalToConstant: 65),
            name.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 16),
            name.centerYAnchor.constraint(equalTo: avatar.centerYAnchor),
            caption.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            caption.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            caption.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 18),
            acclaim.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            acclaim.centerYAnchor.constraint(equalTo: connect.centerYAnchor),
            acclaim.widthAnchor.constraint(equalToConstant: 54),
            acclaim.heightAnchor.constraint(equalToConstant: 54),
            connect.leadingAnchor.constraint(equalTo: acclaim.trailingAnchor, constant: 8),
            connect.trailingAnchor.constraint(equalTo: remark.leadingAnchor, constant: -8),
            connect.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            connect.heightAnchor.constraint(equalToConstant: 54),
            remark.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            remark.centerYAnchor.constraint(equalTo: connect.centerYAnchor),
            remark.widthAnchor.constraint(equalToConstant: 54),
            remark.heightAnchor.constraint(equalToConstant: 54)
        ])
    }

    @objc private func showRemarks() {
        let sheet = RemarksPanelViewController(entryToken: presentation?.entryToken)
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    @objc private func reportTapped() {
        let sheet = ReportBlockViewController(
            targetMember: presentation?.displayAlias ?? "Nolly",
            targetAccountToken: presentation?.accountToken,
            targetContent: presentation?.copyText
        )
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    @objc private func acclaimTapped(_ sender: UIControl) {
        guard let entryToken = presentation?.entryToken else {
            runAfterCenterLoading {
                sender.isSelected.toggle()
            }
            return
        }
        runAfterCenterLoading {
            sender.isSelected = AppState.shared.toggleEntryAcclaim(entryToken)
        }
    }

    @objc private func connectTapped(_ sender: UIControl) {
        guard let accountToken = presentation?.accountToken else {
            runAfterCenterLoading {
                sender.isSelected.toggle()
            }
            return
        }
        runAfterCenterLoading {
            sender.isSelected = AppState.shared.toggleOutboundPeer(accountToken: accountToken)
        }
    }

    @objc private func openOtherProfile() {
        UIApplication.shared.openRiderProfile(accountToken: presentation?.accountToken)
    }

    @objc private func openMoviePreview() {
        guard presentation?.mediaKind == "video",
              let url = appMediaFileURL(reference: presentation?.movieResource) else {
            return
        }
        let preview = EntryMoviePreviewViewController(url: url)
        preview.modalPresentationStyle = .fullScreen
        present(preview, animated: true)
    }
}

private final class EntryMoviePreviewViewController: UIViewController {
    private let playerViewController = AVPlayerViewController()
    private let loadingCover = UIView()
    private let loadingView = CenterLoadingView()
    private let url: URL
    private var timeControlObservation: NSKeyValueObservation?
    private var didStartPreparing = false

    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .fullScreen
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        timeControlObservation?.invalidate()
    }

    override var prefersStatusBarHidden: Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        addChild(playerViewController)
        view.addSubview(playerViewController.view)
        playerViewController.view.translatesAutoresizingMaskIntoConstraints = false
        playerViewController.didMove(toParent: self)

        loadingCover.backgroundColor = UIColor.black.withAlphaComponent(0.35)
        loadingCover.isUserInteractionEnabled = false
        view.addSubview(loadingCover)
        loadingCover.translatesAutoresizingMaskIntoConstraints = false
        loadingCover.addSubview(loadingView)
        loadingView.translatesAutoresizingMaskIntoConstraints = false
        loadingView.startAnimating()

        let close = UIButton(type: .system)
        close.setImage(UIImage(systemName: "xmark"), for: .normal)
        close.tintColor = .white
        close.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        close.layer.cornerRadius = 18
        close.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        view.addSubview(close)
        close.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            playerViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            playerViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            playerViewController.view.topAnchor.constraint(equalTo: view.topAnchor),
            playerViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            loadingCover.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            loadingCover.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            loadingCover.topAnchor.constraint(equalTo: view.topAnchor),
            loadingCover.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            loadingView.centerXAnchor.constraint(equalTo: loadingCover.centerXAnchor),
            loadingView.centerYAnchor.constraint(equalTo: loadingCover.centerYAnchor),
            loadingView.widthAnchor.constraint(equalToConstant: 44),
            loadingView.heightAnchor.constraint(equalToConstant: 44),
            close.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -18),
            close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            close.widthAnchor.constraint(equalToConstant: 36),
            close.heightAnchor.constraint(equalToConstant: 36)
        ])
        view.bringSubviewToFront(close)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        view.layoutIfNeeded()
        loadingView.startAnimating()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [weak self] in
            self?.preparePlayerIfNeeded()
        }
    }

    @objc private func closeTapped() {
        playerViewController.player?.pause()
        dismiss(animated: true)
    }

    private func preparePlayerIfNeeded() {
        guard !didStartPreparing else { return }
        didStartPreparing = true
        let asset = AVURLAsset(url: url)
        asset.loadValuesAsynchronously(forKeys: ["playable"]) { [weak self] in
            DispatchQueue.main.async {
                guard let self, self.view.window != nil else { return }
                var error: NSError?
                let status = asset.statusOfValue(forKey: "playable", error: &error)
                guard status == .loaded, asset.isPlayable else {
                    self.hideLoadingCover()
                    self.presentInfo(title: "", copy: "Video unavailable.")
                    return
                }
                let item = AVPlayerItem(asset: asset)
                let player = AVPlayer(playerItem: item)
                player.automaticallyWaitsToMinimizeStalling = true
                self.playerViewController.player = player
                self.timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) { [weak self] player, _ in
                    guard player.timeControlStatus == .playing else { return }
                    DispatchQueue.main.async {
                        self?.hideLoadingCover()
                    }
                }
                player.play()
            }
        }
    }

    private func hideLoadingCover() {
        guard !loadingCover.isHidden else { return }
        UIView.animate(withDuration: 0.18, animations: {
            self.loadingCover.alpha = 0
        }, completion: { _ in
            self.loadingView.stopAnimating()
            self.loadingCover.isHidden = true
        })
    }
}

private final class SquareIconActionButton: UIControl {
    private let icon = UIImageView()
    private let tintable: Bool

    override var isSelected: Bool {
        didSet {
            updateTint()
        }
    }

    init(imageName: String, tintable: Bool = false) {
        self.tintable = tintable
        super.init(frame: .zero)
        backgroundColor = .white
        layer.cornerRadius = 4

        let renderingMode: UIImage.RenderingMode = tintable ? .alwaysTemplate : .alwaysOriginal
        icon.image = UIImage(named: imageName)?.withRenderingMode(renderingMode)
        icon.contentMode = .scaleAspectFit
        icon.isUserInteractionEnabled = false
        addSubview(icon)
        icon.translatesAutoresizingMaskIntoConstraints = false
        updateTint()

        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 28),
            icon.heightAnchor.constraint(equalToConstant: 28)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateTint() {
        guard tintable else { return }
        icon.tintColor = isSelected ? Theme.orange : UIColor(red: 142 / 255, green: 142 / 255, blue: 142 / 255, alpha: 1)
    }
}

private final class ConnectActionButton: UIControl {
    private let innerStroke = UIView()
    private let plus = PlusMarkView()
    private let title = UILabel()

    override var isSelected: Bool {
        didSet {
            updateState()
        }
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = Theme.orange
        layer.cornerRadius = 4

        innerStroke.isUserInteractionEnabled = false
        innerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.6).cgColor
        innerStroke.layer.borderWidth = 1.3

        plus.backgroundColor = .clear
        plus.lineWidth = 2
        plus.isUserInteractionEnabled = false

        title.text = "Follow"
        title.textColor = .black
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

private final class VerticalEdgeFadeView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        let gradient = layer as! CAGradientLayer
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
        gradient.colors = [
            UIColor.black.withAlphaComponent(0.5).cgColor,
            UIColor.black.withAlphaComponent(0).cgColor,
            UIColor.black.withAlphaComponent(0.5).cgColor
        ]
        gradient.locations = [0, 0.5, 1]
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

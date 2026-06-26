import UIKit

final class InboxViewController: BaseViewController {
    private let activeStack = UIStackView()
    private let listStack = UIStackView()
    private let emptyView = InboxEmptyView()
    private var activeRiders: [RiderDirectorySnapshot] = []
    private var threads: [RiderDialogThreadSnapshot] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        let navigationBar = addTopNavigationBar(
            title: "Message",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let active = titleLabel("Active", size: 17)
        view.addSubview(active)
        active.translatesAutoresizingMaskIntoConstraints = false

        let avatars = activeRow()
        listStack.axis = .vertical
        listStack.spacing = 10

        view.addSubview(avatars)
        view.addSubview(listStack)
        view.addSubview(emptyView)
        avatars.translatesAutoresizingMaskIntoConstraints = false
        listStack.translatesAutoresizingMaskIntoConstraints = false
        emptyView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            active.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            active.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 34),
            avatars.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            avatars.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            avatars.topAnchor.constraint(equalTo: active.bottomAnchor, constant: 16),
            avatars.heightAnchor.constraint(equalToConstant: 72),
            listStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            listStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            listStack.topAnchor.constraint(equalTo: avatars.bottomAnchor, constant: 12),
            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            emptyView.topAnchor.constraint(equalTo: avatars.bottomAnchor, constant: 44),
            emptyView.heightAnchor.constraint(equalToConstant: 160)
        ])

        observeDialogThreads()
        reloadActiveRiders()
        reloadThreads()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func activeRow() -> UIScrollView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        activeStack.spacing = 18
        scroll.addSubview(activeStack)
        activeStack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            activeStack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            activeStack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -20),
            activeStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            activeStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            activeStack.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor)
        ])
        return scroll
    }

    private func reloadActiveRiders() {
        activeStack.arrangedSubviews.forEach {
            activeStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        activeRiders = AppState.shared.seededRiderDirectory(limit: 8)
        activeRiders.forEach { activeStack.addArrangedSubview(activeAvatar($0)) }
    }

    private func reloadThreads() {
        listStack.arrangedSubviews.forEach {
            listStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        threads = AppState.shared.privateDialogThreads
        threads.forEach { listStack.addArrangedSubview(inboxRow($0)) }
        emptyView.isHidden = !threads.isEmpty
    }

    private func activeAvatar(_ rider: RiderDirectorySnapshot) -> UIControl {
        let wrapper = UIControl()
        wrapper.addTarget(self, action: #selector(activeTapped(_:)), for: .touchUpInside)
        wrapper.accessibilityIdentifier = rider.accountToken
        let image = UIImageView(image: appVisualImage(reference: rider.avatarAsset, fallback: "inbox_cell_avatar"))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 22
        image.clipsToBounds = true
        let label = bodyLabel(rider.displayAlias, size: 14, color: .white)
        label.textAlignment = .center
        label.lineBreakMode = .byTruncatingTail
        [image, label].forEach {
            wrapper.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            wrapper.widthAnchor.constraint(equalToConstant: 58),
            image.topAnchor.constraint(equalTo: wrapper.topAnchor),
            image.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            image.widthAnchor.constraint(equalToConstant: 44),
            image.heightAnchor.constraint(equalToConstant: 44),
            label.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor),
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8)
        ])
        return wrapper
    }

    private func inboxRow(_ item: RiderDialogThreadSnapshot) -> UIControl {
        let row = UIControl()
        row.backgroundColor = .black
        row.layer.cornerRadius = 4
        row.accessibilityIdentifier = item.peerAccountToken
        row.addTarget(self, action: #selector(openDialogFromRow(_:)), for: .touchUpInside)
        let image = UIImageView(image: appVisualImage(reference: item.avatarAsset, fallback: "inbox_cell_avatar"))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 20
        image.clipsToBounds = true
        let title = bodyLabel(item.displayAlias, size: 16, color: .white)
        let sub = bodyLabel(item.previewText, size: 13, color: .white.withAlphaComponent(0.82), lines: 1)
        let badge = PaddingLabel()
        badge.text = "\(item.unreadCount)"
        badge.textColor = .white
        badge.font = Theme.bodyFont(10)
        badge.backgroundColor = Theme.orange
        badge.layer.cornerRadius = 8
        badge.clipsToBounds = true
        badge.insets = UIEdgeInsets(top: 2, left: 5, bottom: 2, right: 5)
        badge.isHidden = item.unreadCount <= 0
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
            title.trailingAnchor.constraint(lessThanOrEqualTo: badge.leadingAnchor, constant: -10),
            title.topAnchor.constraint(equalTo: row.topAnchor, constant: 16),
            sub.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            sub.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -16),
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            badge.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -8),
            badge.topAnchor.constraint(equalTo: row.topAnchor, constant: 8)
        ])
        return row
    }

    private func observeDialogThreads() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(dialogThreadsDidChange),
            name: .riderPrivateDialogsDidChange,
            object: nil
        )
    }

    @objc private func dialogThreadsDidChange() {
        reloadThreads()
    }

    @objc private func activeTapped(_ sender: UIControl) {
        guard let token = sender.accessibilityIdentifier else { return }
        UIApplication.shared.openRiderProfile(accountToken: token)
    }

    @objc private func openDialogFromRow(_ sender: UIControl) {
        guard let token = sender.accessibilityIdentifier else { return }
        UIApplication.shared.topNavigationController?.pushViewController(DialogViewController(peerAccountToken: token), animated: true)
    }
}

private final class InboxEmptyView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        let icon = UIImageView(image: UIImage(systemName: "bubble.left.and.bubble.right"))
        icon.tintColor = UIColor.white.withAlphaComponent(0.45)
        icon.contentMode = .scaleAspectFit
        let label = UILabel()
        label.text = "No conversations yet."
        label.textColor = UIColor.white.withAlphaComponent(0.55)
        label.font = Theme.adventorFont(14)
        label.textAlignment = .center
        [icon, label].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: centerXAnchor),
            icon.topAnchor.constraint(equalTo: topAnchor, constant: 38),
            icon.widthAnchor.constraint(equalToConstant: 34),
            icon.heightAnchor.constraint(equalToConstant: 34),
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            label.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 14)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

import UIKit

final class VoiceRoomViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    private var recording = false
    private let mic = UIButton(type: .system)
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let rooms: [(title: String, backgroundName: String)] = [
        ("Luxury Ride Modders", "room_modders_background"),
        ("Luxury Riders", "room_riders_background")
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "RideChat Rooms",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openMore() }
        )
        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.18
        view.insertSubview(bg, aboveSubview: view.subviews.first!)
        bg.translatesAutoresizingMaskIntoConstraints = false

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(VoiceRoomRoomCell.self, forCellReuseIdentifier: VoiceRoomRoomCell.reuseIdentifier)
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 96, right: 0)

        mic.setImage(UIImage(systemName: "hand.tap.fill"), for: .normal)
        mic.tintColor = .black
        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 28
        mic.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        [tableView, mic].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 76),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            mic.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            mic.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            mic.widthAnchor.constraint(equalToConstant: 56),
            mic.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    @objc private func toggle() {
        recording.toggle()
        mic.backgroundColor = recording ? .systemGreen : Theme.orange
        mic.setImage(UIImage(systemName: recording ? "checkmark" : "hand.tap.fill"), for: .normal)
        presentInfo(title: recording ? "Joined Room" : "Room Muted", message: "RideChat is showing a local room preview. No microphone audio is captured.")
    }

    @objc private func openMore() {
        UIApplication.shared.topNavigationController?.pushViewController(GroupMoreViewController(), animated: true)
    }
}

extension VoiceRoomViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rooms.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: VoiceRoomRoomCell.reuseIdentifier, for: indexPath) as? VoiceRoomRoomCell else {
            return UITableViewCell()
        }
        let room = rooms[indexPath.row]
        cell.configure(title: room.title, backgroundName: room.backgroundName)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        146
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        toggle()
    }
}

private final class VoiceRoomRoomCell: UITableViewCell {
    static let reuseIdentifier = "VoiceRoomRoomCell"

    private let card = UIView()
    private let backgroundImageView = UIImageView()
    private let titleLabel = UILabel()
    private let joinButton = SlantButton(title: "Join")

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    func configure(title: String, backgroundName: String) {
        titleLabel.text = title
        backgroundImageView.image = UIImage(named: backgroundName)
    }

    private func setup() {
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        card.clipsToBounds = true
        backgroundImageView.contentMode = .scaleAspectFill
        titleLabel.textColor = .white
        titleLabel.font = Theme.bodyFont(16)
        titleLabel.textAlignment = .center
        joinButton.isUserInteractionEnabled = false

        contentView.addSubview(card)
        [backgroundImageView, titleLabel, joinButton].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        card.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14),
            backgroundImageView.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: card.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: card.bottomAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: card.centerYAnchor, constant: -4),
            joinButton.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            joinButton.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16),
            joinButton.widthAnchor.constraint(equalToConstant: 92),
            joinButton.heightAnchor.constraint(equalToConstant: 34)
        ])
    }
}

import UIKit

final class VoiceRoomViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    private var recording = false
    private let mic = UIButton(type: .system)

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

        let rooms = roomCards()
        mic.setImage(UIImage(systemName: "hand.tap.fill"), for: .normal)
        mic.tintColor = .black
        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 28
        mic.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        [rooms, mic].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            rooms.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            rooms.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            rooms.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 76),
            rooms.heightAnchor.constraint(equalToConstant: 132),
            mic.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            mic.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -24),
            mic.widthAnchor.constraint(equalToConstant: 56),
            mic.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    private func roomCards() -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false

        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        scrollView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        [
            ("Luxury Ride Modders", "room_modders_background"),
            ("Luxury Riders", "room_riders_background")
        ].forEach { title, backgroundName in
            let card = voiceRoomCard(title, backgroundName: backgroundName)
            stack.addArrangedSubview(card)
            card.widthAnchor.constraint(equalToConstant: 222).isActive = true
            card.heightAnchor.constraint(equalToConstant: 132).isActive = true
        }

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])
        return scrollView
    }

    private func voiceRoomCard(_ title: String, backgroundName: String) -> UIView {
        let button = UIButton(type: .system)
        button.backgroundColor = .black
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(toggle), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: backgroundName))
        image.contentMode = .scaleAspectFill
        let titleLabel = bodyLabel(title, size: 16, color: .white)
        let join = SlantButton(title: "Join")
        join.isUserInteractionEnabled = false

        [image, titleLabel, join].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            image.topAnchor.constraint(equalTo: button.topAnchor),
            image.bottomAnchor.constraint(equalTo: button.bottomAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: -4),
            join.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            join.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -16),
            join.widthAnchor.constraint(equalToConstant: 92),
            join.heightAnchor.constraint(equalToConstant: 34)
        ])
        return button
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

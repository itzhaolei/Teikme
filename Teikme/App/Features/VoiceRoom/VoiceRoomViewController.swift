import UIKit

final class VoiceRoomViewController: BaseViewController {
    private var recording = false
    private let mic = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("RideChat Rooms", size: 22)
        let more = UIButton(type: .system)
        more.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        more.tintColor = .white
        more.addTarget(self, action: #selector(openMore), for: .touchUpInside)
        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.18
        view.insertSubview(bg, aboveSubview: view.subviews.first!)
        bg.translatesAutoresizingMaskIntoConstraints = false

        let messages = UIStackView()
        messages.axis = .vertical
        messages.spacing = 14
        ["Yokura  12''", "Kolly  Thinking about swapping out my stock exhaust.", "Lucas  Definitely go for a titanium exhaust."].forEach {
            let bubble = PaddingLabel()
            bubble.text = $0
            bubble.textColor = .white
            bubble.backgroundColor = .black
            bubble.font = Theme.bodyFont(14)
            bubble.layer.cornerRadius = 5
            bubble.clipsToBounds = true
            messages.addArrangedSubview(bubble)
        }
        mic.setImage(UIImage(systemName: "hand.tap.fill"), for: .normal)
        mic.tintColor = .black
        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 28
        mic.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        [title, more, messages, mic].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bg.topAnchor.constraint(equalTo: view.topAnchor),
            bg.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            more.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            more.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            more.widthAnchor.constraint(equalToConstant: 34),
            more.heightAnchor.constraint(equalToConstant: 34),
            messages.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            messages.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            messages.topAnchor.constraint(equalTo: view.topAnchor, constant: 170),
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

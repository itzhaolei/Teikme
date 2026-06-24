import UIKit

final class ChatViewController: BaseViewController {
    private var sections = [
        ChatSection(
            title: "Today",
            messages: [
                ChatMessage(text: "Ugh, my legs are so sore from practice yesterday! 😖", isMine: true),
                ChatMessage(text: "Same! Those jumps were no joke. 😂", isMine: false)
            ]
        )
    ]
    private let stack = UIStackView()
    private let input = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()
        let navigationBar = addTopNavigationBar(
            title: "Pyrlen",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openReport() }
        )

        let video = UIButton(type: .custom)
        video.setImage(UIImage(named: "chat_video_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        video.imageView?.contentMode = .scaleAspectFit
        video.addTarget(self, action: #selector(openVideo), for: .touchUpInside)
        navigationBar.addSubview(video)
        video.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        stack.axis = .vertical
        stack.spacing = 12
        scroll.addSubview(stack)
        view.addSubview(scroll)
        let bar = inputBar()
        view.addSubview(bar)
        [scroll, stack, bar].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([
            video.trailingAnchor.constraint(equalTo: navigationBar.trailingAnchor, constant: -58),
            video.centerYAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -22),
            video.widthAnchor.constraint(equalToConstant: 34),
            video.heightAnchor.constraint(equalToConstant: 34),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 34),
            scroll.bottomAnchor.constraint(equalTo: bar.topAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            bar.heightAnchor.constraint(equalToConstant: 46)
        ])
        reload()
    }

    private func inputBar() -> UIView {
        let row = UIStackView()
        row.spacing = 8
        input.placeholder = "Type a message"
        input.textColor = .white
        input.backgroundColor = .black
        input.layer.cornerRadius = 4
        input.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        input.leftViewMode = .always
        let sendButton = SlantButton(title: "➤")
        sendButton.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        row.addArrangedSubview(input)
        row.addArrangedSubview(sendButton)
        sendButton.widthAnchor.constraint(equalToConstant: 58).isActive = true
        return row
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        sections.forEach { section in
            let day = bodyLabel(section.title, size: 9, color: UIColor.white.withAlphaComponent(0.45))
            day.textAlignment = .center
            stack.addArrangedSubview(day)
            section.messages.forEach { item in
                stack.addArrangedSubview(ChatBubbleRowView(message: item))
            }
        }
    }

    @objc private func sendMessage() {
        sections[sections.count - 1].messages.append(ChatMessage(text: input.text?.isEmpty == false ? input.text! : "Looks clean!", isMine: true))
        input.text = nil
        reload()
    }

    @objc private func openVideo() {
        UIApplication.shared.topNavigationController?.pushViewController(VideoCallViewController(), animated: true)
    }

    @objc private func openReport() {
        let sheet = ReportBlockViewController(targetUser: "Pyrlen", targetContent: "Chat conversation")
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }
}

private struct ChatSection {
    let title: String
    var messages: [ChatMessage]
}

private final class ChatBubbleRowView: UIView {
    init(message: ChatMessage) {
        super.init(frame: .zero)

        let avatar = UIImageView(image: UIImage(named: "message_cell_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 15
        avatar.clipsToBounds = true

        let bubble = PaddingLabel()
        bubble.text = message.text
        bubble.textColor = message.isMine ? .black : .white
        bubble.backgroundColor = message.isMine ? .white : .black
        bubble.font = Theme.bodyFont(10)
        bubble.numberOfLines = 0
        bubble.layer.cornerRadius = 3
        bubble.clipsToBounds = true
        bubble.insets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)

        [avatar, bubble].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        let topConstraint: NSLayoutConstraint
        let bottomConstraint: NSLayoutConstraint
        if message.isMine {
            topConstraint = bubble.topAnchor.constraint(equalTo: topAnchor)
            bottomConstraint = bubble.bottomAnchor.constraint(equalTo: bottomAnchor)
            NSLayoutConstraint.activate([
                avatar.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -28),
                avatar.topAnchor.constraint(equalTo: topAnchor),
                avatar.widthAnchor.constraint(equalToConstant: 30),
                avatar.heightAnchor.constraint(equalToConstant: 30),
                bubble.trailingAnchor.constraint(equalTo: avatar.leadingAnchor, constant: -10),
                bubble.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 58),
                bubble.widthAnchor.constraint(lessThanOrEqualToConstant: 160)
            ])
        } else {
            topConstraint = bubble.topAnchor.constraint(equalTo: topAnchor)
            bottomConstraint = bubble.bottomAnchor.constraint(equalTo: bottomAnchor)
            NSLayoutConstraint.activate([
                avatar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 28),
                avatar.topAnchor.constraint(equalTo: topAnchor),
                avatar.widthAnchor.constraint(equalToConstant: 30),
                avatar.heightAnchor.constraint(equalToConstant: 30),
                bubble.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
                bubble.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -58),
                bubble.widthAnchor.constraint(lessThanOrEqualToConstant: 160)
            ])
        }

        NSLayoutConstraint.activate([
            topConstraint,
            bottomConstraint,
            heightAnchor.constraint(greaterThanOrEqualToConstant: 38)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

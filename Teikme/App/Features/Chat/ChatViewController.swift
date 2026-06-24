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
    private let inputBar = ChatInputBar()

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
        inputBar.onSend = { [weak self] text in
            self?.sendMessage(text)
        }
        view.addSubview(inputBar)
        [scroll, stack, inputBar].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([
            video.trailingAnchor.constraint(equalTo: navigationBar.trailingAnchor, constant: -58),
            video.centerYAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -22),
            video.widthAnchor.constraint(equalToConstant: 34),
            video.heightAnchor.constraint(equalToConstant: 34),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 34),
            scroll.bottomAnchor.constraint(equalTo: inputBar.topAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            inputBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            inputBar.heightAnchor.constraint(equalToConstant: 46)
        ])
        reload()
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

    private func sendMessage(_ text: String) {
        sections[sections.count - 1].messages.append(ChatMessage(text: text.isEmpty ? "Looks clean!" : text, isMine: true))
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

private final class ChatInputBar: UIView {
    var onSend: ((String) -> Void)?

    private let textField = UITextField()
    private let input = UIView()
    private let send = ChatExpandedTouchButton(type: .custom)
    private let mic = UIButton(type: .custom)
    private var inputTrailingConstraint: NSLayoutConstraint!
    private var inputCompactWidthConstraint: NSLayoutConstraint!
    private var micLeadingConstraint: NSLayoutConstraint!
    private var micWidthConstraint: NSLayoutConstraint!
    private var sendTrailingConstraint: NSLayoutConstraint!
    private var sendCenterConstraint: NSLayoutConstraint!
    private var textFieldLeadingConstraint: NSLayoutConstraint!
    private var textFieldTrailingConstraint: NSLayoutConstraint!
    private var isRecordingMode = false

    override init(frame: CGRect) {
        super.init(frame: frame)

        input.backgroundColor = .black
        input.layer.cornerRadius = 4

        textField.attributedPlaceholder = NSAttributedString(
            string: "Leave a comment",
            attributes: [
                .foregroundColor: UIColor.white.withAlphaComponent(0.32),
                .font: Theme.bodyFont(12)
            ]
        )
        textField.textColor = .white
        textField.font = Theme.bodyFont(12)
        textField.tintColor = .white
        textField.returnKeyType = .send
        textField.addTarget(self, action: #selector(sendTapped), for: .editingDidEndOnExit)

        send.setImage(UIImage(named: "voice_room_send_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        send.imageView?.contentMode = .scaleAspectFit
        send.addTarget(self, action: #selector(sendTapped), for: .touchUpInside)

        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 4
        mic.clipsToBounds = true
        mic.setImage(UIImage(named: "voice_room_mic_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        mic.imageView?.contentMode = .scaleAspectFit
        mic.titleLabel?.font = Theme.bodyFont(12)
        mic.setTitleColor(.black, for: .normal)
        mic.addTarget(self, action: #selector(micTapped), for: .touchUpInside)

        addSubview(input)
        addSubview(mic)
        input.translatesAutoresizingMaskIntoConstraints = false
        mic.translatesAutoresizingMaskIntoConstraints = false
        [textField, send].forEach {
            input.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        inputTrailingConstraint = input.trailingAnchor.constraint(equalTo: mic.leadingAnchor, constant: -10)
        inputCompactWidthConstraint = input.widthAnchor.constraint(equalToConstant: 52)
        micLeadingConstraint = mic.leadingAnchor.constraint(equalTo: input.trailingAnchor, constant: 10)
        micWidthConstraint = mic.widthAnchor.constraint(equalToConstant: 52)
        sendTrailingConstraint = send.trailingAnchor.constraint(equalTo: input.trailingAnchor, constant: -18)
        sendCenterConstraint = send.centerXAnchor.constraint(equalTo: input.centerXAnchor)
        textFieldLeadingConstraint = textField.leadingAnchor.constraint(equalTo: input.leadingAnchor, constant: 23)
        textFieldTrailingConstraint = textField.trailingAnchor.constraint(equalTo: send.leadingAnchor, constant: -10)

        NSLayoutConstraint.activate([
            input.leadingAnchor.constraint(equalTo: leadingAnchor),
            input.topAnchor.constraint(equalTo: topAnchor),
            input.bottomAnchor.constraint(equalTo: bottomAnchor),
            inputTrailingConstraint,
            mic.trailingAnchor.constraint(equalTo: trailingAnchor),
            mic.topAnchor.constraint(equalTo: topAnchor),
            mic.bottomAnchor.constraint(equalTo: bottomAnchor),
            micWidthConstraint,
            textFieldLeadingConstraint,
            textFieldTrailingConstraint,
            textField.centerYAnchor.constraint(equalTo: input.centerYAnchor),
            sendTrailingConstraint,
            send.centerYAnchor.constraint(equalTo: input.centerYAnchor),
            send.widthAnchor.constraint(equalToConstant: 24),
            send.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    @objc private func sendTapped() {
        if isRecordingMode {
            setRecordingMode(false, animated: true)
            return
        }
        let text = textField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        textField.text = nil
        textField.resignFirstResponder()
        onSend?(text)
    }

    @objc private func micTapped() {
        guard !isRecordingMode else { return }
        textField.resignFirstResponder()
        setRecordingMode(true, animated: true)
    }

    private func setRecordingMode(_ enabled: Bool, animated: Bool) {
        guard isRecordingMode != enabled else { return }
        isRecordingMode = enabled

        inputTrailingConstraint.isActive = !enabled
        inputCompactWidthConstraint.isActive = enabled
        micLeadingConstraint.isActive = enabled
        micWidthConstraint.isActive = !enabled
        sendTrailingConstraint.isActive = !enabled
        sendCenterConstraint.isActive = enabled
        textFieldLeadingConstraint.isActive = !enabled
        textFieldTrailingConstraint.isActive = !enabled

        send.setImage(
            UIImage(named: enabled ? "voice_room_keyboard_icon" : "voice_room_send_icon")?.withRenderingMode(.alwaysOriginal),
            for: .normal
        )
        if !enabled {
            applyNormalMicAppearance()
        }

        let updates = {
            self.textField.alpha = enabled ? 0 : 1
            self.superview?.layoutIfNeeded()
        }
        if animated {
            UIView.animate(withDuration: 0.25, delay: 0, options: [.curveEaseInOut], animations: updates) { _ in
                if enabled {
                    self.applyRecordingMicAppearance()
                }
            }
        } else {
            updates()
            if enabled {
                applyRecordingMicAppearance()
            }
        }
    }

    private func applyRecordingMicAppearance() {
        var configuration = UIButton.Configuration.plain()
        configuration.image = UIImage(named: "voice_room_mic_icon")?.withRenderingMode(.alwaysOriginal)
        configuration.title = "Hold to speak"
        configuration.imagePadding = 8
        configuration.baseForegroundColor = .black
        configuration.background.backgroundColor = Theme.orange
        configuration.background.cornerRadius = 4
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = Theme.titleFont(12)
            return attributes
        }
        mic.configuration = configuration
    }

    private func applyNormalMicAppearance() {
        mic.configuration = nil
        mic.backgroundColor = Theme.orange
        mic.layer.cornerRadius = 4
        mic.setImage(UIImage(named: "voice_room_mic_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class ChatExpandedTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -10, dy: -10).contains(point)
    }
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

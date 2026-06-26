import UIKit

final class DialogViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private var peerDisplayAlias = "Pyrlen"
    private var sections = [
        DialogSection(
            title: "Today",
            lines: [
                DialogLine(content: .text("Ugh, my legs are so sore from practice yesterday! 😩"), isMine: true),
                DialogLine(content: .text("Same! Those jumps were no joke. 😂"), isMine: false),
                DialogLine(content: .voice(duration: "12'"), isMine: false)
            ]
        )
    ]
    private let stack = UIStackView()
    private let inputBar = DialogInputBar()
    private var inputBarBottomConstraint: NSLayoutConstraint?

    init(dialogToken: String? = nil) {
        self.dialogToken = dialogToken
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        self.dialogToken = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        if let dialogToken,
           let thread = AppState.shared.privateDialogThread(dialogToken: dialogToken) {
            dialogThread = thread
            peerDisplayAlias = thread.displayAlias
        }
        let navigationBar = addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openReport() }
        )

        let titleLabel = UILabel()
        titleLabel.attributedText = Theme.attributedTitle(peerDisplayAlias, size: 20)
        titleLabel.contentMode = .center
        titleLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let presenceLabel = UILabel()
        presenceLabel.text = "Online"
        presenceLabel.textColor = UIColor(red: 0x40 / 255.0, green: 0xED / 255.0, blue: 0x71 / 255.0, alpha: 1)
        presenceLabel.font = Theme.adventorFont(12)
        presenceLabel.contentMode = .center
        presenceLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        let video = UIButton(type: .custom)
        video.setImage(UIImage(named: "dialog_video_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        video.imageView?.contentMode = .scaleAspectFit
        video.addTarget(self, action: #selector(openVideo), for: .touchUpInside)
        [titleLabel, presenceLabel, video].forEach {
            navigationBar.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        let scroll = UIScrollView()
        stack.axis = .vertical
        stack.spacing = 24
        scroll.addSubview(stack)
        view.addSubview(scroll)
        inputBar.onSend = { [weak self] text in
            self?.view.endEditing(true)
            self?.dispatchLine(text)
        }

        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)

        view.addSubview(inputBar)
        [scroll, stack, inputBar].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        inputBarBottomConstraint = inputBar.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -(view.safeAreaInsets.bottom + 20))
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: navigationBar.leadingAnchor, constant: 62),
            titleLabel.centerYAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -22),
            titleLabel.heightAnchor.constraint(equalToConstant: 34),
            presenceLabel.leadingAnchor.constraint(equalTo: titleLabel.trailingAnchor, constant: 12),
            presenceLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            presenceLabel.heightAnchor.constraint(equalTo: titleLabel.heightAnchor),
            presenceLabel.trailingAnchor.constraint(lessThanOrEqualTo: video.leadingAnchor, constant: -12),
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
            inputBarBottomConstraint!,
            inputBar.heightAnchor.constraint(equalToConstant: 46)
        ])
        reload()
        observeKeyboard()
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        if view.window?.isKeyWindow == true {
            inputBarBottomConstraint?.constant = -(view.safeAreaInsets.bottom + 20)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        sections.forEach { section in
            let day = bodyLabel(section.title, size: 9, color: UIColor.white.withAlphaComponent(0.45))
            day.textAlignment = .center
            stack.addArrangedSubview(day)
            section.lines.forEach { item in
                stack.addArrangedSubview(DialogBubbleRowView(line: item))
            }
        }
    }

    private func dispatchLine(_ text: String) {
        let copy = text.isEmpty ? "Looks clean!" : text
        sections[sections.count - 1].lines.append(DialogLine(content: .text(copy), isMine: true))
        if let peerAccountToken = dialogThread?.peerAccountToken {
            dialogThread = AppState.shared.registerPrivateDialog(peerAccountToken: peerAccountToken, previewText: copy)
        }
        reload()
    }

    @objc private func openVideo() {
        UIApplication.shared.topNavigationController?.pushViewController(VideoCallViewController(dialogToken: dialogToken), animated: true)
    }

    @objc private func openReport() {
        let sheet = ReportBlockViewController(
            targetMember: peerDisplayAlias,
            targetAccountToken: dialogThread?.peerAccountToken,
            targetContent: "Chat conversation"
        )
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard
            let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect
        else { return }
        let keyboardFrame = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY)
        updateInputBarBottom(overlap > 0 ? -(overlap + 10) : -(view.safeAreaInsets.bottom + 20), notification: notification)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        updateInputBarBottom(-(view.safeAreaInsets.bottom + 20), notification: notification)
    }

    private func updateInputBarBottom(_ constant: CGFloat, notification: Notification) {
        inputBarBottomConstraint?.constant = constant
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        let curveRaw = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? UIView.AnimationOptions.curveEaseInOut.rawValue
        let options = UIView.AnimationOptions(rawValue: curveRaw << 16)
        UIView.animate(withDuration: duration, delay: 0, options: options) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension DialogViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        return touchedView !== inputBar && !touchedView.isDescendant(of: inputBar)
    }
}

private struct DialogSection {
    let title: String
    var lines: [DialogLine]
}

private final class DialogInputBar: UIView {
    var onSend: ((String) -> Void)?

    private let textField = UITextField()
    private let input = UIView()
    private let send = DialogExpandedTouchButton(type: .custom)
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
            string: "Type a message",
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

private final class DialogExpandedTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -10, dy: -10).contains(point)
    }
}

private final class DialogBubbleRowView: UIView {
    init(line: DialogLine) {
        super.init(frame: .zero)

        let avatar = UIImageView(image: UIImage(named: "inbox_cell_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 20
        avatar.clipsToBounds = true

        let bubble = DialogLineContentView(line: line)

        [avatar, bubble].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        let topConstraint: NSLayoutConstraint
        let bottomConstraint: NSLayoutConstraint
        if line.isMine {
            topConstraint = bubble.topAnchor.constraint(equalTo: topAnchor)
            bottomConstraint = bubble.bottomAnchor.constraint(equalTo: bottomAnchor)
            NSLayoutConstraint.activate([
                avatar.trailingAnchor.constraint(equalTo: trailingAnchor),
                avatar.topAnchor.constraint(equalTo: topAnchor),
                avatar.widthAnchor.constraint(equalToConstant: 40),
                avatar.heightAnchor.constraint(equalToConstant: 40),
                bubble.trailingAnchor.constraint(equalTo: avatar.leadingAnchor, constant: -10),
                bubble.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 70)
            ])
        } else {
            topConstraint = bubble.topAnchor.constraint(equalTo: topAnchor)
            bottomConstraint = bubble.bottomAnchor.constraint(equalTo: bottomAnchor)
            NSLayoutConstraint.activate([
                avatar.leadingAnchor.constraint(equalTo: leadingAnchor),
                avatar.topAnchor.constraint(equalTo: topAnchor),
                avatar.widthAnchor.constraint(equalToConstant: 40),
                avatar.heightAnchor.constraint(equalToConstant: 40),
                bubble.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
                bubble.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -70)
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

private final class DialogLineContentView: UIView {
    init(line: DialogLine) {
        super.init(frame: .zero)
        layer.cornerRadius = 3
        clipsToBounds = true

        switch line.content {
        case .text(let text):
            backgroundColor = line.isMine ? .white : .black
            let label = UILabel()
            label.text = text
            label.textColor = line.isMine ? .black : .white
            label.font = Theme.bodyFont(12)
            label.numberOfLines = 0
            label.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            addSubview(label)
            label.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                label.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                label.topAnchor.constraint(equalTo: topAnchor, constant: 10),
                label.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -10)
            ])
        case .voice(let duration):
            backgroundColor = line.isMine ? .white : .black
            let audio = DialogAudioPill(duration: duration, tintColor: line.isMine ? .black : .white)
            addSubview(audio)
            audio.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                audio.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
                audio.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -12),
                audio.topAnchor.constraint(equalTo: topAnchor, constant: 7),
                audio.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -7),
                audio.widthAnchor.constraint(equalToConstant: 66),
                audio.heightAnchor.constraint(equalToConstant: 24)
            ])
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class DialogAudioPill: UIView {
    init(duration: String, tintColor: UIColor) {
        super.init(frame: .zero)
        backgroundColor = .clear

        let bars = DialogVoiceWaveBarsView(tintColor: tintColor)
        let label = UILabel()
        label.text = duration
        label.textColor = tintColor
        label.font = Theme.bodyFont(11)

        [bars, label].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            bars.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 10),
            bars.centerYAnchor.constraint(equalTo: centerYAnchor),
            bars.widthAnchor.constraint(equalToConstant: 24),
            bars.heightAnchor.constraint(equalToConstant: 14),
            label.leadingAnchor.constraint(equalTo: bars.trailingAnchor, constant: 5),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class DialogVoiceWaveBarsView: UIView {
    init(tintColor: UIColor) {
        super.init(frame: .zero)
        let heights: [CGFloat] = [5, 10, 14, 8, 12, 6]
        var previous: UIView?
        heights.forEach { height in
            let bar = UIView()
            bar.backgroundColor = tintColor
            bar.layer.cornerRadius = 0.8
            addSubview(bar)
            bar.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                bar.centerYAnchor.constraint(equalTo: centerYAnchor),
                bar.widthAnchor.constraint(equalToConstant: 1.5),
                bar.heightAnchor.constraint(equalToConstant: height)
            ])
            if let previous {
                bar.leadingAnchor.constraint(equalTo: previous.trailingAnchor, constant: 3).isActive = true
            } else {
                bar.leadingAnchor.constraint(equalTo: leadingAnchor).isActive = true
            }
            previous = bar
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

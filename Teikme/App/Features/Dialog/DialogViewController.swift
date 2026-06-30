@preconcurrency import AVFoundation
import UIKit

final class DialogViewController: BaseViewController {
    private static let timeOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    private static let dateOnlyFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "MMM d, yyyy"
        return formatter
    }()

    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private var peerDisplayAlias = "Pyrlen"
    private var lines: [DialogLine] = []
    private let scrollView = UIScrollView()
    private let stack = UIStackView()
    private let inputBar = DialogInputBar()
    private let recordingIndicator = DialogRecordingIndicatorView()
    private var inputBarBottomConstraint: NSLayoutConstraint?
    private var audioRecorder: AVAudioRecorder?
    private var audioRecorderURL: URL?
    private var audioPlayer: AVAudioPlayer?
    private var playingLineToken: String?
    private var wantsVoiceCapture = false
    private var voiceCaptureStartedAt: Date?
    private var voiceCaptureTimer: Timer?
    private var voiceCaptureRequestID = 0
    private var timeRefreshTimer: Timer?
    private var isSimulatedVoiceCaptureActive = false
    private var simulatedVoicePlaybackWorkItem: DispatchWorkItem?
    private let maximumVoiceCaptureDuration: TimeInterval = 60
    private let minimumVoiceCaptureDuration: TimeInterval = 0.35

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

        stack.axis = .vertical
        stack.spacing = 24
        scrollView.addSubview(stack)
        view.addSubview(scrollView)
        inputBar.onSend = { [weak self] text in
            self?.view.endEditing(true)
            self?.dispatchLine(text)
        }
        inputBar.onRecordingStateChange = { [weak self] isRecording in
            if isRecording {
                self?.beginVoiceCapture()
            } else if self?.audioRecorder == nil, self?.isSimulatedVoiceCaptureActive == false {
                self?.recordingIndicator.setRecording(false, elapsed: 0)
            }
        }
        inputBar.onVoiceFinished = { [weak self] in
            self?.finishVoiceCapture()
        }
        inputBar.onVoiceCancelled = { [weak self] in
            self?.cancelVoiceCapture()
        }

        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)

        view.addSubview(inputBar)
        view.addSubview(recordingIndicator)
        [scrollView, stack, inputBar, recordingIndicator].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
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
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scrollView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 34),
            scrollView.bottomAnchor.constraint(equalTo: inputBar.topAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            inputBarBottomConstraint!,
            inputBar.heightAnchor.constraint(equalToConstant: 46),
            recordingIndicator.centerXAnchor.constraint(equalTo: inputBar.recordingCenterXAnchor),
            recordingIndicator.bottomAnchor.constraint(equalTo: inputBar.topAnchor, constant: -14),
            recordingIndicator.widthAnchor.constraint(equalToConstant: 204),
            recordingIndicator.heightAnchor.constraint(equalToConstant: 110)
        ])
        reloadDialogLines()
        observeKeyboard()
        observeDialogLines()
        startTimeRefreshTimer()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadDialogLines()
        startTimeRefreshTimer()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopTimeRefreshTimer()
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        if view.window?.isKeyWindow == true {
            inputBarBottomConstraint?.constant = -(view.safeAreaInsets.bottom + 20)
        }
    }

    deinit {
        simulatedVoicePlaybackWorkItem?.cancel()
        audioRecorder?.stop()
        audioPlayer?.stop()
        Self.deactivateSharedAudioSession()
        NotificationCenter.default.removeObserver(self)
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        guard !lines.isEmpty else {
            view.setNeedsLayout()
            view.layoutIfNeeded()
            return
        }
        var previousTimeTitle: String?
        lines.forEach { item in
            let timeTitle = dialogTimeTitle(for: item.createdAt)
            if timeTitle != previousTimeTitle {
                let day = bodyLabel(timeTitle, size: 9, color: UIColor.white.withAlphaComponent(0.45))
                day.textAlignment = .center
                stack.addArrangedSubview(day)
                previousTimeTitle = timeTitle
            }
            stack.addArrangedSubview(DialogBubbleRowView(line: item) { [weak self] tappedLine in
                self?.playVoiceLine(tappedLine)
            })
        }
        view.setNeedsLayout()
        view.layoutIfNeeded()
        scrollToBottom()
    }

    private func reloadDialogLines() {
        guard let dialogToken else {
            lines = []
            reload()
            return
        }

        let activeToken = AppState.shared.activeAccountToken
        lines = AppState.shared.privateDialogLines(dialogToken: dialogToken).map { item in
            if item.lineKind == "voice" {
                return DialogLine(
                    lineToken: item.lineToken,
                    name: item.displayAlias,
                    avatarName: item.avatarAsset,
                    content: .voice(duration: item.durationText ?? "1'", audioResource: item.audioResource),
                    isMine: item.accountToken == activeToken,
                    isPlaying: item.lineToken == playingLineToken,
                    createdAt: item.createdAt
                )
            }

            return DialogLine(
                lineToken: item.lineToken,
                name: item.displayAlias,
                avatarName: item.avatarAsset,
                content: .text(item.bodyText),
                isMine: item.accountToken == activeToken,
                createdAt: item.createdAt
            )
        }
        reload()
    }

    private func dialogTimeTitle(for date: Date) -> String {
        let now = Date()
        let calendar = Calendar.current
        let interval = max(0, now.timeIntervalSince(date))
        let minute = 60.0
        let hour = 60.0 * minute

        if interval < minute {
            return "Just now"
        }
        if interval < 10 * minute {
            return "\(max(1, Int(interval / minute))) minutes ago"
        }
        if interval < 30 * minute {
            return "\(max(10, Int(interval / minute))) minutes ago"
        }
        if interval < hour {
            return "Half an hour ago"
        }
        if interval < 2 * hour {
            return "1 hour ago"
        }
        if calendar.isDateInToday(date) {
            return Self.timeOnlyFormatter.string(from: date)
        }
        if calendar.isDateInYesterday(date) {
            return "Yesterday"
        }
        return Self.dateOnlyFormatter.string(from: date)
    }

    private func dispatchLine(_ text: String) {
        let copy = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let dialogToken, !copy.isEmpty else { return }
        runAfterCenterLoading { [weak self] in
            guard let self else { return }
            guard AppState.shared.addPrivateDialogTextLine(dialogToken: dialogToken, bodyText: copy) else {
                self.presentInfo(title: "", copy: "Send failed. Please try again.")
                return
            }
            self.dialogThread = AppState.shared.privateDialogThread(dialogToken: dialogToken)
            self.reloadDialogLines()
        }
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

    private func addVoiceLine(durationText: String, audioResource: String?) {
        guard let dialogToken else { return }
        if AppState.shared.addPrivateDialogVoiceLine(dialogToken: dialogToken, durationText: durationText, audioResource: audioResource) {
            dialogThread = AppState.shared.privateDialogThread(dialogToken: dialogToken)
            reloadDialogLines()
        }
    }

    private func beginVoiceCapture() {
        guard audioRecorder == nil, !isSimulatedVoiceCaptureActive else { return }
        voiceCaptureRequestID += 1
        let requestID = voiceCaptureRequestID
        wantsVoiceCapture = true
        recordingIndicator.setRecording(true, elapsed: 0)
        ensureMicrophoneAccess(copy: "Microphone access is required to record voice messages. Please enable microphone access in Settings.") { [weak self] allowed in
            guard let self else { return }
            guard requestID == self.voiceCaptureRequestID else { return }
            if allowed, self.wantsVoiceCapture {
                self.startVoiceCapture()
            } else {
                self.recordingIndicator.setRecording(false, elapsed: 0)
                self.deactivateAudioSession()
            }
        }
    }

    private func startVoiceCapture() {
        guard wantsVoiceCapture, audioRecorder == nil, !isSimulatedVoiceCaptureActive else { return }

        do {
            audioPlayer?.stop()
            audioPlayer = nil
            playingLineToken = nil
#if targetEnvironment(simulator)
            let url = try DialogAudioStore.makeAudioURL(withExtension: "wav")
            audioRecorderURL = url
            voiceCaptureStartedAt = Date()
            isSimulatedVoiceCaptureActive = true
            recordingIndicator.setRecording(true, elapsed: 0)
            startVoiceCaptureTimer()
            return
#else
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .default)
            try session.setActive(true)
            guard let availableInputs = session.availableInputs, !availableInputs.isEmpty else {
                deactivateAudioSession()
                throw DialogAudioError.noInputDevice
            }

            let url = try DialogAudioStore.makeAudioURL()
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
            ]
            let recorder = try AVAudioRecorder(url: url, settings: settings)
            recorder.delegate = self
            recorder.prepareToRecord()
            recorder.record()
            audioRecorder = recorder
            audioRecorderURL = url
            voiceCaptureStartedAt = Date()
            recordingIndicator.setRecording(true, elapsed: 0)
            startVoiceCaptureTimer()
#endif
        } catch {
            audioRecorder = nil
            audioRecorderURL = nil
            voiceCaptureStartedAt = nil
            isSimulatedVoiceCaptureActive = false
            stopVoiceCaptureTimer()
            recordingIndicator.setRecording(false, elapsed: 0)
            deactivateAudioSession()
            if case DialogAudioError.noInputDevice = error {
                presentInfo(title: "", copy: "No microphone input is available.")
            } else {
                presentInfo(title: "", copy: "Unable to start recording.")
            }
        }
    }

    private func finishVoiceCapture() {
        wantsVoiceCapture = false
        voiceCaptureRequestID += 1
        guard let url = audioRecorderURL, audioRecorder != nil || isSimulatedVoiceCaptureActive else {
            stopVoiceCaptureTimer()
            voiceCaptureStartedAt = nil
            isSimulatedVoiceCaptureActive = false
            recordingIndicator.setRecording(false, elapsed: 0)
            return
        }

        if let voiceCaptureStartedAt,
           Date().timeIntervalSince(voiceCaptureStartedAt) < minimumVoiceCaptureDuration {
            cancelVoiceCapture()
            return
        }

        let duration = currentVoiceCaptureDuration()
        if let recorder = audioRecorder {
            recorder.stop()
        } else if isSimulatedVoiceCaptureActive {
            do {
                try DialogAudioStore.writeSilentWave(to: url, duration: duration)
            } catch {
                audioRecorder = nil
                audioRecorderURL = nil
                voiceCaptureStartedAt = nil
                isSimulatedVoiceCaptureActive = false
                stopVoiceCaptureTimer()
                recordingIndicator.setRecording(false, elapsed: 0)
                presentInfo(title: "", copy: "Unable to save recording.")
                return
            }
        }

        audioRecorder = nil
        audioRecorderURL = nil
        voiceCaptureStartedAt = nil
        isSimulatedVoiceCaptureActive = false
        stopVoiceCaptureTimer()
        recordingIndicator.setRecording(false, elapsed: 0)
        deactivateAudioSession()

        guard FileManager.default.fileExists(atPath: url.path),
              let resource = DialogAudioStore.reference(for: url)
        else {
            presentInfo(title: "", copy: "Unable to save recording.")
            return
        }

        runAfterCenterLoading { [weak self] in
            self?.addVoiceLine(durationText: "\(duration)'", audioResource: resource)
        }
    }

    private func cancelVoiceCapture() {
        wantsVoiceCapture = false
        voiceCaptureRequestID += 1
        audioRecorder?.stop()
        audioRecorder = nil
        isSimulatedVoiceCaptureActive = false
        voiceCaptureStartedAt = nil
        stopVoiceCaptureTimer()
        recordingIndicator.setRecording(false, elapsed: 0)
        deactivateAudioSession()
        if let audioRecorderURL {
            try? FileManager.default.removeItem(at: audioRecorderURL)
        }
        audioRecorderURL = nil
    }

    private func startVoiceCaptureTimer() {
        stopVoiceCaptureTimer()
        voiceCaptureTimer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.voiceCaptureTimerTick()
            }
        }
    }

    private func stopVoiceCaptureTimer() {
        voiceCaptureTimer?.invalidate()
        voiceCaptureTimer = nil
    }

    private func voiceCaptureTimerTick() {
        let duration = currentVoiceCaptureDuration()
        recordingIndicator.setRecording(true, elapsed: duration)
        if TimeInterval(duration) >= maximumVoiceCaptureDuration {
            finishVoiceCapture()
        }
    }

    private func currentVoiceCaptureDuration() -> Int {
        guard let voiceCaptureStartedAt else { return 1 }
        return min(max(1, Int(ceil(Date().timeIntervalSince(voiceCaptureStartedAt)))), Int(maximumVoiceCaptureDuration))
    }

    private func playVoiceLine(_ line: DialogLine) {
        guard case .voice(let duration, let audioResource) = line.content,
              let audioResource,
              let url = DialogAudioStore.url(for: audioResource)
        else { return }

        if playingLineToken == line.lineToken {
            audioPlayer?.stop()
            audioPlayer = nil
            playingLineToken = nil
            deactivateAudioSession()
            reloadDialogLines()
            return
        }

#if targetEnvironment(simulator)
        simulatedVoicePlaybackWorkItem?.cancel()
        audioPlayer?.stop()
        audioPlayer = nil
        playingLineToken = line.lineToken
        reloadDialogLines()

        let workItem = DispatchWorkItem { [weak self] in
            Task { @MainActor in
                guard self?.playingLineToken == line.lineToken else { return }
                self?.playingLineToken = nil
                self?.reloadDialogLines()
            }
        }
        simulatedVoicePlaybackWorkItem = workItem
        let digits = duration.filter(\.isNumber)
        DispatchQueue.main.asyncAfter(deadline: .now() + TimeInterval(max(1, min(Int(digits) ?? 1, 60))), execute: workItem)
        _ = url
        return
#else
        do {
            audioPlayer?.stop()
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            player.prepareToPlay()
            audioPlayer = player
            playingLineToken = line.lineToken
            reloadDialogLines()
            player.play()
        } catch {
            playingLineToken = nil
            audioPlayer = nil
            deactivateAudioSession()
            reloadDialogLines()
            presentInfo(title: "", copy: "Unable to play recording.")
        }
#endif
    }

    private func scrollToBottom() {
        let bottomOffset = max(
            -scrollView.adjustedContentInset.top,
            scrollView.contentSize.height - scrollView.bounds.height + scrollView.adjustedContentInset.bottom
        )
        scrollView.setContentOffset(CGPoint(x: 0, y: bottomOffset), animated: false)
    }

    private func startTimeRefreshTimer() {
        stopTimeRefreshTimer()
        guard !lines.isEmpty else { return }
        timeRefreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.reload()
            }
        }
    }

    private func stopTimeRefreshTimer() {
        timeRefreshTimer?.invalidate()
        timeRefreshTimer = nil
    }

    private func deactivateAudioSession() {
        Self.deactivateSharedAudioSession()
    }

    nonisolated private static func deactivateSharedAudioSession() {
#if targetEnvironment(simulator)
        return
#else
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
#endif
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

    private func observeDialogLines() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(privateDialogLinesDidChange(_:)),
            name: .riderPrivateDialogLinesDidChange,
            object: nil
        )
    }

    @objc private func privateDialogLinesDidChange(_ notification: Notification) {
        guard let token = notification.object as? String, token == dialogToken else { return }
        dialogThread = AppState.shared.privateDialogThread(dialogToken: token)
        reloadDialogLines()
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
            self.scrollToBottom()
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

extension DialogViewController: @preconcurrency AVAudioRecorderDelegate, @preconcurrency AVAudioPlayerDelegate {
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor [weak self] in
            self?.handleVoiceCaptureEncodeError()
        }
    }

    @MainActor
    private func handleVoiceCaptureEncodeError() {
        voiceCaptureRequestID += 1
        wantsVoiceCapture = false
        audioRecorder = nil
        audioRecorderURL = nil
        voiceCaptureStartedAt = nil
        stopVoiceCaptureTimer()
        recordingIndicator.setRecording(false, elapsed: 0)
        deactivateAudioSession()
        presentInfo(title: "", copy: "Unable to save recording.")
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor [weak self] in
            self?.finishVoicePlayback()
        }
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor [weak self] in
            self?.finishVoicePlayback()
        }
    }

    @MainActor
    private func finishVoicePlayback() {
        playingLineToken = nil
        audioPlayer = nil
        deactivateAudioSession()
        reloadDialogLines()
    }
}

private final class DialogRecordingIndicatorView: UIView {
    private let waveformBars: [UIView]
    private let durationLabel = UILabel()

    override init(frame: CGRect) {
        let background = UIImageView(image: UIImage(named: "voice_room_recording_bubble"))
        background.contentMode = .scaleToFill
        let barHeights: [CGFloat] = [8, 14, 20, 12, 17, 24, 16, 12, 19, 11, 7]
        waveformBars = barHeights.enumerated().map { index, height in
            let bar = UIView()
            bar.backgroundColor = index < 5 ? Theme.orange : UIColor.black.withAlphaComponent(0.18)
            bar.layer.cornerRadius = 1
            bar.translatesAutoresizingMaskIntoConstraints = false
            NSLayoutConstraint.activate([
                bar.widthAnchor.constraint(equalToConstant: 2),
                bar.heightAnchor.constraint(equalToConstant: height)
            ])
            return bar
        }

        super.init(frame: frame)
        isHidden = true
        isUserInteractionEnabled = false

        let waveform = UIStackView(arrangedSubviews: waveformBars)
        waveform.axis = .horizontal
        waveform.alignment = .center
        waveform.spacing = 3

        durationLabel.text = "00:00"
        durationLabel.textColor = UIColor.black.withAlphaComponent(0.55)
        durationLabel.font = Theme.adventorFont(11)
        durationLabel.textAlignment = .center

        [background, waveform, durationLabel].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: leadingAnchor),
            background.trailingAnchor.constraint(equalTo: trailingAnchor),
            background.topAnchor.constraint(equalTo: topAnchor),
            background.bottomAnchor.constraint(equalTo: bottomAnchor),
            waveform.centerXAnchor.constraint(equalTo: centerXAnchor),
            waveform.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -12),
            durationLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            durationLabel.topAnchor.constraint(equalTo: waveform.bottomAnchor, constant: 7)
        ])
    }

    func setRecording(_ recording: Bool, elapsed: Int) {
        isHidden = !recording
        durationLabel.text = Self.formatDuration(elapsed)
        waveformBars.forEach { bar in
            bar.layer.removeAnimation(forKey: "dialogVoiceWave")
        }
        guard recording else { return }

        for (index, bar) in waveformBars.enumerated() {
            let animation = CABasicAnimation(keyPath: "transform.scale.y")
            animation.fromValue = 0.45
            animation.toValue = 1.15
            animation.duration = 0.34 + Double(index % 4) * 0.06
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            bar.layer.add(animation, forKey: "dialogVoiceWave")
        }
    }

    private static func formatDuration(_ elapsed: Int) -> String {
        let value = max(elapsed, 0)
        return String(format: "%02d:%02d", value / 60, value % 60)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private enum DialogAudioStore {
    private static let folderReference = "rider_media/dialog_audio"

    static func makeAudioURL(withExtension pathExtension: String = "m4a") throws -> URL {
        let folder = try audioFolderURL()
        return folder.appendingPathComponent("\(UUID().uuidString).\(pathExtension)")
    }

    static func writeSilentWave(to url: URL, duration: Int) throws {
        let sampleRate: UInt32 = 8_000
        let channelCount: UInt16 = 1
        let bitsPerSample: UInt16 = 16
        let byteRate = sampleRate * UInt32(channelCount) * UInt32(bitsPerSample / 8)
        let blockAlign = channelCount * (bitsPerSample / 8)
        let sampleCount = max(1, duration) * Int(sampleRate)
        let audioByteCount = UInt32(sampleCount * Int(blockAlign))

        var data = Data()
        func appendASCII(_ text: String) {
            data.append(text.data(using: .ascii) ?? Data())
        }
        func appendUInt16(_ value: UInt16) {
            var littleEndianValue = value.littleEndian
            data.append(Data(bytes: &littleEndianValue, count: MemoryLayout<UInt16>.size))
        }
        func appendUInt32(_ value: UInt32) {
            var littleEndianValue = value.littleEndian
            data.append(Data(bytes: &littleEndianValue, count: MemoryLayout<UInt32>.size))
        }

        appendASCII("RIFF")
        appendUInt32(36 + audioByteCount)
        appendASCII("WAVE")
        appendASCII("fmt ")
        appendUInt32(16)
        appendUInt16(1)
        appendUInt16(channelCount)
        appendUInt32(sampleRate)
        appendUInt32(byteRate)
        appendUInt16(blockAlign)
        appendUInt16(bitsPerSample)
        appendASCII("data")
        appendUInt32(audioByteCount)
        data.append(Data(repeating: 0, count: Int(audioByteCount)))
        try data.write(to: url, options: [.atomic])
    }

    static func reference(for url: URL) -> String? {
        guard url.path.contains("/\(folderReference)/") else { return nil }
        return "\(folderReference)/\(url.lastPathComponent)"
    }

    static func url(for reference: String) -> URL? {
        guard reference.hasPrefix("\(folderReference)/"),
              let supportURL = try? FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
              )
        else { return nil }

        return supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(reference)
    }

    private static func audioFolderURL() throws -> URL {
        let supportURL = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let folder = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(folderReference, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder
    }
}

private enum DialogAudioError: Error {
    case noInputDevice
}

private struct DialogSection {
    let title: String
    var lines: [DialogLine]
}

private final class DialogInputBar: UIView {
    var onSend: ((String) -> Void)?
    var onRecordingStateChange: ((Bool) -> Void)?
    var onVoiceFinished: (() -> Void)?
    var onVoiceCancelled: (() -> Void)?

    var recordingCenterXAnchor: NSLayoutXAxisAnchor { mic.centerXAnchor }

    private let textField = UITextField()
    private let input = UIView()
    private let send = DialogExpandedTouchButton(type: .custom)
    private let mic = DialogRecordingTouchButton(type: .custom)
    private var inputTrailingConstraint: NSLayoutConstraint!
    private var inputCompactWidthConstraint: NSLayoutConstraint!
    private var micLeadingConstraint: NSLayoutConstraint!
    private var micWidthConstraint: NSLayoutConstraint!
    private var sendTrailingConstraint: NSLayoutConstraint!
    private var sendCenterConstraint: NSLayoutConstraint!
    private var textFieldLeadingConstraint: NSLayoutConstraint!
    private var textFieldTrailingConstraint: NSLayoutConstraint!
    private var recordingPress: UILongPressGestureRecognizer!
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
        recordingPress = UILongPressGestureRecognizer(target: self, action: #selector(recordingPressChanged(_:)))
        recordingPress.minimumPressDuration = 0.12
        recordingPress.cancelsTouchesInView = true
        recordingPress.isEnabled = false
        mic.addGestureRecognizer(recordingPress)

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

    @objc private func recordingPressChanged(_ recognizer: UILongPressGestureRecognizer) {
        guard isRecordingMode else { return }
        let isInsideOrangeArea = mic.bounds.insetBy(dx: -16, dy: -16).contains(recognizer.location(in: mic))
        switch recognizer.state {
        case .began:
            setMicPressed(true)
            onRecordingStateChange?(true)
        case .ended:
            setMicPressed(false)
            onRecordingStateChange?(false)
            if isInsideOrangeArea {
                onVoiceFinished?()
            } else {
                onVoiceCancelled?()
            }
        case .cancelled, .failed:
            setMicPressed(false)
            onRecordingStateChange?(false)
            onVoiceCancelled?()
        default:
            break
        }
    }

    private func setRecordingMode(_ enabled: Bool, animated: Bool) {
        guard isRecordingMode != enabled else { return }
        isRecordingMode = enabled
        recordingPress.isEnabled = enabled
        if !enabled {
            setMicPressed(false)
            onRecordingStateChange?(false)
        }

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

    private func setMicPressed(_ pressed: Bool) {
        let color = pressed ? Theme.orangeDark : Theme.orange
        if var configuration = mic.configuration {
            configuration.background.backgroundColor = color
            mic.configuration = configuration
        } else {
            mic.backgroundColor = color
        }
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

private final class DialogRecordingTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -16, dy: -16).contains(point)
    }
}

private final class DialogExpandedTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -10, dy: -10).contains(point)
    }
}

private final class DialogBubbleRowView: UIView {
    init(line: DialogLine, onVoiceTap: @escaping (DialogLine) -> Void) {
        super.init(frame: .zero)

        let avatar = UIImageView(image: appVisualImage(reference: line.avatarName, fallback: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 20
        avatar.clipsToBounds = true

        let bubble = DialogLineContentView(line: line, onVoiceTap: { onVoiceTap(line) })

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
    init(line: DialogLine, onVoiceTap: @escaping () -> Void) {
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
        case .voice(let duration, _):
            backgroundColor = line.isMine ? .white : .black
            let audio = DialogAudioPill(
                duration: duration,
                tintColor: line.isMine ? .black : .white,
                isPlaying: line.isPlaying,
                onTap: onVoiceTap
            )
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
    private var onTap: (() -> Void)?

    init(duration: String, tintColor: UIColor, isPlaying: Bool, onTap: @escaping () -> Void) {
        super.init(frame: .zero)
        backgroundColor = .clear
        isUserInteractionEnabled = true

        let bars = DialogVoiceWaveBarsView(tintColor: tintColor)
        bars.setPlaying(isPlaying)
        let label = UILabel()
        label.text = duration
        label.textColor = tintColor
        label.font = Theme.bodyFont(11)
        self.onTap = onTap
        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapped)))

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

    @objc private func tapped() {
        onTap?()
    }
}

private final class DialogVoiceWaveBarsView: UIView {
    private var bars: [UIView] = []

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
            bars.append(bar)
            previous = bar
        }
    }

    func setPlaying(_ playing: Bool) {
        bars.enumerated().forEach { index, bar in
            bar.layer.removeAnimation(forKey: "dialogAudioWave")
            guard playing else { return }
            bar.backgroundColor = Theme.orange
            let animation = CABasicAnimation(keyPath: "transform.scale.y")
            animation.fromValue = 0.45
            animation.toValue = 1.25
            animation.duration = 0.28 + Double(index % 3) * 0.06
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            bar.layer.add(animation, forKey: "dialogAudioWave")
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

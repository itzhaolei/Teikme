@preconcurrency import AVFoundation
import UIKit

final class VoiceRoomViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    private var recording = false
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var roomItems: [(title: String, backgroundName: String, token: String)] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "RideChat Rooms",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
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

        [tableView].forEach {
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
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(riderRoomsDidChange),
            name: .riderRoomsDidChange,
            object: nil
        )
        reloadRooms()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadRooms()
    }

    @objc private func toggle() {
        recording.toggle()
        presentInfo(title: recording ? "Joined Room" : "Room Muted", copy: "RideChat is showing a local room preview. No microphone audio is captured.")
    }

    @objc private func riderRoomsDidChange() {
        reloadRooms()
    }

    private func reloadRooms() {
        let rooms = AppState.shared.riderRooms
        roomItems = rooms.map { ($0.descriptionText, $0.coverResource, $0.roomToken) }
        tableView.reloadData()
    }
}

extension VoiceRoomViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        roomItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: VoiceRoomRoomCell.reuseIdentifier, for: indexPath) as? VoiceRoomRoomCell else {
            return UITableViewCell()
        }
        let room = roomItems[indexPath.row]
        cell.configure(title: room.title, backgroundName: room.backgroundName)
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        146
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        navigationController?.pushViewController(VoiceRoomDetailViewController(roomToken: roomItems[indexPath.row].token), animated: true)
    }
}

final class VoiceRoomDetailViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    private let contextToken: String?
    private let lineScrollView = UIScrollView()
    private let lineContentView = UIView()
    private let lineStack = UIStackView()
    private let inputBar = VoiceRoomInputBar()
    private let recordingIndicator = VoiceRoomRecordingIndicatorView()
    private var inputBarBottomConstraint: NSLayoutConstraint?
    private var lines: [VoiceRoomLine] = []
    private var audioRecorder: AVAudioRecorder?
    private var audioRecorderURL: URL?
    private var audioPlayer: AVAudioPlayer?
    private var playingDialogToken: String?
    private var wantsVoiceCapture = false
    private var voiceCaptureStartedAt: Date?
    private var voiceCaptureTimer: Timer?
    private var voiceCaptureRequestID = 0
    private var isSimulatedVoiceCaptureActive = false
    private var simulatedVoicePlaybackWorkItem: DispatchWorkItem?
    private let maximumVoiceCaptureDuration: TimeInterval = 60
    private let minimumVoiceCaptureDuration: TimeInterval = 0.35

    init(roomToken: String? = nil) {
        contextToken = roomToken
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        contextToken = nil
        super.init(coder: coder)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.accessibilityIdentifier = contextToken.map { "voice-room-detail-\($0)" }
        view.backgroundColor = UIColor(red: 31.0 / 255.0, green: 31.0 / 255.0, blue: 31.0 / 255.0, alpha: 1)

        let backgroundImageView = UIImageView(image: UIImage(named: "voice_room_background"))
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.clipsToBounds = true
        // BaseViewController has a full-screen gradient at index 0, so this
        // background must sit above it rather than underneath it.
        view.insertSubview(backgroundImageView, aboveSubview: view.subviews.first!)
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false

        let backgroundMask = UIView()
        backgroundMask.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        view.insertSubview(backgroundMask, aboveSubview: backgroundImageView)
        backgroundMask.translatesAutoresizingMaskIntoConstraints = false

        let topDecorationImageView = UIImageView(image: UIImage(named: "voice_room_top_decoration"))
        topDecorationImageView.contentMode = .scaleAspectFit
        view.insertSubview(topDecorationImageView, aboveSubview: backgroundImageView)
        topDecorationImageView.translatesAutoresizingMaskIntoConstraints = false

        let navigationBar = addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openMore() }
        )

        let room = contextToken.flatMap { token in
            AppState.shared.riderRooms.first { $0.roomToken == token }
        }
        let roster = contextToken.map { AppState.shared.riderRoomRoster(roomToken: $0, limit: 3) } ?? []
        let participants = VoiceRoomParticipantsView(
            avatarReferences: roster.map(\.avatarAsset),
            extraCount: max((room?.memberCount ?? roster.count) - roster.count, 0)
        )
        lineScrollView.showsVerticalScrollIndicator = false
        lineScrollView.alwaysBounceVertical = true

        lineStack.axis = .vertical
        lineStack.alignment = .fill
        lineStack.spacing = 12

        inputBar.onSend = { [weak self] text in
            self?.addTextLine(text)
            self?.view.endEditing(true)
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

        lineScrollView.addSubview(lineContentView)
        lineContentView.addSubview(lineStack)

        [participants, lineScrollView, inputBar, recordingIndicator].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        lineContentView.translatesAutoresizingMaskIntoConstraints = false
        lineStack.translatesAutoresizingMaskIntoConstraints = false

        inputBarBottomConstraint = inputBar.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -(view.safeAreaInsets.bottom + 20))

        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            backgroundMask.leadingAnchor.constraint(equalTo: backgroundImageView.leadingAnchor),
            backgroundMask.trailingAnchor.constraint(equalTo: backgroundImageView.trailingAnchor),
            backgroundMask.topAnchor.constraint(equalTo: backgroundImageView.topAnchor),
            backgroundMask.bottomAnchor.constraint(equalTo: backgroundImageView.bottomAnchor),

            topDecorationImageView.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            topDecorationImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            participants.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            participants.centerYAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -22),
            participants.heightAnchor.constraint(equalToConstant: 40),

            lineScrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            lineScrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            lineScrollView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 64),
            lineScrollView.bottomAnchor.constraint(equalTo: inputBar.topAnchor, constant: -32),

            lineContentView.leadingAnchor.constraint(equalTo: lineScrollView.contentLayoutGuide.leadingAnchor),
            lineContentView.trailingAnchor.constraint(equalTo: lineScrollView.contentLayoutGuide.trailingAnchor),
            lineContentView.topAnchor.constraint(equalTo: lineScrollView.contentLayoutGuide.topAnchor),
            lineContentView.bottomAnchor.constraint(equalTo: lineScrollView.contentLayoutGuide.bottomAnchor),
            lineContentView.widthAnchor.constraint(equalTo: lineScrollView.frameLayoutGuide.widthAnchor),
            lineContentView.heightAnchor.constraint(greaterThanOrEqualTo: lineScrollView.frameLayoutGuide.heightAnchor),

            lineStack.leadingAnchor.constraint(equalTo: lineContentView.leadingAnchor, constant: 20),
            lineStack.trailingAnchor.constraint(equalTo: lineContentView.trailingAnchor, constant: -20),
            lineStack.topAnchor.constraint(greaterThanOrEqualTo: lineContentView.topAnchor),
            lineStack.bottomAnchor.constraint(equalTo: lineContentView.bottomAnchor),

            inputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            inputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            inputBar.heightAnchor.constraint(equalToConstant: 46),
            inputBarBottomConstraint!,

            recordingIndicator.centerXAnchor.constraint(equalTo: inputBar.recordingCenterXAnchor),
            recordingIndicator.bottomAnchor.constraint(equalTo: inputBar.topAnchor, constant: -14),
            recordingIndicator.widthAnchor.constraint(equalToConstant: 204),
            recordingIndicator.heightAnchor.constraint(equalToConstant: 110)
        ])

        observeKeyboard()
        observeDialogChanges()
        reloadRoomLines()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        scrollLinesToBottom()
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

    @objc private func openMore() {
        let sheet = ReportBlockViewController(showsRestrictionAction: false)
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    private func scrollLinesToBottom() {
        let bottomOffset = max(
            -lineScrollView.adjustedContentInset.top,
            lineScrollView.contentSize.height - lineScrollView.bounds.height + lineScrollView.adjustedContentInset.bottom
        )
        lineScrollView.setContentOffset(CGPoint(x: 0, y: bottomOffset), animated: false)
    }

    private func reloadRoomLines() {
        guard let contextToken else {
            lines = []
            renderLines()
            return
        }

        let activeToken = AppState.shared.activeAccountToken
        lines = AppState.shared.riderRoomDialogs(roomToken: contextToken).map { dialog in
            if dialog.lineKind == "voice" {
                return .voice(
                    dialogToken: dialog.dialogToken,
                    name: dialog.displayAlias,
                    avatarName: dialog.avatarAsset,
                    duration: dialog.durationText ?? "12'",
                    audioResource: dialog.audioResource,
                    isPlaying: dialog.dialogToken == playingDialogToken,
                    isMine: dialog.accountToken == activeToken
                )
            }

            return .text(
                dialogToken: dialog.dialogToken,
                name: dialog.displayAlias,
                avatarName: dialog.avatarAsset,
                text: dialog.bodyText,
                isMine: dialog.accountToken == activeToken
            )
        }
        renderLines()
    }

    private func renderLines() {
        lineStack.arrangedSubviews.forEach {
            lineStack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }
        lines.forEach { line in
            lineStack.addArrangedSubview(VoiceRoomLineBubbleView(line: line) { [weak self] tappedLine in
                self?.playVoiceLine(tappedLine)
            })
        }
        view.setNeedsLayout()
        view.layoutIfNeeded()
        scrollLinesToBottom()
    }

    private func addTextLine(_ text: String) {
        guard let contextToken else { return }
        if AppState.shared.addRiderRoomTextDialog(roomToken: contextToken, bodyText: text) {
            reloadRoomLines()
        }
    }

    private func addVoiceLine(durationText: String, audioResource: String?) {
        guard let contextToken else { return }
        if AppState.shared.addRiderRoomVoiceDialog(roomToken: contextToken, durationText: durationText, audioResource: audioResource) {
            reloadRoomLines()
        }
    }

    private func beginVoiceCapture() {
        guard audioRecorder == nil, !isSimulatedVoiceCaptureActive else { return }
        voiceCaptureRequestID += 1
        let requestID = voiceCaptureRequestID
        wantsVoiceCapture = true
        recordingIndicator.setRecording(true, elapsed: 0)
        ensureMicrophoneAccess(copy: "Microphone access is required to record room audio. Please enable microphone access in Settings.") { [weak self] allowed in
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
            playingDialogToken = nil
#if targetEnvironment(simulator)
            let url = try VoiceRoomAudioStore.makeAudioURL(withExtension: "wav")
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
                throw VoiceRoomAudioError.noInputDevice
            }

            let url = try VoiceRoomAudioStore.makeAudioURL()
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
            if case VoiceRoomAudioError.noInputDevice = error {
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
                try VoiceRoomAudioStore.writeSilentWave(to: url, duration: duration)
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
              let resource = VoiceRoomAudioStore.reference(for: url)
        else {
            presentInfo(title: "", copy: "Unable to save recording.")
            return
        }

        addVoiceLine(durationText: "\(duration)'", audioResource: resource)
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

    private func playVoiceLine(_ line: VoiceRoomLine) {
        guard case .voice(let dialogToken, _, _, _, let audioResource, _, _) = line,
              let audioResource,
              let url = VoiceRoomAudioStore.url(for: audioResource)
        else { return }

        if playingDialogToken == dialogToken {
            audioPlayer?.stop()
            audioPlayer = nil
            playingDialogToken = nil
            deactivateAudioSession()
            reloadRoomLines()
            return
        }

#if targetEnvironment(simulator)
        simulatedVoicePlaybackWorkItem?.cancel()
        audioPlayer?.stop()
        audioPlayer = nil
        playingDialogToken = dialogToken
        reloadRoomLines()

        let workItem = DispatchWorkItem { [weak self] in
            Task { @MainActor in
                guard self?.playingDialogToken == dialogToken else { return }
                self?.playingDialogToken = nil
                self?.reloadRoomLines()
            }
        }
        simulatedVoicePlaybackWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + simulatedPlaybackDuration(for: line), execute: workItem)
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
            playingDialogToken = dialogToken
            reloadRoomLines()
            player.play()
        } catch {
            playingDialogToken = nil
            audioPlayer = nil
            deactivateAudioSession()
            reloadRoomLines()
            presentInfo(title: "", copy: "Unable to play recording.")
        }
#endif
    }

    private func simulatedPlaybackDuration(for line: VoiceRoomLine) -> TimeInterval {
        guard case .voice(_, _, _, let duration, _, _, _) = line else { return 1 }
        let digits = duration.filter(\.isNumber)
        return TimeInterval(max(1, min(Int(digits) ?? 1, Int(maximumVoiceCaptureDuration))))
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

    private func observeDialogChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(roomDialogsDidChange(_:)),
            name: .riderRoomDialogsDidChange,
            object: nil
        )
    }

    @objc private func roomDialogsDidChange(_ notification: Notification) {
        guard let token = notification.object as? String, token == contextToken else { return }
        reloadRoomLines()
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
            self.scrollLinesToBottom()
        }
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
}

extension VoiceRoomDetailViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        return touchedView !== inputBar && !touchedView.isDescendant(of: inputBar)
    }
}

extension VoiceRoomDetailViewController: @preconcurrency AVAudioRecorderDelegate, @preconcurrency AVAudioPlayerDelegate {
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
        playingDialogToken = nil
        audioPlayer = nil
        deactivateAudioSession()
        reloadRoomLines()
    }
}

private enum VoiceRoomLine {
    case voice(dialogToken: String, name: String, avatarName: String?, duration: String, audioResource: String?, isPlaying: Bool, isMine: Bool)
    case text(dialogToken: String, name: String, avatarName: String?, text: String, isMine: Bool)

    var name: String {
        switch self {
        case .voice(_, let name, _, _, _, _, _), .text(_, let name, _, _, _):
            return name
        }
    }

    var avatarName: String? {
        switch self {
        case .voice(_, _, let avatarName, _, _, _, _), .text(_, _, let avatarName, _, _):
            return avatarName
        }
    }

    var isMine: Bool {
        switch self {
        case .voice(_, _, _, _, _, _, let isMine), .text(_, _, _, _, let isMine):
            return isMine
        }
    }

    var isPlaying: Bool {
        switch self {
        case .voice(_, _, _, _, _, let isPlaying, _):
            return isPlaying
        case .text:
            return false
        }
    }

}

private final class VoiceRoomParticipantsView: UIView {
    init(avatarReferences: [String?], extraCount: Int) {
        super.init(frame: .zero)
        backgroundColor = .black
        layer.cornerRadius = 4

        let references = avatarReferences.isEmpty ? ["nolly_avatar"] : avatarReferences
        let avatarViews = references.prefix(3).map { avatar($0) }
        let count = UILabel()
        count.text = "+\(extraCount)"
        count.textColor = .white
        count.font = Theme.bodyFont(13)
        count.isHidden = extraCount <= 0

        (avatarViews + [count]).forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        var constraints: [NSLayoutConstraint] = []
        var previousView: UIView?
        avatarViews.forEach { imageView in
            constraints += [
                imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 24),
                imageView.heightAnchor.constraint(equalToConstant: 24)
            ]

            if let previousView {
                constraints.append(imageView.leadingAnchor.constraint(equalTo: previousView.trailingAnchor, constant: 8))
            } else {
                constraints.append(imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 13))
            }
            previousView = imageView
        }

        if let previousView, extraCount > 0 {
            constraints += [
                count.leadingAnchor.constraint(equalTo: previousView.trailingAnchor, constant: 11),
                count.centerYAnchor.constraint(equalTo: centerYAnchor),
                count.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -13)
            ]
        } else if let previousView {
            constraints.append(previousView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -13))
        } else {
            constraints += [
                count.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 13),
                count.centerYAnchor.constraint(equalTo: centerYAnchor),
                count.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -13)
            ]
        }
        NSLayoutConstraint.activate(constraints)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func avatar(_ imageReference: String?) -> UIImageView {
        let imageView = UIImageView(image: appVisualImage(reference: imageReference, fallback: "nolly_avatar"))
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 12
        imageView.clipsToBounds = true
        imageView.layer.borderColor = UIColor.black.cgColor
        imageView.layer.borderWidth = 1
        return imageView
    }
}

private final class VoiceRoomLineBubbleView: UIView {
    init(line: VoiceRoomLine, onVoiceTap: @escaping (VoiceRoomLine) -> Void) {
        super.init(frame: .zero)
        backgroundColor = .clear

        let bubble = UIView()
        bubble.backgroundColor = .black
        bubble.layer.cornerRadius = 4

        let avatar = UIImageView(image: appVisualImage(reference: line.avatarName, fallback: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 20
        avatar.clipsToBounds = true

        let nameLabel = UILabel()
        nameLabel.text = line.name
        nameLabel.textColor = .white
        nameLabel.font = Theme.bodyFont(17)
        nameLabel.numberOfLines = 1

        addSubview(bubble)
        bubble.addSubview(avatar)
        bubble.addSubview(nameLabel)
        bubble.translatesAutoresizingMaskIntoConstraints = false
        avatar.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        var constraints: [NSLayoutConstraint] = [
            bubble.topAnchor.constraint(equalTo: topAnchor),
            bubble.bottomAnchor.constraint(equalTo: bottomAnchor),
            avatar.topAnchor.constraint(equalTo: bubble.topAnchor, constant: 14),
            avatar.widthAnchor.constraint(equalToConstant: 40),
            avatar.heightAnchor.constraint(equalToConstant: 40),
            nameLabel.topAnchor.constraint(equalTo: bubble.topAnchor, constant: 18)
        ]

        switch line {
        case .voice(_, _, _, let duration, _, let isPlaying, _):
            let voice = VoiceRoomAudioPill(duration: duration, isPlaying: isPlaying) {
                onVoiceTap(line)
            }
            bubble.addSubview(voice)
            voice.translatesAutoresizingMaskIntoConstraints = false
            constraints += [
                voice.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
                voice.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
                voice.widthAnchor.constraint(equalToConstant: 66),
                voice.heightAnchor.constraint(equalToConstant: 24),
                voice.bottomAnchor.constraint(equalTo: bubble.bottomAnchor, constant: -14),
                heightAnchor.constraint(greaterThanOrEqualToConstant: 80)
            ]
            if line.isMine {
                constraints.append(voice.trailingAnchor.constraint(lessThanOrEqualTo: avatar.leadingAnchor, constant: -8))
            } else {
                constraints.append(voice.trailingAnchor.constraint(lessThanOrEqualTo: bubble.trailingAnchor, constant: -16))
            }
        case .text(_, _, _, let text, _):
            let textLabel = UILabel()
            textLabel.text = text
            textLabel.textColor = .white
            textLabel.font = Theme.bodyFont(13)
            textLabel.numberOfLines = 0
            bubble.addSubview(textLabel)
            textLabel.translatesAutoresizingMaskIntoConstraints = false
            constraints += [
                textLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
                textLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 6),
                textLabel.widthAnchor.constraint(lessThanOrEqualToConstant: 260),
                textLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 66),
                textLabel.bottomAnchor.constraint(equalTo: bubble.bottomAnchor, constant: -15),
                heightAnchor.constraint(greaterThanOrEqualToConstant: 80)
            ]
            if line.isMine {
                constraints.append(textLabel.trailingAnchor.constraint(lessThanOrEqualTo: avatar.leadingAnchor, constant: -8))
            } else {
                constraints.append(textLabel.trailingAnchor.constraint(equalTo: bubble.trailingAnchor, constant: -16))
            }
        }

        if line.isMine {
            constraints += [
                bubble.trailingAnchor.constraint(equalTo: trailingAnchor),
                bubble.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 70),
                avatar.trailingAnchor.constraint(equalTo: bubble.trailingAnchor, constant: -12),
                avatar.leadingAnchor.constraint(equalTo: nameLabel.trailingAnchor, constant: 8),
                nameLabel.leadingAnchor.constraint(equalTo: bubble.leadingAnchor, constant: 16),
                nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: avatar.leadingAnchor, constant: -8)
            ]
        } else {
            constraints += [
                bubble.leadingAnchor.constraint(equalTo: leadingAnchor),
                bubble.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -70),
                avatar.leadingAnchor.constraint(equalTo: bubble.leadingAnchor, constant: 12),
                nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),
                nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: bubble.trailingAnchor, constant: -16)
            ]
        }

        NSLayoutConstraint.activate(constraints)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private final class VoiceRoomAudioPill: UIView {
    init(duration: String, isPlaying: Bool, onTap: @escaping () -> Void) {
        super.init(frame: .zero)
        backgroundColor = .white
        layer.cornerRadius = 12
        isUserInteractionEnabled = true

        let bars = VoiceWaveBarsView()
        bars.setPlaying(isPlaying)
        let label = UILabel()
        label.text = duration
        label.textColor = .black
        label.font = Theme.bodyFont(11)
        let tap = UITapGestureRecognizer(target: self, action: #selector(tapped))

        [bars, label].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        addGestureRecognizer(tap)
        self.onTap = onTap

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

    private var onTap: (() -> Void)?

    @objc private func tapped() {
        onTap?()
    }
}

private final class VoiceWaveBarsView: UIView {
    private var bars: [UIView] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        let heights: [CGFloat] = [5, 10, 14, 8, 12, 6]
        var previous: UIView?
        heights.forEach { height in
            let bar = UIView()
            bar.backgroundColor = .black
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
            bar.layer.removeAnimation(forKey: "roomAudioWave")
            bar.backgroundColor = playing ? Theme.orange : .black
            guard playing else { return }
            let animation = CABasicAnimation(keyPath: "transform.scale.y")
            animation.fromValue = 0.45
            animation.toValue = 1.25
            animation.duration = 0.28 + Double(index % 3) * 0.06
            animation.autoreverses = true
            animation.repeatCount = .infinity
            animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            bar.layer.add(animation, forKey: "roomAudioWave")
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

private enum VoiceRoomAudioStore {
    private static let folderReference = "rider_media/room_audio"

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

private enum VoiceRoomAudioError: Error {
    case noInputDevice
}

private final class VoiceRoomInputBar: UIView {
    var onSend: ((String) -> Void)?
    var onRecordingStateChange: ((Bool) -> Void)?
    var onVoiceFinished: (() -> Void)?
    var onVoiceCancelled: (() -> Void)?

    var recordingCenterXAnchor: NSLayoutXAxisAnchor { mic.centerXAnchor }

    private let textField = UITextField()
    private let input = UIView()
    private let send = ExpandedTouchButton(type: .custom)
    private let mic = VoiceRoomRecordingTouchButton(type: .custom)
    private var inputTrailingConstraint: NSLayoutConstraint!
    private var inputCompactWidthConstraint: NSLayoutConstraint!
    private var micTrailingConstraint: NSLayoutConstraint!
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
        micTrailingConstraint = mic.trailingAnchor.constraint(equalTo: trailingAnchor)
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
            micTrailingConstraint,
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
        let text = (textField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            textField.resignFirstResponder()
            return
        }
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

        NSLayoutConstraint.deactivate([
            inputTrailingConstraint,
            inputCompactWidthConstraint,
            micLeadingConstraint,
            micWidthConstraint,
            sendTrailingConstraint,
            sendCenterConstraint,
            textFieldLeadingConstraint,
            textFieldTrailingConstraint
        ])

        NSLayoutConstraint.activate(enabled ? [
            inputCompactWidthConstraint,
            micLeadingConstraint,
            sendCenterConstraint
        ] : [
            inputTrailingConstraint,
            micWidthConstraint,
            sendTrailingConstraint,
            textFieldLeadingConstraint,
            textFieldTrailingConstraint
        ])

        send.setImage(
            UIImage(named: enabled ? "voice_room_keyboard_icon" : "voice_room_send_icon")?.withRenderingMode(.alwaysOriginal),
            for: .normal
        )
        if !enabled {
            applyNormalMicAppearance()
        }
        textField.resignFirstResponder()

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

private final class ExpandedTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -10, dy: -10).contains(point)
    }
}

private final class VoiceRoomRecordingTouchButton: UIButton {
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        bounds.insetBy(dx: -16, dy: -16).contains(point)
    }
}

private final class VoiceRoomRecordingIndicatorView: UIView {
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
            bar.layer.removeAnimation(forKey: "voiceWave")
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
            bar.layer.add(animation, forKey: "voiceWave")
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
        backgroundImageView.image = appVisualImage(reference: backgroundName, fallback: "room_modders_background")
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
        titleLabel.numberOfLines = 2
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

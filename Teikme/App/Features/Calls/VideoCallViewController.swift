@preconcurrency import AVFoundation
import UIKit

final class VideoCallViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private let rearCameraView = UIView()
    private let frontCameraView = UIView()
    private let multiCameraSession = AVCaptureMultiCamSession()
    private let singleCameraSession = AVCaptureSession()
    private var rearPreviewLayer: AVCaptureVideoPreviewLayer?
    private var frontPreviewLayer: AVCaptureVideoPreviewLayer?
    private var didConfigureCameras = false
    private var usesMultiCameraSession = false
    private let durationLabel = UILabel()
    private var callStartedAt: Date?
    private var callTimer: Timer?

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
        if let dialogToken {
            dialogThread = AppState.shared.privateDialogThread(dialogToken: dialogToken)
        }
        view.backgroundColor = .black
        view.subviews
            .compactMap { $0 as? GradientBackgroundView }
            .forEach { $0.isHidden = true }
        let navigationBar = addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openMore() }
        )

        rearCameraView.backgroundColor = .black
        rearCameraView.clipsToBounds = true
        view.insertSubview(rearCameraView, belowSubview: navigationBar)
        rearCameraView.translatesAutoresizingMaskIntoConstraints = false

        frontCameraView.backgroundColor = .white
        frontCameraView.clipsToBounds = true
        view.addSubview(frontCameraView)
        frontCameraView.translatesAutoresizingMaskIntoConstraints = false

        let hangup = UIButton(type: .system)
        hangup.backgroundColor = Theme.orange
        hangup.tintColor = .black
        hangup.setImage(UIImage(systemName: "phone.down.fill"), for: .normal)
        hangup.layer.cornerRadius = 5
        hangup.addTarget(self, action: #selector(endCall), for: .touchUpInside)
        durationLabel.text = "00:00"
        durationLabel.textColor = .white
        durationLabel.font = Theme.adventorFont(12)
        durationLabel.textAlignment = .center

        [hangup, durationLabel].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            rearCameraView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            rearCameraView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            rearCameraView.topAnchor.constraint(equalTo: view.topAnchor),
            rearCameraView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            frontCameraView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            frontCameraView.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 23),
            frontCameraView.widthAnchor.constraint(equalToConstant: 137),
            frontCameraView.heightAnchor.constraint(equalToConstant: 163),
            hangup.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hangup.bottomAnchor.constraint(equalTo: durationLabel.topAnchor, constant: -16),
            hangup.widthAnchor.constraint(equalToConstant: 68),
            hangup.heightAnchor.constraint(equalToConstant: 68),
            durationLabel.centerXAnchor.constraint(equalTo: hangup.centerXAnchor),
            durationLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
        requestCameraAccess()
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startCallTimer()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        rearPreviewLayer?.frame = rearCameraView.bounds
        frontPreviewLayer?.frame = frontCameraView.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        stopCameraCapture()
        stopCallTimer()
    }

    @objc private func endCall() {
        UIApplication.shared.topNavigationController?.popViewController(animated: true)
    }

    @objc private func openMore() {
        let sheet = ReportBlockViewController(
            targetMember: dialogThread?.displayAlias ?? "Pyrlen",
            targetAccountToken: dialogThread?.peerAccountToken,
            targetContent: "Video call"
        )
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    private func requestCameraAccess() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            configureAndStartCameraCapture()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted {
                        self?.configureAndStartCameraCapture()
                    } else {
                        self?.presentInfo(title: "", copy: "Camera access is required for video calls.")
                    }
                }
            }
        case .denied, .restricted:
            presentInfo(title: "", copy: "Camera access is required for video calls.")
        @unknown default:
            presentInfo(title: "", copy: "Camera access is required for video calls.")
        }
    }

    private func configureAndStartCameraCapture() {
        guard !didConfigureCameras else {
            startCameraCapture()
            return
        }
        didConfigureCameras = true
        let configured = AVCaptureMultiCamSession.isMultiCamSupported
            ? configureMultiCameraSession()
            : configureSingleCameraSession()

        if !configured.rear, !configured.front {
            presentInfo(title: "", copy: "No camera input is available.")
            return
        }
        if !configured.rear {
            presentInfo(title: "", copy: "Rear camera is unavailable.")
        } else if !configured.front {
            presentInfo(title: "", copy: "Front camera is unavailable.")
        }
        startCameraCapture()
    }

    private func configureMultiCameraSession() -> (rear: Bool, front: Bool) {
        usesMultiCameraSession = true
        multiCameraSession.beginConfiguration()
        multiCameraSession.sessionPreset = .high
        defer { multiCameraSession.commitConfiguration() }

        let rearConfigured = configureCameraInput(
            position: .back,
            session: multiCameraSession,
            targetView: rearCameraView,
            previewLayerStore: { [weak self] in self?.rearPreviewLayer = $0 }
        )
        let frontConfigured = configureCameraInput(
            position: .front,
            session: multiCameraSession,
            targetView: frontCameraView,
            previewLayerStore: { [weak self] in self?.frontPreviewLayer = $0 }
        )
        return (rearConfigured, frontConfigured)
    }

    private func configureSingleCameraSession() -> (rear: Bool, front: Bool) {
        usesMultiCameraSession = false
        singleCameraSession.beginConfiguration()
        singleCameraSession.sessionPreset = .high
        defer { singleCameraSession.commitConfiguration() }

        let rearConfigured = configureCameraInput(
            position: .back,
            session: singleCameraSession,
            targetView: rearCameraView,
            previewLayerStore: { [weak self] in self?.rearPreviewLayer = $0 }
        )
        return (rearConfigured, false)
    }

    private func configureCameraInput(
        position: AVCaptureDevice.Position,
        session: AVCaptureSession,
        targetView: UIView,
        previewLayerStore: (AVCaptureVideoPreviewLayer) -> Void
    ) -> Bool {
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            return false
        }
        session.addInputWithNoConnections(input)

        let previewLayer = AVCaptureVideoPreviewLayer(sessionWithNoConnection: session)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = targetView.bounds
        targetView.layer.insertSublayer(previewLayer, at: 0)
        previewLayerStore(previewLayer)

        guard let videoPort = input.ports.first(where: { $0.mediaType == .video }) else {
            previewLayer.removeFromSuperlayer()
            return false
        }
        let connection = AVCaptureConnection(inputPort: videoPort, videoPreviewLayer: previewLayer)
        guard session.canAddConnection(connection) else {
            previewLayer.removeFromSuperlayer()
            return false
        }
        session.addConnection(connection)
        return true
    }

    private func startCameraCapture() {
        let session = usesMultiCameraSession ? multiCameraSession : singleCameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if !session.isRunning {
                session.startRunning()
            }
        }
    }

    private func stopCameraCapture() {
        let session = usesMultiCameraSession ? multiCameraSession : singleCameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if session.isRunning {
                session.stopRunning()
            }
        }
    }

    private func startCallTimer() {
        stopCallTimer()
        callStartedAt = Date()
        updateCallDuration()
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateCallDuration()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        callTimer = timer
    }

    private func stopCallTimer() {
        callTimer?.invalidate()
        callTimer = nil
    }

    private func updateCallDuration() {
        let elapsed = max(0, Int(Date().timeIntervalSince(callStartedAt ?? Date())))
        durationLabel.text = String(format: "%02d:%02d", elapsed / 60, elapsed % 60)
    }
}

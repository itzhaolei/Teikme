@preconcurrency import AVFoundation
import UIKit

final class VideoCallViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private let rearCameraView = UIView()
    private let frontCameraView = UIView()
    private let cameraSession = AVCaptureSession()
    private let multiCameraSession = AVCaptureMultiCamSession()
    private var rearPreviewLayer: AVCaptureVideoPreviewLayer?
    private var frontPreviewLayer: AVCaptureVideoPreviewLayer?
    private var didConfigureCameras = false
    private var didRequestCameraAccess = false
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
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startCallTimer()
        requestCameraAccessIfNeeded()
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

    private func requestCameraAccessIfNeeded() {
        guard !didRequestCameraAccess else {
            startCameraCapture()
            return
        }
        didRequestCameraAccess = true
        view.layoutIfNeeded()
        requestCameraAccess()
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
        var rearConfigured: Bool
        if AVCaptureMultiCamSession.isMultiCamSupported {
            let configured = configureMultiCameraSession()
            rearConfigured = configured.rear
            if !configured.rear {
                print("VideoCall multicam rear failed, fallback to rear-only session.")
                rearPreviewLayer?.removeFromSuperlayer()
                rearPreviewLayer = nil
                frontPreviewLayer?.removeFromSuperlayer()
                frontPreviewLayer = nil
                rearConfigured = configureCameraSession()
            }
        } else {
            rearConfigured = configureCameraSession()
        }

        if !rearConfigured {
            presentInfo(title: "", copy: "No camera input is available.")
            return
        }
        startCameraCapture()
    }

    private func configureMultiCameraSession() -> (rear: Bool, front: Bool) {
        usesMultiCameraSession = true
        multiCameraSession.beginConfiguration()
        defer { multiCameraSession.commitConfiguration() }

        let rearConfigured = configureMultiCameraPreview(position: .back, targetView: rearCameraView) { [weak self] in
            self?.rearPreviewLayer = $0
        }
        let frontConfigured = configureMultiCameraPreview(position: .front, targetView: frontCameraView) { [weak self] in
            self?.frontPreviewLayer = $0
        }
        return (rearConfigured, frontConfigured)
    }

    private func configureMultiCameraPreview(
        position: AVCaptureDevice.Position,
        targetView: UIView,
        previewLayerStore: (AVCaptureVideoPreviewLayer) -> Void
    ) -> Bool {
        guard let device = cameraDevice(position: position),
              let input = try? AVCaptureDeviceInput(device: device),
              multiCameraSession.canAddInput(input) else {
            return false
        }
        multiCameraSession.addInputWithNoConnections(input)

        let previewLayer = AVCaptureVideoPreviewLayer(sessionWithNoConnection: multiCameraSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = targetView.bounds

        guard let port = input.ports(
            for: .video,
            sourceDeviceType: device.deviceType,
            sourceDevicePosition: position
        ).first else {
            return false
        }

        let connection = AVCaptureConnection(inputPort: port, videoPreviewLayer: previewLayer)
        guard multiCameraSession.canAddConnection(connection) else {
            return false
        }

        multiCameraSession.addConnection(connection)
        targetView.layer.insertSublayer(previewLayer, at: 0)
        previewLayerStore(previewLayer)
        return true
    }

    private func configureCameraSession() -> Bool {
        usesMultiCameraSession = false
        cameraSession.beginConfiguration()
        if cameraSession.canSetSessionPreset(.high) {
            cameraSession.sessionPreset = .high
        }
        defer { cameraSession.commitConfiguration() }

        guard let input = rearCameraInput() else {
            return false
        }
        cameraSession.addInput(input)

        let previewLayer = AVCaptureVideoPreviewLayer(session: cameraSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = rearCameraView.bounds
        rearCameraView.layer.insertSublayer(previewLayer, at: 0)
        rearPreviewLayer = previewLayer
        return true
    }

    private func rearCameraInput() -> AVCaptureDeviceInput? {
        for device in cameraDevices(position: .back) {
            do {
                let input = try AVCaptureDeviceInput(device: device)
                if cameraSession.canAddInput(input) {
                    return input
                }
            } catch {
                print("VideoCall rear camera input failed:", device.localizedName, error.localizedDescription)
            }
        }
        print("VideoCall rear camera unavailable. Back devices:", cameraDevices(position: .back).map(\.localizedName))
        return nil
    }

    private func cameraDevice(position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        cameraDevices(position: position).first
    }

    private func cameraDevices(position: AVCaptureDevice.Position) -> [AVCaptureDevice] {
        let deviceTypes: [AVCaptureDevice.DeviceType] = [
            .builtInWideAngleCamera,
            .builtInUltraWideCamera,
            .builtInTelephotoCamera,
            .builtInDualWideCamera,
            .builtInDualCamera,
            .builtInTripleCamera
        ]
        return AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: position
        ).devices
    }

    private func startCameraCapture() {
        let activeSession = usesMultiCameraSession ? multiCameraSession : cameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if !activeSession.isRunning {
                activeSession.startRunning()
            }
        }
    }

    private func stopCameraCapture() {
        let activeSession = usesMultiCameraSession ? multiCameraSession : cameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if activeSession.isRunning {
                activeSession.stopRunning()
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

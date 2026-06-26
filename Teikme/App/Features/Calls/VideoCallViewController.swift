@preconcurrency import AVFoundation
import UIKit

final class VideoCallViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private let rearCameraView = UIView()
    private let frontCameraView = UIView()
    private let rearSession = AVCaptureSession()
    private let frontSession = AVCaptureSession()
    private var rearPreviewLayer: AVCaptureVideoPreviewLayer?
    private var frontPreviewLayer: AVCaptureVideoPreviewLayer?
    private var didConfigureCameras = false
    private var didRequestCameraAccess = false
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
        let rearConfigured = configureRearCameraSession()
        let frontConfigured = configureFrontCameraSession()

        if !rearConfigured, !frontConfigured {
            presentInfo(title: "", copy: "No camera input is available.")
            return
        }
        startCameraCapture()
    }

    private func configureRearCameraSession() -> Bool {
        rearSession.beginConfiguration()
        rearSession.sessionPreset = .high
        defer { rearSession.commitConfiguration() }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: device),
              rearSession.canAddInput(input) else {
            return false
        }
        rearSession.addInput(input)

        let previewLayer = AVCaptureVideoPreviewLayer(session: rearSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = rearCameraView.bounds
        rearCameraView.layer.insertSublayer(previewLayer, at: 0)
        rearPreviewLayer = previewLayer
        return true
    }

    private func configureFrontCameraSession() -> Bool {
        frontSession.beginConfiguration()
        frontSession.sessionPreset = .medium
        defer { frontSession.commitConfiguration() }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device),
              frontSession.canAddInput(input) else {
            return false
        }
        frontSession.addInput(input)

        let previewLayer = AVCaptureVideoPreviewLayer(session: frontSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = frontCameraView.bounds
        frontCameraView.layer.insertSublayer(previewLayer, at: 0)
        frontPreviewLayer = previewLayer
        return true
    }

    private func startCameraCapture() {
        let rearSession = rearSession
        let frontSession = frontSession
        DispatchQueue.global(qos: .userInitiated).async {
            if !rearSession.isRunning {
                rearSession.startRunning()
            }
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.4) {
                if !frontSession.isRunning {
                    frontSession.startRunning()
                }
            }
        }
    }

    private func stopCameraCapture() {
        let rearSession = rearSession
        let frontSession = frontSession
        DispatchQueue.global(qos: .userInitiated).async {
            if rearSession.isRunning {
                rearSession.stopRunning()
            }
            if frontSession.isRunning {
                frontSession.stopRunning()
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

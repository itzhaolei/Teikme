@preconcurrency import AVFoundation
import UIKit

final class VideoCallViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?
    private let rearCameraView = UIView()
    private let frontCameraView = UIView()
    private let cameraSession = AVCaptureSession()
    private let frontCameraSession = AVCaptureSession()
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
        let rearConfigured = configureCameraSession()
        _ = configureFrontCameraSession()

        if !rearConfigured {
            presentInfo(title: "", copy: "No camera input is available.")
            return
        }
        startCameraCapture()
    }

    private func configureCameraSession() -> Bool {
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
        let deviceTypes: [AVCaptureDevice.DeviceType] = [
            .builtInWideAngleCamera,
            .builtInUltraWideCamera,
            .builtInTelephotoCamera,
            .builtInDualWideCamera,
            .builtInDualCamera,
            .builtInTripleCamera
        ]
        let devices = AVCaptureDevice.DiscoverySession(
            deviceTypes: deviceTypes,
            mediaType: .video,
            position: .back
        ).devices

        for device in devices {
            do {
                let input = try AVCaptureDeviceInput(device: device)
                if cameraSession.canAddInput(input) {
                    return input
                }
            } catch {
                print("VideoCall rear camera input failed:", device.localizedName, error.localizedDescription)
            }
        }
        print("VideoCall rear camera unavailable. Back devices:", devices.map(\.localizedName))
        return nil
    }

    private func configureFrontCameraSession() -> Bool {
        frontCameraSession.beginConfiguration()
        if frontCameraSession.canSetSessionPreset(.medium) {
            frontCameraSession.sessionPreset = .medium
        }
        defer { frontCameraSession.commitConfiguration() }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front),
              let input = try? AVCaptureDeviceInput(device: device),
              frontCameraSession.canAddInput(input) else {
            return false
        }
        frontCameraSession.addInput(input)

        let previewLayer = AVCaptureVideoPreviewLayer(session: frontCameraSession)
        previewLayer.videoGravity = .resizeAspectFill
        previewLayer.frame = frontCameraView.bounds
        frontCameraView.layer.insertSublayer(previewLayer, at: 0)
        frontPreviewLayer = previewLayer
        return true
    }

    private func startCameraCapture() {
        let cameraSession = cameraSession
        let frontCameraSession = frontCameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if !cameraSession.isRunning {
                cameraSession.startRunning()
            }
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.35) {
                if !frontCameraSession.isRunning {
                    frontCameraSession.startRunning()
                }
            }
        }
    }

    private func stopCameraCapture() {
        let cameraSession = cameraSession
        let frontCameraSession = frontCameraSession
        DispatchQueue.global(qos: .userInitiated).async {
            if cameraSession.isRunning {
                cameraSession.stopRunning()
            }
            if frontCameraSession.isRunning {
                frontCameraSession.stopRunning()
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

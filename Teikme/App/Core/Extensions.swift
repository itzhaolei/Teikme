import AVFoundation
import Photos
import UIKit

extension UIViewController {
    private var centerLoadingOverlayTag: Int { 9_002 }

    @MainActor
    func runAfterCenterLoading(duration: TimeInterval = 0.5, completion: @escaping () -> Void) {
        showCenterLoading()

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            self.hideCenterLoading()
            completion()
        }
    }

    @MainActor
    func showCenterLoading() {
        view.viewWithTag(centerLoadingOverlayTag)?.removeFromSuperview()

        let overlay = UIView()
        overlay.tag = centerLoadingOverlayTag
        overlay.backgroundColor = .clear
        overlay.isUserInteractionEnabled = true

        let indicator = CenterLoadingView()

        view.addSubview(overlay)
        view.bringSubviewToFront(overlay)
        overlay.addSubview(indicator)
        overlay.translatesAutoresizingMaskIntoConstraints = false
        indicator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            overlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            overlay.topAnchor.constraint(equalTo: view.topAnchor),
            overlay.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            indicator.centerXAnchor.constraint(equalTo: overlay.centerXAnchor),
            indicator.centerYAnchor.constraint(equalTo: overlay.centerYAnchor),
            indicator.widthAnchor.constraint(equalToConstant: 48),
            indicator.heightAnchor.constraint(equalToConstant: 48)
        ])

        indicator.startAnimating()
    }

    @MainActor
    func hideCenterLoading() {
        guard let overlay = view.viewWithTag(centerLoadingOverlayTag) else { return }
        overlay.subviews
            .compactMap { $0 as? CenterLoadingView }
            .forEach { $0.stopAnimating() }
        overlay.removeFromSuperview()
    }

    @MainActor
    func presentInfo(title _: String, copy: String) {
        let toastTag = 9_001
        view.viewWithTag(toastTag)?.removeFromSuperview()

        let toast = UIView()
        toast.tag = toastTag
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.88)
        toast.layer.cornerRadius = 12
        toast.alpha = 0

        let copyLabel = UILabel()
        copyLabel.text = copy
        copyLabel.textColor = .white
        copyLabel.font = Theme.bodyFont(14)
        copyLabel.numberOfLines = 0
        copyLabel.textAlignment = .center

        view.addSubview(toast)
        toast.addSubview(copyLabel)
        toast.translatesAutoresizingMaskIntoConstraints = false
        copyLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            toast.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            toast.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            copyLabel.leadingAnchor.constraint(equalTo: toast.leadingAnchor, constant: 22),
            copyLabel.trailingAnchor.constraint(equalTo: toast.trailingAnchor, constant: -22),
            copyLabel.topAnchor.constraint(equalTo: toast.topAnchor, constant: 18),
            copyLabel.bottomAnchor.constraint(equalTo: toast.bottomAnchor, constant: -18)
        ])

        UIView.animate(withDuration: 0.2) {
            toast.alpha = 1
        }
        UIView.animate(withDuration: 0.2, delay: 2.0) {
            toast.alpha = 0
        } completion: { _ in
            toast.removeFromSuperview()
        }
    }

    @MainActor
    func presentPermissionSettingsPrompt(copy: String) {
        guard view.window != nil else { return }
        guard presentedViewController == nil else {
            presentInfo(title: "", copy: copy)
            return
        }
        let alert = UIAlertController(title: nil, message: copy, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
            guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(url)
        })
        present(alert, animated: true)
    }

    @MainActor
    private func presentPermissionToastAfterSystemDismiss(copy: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.presentInfo(title: "", copy: copy)
        }
    }

    @MainActor
    func ensureCameraAccess(copy: String, completion: @escaping @MainActor @Sendable (Bool) -> Void) {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    completion(granted)
                    if !granted {
                        self?.presentPermissionToastAfterSystemDismiss(copy: copy)
                    }
                }
            }
        case .denied, .restricted:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        @unknown default:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        }
    }

    @MainActor
    func ensurePhotoLibraryAccess(copy: String, completion: @escaping @MainActor @Sendable (Bool) -> Void) {
        switch PHPhotoLibrary.authorizationStatus(for: .readWrite) {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] status in
                DispatchQueue.main.async {
                    let allowed = status == .authorized || status == .limited
                    completion(allowed)
                    if !allowed {
                        self?.presentPermissionToastAfterSystemDismiss(copy: copy)
                    }
                }
            }
        case .denied, .restricted:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        @unknown default:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        }
    }

    @MainActor
    func ensurePhotoLibraryAddAccess(copy: String, completion: @escaping @MainActor @Sendable (Bool) -> Void) {
        switch PHPhotoLibrary.authorizationStatus(for: .addOnly) {
        case .authorized, .limited:
            completion(true)
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { [weak self] status in
                DispatchQueue.main.async {
                    let allowed = status == .authorized || status == .limited
                    completion(allowed)
                    if !allowed {
                        self?.presentPermissionToastAfterSystemDismiss(copy: copy)
                    }
                }
            }
        case .denied, .restricted:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        @unknown default:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        }
    }

    @MainActor
    func ensureMicrophoneAccess(copy: String, completion: @escaping @MainActor @Sendable (Bool) -> Void) {
#if targetEnvironment(simulator)
        completion(true)
#else
        let session = AVAudioSession.sharedInstance()
        switch session.recordPermission {
        case .granted:
            completion(true)
        case .undetermined:
            let permissionHandler: @Sendable (Bool) -> Void = { [weak self] granted in
                Task { @MainActor in
                    completion(granted)
                    guard !granted else { return }
                    self?.presentPermissionToastAfterSystemDismiss(copy: copy)
                }
            }
            if #available(iOS 17.0, *) {
                AVAudioApplication.requestRecordPermission(completionHandler: permissionHandler)
            } else {
                session.requestRecordPermission(permissionHandler)
            }
        case .denied:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        @unknown default:
            presentPermissionSettingsPrompt(copy: copy)
            completion(false)
        }
#endif
    }

    @MainActor
    func presentSystemControllerWithLoading(_ controller: UIViewController, animated: Bool = true) {
        showCenterLoading()
        DispatchQueue.main.async {
            self.present(controller, animated: animated) { [weak self] in
                self?.hideCenterLoading()
            }
        }
    }
}

extension UIApplication {
    @MainActor
    var topNavigationController: UINavigationController? {
        let root = connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }.first?.rootViewController
        if let nav = root as? UINavigationController {
            return nav
        }
        if let tab = root as? UITabBarController {
            if let selected = tab.selectedViewController {
                return selected.navigationController
            }
            return nil
        }
        return (root?.presentedViewController as? UINavigationController) ?? root?.navigationController
    }

    @MainActor
    func openRiderProfile(accountToken: String?) {
        guard let accountToken,
              accountToken == AppState.shared.activeAccountToken,
              let navigationController = topNavigationController else {
            topNavigationController?.pushViewController(OtherProfileViewController(accountToken: accountToken), animated: true)
            return
        }

        navigationController.popToRootViewController(animated: false)
        if let mainTabs = navigationController.viewControllers.first as? MainTabBarController {
            mainTabs.showProfileTab()
        }
    }
}

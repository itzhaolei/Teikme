import UIKit

final class VideoCallViewController: BaseViewController {
    private let dialogToken: String?
    private var dialogThread: RiderDialogThreadSnapshot?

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

        let preview = UIImageView(image: UIImage(named: "video_call_avatar"))
        preview.contentMode = .scaleAspectFill
        preview.clipsToBounds = true
        view.addSubview(preview)
        preview.translatesAutoresizingMaskIntoConstraints = false

        let hangup = UIButton(type: .system)
        hangup.backgroundColor = Theme.orange
        hangup.tintColor = .black
        hangup.setImage(UIImage(systemName: "phone.down.fill"), for: .normal)
        hangup.layer.cornerRadius = 5
        hangup.addTarget(self, action: #selector(endCall), for: .touchUpInside)
        let durationLabel = UILabel()
        durationLabel.text = "04:32"
        durationLabel.textColor = .white
        durationLabel.font = Theme.adventorFont(12)
        durationLabel.textAlignment = .center

        [hangup, durationLabel].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            preview.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            preview.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 23),
            preview.widthAnchor.constraint(equalToConstant: 137),
            preview.heightAnchor.constraint(equalToConstant: 163),
            hangup.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hangup.bottomAnchor.constraint(equalTo: durationLabel.topAnchor, constant: -16),
            hangup.widthAnchor.constraint(equalToConstant: 68),
            hangup.heightAnchor.constraint(equalToConstant: 68),
            durationLabel.centerXAnchor.constraint(equalTo: hangup.centerXAnchor),
            durationLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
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
}

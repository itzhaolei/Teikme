import UIKit

final class VideoCallViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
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
        view.addSubview(hangup)
        hangup.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            preview.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            preview.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 23),
            preview.widthAnchor.constraint(equalToConstant: 137),
            preview.heightAnchor.constraint(equalToConstant: 163),
            hangup.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hangup.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            hangup.widthAnchor.constraint(equalToConstant: 68),
            hangup.heightAnchor.constraint(equalToConstant: 68)
        ])
    }

    @objc private func endCall() {
        UIApplication.shared.topNavigationController?.popViewController(animated: true)
    }

    @objc private func openMore() {
        let sheet = ReportBlockViewController(targetUser: "Pyrlen", targetContent: "Video call")
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }
}

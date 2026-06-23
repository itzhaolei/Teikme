import UIKit

final class VideoCallViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        let image = UIImageView(image: UIImage(named: "rider_scene_clean"))
        image.contentMode = .scaleAspectFill
        image.alpha = 0.74
        let title = titleLabel("Video Call", size: 28)
        let subtitle = bodyLabel("Local preview placeholder", size: 16, color: .white)
        let hangup = UIButton(type: .system)
        hangup.backgroundColor = Theme.orange
        hangup.tintColor = .black
        hangup.setImage(UIImage(systemName: "phone.down.fill"), for: .normal)
        hangup.layer.cornerRadius = 28
        hangup.addTarget(self, action: #selector(endCall), for: .touchUpInside)
        [image, title, subtitle, hangup].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 110),
            subtitle.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 10),
            hangup.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            hangup.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            hangup.widthAnchor.constraint(equalToConstant: 56),
            hangup.heightAnchor.constraint(equalToConstant: 56)
        ])
    }

    @objc private func endCall() {
        UIApplication.shared.topNavigationController?.popViewController(animated: true)
    }
}

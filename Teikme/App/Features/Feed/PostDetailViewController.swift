import UIKit

final class PostDetailViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.reportTapped() }
        )
        let image = UIImageView(image: UIImage(named: "post_detail_hero_image"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let caption = bodyLabel("Nolly\nWhen performance meets luxury - the ultimate car upgrade. 🔧✨\n#CustomCars #CarEnthusiast", size: 16, color: .white, lines: 0)
        let follow = SlantButton(title: "+ Follow")
        follow.addTarget(self, action: #selector(openOtherProfile), for: .touchUpInside)
        let comment = SlantButton(title: "Comment")
        comment.addTarget(self, action: #selector(comments), for: .touchUpInside)
        [image, caption, follow, comment].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.heightAnchor.constraint(equalToConstant: 520),
            caption.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            caption.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            caption.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 18),
            follow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            follow.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            follow.widthAnchor.constraint(equalToConstant: 120),
            follow.heightAnchor.constraint(equalToConstant: 46),
            comment.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            comment.bottomAnchor.constraint(equalTo: follow.bottomAnchor),
            comment.widthAnchor.constraint(equalToConstant: 120),
            comment.heightAnchor.constraint(equalToConstant: 46)
        ])
    }

    @objc private func comments() {
        let sheet = CommentsViewController()
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    @objc private func reportTapped() {
        let sheet = ReportBlockViewController()
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }

    @objc private func openOtherProfile() {
        UIApplication.shared.topNavigationController?.pushViewController(OtherProfileViewController(), animated: true)
    }
}

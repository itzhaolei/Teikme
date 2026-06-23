import UIKit

final class PostDetailViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let image = UIImageView(image: UIImage(named: "rider_scene_clean"))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let caption = bodyLabel("Nolly\nWhen performance meets luxury - the ultimate car upgrade. 🔧✨\n#CustomCars #CarEnthusiast", size: 16, color: .white, lines: 0)
        let follow = SlantButton(title: "+ Follow")
        follow.addTarget(self, action: #selector(openOtherProfile), for: .touchUpInside)
        let comment = SlantButton(title: "Comment")
        comment.addTarget(self, action: #selector(comments), for: .touchUpInside)
        let report = UIButton(type: .system)
        report.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        report.tintColor = .white
        report.addTarget(self, action: #selector(reportTapped), for: .touchUpInside)
        [image, caption, follow, comment, report].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            image.topAnchor.constraint(equalTo: view.topAnchor),
            image.heightAnchor.constraint(equalToConstant: 520),
            report.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            report.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            report.widthAnchor.constraint(equalToConstant: 36),
            report.heightAnchor.constraint(equalToConstant: 36),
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

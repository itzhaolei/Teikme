import UIKit

final class MessagesViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Message", size: 18)
        let active = titleLabel("Active", size: 17)
        view.addSubview(title)
        view.addSubview(active)
        title.translatesAutoresizingMaskIntoConstraints = false
        active.translatesAutoresizingMaskIntoConstraints = false

        let avatars = activeRow()
        let list = UIStackView()
        list.axis = .vertical
        list.spacing = 10
        list.addArrangedSubview(messageRow(name: "Pyrlen", message: "Could you give me some suggestions.", imageName: "rider_scene_clean"))
        list.addArrangedSubview(messageRow(name: "Tom", message: "Clean and classy! Those rims are perfect.", imageName: "onboarding_hero_clean"))
        view.addSubview(avatars)
        view.addSubview(list)
        avatars.translatesAutoresizingMaskIntoConstraints = false
        list.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            active.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            active.topAnchor.constraint(equalTo: view.topAnchor, constant: 130),
            avatars.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            avatars.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            avatars.topAnchor.constraint(equalTo: active.bottomAnchor, constant: 16),
            avatars.heightAnchor.constraint(equalToConstant: 72),
            list.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            list.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            list.topAnchor.constraint(equalTo: avatars.bottomAnchor, constant: 12)
        ])
    }

    private func activeRow() -> UIScrollView {
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        let stack = UIStackView()
        stack.spacing = 18
        AppState.shared.visibleUsers(["Josiri", "Nolly", "Zara", "Jax", "Lyra", "Ofis"]).enumerated().forEach { index, name in
            stack.addArrangedSubview(activeAvatar(name: name, imageName: index.isMultiple(of: 2) ? "rider_scene_clean" : "onboarding_hero_clean"))
        }
        scroll.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor)
        ])
        return scroll
    }

    private func activeAvatar(name: String, imageName: String) -> UIView {
        let wrapper = UIView()
        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 22
        image.clipsToBounds = true
        let label = bodyLabel(name, size: 14, color: .white)
        label.textAlignment = .center
        [image, label].forEach {
            wrapper.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            wrapper.widthAnchor.constraint(equalToConstant: 48),
            image.topAnchor.constraint(equalTo: wrapper.topAnchor),
            image.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor),
            image.widthAnchor.constraint(equalToConstant: 44),
            image.heightAnchor.constraint(equalToConstant: 44),
            label.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 8),
            label.centerXAnchor.constraint(equalTo: wrapper.centerXAnchor)
        ])
        return wrapper
    }

    private func messageRow(name: String, message: String, imageName: String) -> UIButton {
        let row = UIButton(type: .system)
        row.backgroundColor = .black
        row.layer.cornerRadius = 4
        row.addTarget(self, action: #selector(openChat), for: .touchUpInside)
        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 20
        image.clipsToBounds = true
        let title = bodyLabel(name, size: 16, color: .white)
        let sub = bodyLabel(message, size: 13, color: .white)
        let badge = PaddingLabel()
        badge.text = "1"
        badge.textColor = .white
        badge.font = Theme.bodyFont(10)
        badge.backgroundColor = Theme.orange
        badge.layer.cornerRadius = 8
        badge.clipsToBounds = true
        badge.insets = UIEdgeInsets(top: 2, left: 5, bottom: 2, right: 5)
        [image, title, sub, badge].forEach {
            row.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            row.heightAnchor.constraint(equalToConstant: 72),
            image.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 12),
            image.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            image.widthAnchor.constraint(equalToConstant: 40),
            image.heightAnchor.constraint(equalToConstant: 40),
            title.leadingAnchor.constraint(equalTo: image.trailingAnchor, constant: 10),
            title.topAnchor.constraint(equalTo: row.topAnchor, constant: 16),
            sub.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            sub.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 6),
            badge.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -8),
            badge.topAnchor.constraint(equalTo: row.topAnchor, constant: 8)
        ])
        return row
    }

    @objc private func openChat() { UIApplication.shared.topNavigationController?.pushViewController(ChatViewController(), animated: true) }
}

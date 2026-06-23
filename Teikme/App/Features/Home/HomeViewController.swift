import UIKit

final class HomeViewController: BaseViewController {
    private let scroll = UIScrollView()
    private let content = UIView()

    override func viewDidLoad() {
        super.viewDidLoad()
        build()
    }

    private func build() {
        view.addSubview(scroll)
        scroll.addSubview(content)
        scroll.showsVerticalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false

        let hero = heroHeader()
        let roomTitle = titleLabel("RideChat\nRooms", size: 35, lines: 2)
        let arrow = CheckeredArrowView()
        let rooms = horizontalRooms()
        let categories = categoryTabs()
        let post = AppState.shared.isBlocked("Nolly")
            ? blockedContentCard(message: "Content from a blocked rider is hidden.")
            : postCard(imageName: "rider_scene_clean", author: "Nolly", caption: "When performance meets luxury - the ultimate car upgrade. 🔧✨", likes: 123)

        [hero, roomTitle, arrow, rooms, categories, post].forEach {
            content.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.topAnchor.constraint(equalTo: view.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            content.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            content.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            content.topAnchor.constraint(equalTo: scroll.topAnchor),
            content.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            content.widthAnchor.constraint(equalTo: scroll.widthAnchor),
            hero.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            hero.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            hero.topAnchor.constraint(equalTo: content.topAnchor),
            hero.heightAnchor.constraint(equalToConstant: 232),
            roomTitle.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            roomTitle.topAnchor.constraint(equalTo: hero.bottomAnchor, constant: 18),
            arrow.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            arrow.centerYAnchor.constraint(equalTo: roomTitle.centerYAnchor),
            arrow.widthAnchor.constraint(equalToConstant: 72),
            arrow.heightAnchor.constraint(equalToConstant: 30),
            rooms.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            rooms.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            rooms.topAnchor.constraint(equalTo: roomTitle.bottomAnchor, constant: 14),
            rooms.heightAnchor.constraint(equalToConstant: 132),
            categories.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            categories.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            categories.topAnchor.constraint(equalTo: rooms.bottomAnchor, constant: 24),
            categories.heightAnchor.constraint(equalToConstant: 34),
            post.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            post.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            post.topAnchor.constraint(equalTo: categories.bottomAnchor, constant: 12),
            post.heightAnchor.constraint(equalToConstant: 326),
            post.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -102)
        ])
    }

    private func heroHeader() -> UIView {
        let header = UIView()
        header.backgroundColor = .black
        header.clipsToBounds = true

        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.28
        let texture = UIImageView(image: UIImage(named: "bike_detail"))
        texture.contentMode = .scaleAspectFill
        texture.alpha = 0.55
        let logo = LogoFlagView()
        let name = titleLabel("TEIKME", size: 24)
        let sub = bodyLabel("Sculpted Bodies, Tuned Engines.", size: 16, color: Theme.white70)
        let ai = titleLabel("AI CarFit", size: 21)
        let go = SlantButton(title: "GO")
        go.addTarget(self, action: #selector(openAI), for: .touchUpInside)
        let bell = UIButton(type: .system)
        bell.setImage(UIImage(systemName: "bell.fill"), for: .normal)
        bell.tintColor = .white
        bell.addTarget(self, action: #selector(openMessages), for: .touchUpInside)
        let rider = UIImageView(image: UIImage(named: "motor_garage_scene_clean"))
        rider.contentMode = .scaleAspectFit

        [bg, texture, logo, name, sub, ai, go, rider, bell].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            bg.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            bg.topAnchor.constraint(equalTo: header.topAnchor),
            bg.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            texture.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 24),
            texture.topAnchor.constraint(equalTo: header.topAnchor, constant: 92),
            texture.widthAnchor.constraint(equalToConstant: 160),
            texture.heightAnchor.constraint(equalToConstant: 120),
            logo.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
            logo.topAnchor.constraint(equalTo: header.topAnchor, constant: 58),
            logo.widthAnchor.constraint(equalToConstant: 0),
            logo.heightAnchor.constraint(equalToConstant: 0),
            name.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 20),
            name.topAnchor.constraint(equalTo: header.topAnchor, constant: 66),
            sub.leadingAnchor.constraint(equalTo: name.leadingAnchor),
            sub.topAnchor.constraint(equalTo: name.bottomAnchor, constant: 8),
            ai.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 42),
            ai.topAnchor.constraint(equalTo: sub.bottomAnchor, constant: 26),
            go.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 46),
            go.topAnchor.constraint(equalTo: ai.bottomAnchor, constant: 12),
            go.widthAnchor.constraint(equalToConstant: 80),
            go.heightAnchor.constraint(equalToConstant: 34),
            rider.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: 34),
            rider.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: 18),
            rider.widthAnchor.constraint(equalToConstant: 196),
            rider.heightAnchor.constraint(equalToConstant: 206),
            bell.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: -24),
            bell.topAnchor.constraint(equalTo: header.topAnchor, constant: 82),
            bell.widthAnchor.constraint(equalToConstant: 34),
            bell.heightAnchor.constraint(equalToConstant: 34)
        ])
        return header
    }

    private func horizontalRooms() -> UIScrollView {
        let scrollView = UIScrollView()
        scrollView.showsHorizontalScrollIndicator = false
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = 12
        scrollView.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        ["Luxury Ride Modders", "Luxury Riders"].forEach { title in
            let card = roomCard(title)
            stack.addArrangedSubview(card)
            card.widthAnchor.constraint(equalToConstant: 222).isActive = true
            card.heightAnchor.constraint(equalToConstant: 132).isActive = true
        }
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: scrollView.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor)
        ])
        return scrollView
    }

    private func roomCard(_ title: String) -> UIView {
        let button = UIButton(type: .system)
        button.backgroundColor = .black
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(openVoiceRoom), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        image.contentMode = .scaleAspectFill
        image.alpha = 0.55
        let titleLabel = bodyLabel(title, size: 16, color: .white)
        let join = SlantButton(title: "Join")
        join.isUserInteractionEnabled = false

        [image, titleLabel, join].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            image.trailingAnchor.constraint(equalTo: button.trailingAnchor),
            image.topAnchor.constraint(equalTo: button.topAnchor),
            image.bottomAnchor.constraint(equalTo: button.bottomAnchor),
            titleLabel.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: -4),
            join.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -20),
            join.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -16),
            join.widthAnchor.constraint(equalToConstant: 92),
            join.heightAnchor.constraint(equalToConstant: 34)
        ])
        return button
    }

    private func categoryTabs() -> UIStackView {
        let stack = UIStackView()
        stack.distribution = .fillEqually
        ["Trends", "Appearance", "Interior"].enumerated().forEach { index, title in
            let label = titleLabel(title, size: index == 0 ? 15 : 17)
            label.textColor = .white
            stack.addArrangedSubview(label)
        }
        return stack
    }

    private func postCard(imageName: String, author: String, caption: String, likes: Int) -> UIView {
        let card = UIControl()
        card.backgroundColor = .black
        card.layer.cornerRadius = 0
        card.clipsToBounds = true
        card.addTarget(self, action: #selector(openPostDetail), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: imageName))
        image.contentMode = .scaleAspectFill
        image.clipsToBounds = true
        let text = bodyLabel("\(caption)\n\n\(author)                                      \(likes)", size: 15, color: .white, lines: 4)
        let like = UIImageView(image: UIImage(systemName: "hand.thumbsup.fill"))
        like.tintColor = Theme.orange

        [image, text, like].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            image.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            image.heightAnchor.constraint(equalToConstant: 205),
            text.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            text.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            text.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 12),
            like.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -62),
            like.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),
            like.widthAnchor.constraint(equalToConstant: 22),
            like.heightAnchor.constraint(equalToConstant: 22)
        ])
        return card
    }

    private func blockedContentCard(message: String) -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        let label = bodyLabel(message, size: 15, color: .white, lines: 0)
        label.textAlignment = .center
        card.addSubview(label)
        label.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 22),
            label.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -22),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor)
        ])
        return card
    }

    @objc private func openAI() { UIApplication.shared.topNavigationController?.pushViewController(AIIntroViewController(), animated: true) }
    @objc private func openMessages() { tabBarController?.selectedIndex = 1 }
    @objc private func openVoiceRoom() { UIApplication.shared.topNavigationController?.pushViewController(VoiceRoomViewController(), animated: true) }
    @objc private func openPostDetail() { UIApplication.shared.topNavigationController?.pushViewController(PostDetailViewController(), animated: true) }
}

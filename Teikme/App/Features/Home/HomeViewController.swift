import UIKit

final class HomeViewController: BaseViewController {
    private let scroll = UIScrollView()
    private let content = UIView()
    private let categoryContent = UIView()
    private var categoryCard: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()
        build()
    }

    private func build() {
        addTopNavigationBar(
            rightImage: UIImage(named: "home_nav_action_icon"),
            onRightTap: { [weak self] in self?.tabBarController?.selectedIndex = 1 }
        )
        view.addSubview(scroll)
        scroll.addSubview(content)
        scroll.showsVerticalScrollIndicator = false
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.translatesAutoresizingMaskIntoConstraints = false
        content.translatesAutoresizingMaskIntoConstraints = false

        let hero = heroHeader()
        let roomTitle = titleLabel("RideChat\nRooms", size: 35, lines: 2)
        let roomsButton = UIButton(type: .custom)
        roomsButton.setBackgroundImage(UIImage(named: "rooms_action_icon"), for: .normal)
        roomsButton.addTarget(self, action: #selector(openVoiceRoom), for: .touchUpInside)
        let rooms = horizontalRooms()
        let categories = CategorySelectorView(
            titles: ["Trends", "Appearance", "Interior"],
            onSelection: { [weak self] index in self?.refreshCategoryContent(for: index) }
        )

        [hero, roomTitle, roomsButton, rooms, categories, categoryContent].forEach {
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
            hero.heightAnchor.constraint(equalTo: hero.widthAnchor, multiplier: 598.0 / 854.0),
            roomTitle.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            roomTitle.topAnchor.constraint(equalTo: hero.bottomAnchor, constant: -32),
            roomsButton.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            roomsButton.centerYAnchor.constraint(equalTo: roomTitle.centerYAnchor),
            roomsButton.widthAnchor.constraint(equalToConstant: 70),
            roomsButton.heightAnchor.constraint(equalToConstant: 40),
            rooms.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            rooms.trailingAnchor.constraint(equalTo: content.trailingAnchor),
            rooms.topAnchor.constraint(equalTo: roomTitle.bottomAnchor, constant: 14),
            rooms.heightAnchor.constraint(equalToConstant: 132),
            categories.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            categories.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            categories.topAnchor.constraint(equalTo: rooms.bottomAnchor, constant: 24),
            categories.heightAnchor.constraint(equalToConstant: 43),
            categoryContent.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            categoryContent.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            categoryContent.topAnchor.constraint(equalTo: categories.bottomAnchor, constant: 12),
            categoryContent.heightAnchor.constraint(equalToConstant: 326),
            categoryContent.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -112)
        ])
        refreshCategoryContent(for: 0)
    }

    private func heroHeader() -> UIView {
        let header = UIView()
        header.backgroundColor = .clear
        header.clipsToBounds = true

        let background = UIImageView(image: UIImage(named: "top_background"))
        background.contentMode = .scaleAspectFill
        let logo = LogoFlagView()
        let name = titleLabel("TEIKME", size: 24)
        let sub = bodyLabel("Sculpted Bodies, Tuned Engines.", size: 16, color: Theme.white70)
        let ai = titleLabel("AI CarFit", size: 21)
        let go = SlantButton(title: "GO")
        go.addTarget(self, action: #selector(openAI), for: .touchUpInside)
        [background, logo, name, sub, ai, go].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            background.topAnchor.constraint(equalTo: header.topAnchor),
            background.bottomAnchor.constraint(equalTo: header.bottomAnchor),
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
            go.heightAnchor.constraint(equalToConstant: 34)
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
        [("Luxury Ride Modders", "room_modders_background"), ("Luxury Riders", "room_riders_background")].forEach { title, backgroundName in
            let card = roomCard(title, backgroundName: backgroundName)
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

    private func roomCard(_ title: String, backgroundName: String) -> UIView {
        let button = UIButton(type: .system)
        button.backgroundColor = .black
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.addTarget(self, action: #selector(openVoiceRoom), for: .touchUpInside)

        let image = UIImageView(image: UIImage(named: backgroundName))
        image.contentMode = .scaleAspectFill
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
            join.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            join.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -16),
            join.widthAnchor.constraint(equalToConstant: 92),
            join.heightAnchor.constraint(equalToConstant: 34)
        ])
        return button
    }

    private func refreshCategoryContent(for index: Int) {
        categoryCard?.removeFromSuperview()
        let categories = [
            ("trends_cell_main_image", "Nolly", "When performance meets luxury – the ultimate car upgrade. 🔧✨", 123),
            ("rider_scene_clean", "Appearance", "Shape, paint and stance — make it yours.", 86),
            ("bike_detail", "Interior", "Every detail is tuned for the rider.", 54)
        ]
        let category = categories[index]
        let card = postCard(imageName: category.0, author: category.1, caption: category.2, likes: category.3)
        categoryContent.addSubview(card)
        card.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: categoryContent.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: categoryContent.trailingAnchor),
            card.topAnchor.constraint(equalTo: categoryContent.topAnchor),
            card.bottomAnchor.constraint(equalTo: categoryContent.bottomAnchor)
        ])
        categoryCard = card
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
        let captionLabel = bodyLabel(caption, size: 15, color: .white, lines: 2)
        let avatar = UIImageView(image: UIImage(named: "nolly_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 12
        avatar.clipsToBounds = true
        let authorLabel = bodyLabel(author, size: 15, color: .white)
        let like = UIImageView(image: UIImage(systemName: "hand.thumbsup.fill"))
        like.tintColor = Theme.orange
        like.contentMode = .scaleAspectFit
        let likesLabel = bodyLabel("\(likes)", size: 15, color: .white)
        likesLabel.textAlignment = .right

        [image, captionLabel, avatar, authorLabel, like, likesLabel].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            image.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            image.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            image.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            image.heightAnchor.constraint(equalToConstant: 205),
            captionLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            captionLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            captionLabel.topAnchor.constraint(equalTo: image.bottomAnchor, constant: 12),
            avatar.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            avatar.centerYAnchor.constraint(equalTo: authorLabel.centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 24),
            avatar.heightAnchor.constraint(equalToConstant: 24),
            authorLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 8),
            authorLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),
            like.leadingAnchor.constraint(greaterThanOrEqualTo: authorLabel.trailingAnchor, constant: 16),
            like.centerYAnchor.constraint(equalTo: authorLabel.centerYAnchor),
            like.widthAnchor.constraint(equalToConstant: 22),
            like.heightAnchor.constraint(equalToConstant: 22),
            likesLabel.leadingAnchor.constraint(equalTo: like.trailingAnchor, constant: 6),
            likesLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            likesLabel.centerYAnchor.constraint(equalTo: like.centerYAnchor)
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
    @objc private func openVoiceRoom() { UIApplication.shared.topNavigationController?.pushViewController(VoiceRoomViewController(), animated: true) }
    @objc private func openPostDetail() { UIApplication.shared.topNavigationController?.pushViewController(PostDetailViewController(), animated: true) }
}

private final class CategorySelectorView: UIView {
    private let titles: [String]
    private let onSelection: (Int) -> Void
    private let indicator = UIImageView()
    private var buttons: [UIButton] = []
    private var selectedIndex = 0

    init(titles: [String], onSelection: @escaping (Int) -> Void) {
        self.titles = titles
        self.onSelection = onSelection
        super.init(frame: .zero)

        addSubview(indicator)
        indicator.image = UIImage(named: "category_indicator")?.resizableImage(
            withCapInsets: UIEdgeInsets(top: 0, left: 48, bottom: 0, right: 30),
            resizingMode: .stretch
        )
        indicator.contentMode = .scaleToFill

        titles.enumerated().forEach { index, title in
            let button = UIButton(type: .system)
            button.tag = index
            button.setTitle(title, for: .normal)
            button.setTitleColor(index == 0 ? .white : UIColor.white.withAlphaComponent(0.62), for: .normal)
            button.titleLabel?.font = Theme.titleFont(16)
            button.addTarget(self, action: #selector(categoryTapped(_:)), for: .touchUpInside)
            addSubview(button)
            buttons.append(button)
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        guard !titles.isEmpty else { return }
        let selectedWidth = min(140, bounds.width * 0.42)
        let remainingWidth = (bounds.width - selectedWidth) / CGFloat(max(titles.count - 1, 1))
        var itemX: CGFloat = 0
        var selectedFrame = CGRect.zero
        var selectedButton: UIButton?
        for button in buttons {
            let itemWidth = button.tag == selectedIndex ? selectedWidth : remainingWidth
            button.frame = CGRect(x: itemX, y: 0, width: itemWidth, height: 34)
            button.contentHorizontalAlignment = button.tag == selectedIndex ? .left : .center
            button.contentEdgeInsets = button.tag == selectedIndex
                ? UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 0)
                : .zero
            if button.tag == selectedIndex {
                selectedFrame = button.frame
                selectedButton = button
            }
            itemX += itemWidth
        }
        selectedButton?.layoutIfNeeded()
        let textFrame = selectedButton.flatMap { button in
            button.titleLabel.map { button.convert($0.frame, to: self) }
        } ?? selectedFrame
        let indicatorWidth = max(78, textFrame.width + 30)
        let indicatorHeight: CGFloat = 9
        indicator.frame = CGRect(
            x: textFrame.minX,
            y: bounds.height - indicatorHeight - 10,
            width: indicatorWidth,
            height: indicatorHeight
        )
    }

    @objc private func categoryTapped(_ sender: UIButton) {
        selectedIndex = sender.tag
        for button in buttons {
            button.setTitleColor(button.tag == selectedIndex ? .white : UIColor.white.withAlphaComponent(0.62), for: .normal)
        }
        UIView.animate(withDuration: 0.2) {
            self.setNeedsLayout()
            self.layoutIfNeeded()
        }
        onSelection(selectedIndex)
    }
}

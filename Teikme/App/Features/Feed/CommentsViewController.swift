import UIKit

final class CommentsViewController: UIViewController {
    private let commentInput = UITextField()
    private let commentsStack = UIStackView()
    private weak var commentsScrollView: UIScrollView?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.72
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(close)))

        let sheet = UIView()
        sheet.backgroundColor = .clear
        sheet.layer.cornerRadius = 4
        sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheet.clipsToBounds = true

        let sheetBackground = UIImageView(image: UIImage(named: "report_block_sheet_background"))
        sheetBackground.contentMode = .scaleAspectFill

        let handle = UIButton(type: .system)
        handle.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        handle.layer.cornerRadius = 2.5
        handle.addTarget(self, action: #selector(close), for: .touchUpInside)

        let title = UILabel()
        title.text = "Comments"
        title.textColor = .white
        title.font = Theme.titleFont(15)
        let underline = UIImageView(image: UIImage(named: "comments_title_decoration"))
        underline.contentMode = .scaleAspectFit

        let scroll = UIScrollView()
        commentsScrollView = scroll
        scroll.showsVerticalScrollIndicator = false
        commentsStack.axis = .vertical
        commentsStack.spacing = 12
        commentsStack.addArrangedSubview(commentCard(name: "Brycen", message: "That’s a beast! 🔥 What mods did you go for?"))
        commentsStack.addArrangedSubview(commentCard(name: "Tom", message: "Clean and classy! Those rims are perfect."))
        let input = inputBar()

        sheet.addSubview(sheetBackground)
        sheetBackground.translatesAutoresizingMaskIntoConstraints = false
        [handle, title, underline, scroll, input].forEach {
            sheet.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        scroll.addSubview(commentsStack)
        commentsStack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(sheet)
        sheet.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sheet.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sheet.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.heightAnchor.constraint(equalToConstant: 408),
            sheetBackground.leadingAnchor.constraint(equalTo: sheet.leadingAnchor),
            sheetBackground.trailingAnchor.constraint(equalTo: sheet.trailingAnchor),
            sheetBackground.topAnchor.constraint(equalTo: sheet.topAnchor),
            sheetBackground.bottomAnchor.constraint(equalTo: sheet.bottomAnchor),
            handle.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            handle.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 8),
            handle.widthAnchor.constraint(equalToConstant: 64),
            handle.heightAnchor.constraint(equalToConstant: 5),
            title.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 20),
            title.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 24),
            underline.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            underline.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 2),
            underline.widthAnchor.constraint(equalToConstant: 103),
            underline.heightAnchor.constraint(equalToConstant: 9),
            scroll.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 20),
            scroll.trailingAnchor.constraint(equalTo: sheet.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 28),
            scroll.bottomAnchor.constraint(equalTo: input.topAnchor, constant: -14),
            commentsStack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            commentsStack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            commentsStack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            commentsStack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            commentsStack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor),
            input.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            input.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            input.heightAnchor.constraint(equalToConstant: 46)
        ])
    }

    private func commentCard(name: String, message: String) -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4

        let avatar = UIImageView(image: UIImage(named: "comments_cell_avatar"))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 20
        avatar.clipsToBounds = true

        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.textColor = .white
        nameLabel.font = Theme.bodyFont(16)

        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = .white
        messageLabel.font = Theme.bodyFont(13)
        messageLabel.numberOfLines = 2

        [avatar, nameLabel, messageLabel].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            avatar.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            avatar.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            avatar.widthAnchor.constraint(equalToConstant: 40),
            avatar.heightAnchor.constraint(equalToConstant: 40),
            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            messageLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            messageLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            messageLabel.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -14),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 72)
        ])
        return card
    }

    private func inputBar() -> UIView {
        let row = UIView()
        row.backgroundColor = .black
        row.layer.cornerRadius = 4

        commentInput.placeholder = "Input Comment"
        commentInput.textColor = .white
        commentInput.font = Theme.bodyFont(12)
        commentInput.attributedPlaceholder = NSAttributedString(
            string: "Input Comment",
            attributes: [.foregroundColor: UIColor.white.withAlphaComponent(0.35)]
        )

        let send = UIButton(type: .system)
        send.backgroundColor = .clear
        let plane = UIImageView(image: UIImage(named: "comments_send_icon")?.withRenderingMode(.alwaysOriginal))
        plane.contentMode = .scaleAspectFit
        plane.isUserInteractionEnabled = false
        send.addTarget(self, action: #selector(sendComment), for: .touchUpInside)

        [commentInput, send].forEach {
            row.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        send.addSubview(plane)
        plane.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            commentInput.leadingAnchor.constraint(equalTo: row.leadingAnchor, constant: 22),
            commentInput.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            commentInput.trailingAnchor.constraint(equalTo: send.leadingAnchor, constant: -10),
            send.trailingAnchor.constraint(equalTo: row.trailingAnchor, constant: -14),
            send.centerYAnchor.constraint(equalTo: row.centerYAnchor),
            send.widthAnchor.constraint(equalToConstant: 28),
            send.heightAnchor.constraint(equalToConstant: 28),
            plane.leadingAnchor.constraint(equalTo: send.leadingAnchor),
            plane.trailingAnchor.constraint(equalTo: send.trailingAnchor),
            plane.topAnchor.constraint(equalTo: send.topAnchor),
            plane.bottomAnchor.constraint(equalTo: send.bottomAnchor)
        ])
        return row
    }

    @objc private func sendComment() {
        guard let text = commentInput.text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            return
        }
        commentsStack.addArrangedSubview(commentCard(name: "You", message: text))
        commentInput.text = nil
        commentInput.resignFirstResponder()
        view.layoutIfNeeded()
        let offsetY = max(0, (commentsScrollView?.contentSize.height ?? 0) - (commentsScrollView?.bounds.height ?? 0))
        commentsScrollView?.setContentOffset(CGPoint(x: 0, y: offsetY), animated: true)
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}

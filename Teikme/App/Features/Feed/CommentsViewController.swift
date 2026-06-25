import UIKit

final class CommentsViewController: UIViewController {
    private struct Comment {
        let name: String
        let message: String
    }

    private let commentInput = UITextField()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var inputBottomConstraint: NSLayoutConstraint?
    private var isKeyboardVisible = false
    private var comments: [Comment] = [
        Comment(name: "Brycen", message: "That’s a beast! 🔥 What mods did you go for?"),
        Comment(name: "Tom", message: "Clean and classy! Those rims are perfect.")
    ]

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.72
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(backgroundTapped)))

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

        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 84
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CommentCell.self, forCellReuseIdentifier: CommentCell.reuseIdentifier)
        tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        let input = inputBar()

        let dismissKeyboardTap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)

        sheet.addSubview(sheetBackground)
        sheetBackground.translatesAutoresizingMaskIntoConstraints = false
        [handle, title, underline, tableView].forEach {
            sheet.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(sheet)
        view.addSubview(input)
        sheet.translatesAutoresizingMaskIntoConstraints = false
        input.translatesAutoresizingMaskIntoConstraints = false
        inputBottomConstraint = input.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -(view.safeAreaInsets.bottom + 16))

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
            tableView.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 20),
            tableView.trailingAnchor.constraint(equalTo: sheet.trailingAnchor, constant: -20),
            tableView.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 28),
            tableView.bottomAnchor.constraint(equalTo: input.topAnchor, constant: -14),
            input.leadingAnchor.constraint(equalTo: tableView.leadingAnchor),
            input.trailingAnchor.constraint(equalTo: tableView.trailingAnchor),
            inputBottomConstraint!,
            input.heightAnchor.constraint(equalToConstant: 46)
        ])
        observeKeyboard()
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        if view.window?.isKeyWindow == true {
            inputBottomConstraint?.constant = -(view.safeAreaInsets.bottom + 16)
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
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
        comments.append(Comment(name: "You", message: text))
        commentInput.text = nil
        commentInput.resignFirstResponder()
        let indexPath = IndexPath(row: comments.count - 1, section: 0)
        tableView.insertRows(at: [indexPath], with: .automatic)
        tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
    }

    @objc private func close() {
        dismiss(animated: true)
    }

    @objc private func backgroundTapped() {
        if isKeyboardVisible {
            view.endEditing(true)
        } else {
            close()
        }
    }

    private func observeKeyboard() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardFrame = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY)
        isKeyboardVisible = overlap > 0
        updateInputBottom(overlap > 0 ? -(overlap + 10) : -(view.safeAreaInsets.bottom + 16), notification: notification)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        isKeyboardVisible = false
        updateInputBottom(-(view.safeAreaInsets.bottom + 16), notification: notification)
    }

    private func updateInputBottom(_ constant: CGFloat, notification: Notification) {
        inputBottomConstraint?.constant = constant
        let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? TimeInterval ?? 0.25
        let curveRaw = notification.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey] as? UInt ?? UIView.AnimationOptions.curveEaseInOut.rawValue
        let options = UIView.AnimationOptions(rawValue: curveRaw << 16)
        UIView.animate(withDuration: duration, delay: 0, options: options) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func dismissKeyboard() {
        if isKeyboardVisible {
            view.endEditing(true)
        }
    }
}

extension CommentsViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        comments.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CommentCell.reuseIdentifier, for: indexPath) as! CommentCell
        let comment = comments[indexPath.row]
        cell.configure(name: comment.name, message: comment.message)
        return cell
    }
}

extension CommentsViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        guard let touchedView = touch.view else { return true }
        guard isKeyboardVisible else { return false }
        return touchedView !== commentInput && !touchedView.isDescendant(of: commentInput)
    }
}

private final class CommentCell: UITableViewCell {
    static let reuseIdentifier = "CommentCell"

    private let card = UIView()
    private let avatar = UIImageView(image: UIImage(named: "comments_cell_avatar"))
    private let nameLabel = UILabel()
    private let messageLabel = UILabel()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        selectionStyle = .none

        card.backgroundColor = .black
        card.layer.cornerRadius = 4

        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 20
        avatar.clipsToBounds = true

        nameLabel.textColor = .white
        nameLabel.font = Theme.bodyFont(16)

        messageLabel.textColor = .white
        messageLabel.font = Theme.bodyFont(13)
        messageLabel.numberOfLines = 0

        contentView.addSubview(card)
        [avatar, nameLabel, messageLabel].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        card.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            card.topAnchor.constraint(equalTo: contentView.topAnchor),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: 72),

            avatar.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 14),
            avatar.topAnchor.constraint(equalTo: card.topAnchor, constant: 14),
            avatar.widthAnchor.constraint(equalToConstant: 40),
            avatar.heightAnchor.constraint(equalToConstant: 40),
            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
            nameLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: card.trailingAnchor, constant: -14),
            messageLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            messageLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -14),
            messageLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 8),
            messageLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -14)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(name: String, message: String) {
        nameLabel.text = name
        messageLabel.text = message
    }
}

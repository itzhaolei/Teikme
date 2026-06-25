import UIKit

final class CreateSheetViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    private let createRequiredAmount = 100

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.72
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false

        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(close))
        blur.addGestureRecognizer(dismissTap)

        let entry = publishOption(title: "Post", kind: .entry, filled: false)
        let create = publishOption(title: "Create", kind: .create, filled: true)
        entry.addTarget(self, action: #selector(openEntry), for: .touchUpInside)
        create.addTarget(self, action: #selector(openGroupCreate), for: .touchUpInside)

        let burst = UIImageView(image: UIImage(named: "create_sheet_create_decoration"))
        burst.contentMode = .scaleAspectFit
        let price = makeCreatePriceBadge()
        view.addSubview(burst)
        view.addSubview(price)
        burst.translatesAutoresizingMaskIntoConstraints = false
        price.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [entry, create])
        stack.spacing = 20
        stack.alignment = .bottom
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            stack.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stack.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -88),
            entry.widthAnchor.constraint(equalToConstant: 136),
            entry.heightAnchor.constraint(equalToConstant: 136),
            create.widthAnchor.constraint(equalToConstant: 136),
            create.heightAnchor.constraint(equalToConstant: 136),
            burst.centerXAnchor.constraint(equalTo: create.centerXAnchor, constant: -25),
            burst.centerYAnchor.constraint(equalTo: create.centerYAnchor),
            burst.widthAnchor.constraint(equalToConstant: 224),
            burst.heightAnchor.constraint(equalToConstant: 224),
            price.topAnchor.constraint(equalTo: create.topAnchor, constant: -20),
            price.trailingAnchor.constraint(equalTo: create.trailingAnchor, constant: 19),
            price.widthAnchor.constraint(equalToConstant: 114),
            price.heightAnchor.constraint(equalToConstant: 36)
        ])
        view.bringSubviewToFront(stack)
        view.bringSubviewToFront(price)
    }

    private enum PublishOptionKind {
        case entry
        case create
    }

    private func makeCreatePriceBadge() -> UIView {
        let badge = UIView()
        let background = UIImageView(image: UIImage(named: "create_sheet_badge_background"))
        background.contentMode = .scaleAspectFit
        let gem = UIImageView(image: UIImage(named: "create_sheet_badge_gem"))
        gem.contentMode = .scaleAspectFit
        let amount = UILabel()
        amount.text = "*100"
        amount.textColor = .white
        amount.font = Theme.titleFont(16)

        [background, gem, amount].forEach {
            badge.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: badge.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: badge.trailingAnchor),
            background.topAnchor.constraint(equalTo: badge.topAnchor),
            background.bottomAnchor.constraint(equalTo: badge.bottomAnchor),
            gem.leadingAnchor.constraint(equalTo: badge.leadingAnchor, constant: 22),
            gem.centerYAnchor.constraint(equalTo: badge.centerYAnchor),
            gem.widthAnchor.constraint(equalToConstant: 28),
            gem.heightAnchor.constraint(equalToConstant: 40),
            amount.leadingAnchor.constraint(equalTo: gem.trailingAnchor, constant: 6),
            amount.centerYAnchor.constraint(equalTo: badge.centerYAnchor)
        ])
        return badge
    }

    private func publishOption(title: String, kind: PublishOptionKind, filled: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = filled ? Theme.orange : .white
        button.tintColor = .black
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 0
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = filled ? 0.24 : 0.16
        button.layer.shadowRadius = filled ? 8 : 5
        button.layer.shadowOffset = CGSize(width: 0, height: 3)
        button.clipsToBounds = false

        let innerStroke = UIView()
        innerStroke.isUserInteractionEnabled = false
        innerStroke.layer.borderWidth = 1
        innerStroke.layer.borderColor = (filled ? UIColor.black.withAlphaComponent(0.45) : Theme.orange.withAlphaComponent(0.62)).cgColor
        innerStroke.layer.cornerRadius = 3

        let icon: UIView
        if kind == .entry {
            let imageView = UIImageView(image: UIImage(named: "create_sheet_entry_icon"))
            imageView.contentMode = .scaleAspectFit
            icon = imageView
        } else {
            let imageView = UIImageView(image: UIImage(named: "create_sheet_create_icon"))
            imageView.contentMode = .scaleAspectFit
            icon = imageView
        }
        icon.backgroundColor = .clear
        let label = UILabel()
        label.text = title
        label.textColor = .black
        label.font = Theme.titleFont(17)
        label.textAlignment = .center
        let underline = UIImageView(image: UIImage(named: "create_sheet_checkered_line"))
        underline.contentMode = .scaleAspectFit
        let content = UIView()
        content.isUserInteractionEnabled = false
        button.addSubview(innerStroke)
        button.addSubview(content)
        [icon, label, underline].forEach {
            content.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [innerStroke, content].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            innerStroke.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 4),
            innerStroke.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -4),
            innerStroke.topAnchor.constraint(equalTo: button.topAnchor, constant: 4),
            innerStroke.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -4),

            content.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            content.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            content.leadingAnchor.constraint(greaterThanOrEqualTo: button.leadingAnchor, constant: 8),
            content.trailingAnchor.constraint(lessThanOrEqualTo: button.trailingAnchor, constant: -8),

            icon.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            icon.topAnchor.constraint(equalTo: content.topAnchor),
            icon.widthAnchor.constraint(equalToConstant: kind == .entry ? 40 : 36),
            icon.heightAnchor.constraint(equalToConstant: kind == .entry ? 40 : 36),
            label.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            label.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 27),
            underline.centerXAnchor.constraint(equalTo: content.centerXAnchor),
            underline.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
            underline.widthAnchor.constraint(equalToConstant: 68),
            underline.heightAnchor.constraint(equalToConstant: 5),
            underline.bottomAnchor.constraint(equalTo: content.bottomAnchor)
        ])
        return button
    }

    @objc private func close() {
        dismiss(animated: false)
    }

    @objc private func openEntry() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(CreateEntryViewController(), animated: true)
        }
    }

    @objc private func openGroupCreate() {
        guard AppState.shared.hasEnoughWalletBalance(createRequiredAmount) else {
            dismiss(animated: false) {
                UIApplication.shared.topNavigationController?.showInsufficientBalancePrompt(requiredAmount: self.createRequiredAmount)
            }
            return
        }
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(CreateGroupDialogViewController(), animated: true)
        }
    }
}

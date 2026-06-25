import UIKit

final class CreateSheetViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.2)
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.72
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false

        let dismissTap = UITapGestureRecognizer(target: self, action: #selector(close))
        blur.addGestureRecognizer(dismissTap)

        let post = publishOption(title: "", kind: .post, filled: false)
        let create = publishOption(title: "Create", kind: .create, filled: true)
        post.addTarget(self, action: #selector(openPost), for: .touchUpInside)
        create.addTarget(self, action: #selector(openAI), for: .touchUpInside)

        let burst = DottedBurstView()
        let price = UIImageView(image: UIImage(named: "create_sheet_badge_background"))
        price.contentMode = .scaleAspectFit
        view.addSubview(burst)
        create.addSubview(price)
        burst.translatesAutoresizingMaskIntoConstraints = false
        price.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [post, create])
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
            post.widthAnchor.constraint(equalToConstant: 136),
            post.heightAnchor.constraint(equalToConstant: 136),
            create.widthAnchor.constraint(equalToConstant: 136),
            create.heightAnchor.constraint(equalToConstant: 136),
            burst.centerXAnchor.constraint(equalTo: create.centerXAnchor),
            burst.centerYAnchor.constraint(equalTo: create.centerYAnchor, constant: 34),
            burst.widthAnchor.constraint(equalToConstant: 160),
            burst.heightAnchor.constraint(equalToConstant: 160),
            price.topAnchor.constraint(equalTo: create.topAnchor, constant: -25),
            price.trailingAnchor.constraint(equalTo: create.trailingAnchor, constant: 24),
            price.widthAnchor.constraint(equalToConstant: 114),
            price.heightAnchor.constraint(equalToConstant: 36)
        ])
        view.bringSubviewToFront(stack)
    }

    private enum PublishOptionKind {
        case post
        case create
    }

    private func publishOption(title: String, kind: PublishOptionKind, filled: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = filled ? Theme.orange : .white
        button.tintColor = .black
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 2
        button.layer.borderColor = filled ? Theme.orangeDark.cgColor : Theme.orange.cgColor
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

        let icon: UIView = kind == .post ? PaperPlaneMarkView() : PlusMarkView()
        icon.backgroundColor = .clear
        let label = UILabel()
        label.text = title
        label.textColor = .black
        label.font = Theme.bodyFont(17, weight: .bold)
        label.textAlignment = .center
        let underline = CheckeredArrowView()
        underline.isHidden = title.isEmpty
        let bottom = CardBottomMarkView()
        bottom.isHidden = !title.isEmpty
        [innerStroke, icon, label, underline, bottom].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            innerStroke.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 4),
            innerStroke.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -4),
            innerStroke.topAnchor.constraint(equalTo: button.topAnchor, constant: 4),
            innerStroke.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -4),
            icon.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: title.isEmpty ? -4 : -18),
            icon.widthAnchor.constraint(equalToConstant: filled ? 46 : 50),
            icon.heightAnchor.constraint(equalToConstant: filled ? 46 : 50),
            label.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            label.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 18),
            underline.centerXAnchor.constraint(equalTo: button.centerXAnchor, constant: 18),
            underline.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 4),
            underline.widthAnchor.constraint(equalToConstant: 44),
            underline.heightAnchor.constraint(equalToConstant: 14),
            bottom.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 34),
            bottom.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -34),
            bottom.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -17),
            bottom.heightAnchor.constraint(equalToConstant: 12)
        ])
        return button
    }

    @objc private func close() {
        dismiss(animated: false)
    }

    @objc private func openPost() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(CreatePostViewController(), animated: true)
        }
    }

    @objc private func openAI() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(AIIntroViewController(), animated: true)
        }
    }
}

import UIKit

final class CreatePostViewController: BaseViewController {
    private var uploadTile: UIView?
    private var selectedCategory = "Appearance"
    private var categoryButtons: [UIButton] = []
    private var postText: PlaceholderTextView?

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderColor = Theme.orangeDark.cgColor
        upload.layer.borderWidth = 2
        upload.layer.cornerRadius = 6
        upload.clipsToBounds = false
        upload.layer.shadowColor = UIColor.black.cgColor
        upload.layer.shadowOpacity = 0.12
        upload.layer.shadowRadius = 3
        upload.layer.shadowOffset = CGSize(width: 0, height: 2)
        upload.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectLocalImage)))
        upload.isUserInteractionEnabled = true
        uploadTile = upload
        let uploadStroke = UIView()
        uploadStroke.isUserInteractionEnabled = false
        uploadStroke.layer.borderWidth = 1.2
        uploadStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.38).cgColor
        uploadStroke.layer.cornerRadius = 3
        let plus = PlusMarkView()
        plus.backgroundColor = .clear
        plus.lineWidth = 3
        upload.addSubview(uploadStroke)
        upload.addSubview(plus)
        uploadStroke.translatesAutoresizingMaskIntoConstraints = false
        plus.translatesAutoresizingMaskIntoConstraints = false

        let copyTitle = bodyLabel("Caption", size: 15, color: .white)
        copyTitle.font = Theme.bodyFont(15, weight: .bold)
        let text = PlaceholderTextView(placeholder: "Share what changed on your ride.")
        text.backgroundColor = UIColor.white.withAlphaComponent(0.23)
        text.font = Theme.bodyFont(12)
        text.layer.cornerRadius = 4
        text.textContainerInset = UIEdgeInsets(top: 12, left: 6, bottom: 12, right: 6)
        postText = text
        let typeTitle = bodyLabel("Modification Types", size: 15, color: .white)
        typeTitle.font = Theme.bodyFont(15, weight: .bold)
        let appearance = typeChip("Appearance", selected: true)
        let performance = typeChip("Performance", selected: false)
        let interior = typeChip("Interior", selected: false)
        categoryButtons = [appearance, performance, interior]
        let post = UIButton(type: .system)
        post.backgroundColor = Theme.orange
        post.layer.cornerRadius = 4
        post.layer.borderWidth = 2
        post.layer.borderColor = Theme.orangeDark.cgColor
        post.setTitle("POST", for: .normal)
        post.setTitleColor(.black, for: .normal)
        post.titleLabel?.font = Theme.bodyFont(14, weight: .bold)
        post.addTarget(self, action: #selector(done), for: .touchUpInside)
        let postInnerStroke = UIView()
        postInnerStroke.isUserInteractionEnabled = false
        postInnerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        postInnerStroke.layer.borderWidth = 1.3
        post.addSubview(postInnerStroke)
        postInnerStroke.translatesAutoresizingMaskIntoConstraints = false
        [upload, copyTitle, text, typeTitle, appearance, performance, interior, post].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            upload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            upload.topAnchor.constraint(equalTo: view.topAnchor, constant: 120),
            upload.widthAnchor.constraint(equalToConstant: 136),
            upload.heightAnchor.constraint(equalToConstant: 136),
            uploadStroke.leadingAnchor.constraint(equalTo: upload.leadingAnchor, constant: 4),
            uploadStroke.trailingAnchor.constraint(equalTo: upload.trailingAnchor, constant: -4),
            uploadStroke.topAnchor.constraint(equalTo: upload.topAnchor, constant: 4),
            uploadStroke.bottomAnchor.constraint(equalTo: upload.bottomAnchor, constant: -4),
            plus.centerXAnchor.constraint(equalTo: upload.centerXAnchor),
            plus.centerYAnchor.constraint(equalTo: upload.centerYAnchor),
            plus.widthAnchor.constraint(equalToConstant: 38),
            plus.heightAnchor.constraint(equalToConstant: 38),
            copyTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            copyTitle.topAnchor.constraint(equalTo: upload.bottomAnchor, constant: 25),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            text.topAnchor.constraint(equalTo: copyTitle.bottomAnchor, constant: 10),
            text.heightAnchor.constraint(equalToConstant: 111),
            typeTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            typeTitle.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 26),
            appearance.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            appearance.topAnchor.constraint(equalTo: typeTitle.bottomAnchor, constant: 12),
            appearance.widthAnchor.constraint(equalToConstant: 126),
            appearance.heightAnchor.constraint(equalToConstant: 42),
            performance.leadingAnchor.constraint(equalTo: appearance.trailingAnchor, constant: 15),
            performance.topAnchor.constraint(equalTo: appearance.topAnchor),
            performance.widthAnchor.constraint(equalToConstant: 142),
            performance.heightAnchor.constraint(equalToConstant: 42),
            interior.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            interior.topAnchor.constraint(equalTo: appearance.bottomAnchor, constant: 16),
            interior.widthAnchor.constraint(equalToConstant: 88),
            interior.heightAnchor.constraint(equalToConstant: 42),
            post.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            post.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            post.heightAnchor.constraint(equalToConstant: 50),
            post.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            postInnerStroke.leadingAnchor.constraint(equalTo: post.leadingAnchor, constant: 8),
            postInnerStroke.trailingAnchor.constraint(equalTo: post.trailingAnchor, constant: -8),
            postInnerStroke.topAnchor.constraint(equalTo: post.topAnchor, constant: 8),
            postInnerStroke.bottomAnchor.constraint(equalTo: post.bottomAnchor, constant: -8)
        ])
    }

    private func typeChip(_ title: String, selected: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.tag = categoryButtons.count
        button.backgroundColor = selected ? .white : .clear
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 1.2
        button.layer.borderColor = UIColor.white.cgColor
        button.setTitle(title, for: .normal)
        button.setTitleColor(selected ? .black : .white, for: .normal)
        button.titleLabel?.font = Theme.bodyFont(16, weight: selected ? .regular : .medium)
        button.addTarget(self, action: #selector(selectCategory(_:)), for: .touchUpInside)
        return button
    }

    @objc private func selectLocalImage() {
        uploadTile?.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        presentInfo(title: "Image Selected", message: "A Teikme gallery image is attached to this local post.")
    }

    @objc private func selectCategory(_ sender: UIButton) {
        selectedCategory = sender.currentTitle ?? selectedCategory
        categoryButtons.forEach { button in
            let selected = button === sender
            button.backgroundColor = selected ? .white : .clear
            button.setTitleColor(selected ? .black : .white, for: .normal)
        }
    }

    @objc private func done() {
        let caption = postText?.effectiveText(default: "Shared a new \(selectedCategory.lowercased()) update.") ?? "Shared a new \(selectedCategory.lowercased()) update."
        AppState.shared.localPosts = AppState.shared.localPosts + ["\(selectedCategory): \(caption)"]
        let alert = UIAlertController(title: "Post Saved", message: "Your post was added locally to this device.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            UIApplication.shared.topNavigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

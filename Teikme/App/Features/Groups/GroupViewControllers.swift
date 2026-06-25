import UIKit

final class GroupMoreViewController: BasicListViewController {
    init() {
        super.init(title: "Ride Group", rows: ["Members 128", "Create Group Chat", "Mute Notifications", "Leave Room"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CreateGroupChatViewController: BaseViewController {
    private var descriptionTextView: PlaceholderTextView?

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let navigationBar = addTopNavigationBar(
            title: "Create",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let decoration = UIImageView(image: UIImage(named: "create_sheet_create_decoration"))
        decoration.contentMode = .scaleAspectFit

        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderWidth = 0
        upload.layer.cornerRadius = 6
        upload.clipsToBounds = false

        let uploadStroke = UIView()
        uploadStroke.isUserInteractionEnabled = false
        uploadStroke.layer.borderWidth = 1.2
        uploadStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.6).cgColor
        uploadStroke.layer.cornerRadius = 3

        let plus = PlusMarkView()
        plus.backgroundColor = .clear
        plus.lineWidth = 3
        upload.addSubview(uploadStroke)
        upload.addSubview(plus)

        let descriptionTitle = bodyLabel("Add a description", size: 15, color: .white)
        descriptionTitle.font = Theme.titleFont(15)

        let description = PlaceholderTextView(placeholder: "RideChat room description")
        description.backgroundColor = UIColor.white.withAlphaComponent(0.23)
        description.font = Theme.bodyFont(12)
        description.layer.cornerRadius = 4
        description.textContainerInset = UIEdgeInsets(top: 12, left: 6, bottom: 12, right: 6)
        descriptionTextView = description

        let createButton = UIButton(type: .system)
        createButton.backgroundColor = Theme.orange
        createButton.layer.cornerRadius = 4
        createButton.layer.borderWidth = 0
        createButton.setTitle("Create", for: .normal)
        createButton.setTitleColor(.black, for: .normal)
        createButton.titleLabel?.font = Theme.titleFont(14)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)

        let createInnerStroke = UIView()
        createInnerStroke.isUserInteractionEnabled = false
        createInnerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        createInnerStroke.layer.borderWidth = 1.3
        createButton.addSubview(createInnerStroke)

        [decoration, upload, descriptionTitle, description, createButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [uploadStroke, plus, createInnerStroke].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            decoration.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: 48),
            decoration.topAnchor.constraint(equalTo: view.topAnchor, constant: -32),
            decoration.widthAnchor.constraint(equalToConstant: 224),
            decoration.heightAnchor.constraint(equalToConstant: 224),

            upload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            upload.topAnchor.constraint(equalTo: view.topAnchor, constant: 153),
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

            descriptionTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            descriptionTitle.topAnchor.constraint(equalTo: upload.bottomAnchor, constant: 25),
            description.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            description.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            description.topAnchor.constraint(equalTo: descriptionTitle.bottomAnchor, constant: 10),
            description.heightAnchor.constraint(equalToConstant: 111),

            createButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            createButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            createButton.heightAnchor.constraint(equalToConstant: 50),
            createButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            createInnerStroke.leadingAnchor.constraint(equalTo: createButton.leadingAnchor, constant: 8),
            createInnerStroke.trailingAnchor.constraint(equalTo: createButton.trailingAnchor, constant: -8),
            createInnerStroke.topAnchor.constraint(equalTo: createButton.topAnchor, constant: 8),
            createInnerStroke.bottomAnchor.constraint(equalTo: createButton.bottomAnchor, constant: -8)
        ])

        view.insertSubview(decoration, belowSubview: navigationBar)
    }

    @objc private func createTapped() {
        navigationController?.popViewController(animated: true)
    }
}

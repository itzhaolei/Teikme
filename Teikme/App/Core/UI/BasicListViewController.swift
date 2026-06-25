import UIKit

class BasicListViewController: BaseViewController {
    private let screenTitle: String
    private let rows: [String]
    override var showsCustomBackButton: Bool { false }

    init(title: String, rows: [String]) {
        screenTitle = title
        self.rows = rows
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: screenTitle,
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        rows.forEach {
            let label = PaddingLabel()
            label.text = $0
            label.textColor = .white
            label.backgroundColor = .black
            label.font = Theme.titleFont(15)
            label.layer.cornerRadius = 4
            label.clipsToBounds = true
            stack.addArrangedSubview(label)
            label.heightAnchor.constraint(equalToConstant: 54).isActive = true
        }
        [stack].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 126)
        ])
    }
}

class MemberActionListViewController: BaseViewController {
    private let screenTitle: String
    private let membersProvider: () -> [String]
    private let actionTitle: String
    private let emptyCopy: String
    private let onAction: (String) -> Void
    private let stack = UIStackView()
    private let emptyView = UIView()
    override var showsCustomBackButton: Bool { false }

    init(
        title: String,
        membersProvider: @escaping () -> [String],
        actionTitle: String,
        emptyCopy: String,
        onAction: @escaping (String) -> Void
    ) {
        screenTitle = title
        self.membersProvider = membersProvider
        self.actionTitle = actionTitle
        self.emptyCopy = emptyCopy
        self.onAction = onAction
        super.init(nibName: nil, bundle: nil)
        modalPresentationStyle = .pageSheet
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: screenTitle,
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        stack.axis = .vertical
        stack.spacing = 10
        configureEmptyView()
        [stack, emptyView].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 126),

            emptyView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            emptyView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            emptyView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -12),
            emptyView.heightAnchor.constraint(equalToConstant: 150)
        ])
        reloadMembers()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reloadMembers()
    }

    private func reloadMembers() {
        stack.arrangedSubviews.forEach {
            stack.removeArrangedSubview($0)
            $0.removeFromSuperview()
        }

        let members = membersProvider()
        emptyView.isHidden = !members.isEmpty
        stack.isHidden = members.isEmpty

        members.forEach { member in
            let cell = MemberActionListCell(name: member, actionTitle: actionTitle) { [weak self] in
                self?.onAction(member)
                self?.reloadMembers()
            }
            stack.addArrangedSubview(cell)
            cell.heightAnchor.constraint(equalToConstant: 64).isActive = true
        }
    }

    private func configureEmptyView() {
        let icon = UIImageView(image: UIImage(systemName: "person.2.slash"))
        icon.tintColor = UIColor.white.withAlphaComponent(0.45)
        icon.contentMode = .scaleAspectFit

        let text = UILabel()
        text.text = emptyCopy
        text.textColor = UIColor.white.withAlphaComponent(0.72)
        text.font = Theme.bodyFont(14)
        text.textAlignment = .center
        text.numberOfLines = 0

        let content = UIStackView(arrangedSubviews: [icon, text])
        content.axis = .vertical
        content.alignment = .center
        content.spacing = 14

        emptyView.backgroundColor = UIColor.black.withAlphaComponent(0.18)
        emptyView.layer.cornerRadius = 4
        emptyView.addSubview(content)
        content.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            icon.widthAnchor.constraint(equalToConstant: 42),
            icon.heightAnchor.constraint(equalToConstant: 42),
            content.centerXAnchor.constraint(equalTo: emptyView.centerXAnchor),
            content.centerYAnchor.constraint(equalTo: emptyView.centerYAnchor),
            content.leadingAnchor.constraint(greaterThanOrEqualTo: emptyView.leadingAnchor, constant: 24),
            content.trailingAnchor.constraint(lessThanOrEqualTo: emptyView.trailingAnchor, constant: -24)
        ])
    }
}

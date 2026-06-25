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
    private let members: [String]
    private let actionTitle: String
    private let stack = UIStackView()
    override var showsCustomBackButton: Bool { false }

    init(title: String, members: [String], actionTitle: String) {
        screenTitle = title
        self.members = members
        self.actionTitle = actionTitle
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
        view.addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            stack.topAnchor.constraint(equalTo: view.topAnchor, constant: 126)
        ])
        members.forEach { member in
            let cell = MemberActionListCell(name: member, actionTitle: actionTitle)
            stack.addArrangedSubview(cell)
            cell.heightAnchor.constraint(equalToConstant: 64).isActive = true
        }
    }
}

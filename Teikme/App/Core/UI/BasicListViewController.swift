import UIKit

class BasicListViewController: BaseViewController {
    private let screenTitle: String
    private let rows: [String]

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
        let title = titleLabel(screenTitle, size: 20)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 10
        rows.forEach {
            let label = PaddingLabel()
            label.text = $0
            label.textColor = .white
            label.backgroundColor = .black
            label.font = Theme.bodyFont(15)
            label.layer.cornerRadius = 4
            label.clipsToBounds = true
            stack.addArrangedSubview(label)
            label.heightAnchor.constraint(equalToConstant: 54).isActive = true
        }
        [title, stack].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 58),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 34)
        ])
    }
}

import UIKit

final class ReportViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    private let reasons = [
        "Political sensitivity",
        "Violent pornography",
        "Advertising harassment",
        "Other"
    ]
    private var selectedReasonIndex = 0
    private var reasonButtons: [UIButton] = []
    private let descriptionTextView = PlaceholderTextView(placeholder: "Describe more clear reporting information")

    private let targetUser: String
    private let targetContent: String?

    init(targetUser: String, targetContent: String?) {
        self.targetUser = targetUser
        self.targetContent = targetContent
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.greenTop

        addTopNavigationBar(
            title: "Report",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        reasonButtons = reasons.enumerated().map { index, title in
            makeReasonButton(title: title, isSelected: index == selectedReasonIndex, tag: index)
        }

        let titleLabel = UILabel()
        titleLabel.text = "Supplementary description"
        titleLabel.textColor = .white
        titleLabel.font = Theme.bodyFont(14, weight: .bold)

        descriptionTextView.backgroundColor = UIColor(white: 1, alpha: 0.15)
        descriptionTextView.textColor = .white
        descriptionTextView.font = Theme.bodyFont(14)
        descriptionTextView.layer.cornerRadius = 4
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)

        let submitButton = BorderedButton(type: .system)
        submitButton.backgroundColor = Theme.orange
        submitButton.layer.cornerRadius = 4
        submitButton.setTitle("Submit", for: .normal)
        submitButton.setTitleColor(.black, for: .normal)
        submitButton.titleLabel?.font = UIFont(name: "PangMenZhengDao", size: 15)
        submitButton.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: reasonButtons)
        stack.axis = .vertical
        stack.spacing = 12
        stack.distribution = .fillEqually

        [stack, titleLabel, descriptionTextView, submitButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 54),

            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.topAnchor.constraint(equalTo: stack.bottomAnchor, constant: 26),

            descriptionTextView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            descriptionTextView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            descriptionTextView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 14),
            descriptionTextView.heightAnchor.constraint(equalToConstant: 140),

            submitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 52),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -52),
            submitButton.heightAnchor.constraint(equalToConstant: 50),
            submitButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30)
        ])
    }

    private func makeReasonButton(title: String, isSelected: Bool, tag: Int) -> UIButton {
        let button = BorderedButton(type: .system)
        button.tag = tag
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont(name: "PangMenZhengDao", size: 15)
        button.layer.cornerRadius = 4
        button.addTarget(self, action: #selector(reasonTapped(_:)), for: .touchUpInside)
        updateButton(button, selected: isSelected)
        return button
    }

    private func updateButton(_ button: UIButton, selected: Bool) {
        button.backgroundColor = selected ? Theme.orange : UIColor(white: 1, alpha: 0.25)
        button.setTitleColor(selected ? .white : .black, for: .normal)
    }

    @objc private func reasonTapped(_ sender: UIButton) {
        selectedReasonIndex = sender.tag
        reasonButtons.enumerated().forEach { index, button in
            updateButton(button, selected: index == selectedReasonIndex)
        }
    }

    @objc private func submitTapped() {
        let reason = reasons[selectedReasonIndex]
        AppState.shared.report(user: targetUser, content: targetContent, reason: reason)
        navigationController?.popViewController(animated: true)
    }
}

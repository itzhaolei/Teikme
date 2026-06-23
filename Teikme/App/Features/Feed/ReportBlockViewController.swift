import UIKit

final class ReportBlockViewController: UIViewController {
    private let stack = UIStackView()
    private let targetUser: String
    private let targetContent: String?
    private var showingReportForm = false
    private var selectedReason = "Spam or harassment"
    private var reasonButtons: [UIButton] = []

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    init(targetUser: String = "Nolly", targetContent: String? = nil) {
        self.targetUser = targetUser
        self.targetContent = targetContent
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.72
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(close)))

        let sheet = UIView()
        sheet.backgroundColor = UIColor(red: 0.57, green: 0.64, blue: 0.59, alpha: 0.96)
        sheet.layer.cornerRadius = 4
        sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]

        let handle = UIButton(type: .system)
        handle.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        handle.layer.cornerRadius = 2.5
        handle.addTarget(self, action: #selector(close), for: .touchUpInside)

        stack.axis = .vertical
        stack.spacing = 20

        showPrimaryActions()

        [handle, stack].forEach {
            sheet.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(sheet)
        sheet.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            sheet.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            sheet.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            sheet.heightAnchor.constraint(equalToConstant: 274),
            handle.centerXAnchor.constraint(equalTo: sheet.centerXAnchor),
            handle.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 8),
            handle.widthAnchor.constraint(equalToConstant: 64),
            handle.heightAnchor.constraint(equalToConstant: 5),
            stack.leadingAnchor.constraint(equalTo: sheet.leadingAnchor, constant: 68),
            stack.trailingAnchor.constraint(equalTo: sheet.trailingAnchor, constant: -74),
            stack.topAnchor.constraint(equalTo: sheet.topAnchor, constant: 46)
        ])
    }

    private func actionButton(_ title: String, filled: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = filled ? Theme.orange : .white
        button.layer.cornerRadius = 4
        button.layer.borderWidth = 2
        button.layer.borderColor = (filled ? Theme.orangeDark : UIColor(white: 0.45, alpha: 1)).cgColor
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = Theme.bodyFont(15, weight: .bold)
        return button
    }

    private func showPrimaryActions() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let blockButton = actionButton("Block", filled: true)
        let reportButton = actionButton("Report", filled: true)
        let cancelButton = actionButton("Cancel", filled: false)
        blockButton.addTarget(self, action: #selector(block), for: .touchUpInside)
        reportButton.addTarget(self, action: #selector(report), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(close), for: .touchUpInside)

        [blockButton, reportButton, cancelButton].forEach {
            stack.addArrangedSubview($0)
            $0.heightAnchor.constraint(equalToConstant: 50).isActive = true
        }
    }

    private func showReportForm() {
        showingReportForm = true
        selectedReason = "Spam or harassment"
        reasonButtons = []
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let reason = UILabel()
        reason.text = "Report reason"
        reason.textColor = .black
        reason.textAlignment = .center
        reason.font = Theme.bodyFont(15, weight: .bold)

        let spam = actionButton("Spam or harassment", filled: false)
        let unsafe = actionButton("Unsafe content", filled: false)
        let submit = actionButton("Submit Report", filled: true)
        let cancel = actionButton("Cancel", filled: false)
        spam.tag = 0
        unsafe.tag = 1
        spam.addTarget(self, action: #selector(selectReason), for: .touchUpInside)
        unsafe.addTarget(self, action: #selector(selectReason), for: .touchUpInside)
        reasonButtons = [spam, unsafe]
        updateReasonButtons()
        submit.addTarget(self, action: #selector(submitReport), for: .touchUpInside)
        cancel.addTarget(self, action: #selector(close), for: .touchUpInside)

        [reason, spam, unsafe, submit, cancel].forEach {
            stack.addArrangedSubview($0)
            if $0 !== reason {
                $0.heightAnchor.constraint(equalToConstant: 38).isActive = true
            }
        }
        reason.heightAnchor.constraint(equalToConstant: 22).isActive = true
        stack.spacing = 10
    }

    private func updateReasonButtons() {
        reasonButtons.forEach { button in
            let selected = button.currentTitle == selectedReason
            button.backgroundColor = selected ? UIColor.black.withAlphaComponent(0.78) : .white
            button.setTitleColor(selected ? .white : .black, for: .normal)
        }
    }

    private func showReportSubmitted() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        let message = UILabel()
        message.text = "Report submitted"
        message.textColor = .black
        message.textAlignment = .center
        message.font = Theme.bodyFont(15, weight: .bold)
        let done = actionButton("Done", filled: false)
        done.addTarget(self, action: #selector(close), for: .touchUpInside)
        [message, done].forEach {
            stack.addArrangedSubview($0)
            $0.heightAnchor.constraint(equalToConstant: 46).isActive = true
        }
        stack.spacing = 16
    }

    @objc private func block() {
        AppState.shared.block(user: targetUser)
        dismiss(animated: true)
    }

    @objc private func report() {
        showReportForm()
    }

    @objc private func selectReason(_ sender: UIButton) {
        selectedReason = sender.currentTitle ?? selectedReason
        updateReasonButtons()
    }

    @objc private func submitReport() {
        AppState.shared.report(user: targetUser, content: targetContent, reason: selectedReason)
        showReportSubmitted()
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}

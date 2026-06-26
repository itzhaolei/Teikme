import UIKit

final class ReportBlockViewController: UIViewController {
    private let stack = UIStackView()
    private let targetMember: String
    private let targetAccountToken: String?
    private let targetContent: String?
    private let showsRestrictionAction: Bool
    private var restrictionButton: UIButton?

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    init(
        targetMember: String = "Nolly",
        targetAccountToken: String? = nil,
        targetContent: String? = nil,
        showsRestrictionAction: Bool = true
    ) {
        self.targetMember = targetMember
        self.targetAccountToken = targetAccountToken
        self.targetContent = targetContent
        self.showsRestrictionAction = showsRestrictionAction
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.95
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(close)))

        let sheet = UIView()
        sheet.backgroundColor = .clear
        sheet.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        sheet.layer.cornerRadius = 4
        sheet.clipsToBounds = true
        
        let sheetBackground = UIImageView(image: UIImage(named: "report_block_sheet_background"))
        sheetBackground.contentMode = .scaleAspectFill
        sheetBackground.translatesAutoresizingMaskIntoConstraints = false
        sheet.addSubview(sheetBackground)
        
        NSLayoutConstraint.activate([
            sheetBackground.leadingAnchor.constraint(equalTo: sheet.leadingAnchor),
            sheetBackground.trailingAnchor.constraint(equalTo: sheet.trailingAnchor),
            sheetBackground.topAnchor.constraint(equalTo: sheet.topAnchor),
            sheetBackground.bottomAnchor.constraint(equalTo: sheet.bottomAnchor)
        ])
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
            sheet.heightAnchor.constraint(equalToConstant: showsRestrictionAction ? 274 : 204),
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
        let button = BorderedButton(type: .system)
        button.backgroundColor = filled ? Theme.orange : .white
        button.layer.cornerRadius = 4
        button.setTitle(title, for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont(name: "PangMenZhengDao", size: 15)
        return button
    }

    private func showPrimaryActions() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let blockButton = actionButton(isTargetRestricted ? "Revocate" : "Block", filled: true)
        let reportButton = actionButton("Report", filled: true)
        let cancelButton = actionButton("Cancel", filled: false)
        restrictionButton = blockButton
        blockButton.addTarget(self, action: #selector(toggleRestriction), for: .touchUpInside)
        reportButton.addTarget(self, action: #selector(report), for: .touchUpInside)
        cancelButton.addTarget(self, action: #selector(close), for: .touchUpInside)
        
        let buttons = showsRestrictionAction ? [blockButton, reportButton, cancelButton] : [reportButton, cancelButton]
        buttons.forEach {
            stack.addArrangedSubview($0)
            $0.heightAnchor.constraint(equalToConstant: 50).isActive = true
        }
    }

    @objc private func toggleRestriction() {
        let shouldRelease = isTargetRestricted
        runAfterCenterLoading { [weak self] in
            guard let self else { return }
            if shouldRelease {
                AppState.shared.releaseRestriction(accountToken: self.targetAccountToken, alias: self.targetMember)
            } else {
                AppState.shared.restrict(accountToken: self.targetAccountToken, alias: self.targetMember)
            }
            let updatedTitle = self.isTargetRestricted ? "Revocate" : "Block"
            self.restrictionButton?.setTitle(updatedTitle, for: .normal)
        }
    }

    private var isTargetRestricted: Bool {
        if let targetAccountToken {
            return AppState.shared.isRestricted(accountToken: targetAccountToken)
        }
        return AppState.shared.isRestricted(targetMember)
    }

    @objc private func report() {
        dismiss(animated: true) { [weak self] in
            guard let self else { return }
            let vc = ReportViewController(targetMember: self.targetMember, targetContent: self.targetContent)
            UIApplication.shared.topNavigationController?.pushViewController(vc, animated: true)
        }
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}

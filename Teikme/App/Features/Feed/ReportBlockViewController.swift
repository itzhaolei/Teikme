import UIKit

final class ReportBlockViewController: UIViewController {
    private let stack = UIStackView()
    private let targetUser: String
    private let targetContent: String?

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

    @objc private func block() {
        AppState.shared.block(user: targetUser)
        dismiss(animated: true)
    }

    @objc private func report() {
        AppState.shared.report(user: targetUser, content: targetContent, reason: "")
        dismiss(animated: true)
    }

    @objc private func close() {
        dismiss(animated: true)
    }
}

private final class BorderedButton: UIButton {
    private let borderLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBorder()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupBorder() {
        borderLayer.strokeColor = UIColor.black.cgColor
        borderLayer.lineWidth = 1
        borderLayer.fillColor = UIColor.clear.cgColor
        layer.addSublayer(borderLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        borderLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: 5, dy: 5), cornerRadius: layer.cornerRadius).cgPath
    }
}

import UIKit

final class CreateEntryViewController: BaseViewController {
    private var uploadTile: UIView?
    private var selectedCategory = "Appearance"
    private var categoryButtons: [UIButton] = []
    private var entryCopyInput: PlaceholderTextView?

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderWidth = 0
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

        let copyTitle = bodyLabel("copywriter", size: 15, color: .white)
        copyTitle.font = Theme.titleFont(15)
        let text = PlaceholderTextView(placeholder: "Enter your preferred luxury car brand and model (e.g., Ferrari, Lamborghini, BMW).")
        text.backgroundColor = UIColor.white.withAlphaComponent(0.23)
        text.font = Theme.bodyFont(12)
        text.layer.cornerRadius = 4
        text.textContainerInset = UIEdgeInsets(top: 12, left: 6, bottom: 12, right: 6)
        entryCopyInput = text
        let typeTitle = bodyLabel("Modification Types", size: 15, color: .white)
        typeTitle.font = Theme.titleFont(15)
        let appearance = typeChip("Appearance", selected: true)
        let performance = typeChip("Performance", selected: false)
        let interior = typeChip("Interior", selected: false)
        categoryButtons = [appearance, performance, interior]
        let typeWrap = WrappingChipView(horizontalSpacing: 15, verticalSpacing: 16, itemHeight: 42)
        categoryButtons.forEach { typeWrap.addChip($0) }
        let publishAction = UIButton(type: .system)
        publishAction.backgroundColor = Theme.orange
        publishAction.layer.cornerRadius = 4
        publishAction.layer.borderWidth = 0
        publishAction.setTitle("POST", for: .normal)
        publishAction.setTitleColor(.black, for: .normal)
        publishAction.titleLabel?.font = Theme.bodyFont(14, weight: .bold)
        publishAction.addTarget(self, action: #selector(done), for: .touchUpInside)
        let publishInnerStroke = UIView()
        publishInnerStroke.isUserInteractionEnabled = false
        publishInnerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        publishInnerStroke.layer.borderWidth = 1.3
        publishAction.addSubview(publishInnerStroke)
        publishInnerStroke.translatesAutoresizingMaskIntoConstraints = false
        [upload, copyTitle, text, typeTitle, typeWrap, publishAction].forEach {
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
            typeWrap.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            typeWrap.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            typeWrap.topAnchor.constraint(equalTo: typeTitle.bottomAnchor, constant: 12),
            publishAction.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            publishAction.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            publishAction.heightAnchor.constraint(equalToConstant: 50),
            publishAction.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            publishInnerStroke.leadingAnchor.constraint(equalTo: publishAction.leadingAnchor, constant: 8),
            publishInnerStroke.trailingAnchor.constraint(equalTo: publishAction.trailingAnchor, constant: -8),
            publishInnerStroke.topAnchor.constraint(equalTo: publishAction.topAnchor, constant: 8),
            publishInnerStroke.bottomAnchor.constraint(equalTo: publishAction.bottomAnchor, constant: -8)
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
        button.titleLabel?.lineBreakMode = .byTruncatingTail
        button.addTarget(self, action: #selector(selectCategory(_:)), for: .touchUpInside)
        return button
    }

    @objc private func selectLocalImage() {
        uploadTile?.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        presentInfo(title: "Image Selected", copy: "A Teikme gallery image is attached to this local post.")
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
        let caption = entryCopyInput?.effectiveText(default: "Shared a new \(selectedCategory.lowercased()) update.") ?? "Shared a new \(selectedCategory.lowercased()) update."
        AppState.shared.localEntries = AppState.shared.localEntries + ["\(selectedCategory): \(caption)"]
        let alert = UIAlertController(title: "Post Saved", message: "Your post was added locally to this device.", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
            UIApplication.shared.topNavigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}

private final class WrappingChipView: UIView {
    private let horizontalSpacing: CGFloat
    private let verticalSpacing: CGFloat
    private let itemHeight: CGFloat
    private var chips: [UIButton] = []

    init(horizontalSpacing: CGFloat, verticalSpacing: CGFloat, itemHeight: CGFloat) {
        self.horizontalSpacing = horizontalSpacing
        self.verticalSpacing = verticalSpacing
        self.itemHeight = itemHeight
        super.init(frame: .zero)
    }

    func addChip(_ chip: UIButton) {
        chips.append(chip)
        addSubview(chip)
        invalidateIntrinsicContentSize()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: measuredHeight(for: bounds.width > 0 ? bounds.width : UIScreen.main.bounds.width - 40))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutChips()
        invalidateIntrinsicContentSize()
    }

    private func layoutChips() {
        let maxWidth = max(0, bounds.width)
        guard maxWidth > 0 else { return }

        var x: CGFloat = 0
        var y: CGFloat = 0
        chips.forEach { chip in
            let idealWidth = idealWidth(for: chip)
            let width = min(ceil(idealWidth), maxWidth)
            if x > 0, x + width > maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            }
            chip.frame = CGRect(x: x, y: y, width: width, height: itemHeight)
            if width >= maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            } else {
                x += width + horizontalSpacing
            }
        }
    }

    private func measuredHeight(for maxWidth: CGFloat) -> CGFloat {
        guard !chips.isEmpty, maxWidth > 0 else { return 0 }
        var x: CGFloat = 0
        var y: CGFloat = 0
        for (index, chip) in chips.enumerated() {
            let idealWidth = idealWidth(for: chip)
            let width = min(ceil(idealWidth), maxWidth)
            if x > 0, x + width > maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            }
            if width >= maxWidth {
                x = 0
                if index < chips.count - 1 {
                    y += itemHeight + verticalSpacing
                }
            } else {
                x += width + horizontalSpacing
            }
        }
        return y + itemHeight
    }

    private func idealWidth(for chip: UIButton) -> CGFloat {
        let titleWidth = chip.titleLabel?.sizeThatFits(
            CGSize(width: CGFloat.greatestFiniteMagnitude, height: itemHeight)
        ).width ?? 0
        return titleWidth + 38
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

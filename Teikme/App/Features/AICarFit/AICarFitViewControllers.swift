import UIKit

final class AIIntroViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()

        let header = UIView()
        header.backgroundColor = .black
        header.clipsToBounds = true
        let bg = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        bg.contentMode = .scaleAspectFill
        bg.alpha = 0.25
        let title = titleLabel("AI CarFit", size: 22)
        let rider = UIImageView(image: UIImage(named: "motor_garage_scene_clean"))
        rider.contentMode = .scaleAspectFit
        [bg, title, rider].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(header)
        header.translatesAutoresizingMaskIntoConstraints = false

        let text = bodyLabel("AI CarFit provides a local\nvisual concept preview for\ncar modification ideas.\nDescribe your preferred\nstyle, wheels, lighting or\nbody kit direction, then\nreview an in-app concept\nusing Teikme visuals before\nyou refine your build plan.", size: 18, color: .white, lines: 0)
        text.textAlignment = .center
        view.addSubview(text)
        text.translatesAutoresizingMaskIntoConstraints = false

        let button = SlantButton(title: "Open Preview")
        button.addTarget(self, action: #selector(openForm), for: .touchUpInside)
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        diamond.clipsToBounds = true
        view.addSubview(button)
        view.addSubview(diamond)
        button.translatesAutoresizingMaskIntoConstraints = false
        diamond.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            header.topAnchor.constraint(equalTo: view.topAnchor),
            header.heightAnchor.constraint(equalToConstant: 232),
            bg.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            bg.topAnchor.constraint(equalTo: header.topAnchor),
            bg.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            title.leadingAnchor.constraint(equalTo: header.leadingAnchor, constant: 42),
            title.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: -56),
            rider.trailingAnchor.constraint(equalTo: header.trailingAnchor, constant: 34),
            rider.bottomAnchor.constraint(equalTo: header.bottomAnchor, constant: 28),
            rider.widthAnchor.constraint(equalToConstant: 210),
            rider.heightAnchor.constraint(equalToConstant: 210),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            text.topAnchor.constraint(equalTo: header.bottomAnchor, constant: 106),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            diamond.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 18),
            diamond.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            diamond.widthAnchor.constraint(equalToConstant: 54),
            diamond.heightAnchor.constraint(equalToConstant: 68)
        ])
    }

    @objc private func openForm() { UIApplication.shared.topNavigationController?.pushViewController(AIFormViewController(), animated: true) }
}

final class AIFormViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }
    private var modelInput: PlaceholderTextView?
    private var styleInput: PlaceholderTextView?
    private var selectedChip: PaddingLabel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "AI CarFit",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let form = UIStackView()
        form.axis = .vertical
        form.spacing = 16
        let model = input("Enter your preferred luxury car brand and model (e.g., Ferrari, Lamborghini, BMW).")
        let style = input("Enter your preferred modifications for Wheels & Rims, including style and color choices. For Lighting, describe your ideal headlight and tail light designs. Create a car that truly represents your vision!")
        modelInput = model
        styleInput = style
        form.addArrangedSubview(section("Car Model", model, height: 111))
        form.addArrangedSubview(chips(title: "Body Kits", values: ["Sporty", "Classic", "Aggressive", "Elegant"]))
        form.addArrangedSubview(section("Customize Your RideCar Model", style, height: 111))
        let ok = OutlineRectangleButton(title: "OK")
        ok.addTarget(self, action: #selector(generate), for: .touchUpInside)
        let cornerPattern = UIImageView(image: UIImage(named: "ai_corner_pattern"))
        cornerPattern.contentMode = .scaleAspectFit
        cornerPattern.clipsToBounds = true
        view.addSubview(cornerPattern)
        view.addSubview(form)
        view.addSubview(ok)
        cornerPattern.translatesAutoresizingMaskIntoConstraints = false
        form.translatesAutoresizingMaskIntoConstraints = false
        ok.translatesAutoresizingMaskIntoConstraints = false
        ok.heightAnchor.constraint(equalToConstant: 50).isActive = true

        NSLayoutConstraint.activate([
            cornerPattern.topAnchor.constraint(equalTo: view.topAnchor),
            cornerPattern.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            cornerPattern.widthAnchor.constraint(equalToConstant: 176),
            cornerPattern.heightAnchor.constraint(equalToConstant: 154),

            form.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            form.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            form.topAnchor.constraint(equalTo: view.topAnchor, constant: 132),

            ok.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            ok.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            ok.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16)
        ])
    }

    private func section(_ title: String, _ input: UIView, height: CGFloat) -> UIView {
        let label = titleLabel(title, size: 15)
        let stack = UIStackView(arrangedSubviews: [label, input])
        stack.axis = .vertical
        stack.spacing = 8
        input.heightAnchor.constraint(equalToConstant: height).isActive = true
        return stack
    }

    private func input(_ placeholder: String) -> PlaceholderTextView {
        let view = PlaceholderTextView(placeholder: placeholder)
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.font = Theme.bodyFont(14)
        view.layer.cornerRadius = 4
        return view
    }

    private func chips(title: String, values: [String]) -> UIView {
        let label = titleLabel(title, size: 15)
        let stack = WrappingChipView()
        values.enumerated().forEach { index, value in
            let chip = makeChip(value)
            if index == 0 {
                chip.backgroundColor = .white
                chip.textColor = .black
                selectedChip = chip
            }
            stack.addChip(chip)
        }

        let wrapper = UIStackView(arrangedSubviews: [label, stack])
        wrapper.axis = .vertical
        wrapper.spacing = 8
        return wrapper
    }

    private func makeChip(_ value: String) -> PaddingLabel {
        let chip = PaddingLabel()
        chip.text = value
        chip.textColor = .white
        chip.backgroundColor = .clear
        chip.font = Theme.bodyFont(13, weight: .semibold)
        chip.layer.cornerRadius = 4
        chip.layer.borderWidth = 1.5
        chip.layer.borderColor = UIColor.white.cgColor
        chip.clipsToBounds = true
        chip.isUserInteractionEnabled = true
        chip.numberOfLines = 0
        chip.lineBreakMode = .byWordWrapping
        chip.textAlignment = .center
        chip.insets = UIEdgeInsets(top: 10, left: 19, bottom: 10, right: 19)

        let tap = UITapGestureRecognizer(target: self, action: #selector(chipTapped(_:)))
        chip.addGestureRecognizer(tap)
        return chip
    }
    
    @objc private func chipTapped(_ gesture: UITapGestureRecognizer) {
        guard let chip = gesture.view as? PaddingLabel else { return }
        
        if let previousChip = selectedChip {
            previousChip.backgroundColor = .clear
            previousChip.textColor = .white
        }
        chip.backgroundColor = .white
        chip.textColor = .black
        selectedChip = chip
    }

    @objc private func generate() {
        let model = modelInput?.effectiveText(default: "custom performance coupe") ?? "custom performance coupe"
        let style = styleInput?.effectiveText(default: "sport wheels, warm lighting and clean body kit") ?? "sport wheels, warm lighting and clean body kit"
        UIApplication.shared.topNavigationController?.pushViewController(AIResultViewController(model: model, style: style), animated: true)
    }
}

private final class WrappingChipView: UIView {
    private let horizontalSpacing: CGFloat = 8
    private let verticalSpacing: CGFloat = 8
    private var chips: [UIView] = []

    func addChip(_ chip: UIView) {
        chips.append(chip)
        addSubview(chip)
        invalidateIntrinsicContentSize()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutChips(for: bounds.width)
    }

    override var intrinsicContentSize: CGSize {
        let fallbackWidth = UIScreen.main.bounds.width - 40
        let width = bounds.width > 0 ? bounds.width : fallbackWidth
        return CGSize(width: UIView.noIntrinsicMetric, height: measuredHeight(for: width))
    }

    override func sizeThatFits(_ size: CGSize) -> CGSize {
        CGSize(width: size.width, height: measuredHeight(for: size.width))
    }

    private func layoutChips(for width: CGFloat) {
        guard width > 0 else { return }
        var origin = CGPoint.zero
        var rowHeight: CGFloat = 0

        chips.forEach { chip in
            let chipSize = chip.intrinsicContentSize
            let chipWidth = min(chipSize.width, width)
            let chipHeight = chipSize.height

            if origin.x > 0, origin.x + chipWidth > width {
                origin.x = 0
                origin.y += rowHeight + verticalSpacing
                rowHeight = 0
            }

            chip.frame = CGRect(x: origin.x, y: origin.y, width: chipWidth, height: chipHeight)
            origin.x += chipWidth + horizontalSpacing
            rowHeight = max(rowHeight, chipHeight)
        }
    }

    private func measuredHeight(for width: CGFloat) -> CGFloat {
        guard width > 0 else { return 0 }
        var x: CGFloat = 0
        var totalHeight: CGFloat = 0
        var rowHeight: CGFloat = 0

        chips.forEach { chip in
            let chipSize = chip.intrinsicContentSize
            let chipWidth = min(chipSize.width, width)
            let chipHeight = chipSize.height

            if x > 0, x + chipWidth > width {
                totalHeight += rowHeight + verticalSpacing
                x = 0
                rowHeight = 0
            }

            x += chipWidth + horizontalSpacing
            rowHeight = max(rowHeight, chipHeight)
        }

        return totalHeight + rowHeight
    }
}

final class AIResultViewController: BaseViewController {
    private let model: String
    private let style: String

    init(model: String = "custom performance coupe", style: String = "sport wheels, warm lighting and clean body kit") {
        self.model = model
        self.style = style
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Concept Preview", size: 24)
        let text = bodyLabel("Local visual concept for \(model): \(style).", size: 17, color: .white, lines: 3)
        text.textAlignment = .center
        let image = UIImageView(image: UIImage(named: "onboarding_hero_clean"))
        image.contentMode = .scaleAspectFill
        image.layer.cornerRadius = 16
        image.clipsToBounds = true
        let done = SlantButton(title: "Done")
        done.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        [title, text, image, done].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 70),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 48),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -48),
            text.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 56),
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            image.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 32),
            image.heightAnchor.constraint(equalToConstant: 330),
            done.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            done.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            done.heightAnchor.constraint(equalToConstant: 50),
            done.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40)
        ])
    }

    @objc private func doneTapped() { navigationController?.popToRootViewController(animated: true) }
}

final class InsufficientBalanceViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear

        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        blur.alpha = 0.76
        view.addSubview(blur)
        blur.translatesAutoresizingMaskIntoConstraints = false
        blur.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(close)))

        let card = UIView()
        card.backgroundColor = Theme.orange
        card.layer.cornerRadius = 5
        card.layer.borderWidth = 2
        card.layer.borderColor = Theme.orangeDark.cgColor
        card.layer.shadowColor = UIColor.black.cgColor
        card.layer.shadowOpacity = 0.18
        card.layer.shadowRadius = 8
        card.layer.shadowOffset = CGSize(width: 0, height: 4)

        let cardInner = UIView()
        cardInner.isUserInteractionEnabled = false
        cardInner.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        cardInner.layer.borderWidth = 1.2
        cardInner.layer.cornerRadius = 3

        let price = InsufficientPriceBadgeView()
        let title = UILabel()
        title.text = "Sorry"
        title.textColor = .black
        title.font = Theme.bodyFont(17, weight: .bold)
        title.textAlignment = .center

        let text = UILabel()
        text.text = "Your current balance is\ninsufficient"
        text.textColor = .black
        text.font = Theme.bodyFont(13)
        text.textAlignment = .center
        text.numberOfLines = 2

        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 5
        button.setTitle("View Credits", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = Theme.bodyFont(15, weight: .bold)
        button.addTarget(self, action: #selector(wallet), for: .touchUpInside)
        [cardInner, title, text, button].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(price)
        view.addSubview(card)
        price.translatesAutoresizingMaskIntoConstraints = false
        card.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            blur.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            blur.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            blur.topAnchor.constraint(equalTo: view.topAnchor),
            blur.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            card.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            card.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            card.widthAnchor.constraint(equalToConstant: 220),
            card.heightAnchor.constraint(equalToConstant: 218),
            price.centerXAnchor.constraint(equalTo: card.centerXAnchor, constant: 1),
            price.bottomAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            price.widthAnchor.constraint(equalToConstant: 136),
            price.heightAnchor.constraint(equalToConstant: 44),
            cardInner.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 5),
            cardInner.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -5),
            cardInner.topAnchor.constraint(equalTo: card.topAnchor, constant: 5),
            cardInner.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -5),
            title.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            title.topAnchor.constraint(equalTo: card.topAnchor, constant: 56),
            text.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 30),
            text.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -30),
            text.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 23),
            button.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            button.widthAnchor.constraint(equalToConstant: 112),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -16)
        ])
        view.bringSubviewToFront(price)
    }

    @objc private func close() {
        dismiss(animated: true)
    }

    @objc private func wallet() {
        dismiss(animated: true) {
            UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true)
        }
    }
}

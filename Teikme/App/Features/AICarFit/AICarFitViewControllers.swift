import UIKit

final class AIIntroViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

    override func viewDidLoad() {
        super.viewDidLoad()
        let navigationBar = addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let header = UIView()
        header.backgroundColor = .clear
        header.clipsToBounds = true
        let bg = UIImageView(image: UIImage(named: "top_background"))
        bg.contentMode = .scaleAspectFill
        [bg].forEach {
            header.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        view.addSubview(header)
        header.translatesAutoresizingMaskIntoConstraints = false

        let pageTitle = titleLabel("AI CarFit", size: 24)
        view.addSubview(pageTitle)
        pageTitle.translatesAutoresizingMaskIntoConstraints = false

        let text = bodyLabel("I’m AI CarFit, here to help you visualize your car modifications. Simply describe your desired changes — from wheels and rims to lighting and body kits — and I’ll generate a realistic image of your customized ride. Let me bring your car vision to life with ease!", size: 18, color: .white, lines: 0)
        text.textAlignment = .center
        view.addSubview(text)
        text.translatesAutoresizingMaskIntoConstraints = false

        let button = OutlineRectangleButton(title: "300")
        button.addTarget(self, action: #selector(openForm), for: .touchUpInside)
        let gem = UIImageView(image: UIImage(named: "ai_intro_button_gem"))
        gem.contentMode = .scaleAspectFit
        gem.clipsToBounds = false
        view.addSubview(button)
        view.addSubview(gem)
        button.translatesAutoresizingMaskIntoConstraints = false
        gem.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            header.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            header.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            header.topAnchor.constraint(equalTo: view.topAnchor),
            header.heightAnchor.constraint(equalTo: header.widthAnchor, multiplier: 598.0 / 854.0),
            bg.leadingAnchor.constraint(equalTo: header.leadingAnchor),
            bg.trailingAnchor.constraint(equalTo: header.trailingAnchor),
            bg.topAnchor.constraint(equalTo: header.topAnchor),
            bg.bottomAnchor.constraint(equalTo: header.bottomAnchor),
            pageTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            pageTitle.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 50),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 80),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -80),
            text.topAnchor.constraint(equalTo: header.bottomAnchor),
            button.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            button.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            button.heightAnchor.constraint(equalToConstant: 50),
            button.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            gem.leadingAnchor.constraint(equalTo: button.leadingAnchor),
            gem.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            gem.widthAnchor.constraint(equalToConstant: 96),
            gem.heightAnchor.constraint(equalToConstant: 96)
        ])
    }

    @objc private func openForm() {
        // UIApplication.shared.topNavigationController?.pushViewController(AIFormViewController(), animated: true)
        let insufficientBalance = InsufficientBalanceViewController()
        insufficientBalance.modalPresentationStyle = .overFullScreen
        present(insufficientBalance, animated: true)
    }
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
    override var showsCustomBackButton: Bool { false }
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
        addTopNavigationBar(
            title: "Result",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let background = UIImageView(image: UIImage(named: "ai_result_center_background"))
        background.contentMode = .scaleAspectFit
        background.clipsToBounds = false
        background.isUserInteractionEnabled = false
        let text = bodyLabel("Here is the generated preview of your luxury car modification", size: 17, color: .white, lines: 3)
        text.textAlignment = .center
        let image = UIImageView(image: UIImage(named: "ai_result_finished_image"))
        image.contentMode = .scaleAspectFit
        image.clipsToBounds = false
        let download = UIButton(type: .custom)
        download.backgroundColor = .white
        download.layer.cornerRadius = 4
        download.setImage(UIImage(named: "ai_result_download_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        download.addTarget(self, action: #selector(downloadTapped), for: .touchUpInside)
        let done = OutlineRectangleButton(title: "Done")
        done.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        view.addSubview(background)
        background.translatesAutoresizingMaskIntoConstraints = false
        [text, image, download, done].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            background.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            background.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            background.widthAnchor.constraint(equalTo: view.widthAnchor),
            background.heightAnchor.constraint(equalTo: background.widthAnchor, multiplier: 500.0 / 375.0),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 48),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -48),
            text.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 96),
            image.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            image.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            image.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 32),
            image.heightAnchor.constraint(equalToConstant: 330),
            download.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            download.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            download.widthAnchor.constraint(equalToConstant: 112),
            download.heightAnchor.constraint(equalToConstant: 50),
            done.leadingAnchor.constraint(equalTo: download.trailingAnchor, constant: 12),
            done.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            done.heightAnchor.constraint(equalToConstant: 50),
            done.bottomAnchor.constraint(equalTo: download.bottomAnchor)
        ])
    }

    @objc private func downloadTapped() {}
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
        text.text = "your current balance is\ninsufficient"
        text.textColor = .black
        text.font = Theme.bodyFont(13)
        text.textAlignment = .center
        text.numberOfLines = 2

        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 5
        button.setTitle("Recharge", for: .normal)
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

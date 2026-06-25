import UIKit

final class WalletViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }
    private let amountLabel = UILabel()
    private var packByAmount: [Int: CreditPack] = [:]

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            title: "My Wallet",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let walletCard = walletHeader()
        let grid = packageGrid()
        view.addSubview(walletCard)
        view.addSubview(grid)
        walletCard.translatesAutoresizingMaskIntoConstraints = false
        grid.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            walletCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            walletCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            walletCard.topAnchor.constraint(equalTo: view.topAnchor, constant: 126),
            walletCard.heightAnchor.constraint(equalToConstant: 100),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            grid.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16)
        ])
    }

    private func walletHeader() -> UIView {
        let card = UIView()
        card.layer.cornerRadius = 4
        card.clipsToBounds = true

        let background = UIImageView(image: UIImage(named: "wallet_page_banner_background"))
        background.contentMode = .scaleAspectFill
        background.clipsToBounds = true

        let descriptionLabel = bodyLabel("Wallet", size: 16)
        descriptionLabel.font = Theme.titleFont(16)

        amountLabel.attributedText = Theme.attributedTitle("\(AppState.shared.walletBalance)", size: 26)

        [background, descriptionLabel, amountLabel].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: card.leadingAnchor),
            background.trailingAnchor.constraint(equalTo: card.trailingAnchor),
            background.topAnchor.constraint(equalTo: card.topAnchor),
            background.bottomAnchor.constraint(equalTo: card.bottomAnchor),

            descriptionLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            descriptionLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),

            amountLabel.leadingAnchor.constraint(equalTo: descriptionLabel.leadingAnchor),
            amountLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8)
        ])
        return card
    }

    private func packageGrid() -> UIStackView {
        let all = UIStackView()
        all.axis = .vertical
        all.spacing = 8
        packByAmount = Dictionary(uniqueKeysWithValues: CreditStore.packs.map { ($0.amount, $0) })
        let rows = [
            [400, 800, 2450],
            [2940, 4900, 8330],
            [9800, 24500, 44100],
            [49000]
        ]
        rows.forEach { items in
            let row = UIStackView()
            row.spacing = 8
            row.distribution = .fillEqually
            items.forEach { amount in
                guard let pack = packByAmount[amount] else { return }
                row.addArrangedSubview(packageButton(pack: pack))
            }
            if items.count < 3 {
                (0..<(3 - items.count)).forEach { _ in row.addArrangedSubview(UIView()) }
            }
            all.addArrangedSubview(row)
            row.heightAnchor.constraint(equalToConstant: 84).isActive = true
        }
        return all
    }

    private func packageButton(pack: CreditPack) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.tag = pack.amount

        let innerBorder = UIView()
        innerBorder.isUserInteractionEnabled = false
        innerBorder.layer.cornerRadius = 4
        innerBorder.layer.borderWidth = 1.5
        innerBorder.layer.borderColor = Theme.orange.cgColor

        let amountLabel = UILabel()
        amountLabel.text = "+\(pack.amount)"
        amountLabel.textColor = UIColor(red: 39.0 / 255.0, green: 39.0 / 255.0, blue: 39.0 / 255.0, alpha: 1)
        amountLabel.font = Theme.titleFont(19)
        amountLabel.textAlignment = .center

        let priceLabel = UILabel()
        priceLabel.text = pack.fallbackPrice
        priceLabel.textColor = UIColor(red: 39.0 / 255.0, green: 39.0 / 255.0, blue: 39.0 / 255.0, alpha: 1)
        priceLabel.font = Theme.adventorFont(12)
        priceLabel.textAlignment = .center

        let textStack = UIStackView(arrangedSubviews: [amountLabel, priceLabel])
        textStack.axis = .vertical
        textStack.alignment = .center
        textStack.spacing = 10
        textStack.isUserInteractionEnabled = false

        [innerBorder, textStack].forEach {
            button.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            innerBorder.leadingAnchor.constraint(equalTo: button.leadingAnchor, constant: 4),
            innerBorder.trailingAnchor.constraint(equalTo: button.trailingAnchor, constant: -4),
            innerBorder.topAnchor.constraint(equalTo: button.topAnchor, constant: 4),
            innerBorder.bottomAnchor.constraint(equalTo: button.bottomAnchor, constant: -4),

            textStack.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            textStack.centerYAnchor.constraint(equalTo: button.centerYAnchor, constant: 1)
        ])

        button.addTarget(self, action: #selector(recharge(_:)), for: .touchUpInside)
        Task { @MainActor in
            priceLabel.text = await CreditStore.shared.localizedPrice(for: pack)
        }
        return button
    }

    @objc private func recharge(_ sender: UIButton) {
        guard let pack = packByAmount[sender.tag] else { return }
        sender.isEnabled = false
        runAfterCenterLoading(duration: 0.5) { [weak self, weak sender] in
            Task { @MainActor in
                let result = await CreditStore.shared.acquire(pack: pack)
                sender?.isEnabled = true
                switch result {
                case .success:
                    self?.amountLabel.attributedText = Theme.attributedTitle("\(AppState.shared.walletBalance)", size: 26)
                    self?.presentInfo(title: "Credits Updated", copy: "Experience credits were added for local app features. No purchase was made.")
                case .failure(let error):
                    self?.presentInfo(title: "", copy: error.message)
                }
            }
        }
    }
}

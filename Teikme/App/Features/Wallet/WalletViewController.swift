import UIKit

final class WalletViewController: BaseViewController {
    override var showsCustomBackButton: Bool { false }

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
        descriptionLabel.font = Theme.bodyFont(16, weight: .bold)

        let amountLabel = titleLabel("\(AppState.shared.walletBalance)", size: 26)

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
        let rows = [
            [(400, "$0.99"), (800, "$1.99"), (2450, "$4.99")],
            [(2940, "$5.99"), (4900, "$9.99"), (8330, "$16.99")],
            [(9800, "$19.99"), (24500, "$49.99"), (44100, "$89.99")],
            [(49000, "$99.99")]
        ]
        rows.forEach { items in
            let row = UIStackView()
            row.spacing = 8
            row.distribution = .fillEqually
            items.forEach { item in row.addArrangedSubview(packageButton(amount: item.0, price: item.1)) }
            if items.count < 3 {
                (0..<(3 - items.count)).forEach { _ in row.addArrangedSubview(UIView()) }
            }
            all.addArrangedSubview(row)
            row.heightAnchor.constraint(equalToConstant: 84).isActive = true
        }
        return all
    }

    private func packageButton(amount: Int, price: String) -> UIButton {
        let button = UIButton(type: .custom)
        button.backgroundColor = .white
        button.layer.cornerRadius = 4
        button.clipsToBounds = true
        button.tag = amount

        let innerBorder = UIView()
        innerBorder.isUserInteractionEnabled = false
        innerBorder.layer.cornerRadius = 4
        innerBorder.layer.borderWidth = 1.5
        innerBorder.layer.borderColor = Theme.orange.cgColor

        let amountLabel = UILabel()
        amountLabel.text = "+\(amount)"
        amountLabel.textColor = UIColor(red: 39.0 / 255.0, green: 39.0 / 255.0, blue: 39.0 / 255.0, alpha: 1)
        amountLabel.font = Theme.titleFont(19)
        amountLabel.textAlignment = .center

        let priceLabel = UILabel()
        priceLabel.text = price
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
        return button
    }

    @objc private func recharge(_ sender: UIButton) {
        AppState.shared.walletBalance += sender.tag
        presentInfo(title: "Credits Updated", message: "Experience credits were added for local app features. No purchase was made.")
    }
}

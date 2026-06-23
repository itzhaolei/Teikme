import UIKit

final class WalletViewController: BaseViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        addLogo()
        let title = titleLabel("Experience Credits", size: 18)
        title.textAlignment = .center
        view.addSubview(title)
        title.translatesAutoresizingMaskIntoConstraints = false

        let walletCard = walletHeader()
        let grid = packageGrid()
        view.addSubview(walletCard)
        view.addSubview(grid)
        walletCard.translatesAutoresizingMaskIntoConstraints = false
        grid.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            title.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            title.topAnchor.constraint(equalTo: view.topAnchor, constant: 68),
            walletCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            walletCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            walletCard.topAnchor.constraint(equalTo: view.topAnchor, constant: 112),
            walletCard.heightAnchor.constraint(equalToConstant: 100),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            grid.topAnchor.constraint(equalTo: walletCard.bottomAnchor, constant: 16)
        ])
    }

    private func walletHeader() -> UIView {
        let card = UIView()
        card.backgroundColor = .black
        card.layer.cornerRadius = 4
        card.clipsToBounds = true
        let label = titleLabel("Credits\n\(AppState.shared.walletBalance)", size: 20, lines: 2)
        let diamond = UIImageView(image: UIImage(named: "rider_portrait"))
        diamond.contentMode = .scaleAspectFit
        [label, diamond].forEach {
            card.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 20),
            label.centerYAnchor.constraint(equalTo: card.centerYAnchor),
            diamond.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: 24),
            diamond.centerYAnchor.constraint(equalTo: card.centerYAnchor, constant: 8),
            diamond.widthAnchor.constraint(equalToConstant: 160),
            diamond.heightAnchor.constraint(equalToConstant: 112)
        ])
        return card
    }

    private func packageGrid() -> UIStackView {
        let all = UIStackView()
        all.axis = .vertical
        all.spacing = 8
        let rows = [
            [(400, "Daily"), (800, "Creator"), (2450, "Garage")],
            [(2940, "Meetup"), (4900, "Tour"), (8330, "Season")],
            [(9800, "Club"), (24500, "Build"), (44100, "Legend")],
            [(49000, "Showcase")]
        ]
        rows.forEach { items in
            let row = UIStackView()
            row.spacing = 8
            row.distribution = .fillEqually
            items.forEach { item in row.addArrangedSubview(packageButton(amount: item.0, label: item.1)) }
            if items.count < 3 {
                (0..<(3 - items.count)).forEach { _ in row.addArrangedSubview(UIView()) }
            }
            all.addArrangedSubview(row)
            row.heightAnchor.constraint(equalToConstant: 84).isActive = true
        }
        return all
    }

    private func packageButton(amount: Int, label: String) -> UIButton {
        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 4
        button.layer.borderWidth = 1.5
        button.layer.borderColor = Theme.orange.cgColor
        button.tag = amount
        button.setAttributedTitle(
            NSAttributedString(
                string: "+\(amount)\n\(label)",
                attributes: [
                    .font: Theme.titleFont(17),
                    .foregroundColor: UIColor.black
                ]
            ),
            for: .normal
        )
        button.titleLabel?.numberOfLines = 2
        button.titleLabel?.textAlignment = .center
        button.addTarget(self, action: #selector(recharge(_:)), for: .touchUpInside)
        return button
    }

    @objc private func recharge(_ sender: UIButton) {
        AppState.shared.walletBalance += sender.tag
        presentInfo(title: "Credits Updated", message: "Experience credits were added for local app features. No purchase was made.")
    }
}

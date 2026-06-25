import UIKit

extension UIViewController {
    func showInsufficientBalancePrompt(requiredAmount: Int = 300, animated: Bool = false) {
        let insufficientBalance = InsufficientBalanceViewController(requiredAmount: requiredAmount)
        insufficientBalance.modalPresentationStyle = .overFullScreen
        present(insufficientBalance, animated: animated)
    }
}

private final class InsufficientBalancePriceBadgeView: UIView {
    init(requiredAmount: Int) {
        super.init(frame: .zero)

        let badge = UIImageView(image: UIImage(named: "insufficient_balance_price_badge"))
        badge.contentMode = .scaleAspectFit
        badge.clipsToBounds = false

        let gem = UIImageView(image: UIImage(named: "insufficient_balance_gem_icon"))
        gem.contentMode = .scaleAspectFit
        gem.clipsToBounds = false

        let label = UILabel()
        label.text = "*\(requiredAmount)"
        label.textColor = .white
        label.font = UIFont(name: "PangMenZhengDao", size: 18)

        [badge, gem, label].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            badge.leadingAnchor.constraint(equalTo: leadingAnchor),
            badge.trailingAnchor.constraint(equalTo: trailingAnchor),
            badge.topAnchor.constraint(equalTo: topAnchor),
            badge.bottomAnchor.constraint(equalTo: bottomAnchor),
            gem.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 15),
            gem.centerYAnchor.constraint(equalTo: centerYAnchor),
            gem.widthAnchor.constraint(equalToConstant: 49),
            gem.heightAnchor.constraint(equalToConstant: 49),
            label.leadingAnchor.constraint(equalTo: gem.trailingAnchor, constant: -2),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class InsufficientBalanceViewController: UIViewController {
    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
    private let requiredAmount: Int

    init(requiredAmount: Int = 300) {
        self.requiredAmount = requiredAmount
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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

        let price = InsufficientBalancePriceBadgeView(requiredAmount: requiredAmount)
        let title = UILabel()
        title.text = "Sorry"
        title.textColor = .black
        title.font = UIFont(name: "PangMenZhengDao", size: 17)
        title.textAlignment = .center

        let text = UILabel()
        text.text = "your current balance is\ninsufficient"
        text.textColor = UIColor(red: 32.0/255.0, green: 32.0/255.0, blue: 32.0/255.0, alpha: 1.0)
        text.font = UIFont(name: "texgyreadventor-regular", size: 13)
        text.textAlignment = .center
        text.numberOfLines = 2

        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 5
        button.setTitle("Recharge", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont(name: "PangMenZhengDao", size: 15)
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
            price.bottomAnchor.constraint(equalTo: card.topAnchor, constant: 25),
            price.widthAnchor.constraint(equalToConstant: 137),
            price.heightAnchor.constraint(equalToConstant: 49),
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
        dismiss(animated: false)
    }

    @objc private func wallet() {
        dismiss(animated: false) {
            UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true)
        }
    }
}

import UIKit

extension UIViewController {
    func showInsufficientBalancePrompt(animated: Bool = false) {
        let insufficientBalance = InsufficientBalanceViewController()
        insufficientBalance.modalPresentationStyle = .overFullScreen
        present(insufficientBalance, animated: animated)
    }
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
        dismiss(animated: false)
    }

    @objc private func wallet() {
        dismiss(animated: true) {
            UIApplication.shared.topNavigationController?.pushViewController(WalletViewController(), animated: true)
        }
    }
}

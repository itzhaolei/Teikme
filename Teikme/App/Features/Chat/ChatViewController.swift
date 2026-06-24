import UIKit

final class ChatViewController: BaseViewController {
    private var messages = [
        ChatMessage(text: "Ugh, my legs are so sore from practice yesterday!", isMine: true),
        ChatMessage(text: "Same! Those jumps were no joke.", isMine: false)
    ]
    private let stack = UIStackView()
    private let input = UITextField()

    override func viewDidLoad() {
        super.viewDidLoad()
        let navigationBar = addTopNavigationBar(
            title: "Pyrlen",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            rightImage: UIImage(named: "voice_room_more_icon")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) },
            onRightTap: { [weak self] in self?.openReport() }
        )

        let video = UIButton(type: .custom)
        video.setImage(UIImage(named: "chat_video_icon")?.withRenderingMode(.alwaysOriginal), for: .normal)
        video.imageView?.contentMode = .scaleAspectFit
        video.addTarget(self, action: #selector(openVideo), for: .touchUpInside)
        navigationBar.addSubview(video)
        video.translatesAutoresizingMaskIntoConstraints = false

        let scroll = UIScrollView()
        stack.axis = .vertical
        stack.spacing = 14
        scroll.addSubview(stack)
        view.addSubview(scroll)
        let bar = inputBar()
        view.addSubview(bar)
        [scroll, stack, bar].forEach { $0.translatesAutoresizingMaskIntoConstraints = false }
        NSLayoutConstraint.activate([
            video.trailingAnchor.constraint(equalTo: navigationBar.trailingAnchor, constant: -58),
            video.centerYAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: -22),
            video.widthAnchor.constraint(equalToConstant: 34),
            video.heightAnchor.constraint(equalToConstant: 34),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            scroll.topAnchor.constraint(equalTo: navigationBar.bottomAnchor, constant: 34),
            scroll.bottomAnchor.constraint(equalTo: bar.topAnchor, constant: -12),
            stack.leadingAnchor.constraint(equalTo: scroll.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.bottomAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.widthAnchor),
            bar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            bar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            bar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -18),
            bar.heightAnchor.constraint(equalToConstant: 46)
        ])
        reload()
    }

    private func inputBar() -> UIView {
        let row = UIStackView()
        row.spacing = 8
        input.placeholder = "Type a message"
        input.textColor = .white
        input.backgroundColor = .black
        input.layer.cornerRadius = 4
        input.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 1))
        input.leftViewMode = .always
        let sendButton = SlantButton(title: "➤")
        sendButton.addTarget(self, action: #selector(sendMessage), for: .touchUpInside)
        row.addArrangedSubview(input)
        row.addArrangedSubview(sendButton)
        sendButton.widthAnchor.constraint(equalToConstant: 58).isActive = true
        return row
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        messages.forEach { item in
            let bubble = PaddingLabel()
            bubble.text = item.text
            bubble.textColor = item.isMine ? .black : .white
            bubble.backgroundColor = item.isMine ? .white : .black
            bubble.font = Theme.bodyFont(14)
            bubble.numberOfLines = 0
            bubble.layer.cornerRadius = 5
            bubble.clipsToBounds = true
            let wrapper = UIStackView(arrangedSubviews: [bubble])
            wrapper.alignment = item.isMine ? .trailing : .leading
            stack.addArrangedSubview(wrapper)
        }
    }

    @objc private func sendMessage() {
        messages.append(ChatMessage(text: input.text?.isEmpty == false ? input.text! : "Looks clean!", isMine: true))
        input.text = nil
        reload()
    }

    @objc private func openVideo() {
        UIApplication.shared.topNavigationController?.pushViewController(VideoCallViewController(), animated: true)
    }

    @objc private func openReport() {
        let sheet = ReportBlockViewController(targetUser: "Pyrlen", targetContent: "Chat conversation")
        sheet.modalPresentationStyle = .overFullScreen
        sheet.modalTransitionStyle = .crossDissolve
        present(sheet, animated: true)
    }
}

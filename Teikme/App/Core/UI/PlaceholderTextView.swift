import UIKit

final class PlaceholderTextView: UITextView, UITextViewDelegate {
    private let placeholderText: String
    private let placeholderColor = UIColor.white.withAlphaComponent(0.42)
    private let activeColor = UIColor.white
    private let placeholderLabel = UILabel()
    private(set) var isShowingPlaceholder = true

    init(placeholder: String) {
        placeholderText = placeholder
        super.init(frame: .zero, textContainer: nil)
        delegate = self
        text = ""
        textColor = activeColor

        placeholderLabel.text = placeholder
        placeholderLabel.textColor = placeholderColor
        placeholderLabel.font = font
        placeholderLabel.numberOfLines = 0
        placeholderLabel.isUserInteractionEnabled = false
        addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: textContainerInset.left + textContainer.lineFragmentPadding),
            placeholderLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -(textContainerInset.right + textContainer.lineFragmentPadding)),
            placeholderLabel.topAnchor.constraint(equalTo: topAnchor, constant: textContainerInset.top)
        ])
        updatePlaceholderVisibility()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func effectiveText(default fallback: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    override var font: UIFont? {
        didSet {
            placeholderLabel.font = font
        }
    }

    override var textContainerInset: UIEdgeInsets {
        didSet {
            updatePlaceholderInset()
        }
    }

    func textViewDidChange(_ textView: UITextView) {
        updatePlaceholderVisibility()
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        updatePlaceholderVisibility()
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        updatePlaceholderVisibility()
    }

    private func updatePlaceholderVisibility() {
        isShowingPlaceholder = text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        placeholderLabel.isHidden = !isShowingPlaceholder
        textColor = activeColor
    }

    private func updatePlaceholderInset() {
        placeholderLabel.removeFromSuperview()
        addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: textContainerInset.left + textContainer.lineFragmentPadding),
            placeholderLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -(textContainerInset.right + textContainer.lineFragmentPadding)),
            placeholderLabel.topAnchor.constraint(equalTo: topAnchor, constant: textContainerInset.top)
        ])
    }
}

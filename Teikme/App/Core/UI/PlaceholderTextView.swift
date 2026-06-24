import UIKit

final class PlaceholderTextView: UITextView, UITextViewDelegate {
    private let placeholderText: String
    private let placeholderColor = UIColor.white.withAlphaComponent(0.42)
    private let activeColor = UIColor.white
    private let placeholderLabel = UILabel()
    private var placeholderLeadingConstraint: NSLayoutConstraint?
    private var placeholderTrailingConstraint: NSLayoutConstraint?
    private var placeholderTopConstraint: NSLayoutConstraint?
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
        placeholderLabel.lineBreakMode = .byWordWrapping
        placeholderLabel.isUserInteractionEnabled = false
        addSubview(placeholderLabel)
        placeholderLabel.translatesAutoresizingMaskIntoConstraints = false
        placeholderLeadingConstraint = placeholderLabel.leadingAnchor.constraint(equalTo: leadingAnchor)
        placeholderTrailingConstraint = placeholderLabel.trailingAnchor.constraint(equalTo: trailingAnchor)
        placeholderTopConstraint = placeholderLabel.topAnchor.constraint(equalTo: topAnchor)
        [placeholderLeadingConstraint, placeholderTrailingConstraint, placeholderTopConstraint].forEach { $0?.isActive = true }
        updatePlaceholderInset()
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

    override func layoutSubviews() {
        super.layoutSubviews()
        let availableWidth = bounds.width
            - textContainerInset.left
            - textContainerInset.right
            - textContainer.lineFragmentPadding * 2
        placeholderLabel.preferredMaxLayoutWidth = max(0, availableWidth)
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
        placeholderLeadingConstraint?.constant = textContainerInset.left + textContainer.lineFragmentPadding
        placeholderTrailingConstraint?.constant = -(textContainerInset.right + textContainer.lineFragmentPadding)
        placeholderTopConstraint?.constant = textContainerInset.top
        setNeedsLayout()
    }
}

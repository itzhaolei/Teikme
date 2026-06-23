import UIKit

final class PlaceholderTextView: UITextView, UITextViewDelegate {
    private let placeholderText: String
    private let placeholderColor = UIColor.white.withAlphaComponent(0.42)
    private let activeColor = UIColor.white
    private(set) var isShowingPlaceholder = true

    init(placeholder: String) {
        placeholderText = placeholder
        super.init(frame: .zero, textContainer: nil)
        delegate = self
        text = placeholder
        textColor = placeholderColor
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func effectiveText(default fallback: String) -> String {
        let trimmed = isShowingPlaceholder ? "" : text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? fallback : trimmed
    }

    func textViewDidBeginEditing(_ textView: UITextView) {
        guard isShowingPlaceholder else { return }
        text = ""
        textColor = activeColor
        isShowingPlaceholder = false
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        guard text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        text = placeholderText
        textColor = placeholderColor
        isShowingPlaceholder = true
    }
}

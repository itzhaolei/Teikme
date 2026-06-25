import UIKit
import CoreText

enum Theme {
    static let orange = UIColor(red: 0.96, green: 0.34, blue: 0.24, alpha: 1)
    static let orangeDark = UIColor(red: 0.66, green: 0.13, blue: 0.07, alpha: 1)
    static let greenTop = UIColor(red: 0.42, green: 0.48, blue: 0.44, alpha: 1)
    static let sandMid = UIColor(red: 0.63, green: 0.56, blue: 0.47, alpha: 1)
    static let sandBottom = UIColor(red: 0.81, green: 0.58, blue: 0.43, alpha: 1)
    static let ink = UIColor.black
    static let white70 = UIColor.white.withAlphaComponent(0.7)

    static func registerFonts() {
        // Fonts are declared in UIAppFonts, so iOS registers them during launch.
        // Keeping this method as a stable app-start hook avoids duplicate CoreText registration logs.
    }

    static func titleFont(_ size: CGFloat) -> UIFont {
        UIFont(name: "PangMenZhengDao", size: size)
            ?? UIFont(name: "PangMenZhengDaoBiaoTiTi", size: size)
            ?? UIFont(name: "SourceHanSansCN-Normal", size: size)
            ?? .systemFont(ofSize: size, weight: .heavy)
    }

    static func bodyFont(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        UIFont(name: "Inter", size: size)
            ?? UIFont(name: "Inter-Regular", size: size)
            ?? UIFont(name: "SourceHanSansCN-Normal", size: size)
            ?? .systemFont(ofSize: size, weight: weight)
    }

    static func adventorFont(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        let preferredName: String
        switch weight {
        case .bold, .heavy, .black, .semibold:
            preferredName = "TeXGyreAdventor-Bold"
        default:
            preferredName = "TeXGyreAdventor-Regular"
        }
        return UIFont(name: preferredName, size: size)
            ?? UIFont(name: "TeXGyreAdventor-Regular", size: size)
            ?? bodyFont(size, weight: weight)
    }

    static func attributedTitle(_ text: String, size: CGFloat, kern: CGFloat = -0.4) -> NSAttributedString {
        NSAttributedString(
            string: text,
            attributes: [
                .font: titleFont(size),
                .foregroundColor: UIColor.white,
                .kern: kern
            ]
        )
    }
}

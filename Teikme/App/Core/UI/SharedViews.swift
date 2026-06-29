import AVFoundation
import UIKit

private let riderMediaFolderName = "rider_media"

func appVisualImage(reference: String?, fallback: String) -> UIImage? {
    guard let reference, !reference.isEmpty else {
        return UIImage(named: fallback)
    }

    if reference.hasPrefix("\(riderMediaFolderName)/"),
       let supportURL = try? FileManager.default.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
       ) {
        let fileURL = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(reference)
        if let image = UIImage(contentsOfFile: fileURL.path) {
            return image
        }
    }

    if let image = UIImage(named: reference) {
        return image
    }

    let referencePath = reference as NSString
    let resourceName = (referencePath.deletingPathExtension as NSString).lastPathComponent
    let resourceExtension = referencePath.pathExtension
    let resourceDirectory = referencePath.deletingLastPathComponent
    if !resourceDirectory.isEmpty,
       !resourceExtension.isEmpty,
       let resourceURL = Bundle.main.url(
        forResource: resourceName,
        withExtension: resourceExtension,
        subdirectory: resourceDirectory
       ),
       let image = UIImage(contentsOfFile: resourceURL.path) {
        return image
    }
    if let image = UIImage(named: resourceName) {
        return image
    }
    if !resourceExtension.isEmpty,
       let resourceURL = Bundle.main.url(forResource: resourceName, withExtension: resourceExtension),
       let image = UIImage(contentsOfFile: resourceURL.path) {
        return image
    }

    return UIImage(named: fallback)
}

func storeAppVisual(_ image: UIImage, prefix: String) -> String? {
    let maximumSide: CGFloat = 1_400
    let sourceSize = image.size
    let scale = min(1, maximumSide / max(sourceSize.width, sourceSize.height))
    let outputImage: UIImage

    if scale < 1 {
        let targetSize = CGSize(width: sourceSize.width * scale, height: sourceSize.height * scale)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        outputImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    } else {
        outputImage = image
    }

    guard let data = outputImage.jpegData(compressionQuality: 0.86),
          let supportURL = try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
          ) else {
        return nil
    }

    do {
        let folderURL = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(riderMediaFolderName, isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        let fileName = "\(prefix)_\(UUID().uuidString).jpg"
        try data.write(to: folderURL.appendingPathComponent(fileName), options: .atomic)
        return "\(riderMediaFolderName)/\(fileName)"
    } catch {
        return nil
    }
}

func appMediaFileURL(reference: String?) -> URL? {
    guard let reference, !reference.isEmpty else {
        return nil
    }

    if reference.hasPrefix("\(riderMediaFolderName)/"),
       let supportURL = try? FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
       ) {
        return supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(reference)
    }

    let referencePath = reference as NSString
    let resourceName = (referencePath.deletingPathExtension as NSString).lastPathComponent
    let resourceExtension = referencePath.pathExtension
    let resourceDirectory = referencePath.deletingLastPathComponent
    if !resourceDirectory.isEmpty,
       !resourceExtension.isEmpty,
       let url = Bundle.main.url(
        forResource: resourceName,
        withExtension: resourceExtension,
        subdirectory: resourceDirectory
       ) {
        return url
    }
    if !resourceExtension.isEmpty,
       let url = Bundle.main.url(forResource: resourceName, withExtension: resourceExtension) {
        return url
    }
    return nil
}

func storeAppMovie(from sourceURL: URL, prefix: String) -> String? {
    guard let supportURL = try? FileManager.default.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
    ) else {
        return nil
    }

    do {
        let folderURL = supportURL
            .appendingPathComponent("Teikme", isDirectory: true)
            .appendingPathComponent(riderMediaFolderName, isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)
        let fileName = "\(prefix)_\(UUID().uuidString).mov"
        let destinationURL = folderURL.appendingPathComponent(fileName)
        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }
        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
        return "\(riderMediaFolderName)/\(fileName)"
    } catch {
        return nil
    }
}

func appMovieThumbnail(reference: String?, fallback: String) -> UIImage? {
    guard let url = appMediaFileURL(reference: reference) else {
        return UIImage(named: fallback)
    }
    let asset = AVAsset(url: url)
    let generator = AVAssetImageGenerator(asset: asset)
    generator.appliesPreferredTrackTransform = true
    if let cgImage = try? generator.copyCGImage(at: CMTime(seconds: 0.2, preferredTimescale: 600), actualTime: nil) {
        return UIImage(cgImage: cgImage)
    }
    return UIImage(named: fallback)
}

final class GradientBackgroundView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [Theme.greenTop.cgColor, Theme.sandMid.cgColor, Theme.sandBottom.cgColor]
        gradient.locations = [0, 0.56, 1]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class ProfileHeaderGradientView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear

        let edgeColor = UIColor(red: 127.0 / 255.0, green: 123.0 / 255.0, blue: 106.0 / 255.0, alpha: 1)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [
            edgeColor.cgColor,
            edgeColor.withAlphaComponent(0).cgColor,
            edgeColor.cgColor
        ]
        gradient.locations = [0, 0.5, 1]
        gradient.startPoint = CGPoint(x: 0.5, y: 0)
        gradient.endPoint = CGPoint(x: 0.5, y: 1)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class TopNavigationBar: UIView {
    private let onLeftTap: (() -> Void)?
    private let onRightTap: (() -> Void)?

    init(
        title: String? = nil,
        leftImage: UIImage? = nil,
        rightImage: UIImage? = nil,
        onLeftTap: (() -> Void)? = nil,
        onRightTap: (() -> Void)? = nil
    ) {
        self.onLeftTap = onLeftTap
        self.onRightTap = onRightTap
        super.init(frame: .zero)
        backgroundColor = .clear

        let titleLabel = UILabel()
        titleLabel.attributedText = title.map { Theme.attributedTitle($0, size: 20) }
        titleLabel.textAlignment = .center
        titleLabel.isHidden = title == nil

        let leftButton = makeButton(image: leftImage, action: #selector(leftTapped))
        let rightButton = makeButton(image: rightImage, action: #selector(rightTapped))
        leftButton.isHidden = leftImage == nil
        rightButton.isHidden = rightImage == nil

        [titleLabel, leftButton, rightButton].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            titleLabel.centerYAnchor.constraint(equalTo: bottomAnchor, constant: -22),
            leftButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            leftButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            leftButton.widthAnchor.constraint(equalToConstant: 34),
            leftButton.heightAnchor.constraint(equalToConstant: 34),
            rightButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            rightButton.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            rightButton.widthAnchor.constraint(equalToConstant: 34),
            rightButton.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func makeButton(image: UIImage?, action: Selector) -> UIButton {
        let button = UIButton(type: .custom)
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = false
        button.addSubview(imageView)
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: button.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: button.centerYAnchor),
            imageView.widthAnchor.constraint(lessThanOrEqualTo: button.widthAnchor),
            imageView.heightAnchor.constraint(lessThanOrEqualTo: button.heightAnchor),
            imageView.widthAnchor.constraint(equalTo: imageView.heightAnchor)
        ])
        button.addTarget(self, action: action, for: .touchUpInside)
        return button
    }

    @objc private func leftTapped() { onLeftTap?() }
    @objc private func rightTapped() { onRightTap?() }
}

final class FeedEntryCardView: UIControl {
    private let imageView = UIImageView()
    private let videoBadge = UIImageView(image: UIImage(systemName: "play.circle.fill"))
    private let captionLabel = UILabel()
    private let avatarView = UIImageView()
    private let authorLabel = UILabel()
    private let acclaimIcon = UIImageView(image: UIImage(systemName: "hand.thumbsup.fill"))
    private let acclaimCountLabel = UILabel()
    private let onTap: (() -> Void)?

    init(
        imageName: String,
        author: String,
        caption: String,
        acclaimCount: Int,
        avatarImageName: String? = nil,
        isVideo: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.onTap = onTap
        super.init(frame: .zero)
        backgroundColor = .black
        clipsToBounds = true
        addTarget(self, action: #selector(cardTapped), for: .touchUpInside)

        imageView.image = appVisualImage(reference: imageName, fallback: "trends_cell_main_image")
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true

        videoBadge.tintColor = .white
        videoBadge.contentMode = .scaleAspectFit
        videoBadge.isHidden = !isVideo

        captionLabel.text = caption
        captionLabel.textColor = .white
        captionLabel.font = Theme.bodyFont(15)
        captionLabel.numberOfLines = 2

        avatarView.image = appVisualImage(reference: avatarImageName, fallback: "nolly_avatar")
        avatarView.contentMode = .scaleAspectFill
        avatarView.layer.cornerRadius = 12
        avatarView.clipsToBounds = true

        authorLabel.text = author
        authorLabel.textColor = .white
        authorLabel.font = Theme.bodyFont(15)

        acclaimIcon.tintColor = Theme.orange
        acclaimIcon.contentMode = .scaleAspectFit

        acclaimCountLabel.text = "\(acclaimCount)"
        acclaimCountLabel.textColor = .white
        acclaimCountLabel.font = Theme.bodyFont(15)
        acclaimCountLabel.textAlignment = .right

        [imageView, videoBadge, captionLabel, avatarView, authorLabel, acclaimIcon, acclaimCountLabel].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            imageView.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            imageView.heightAnchor.constraint(equalToConstant: 205),
            videoBadge.trailingAnchor.constraint(equalTo: imageView.trailingAnchor, constant: -12),
            videoBadge.bottomAnchor.constraint(equalTo: imageView.bottomAnchor, constant: -12),
            videoBadge.widthAnchor.constraint(equalToConstant: 34),
            videoBadge.heightAnchor.constraint(equalToConstant: 34),

            captionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            captionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            captionLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 12),

            avatarView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            avatarView.centerYAnchor.constraint(equalTo: authorLabel.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 24),
            avatarView.heightAnchor.constraint(equalToConstant: 24),

            authorLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 8),
            authorLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -22),

            acclaimIcon.leadingAnchor.constraint(greaterThanOrEqualTo: authorLabel.trailingAnchor, constant: 16),
            acclaimIcon.centerYAnchor.constraint(equalTo: authorLabel.centerYAnchor),
            acclaimIcon.widthAnchor.constraint(equalToConstant: 22),
            acclaimIcon.heightAnchor.constraint(equalToConstant: 22),

            acclaimCountLabel.leadingAnchor.constraint(equalTo: acclaimIcon.trailingAnchor, constant: 6),
            acclaimCountLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            acclaimCountLabel.centerYAnchor.constraint(equalTo: acclaimIcon.centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func cardTapped() {
        onTap?()
    }
}

final class WalletBalanceBannerView: UIView {
    init(description: String, amount: Int) {
        super.init(frame: .zero)
        layer.cornerRadius = 4
        clipsToBounds = true

        let background = UIImageView(image: UIImage(named: "wallet_banner_background"))
        background.contentMode = .scaleAspectFill
        background.clipsToBounds = true

        let descriptionLabel = UILabel()
        descriptionLabel.text = description
        descriptionLabel.textColor = .white
        descriptionLabel.font = Theme.bodyFont(16, weight: .bold)

        let amountLabel = UILabel()
        amountLabel.text = "\(amount)"
        amountLabel.textColor = .white
        amountLabel.font = Theme.titleFont(26)

        [background, descriptionLabel, amountLabel].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            background.leadingAnchor.constraint(equalTo: leadingAnchor),
            background.trailingAnchor.constraint(equalTo: trailingAnchor),
            background.topAnchor.constraint(equalTo: topAnchor),
            background.bottomAnchor.constraint(equalTo: bottomAnchor),

            descriptionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 20),
            descriptionLabel.topAnchor.constraint(equalTo: topAnchor, constant: 20),

            amountLabel.leadingAnchor.constraint(equalTo: descriptionLabel.leadingAnchor),
            amountLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class SlantButton: UIButton {
    var slant: CGFloat = 18
    var showsInnerLine = false { didSet { setNeedsLayout() } }
    private let shadowLayer = CAShapeLayer()
    private let shapeLayer = CAShapeLayer()
    private let innerLineLayer = CAShapeLayer()

    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        setTitleColor(.black, for: .normal)
        titleLabel?.font = Theme.bodyFont(14, weight: .bold)
        titleLabel?.adjustsFontSizeToFitWidth = true
        titleLabel?.minimumScaleFactor = 0.75
        backgroundColor = .clear
        shadowLayer.fillColor = UIColor.black.withAlphaComponent(0.45).cgColor
        shapeLayer.fillColor = Theme.orange.cgColor
        shapeLayer.strokeColor = Theme.orangeDark.cgColor
        shapeLayer.lineWidth = 2
        innerLineLayer.fillColor = UIColor.clear.cgColor
        innerLineLayer.strokeColor = Theme.orangeDark.withAlphaComponent(0.9).cgColor
        innerLineLayer.lineWidth = 1
        layer.insertSublayer(shadowLayer, at: 0)
        layer.insertSublayer(shapeLayer, above: shadowLayer)
        layer.insertSublayer(innerLineLayer, above: shapeLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let effectiveSlant = min(slant, bounds.width / 2)
        let path = UIBezierPath()
        path.move(to: CGPoint(x: effectiveSlant, y: 0))
        path.addLine(to: CGPoint(x: bounds.width, y: 0))
        path.addLine(to: CGPoint(x: bounds.width - effectiveSlant, y: bounds.height))
        path.addLine(to: CGPoint(x: 0, y: bounds.height))
        path.close()
        let shadowPath = path.copy() as! UIBezierPath
        shadowPath.apply(CGAffineTransform(translationX: 0, y: 4))
        shadowLayer.frame = bounds
        shadowLayer.path = shadowPath.cgPath
        shapeLayer.frame = bounds
        shapeLayer.path = path.cgPath

        let innerInset: CGFloat = 5
        let innerSlant = max(0, effectiveSlant - innerInset)
        let innerPath = UIBezierPath()
        innerPath.move(to: CGPoint(x: innerSlant + innerInset, y: innerInset))
        innerPath.addLine(to: CGPoint(x: bounds.width - innerInset, y: innerInset))
        innerPath.addLine(to: CGPoint(x: bounds.width - innerSlant - innerInset, y: bounds.height - innerInset))
        innerPath.addLine(to: CGPoint(x: innerInset, y: bounds.height - innerInset))
        innerPath.close()
        innerLineLayer.frame = bounds
        innerLineLayer.path = showsInnerLine ? innerPath.cgPath : nil
    }
}

final class OutlineRectangleButton: UIButton {
    private let innerLineLayer = CAShapeLayer()

    init(title: String) {
        super.init(frame: .zero)
        setTitle(title, for: .normal)
        setTitleColor(.black, for: .normal)
        titleLabel?.font = Theme.titleFont(16)
        backgroundColor = Theme.orange
        layer.borderColor = Theme.orangeDark.cgColor
        layer.borderWidth = 2
        layer.cornerRadius = 3
        layer.addSublayer(innerLineLayer)
        innerLineLayer.fillColor = UIColor.clear.cgColor
        innerLineLayer.strokeColor = UIColor.black.cgColor
        innerLineLayer.lineWidth = 1
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let inset: CGFloat = 7
        innerLineLayer.frame = bounds
        innerLineLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: inset, dy: inset), cornerRadius: max(3 - inset, 0)).cgPath
    }
}

final class LogoFlagView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func draw(_ rect: CGRect) {
        UIColor.black.setFill()
        let black = UIBezierPath()
        black.move(to: CGPoint(x: rect.width * 0.23, y: 0))
        black.addLine(to: CGPoint(x: rect.width, y: 0))
        black.addLine(to: CGPoint(x: rect.width * 0.74, y: rect.height))
        black.addLine(to: CGPoint(x: 0, y: rect.height))
        black.close()
        black.fill()

        Theme.orange.setFill()
        let orange = UIBezierPath()
        orange.move(to: CGPoint(x: rect.width * 0.22, y: rect.height * 0.5))
        orange.addLine(to: CGPoint(x: rect.width * 0.82, y: rect.height * 0.27))
        orange.addLine(to: CGPoint(x: rect.width * 0.63, y: rect.height * 0.72))
        orange.close()
        orange.fill()
    }
}

final class CheckeredArrowView: UIView {
    override func draw(_ rect: CGRect) {
        let square: CGFloat = 8
        for row in 0..<3 {
            for col in 0..<4 where (row + col).isMultiple(of: 2) {
                UIColor.black.setFill()
                UIBezierPath(rect: CGRect(x: CGFloat(col) * square, y: CGFloat(row) * square, width: square, height: square)).fill()
            }
        }
        Theme.orange.setFill()
        let triangle = UIBezierPath()
        triangle.move(to: CGPoint(x: 39, y: 2))
        triangle.addLine(to: CGPoint(x: rect.width, y: 13))
        triangle.addLine(to: CGPoint(x: 39, y: 27))
        triangle.close()
        triangle.fill()
    }
}

final class CardBottomMarkView: UIView {
    override func draw(_ rect: CGRect) {
        UIColor.black.withAlphaComponent(0.55).setStroke()
        let line = UIBezierPath()
        line.lineWidth = 1.4
        line.move(to: CGPoint(x: 0, y: rect.midY))
        line.addLine(to: CGPoint(x: rect.width - 14, y: rect.midY))
        line.stroke()

        let square: CGFloat = 3
        for row in 0..<2 {
            for col in 0..<4 where (row + col).isMultiple(of: 2) {
                UIColor.black.setFill()
                UIBezierPath(rect: CGRect(
                    x: rect.width - 14 + CGFloat(col) * square,
                    y: rect.midY - 4 + CGFloat(row) * square,
                    width: square,
                    height: square
                )).fill()
            }
        }
    }
}

final class DottedBurstView: UIView {
    override func draw(_ rect: CGRect) {
        for row in 0..<22 {
            for col in 0..<22 where (row + col).isMultiple(of: 2) {
                let x = CGFloat(col) * rect.width / 22
                let y = CGFloat(row) * rect.height / 22
                let distance = hypot(x - rect.midX, y - rect.midY)
                let alpha = max(0.08, 0.95 - distance / max(rect.width, rect.height))
                Theme.orange.withAlphaComponent(alpha).setFill()
                UIBezierPath(rect: CGRect(x: x, y: y, width: 2.6, height: 2.6)).fill()
            }
        }
    }
}

final class FacetedCrystalView: UIView {
    override func draw(_ rect: CGRect) {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: rect.midX, y: 0))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.height * 0.38))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.addLine(to: CGPoint(x: 0, y: rect.height * 0.38))
        path.close()
        UIColor.white.setFill()
        path.fill()

        let facets: [(UIColor, [CGPoint])] = [
            (UIColor(red: 1, green: 0.95, blue: 0.35, alpha: 1), [CGPoint(x: rect.midX, y: 0), CGPoint(x: rect.maxX, y: rect.height * 0.38), CGPoint(x: rect.midX, y: rect.height * 0.35)]),
            (Theme.orange, [CGPoint(x: rect.midX, y: 0), CGPoint(x: rect.midX, y: rect.height * 0.35), CGPoint(x: 0, y: rect.height * 0.38)]),
            (UIColor(red: 1, green: 0.18, blue: 0.08, alpha: 1), [CGPoint(x: 0, y: rect.height * 0.38), CGPoint(x: rect.midX, y: rect.height * 0.35), CGPoint(x: rect.midX, y: rect.maxY)]),
            (UIColor(red: 1, green: 0.72, blue: 0.12, alpha: 1), [CGPoint(x: rect.midX, y: rect.height * 0.35), CGPoint(x: rect.maxX, y: rect.height * 0.38), CGPoint(x: rect.midX, y: rect.maxY)])
        ]
        facets.forEach { color, points in
            let facet = UIBezierPath()
            facet.move(to: points[0])
            points.dropFirst().forEach { facet.addLine(to: $0) }
            facet.close()
            color.setFill()
            facet.fill()
        }
        UIColor.white.withAlphaComponent(0.85).setStroke()
        path.lineWidth = 1
        path.stroke()
    }
}

final class PlusMarkView: UIView {
    var strokeColor: UIColor = .black { didSet { setNeedsDisplay() } }
    var lineWidth: CGFloat = 3.2 { didSet { setNeedsDisplay() } }

    override func draw(_ rect: CGRect) {
        strokeColor.setStroke()
        let path = UIBezierPath()
        path.lineWidth = lineWidth
        path.lineCapStyle = .square
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX, y: rect.midY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        path.stroke()
    }
}

final class TabHomeIconView: UIView {
    var isSelected: Bool = false { didSet { setNeedsDisplay() } }

    override func draw(_ rect: CGRect) {
        let color = isSelected ? Theme.orange : UIColor(white: 0.68, alpha: 1)
        color.setFill()
        let inset = rect.width * 0.18
        let roof = UIBezierPath()
        roof.move(to: CGPoint(x: rect.midX, y: rect.height * 0.16))
        roof.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.height * 0.43))
        roof.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.height * 0.79))
        roof.addQuadCurve(to: CGPoint(x: rect.maxX - inset - 5, y: rect.height * 0.84), controlPoint: CGPoint(x: rect.maxX - inset, y: rect.height * 0.84))
        roof.addLine(to: CGPoint(x: inset + 5, y: rect.height * 0.84))
        roof.addQuadCurve(to: CGPoint(x: inset, y: rect.height * 0.79), controlPoint: CGPoint(x: inset, y: rect.height * 0.84))
        roof.addLine(to: CGPoint(x: inset, y: rect.height * 0.43))
        roof.close()
        roof.fill()

        UIColor.black.setFill()
        UIBezierPath(roundedRect: CGRect(x: rect.midX - 4, y: rect.height * 0.58, width: 8, height: rect.height * 0.24), cornerRadius: 2).fill()
    }
}

final class TabInboxIconView: UIView {
    var isSelected: Bool = false { didSet { setNeedsDisplay() } }

    override func draw(_ rect: CGRect) {
        let color = isSelected ? Theme.orange : UIColor(white: 0.68, alpha: 1)
        color.setFill()
        let bubble = UIBezierPath(roundedRect: CGRect(x: rect.width * 0.18, y: rect.height * 0.2, width: rect.width * 0.64, height: rect.height * 0.56), cornerRadius: rect.height * 0.2)
        bubble.fill()
        let tail = UIBezierPath()
        tail.move(to: CGPoint(x: rect.width * 0.55, y: rect.height * 0.72))
        tail.addLine(to: CGPoint(x: rect.width * 0.68, y: rect.height * 0.84))
        tail.addLine(to: CGPoint(x: rect.width * 0.49, y: rect.height * 0.76))
        tail.close()
        tail.fill()

        UIColor.white.withAlphaComponent(0.85).setFill()
        [0.39, 0.5, 0.61].forEach { x in
            UIBezierPath(ovalIn: CGRect(x: rect.width * x - 2.2, y: rect.midY - 2.2, width: 4.4, height: 4.4)).fill()
        }
    }
}

final class CustomTabButton: UIControl {
    enum Kind {
        case home
        case inbox
    }

    private let kind: Kind
    private let icon = UIImageView()

    var isTabSelected: Bool = false {
        didSet {
            updateIcon()
        }
    }

    init(kind: Kind) {
        self.kind = kind
        super.init(frame: .zero)
        backgroundColor = .clear
        icon.contentMode = .scaleAspectFit
        addSubview(icon)
        icon.isUserInteractionEnabled = false
        icon.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 32),
            icon.heightAnchor.constraint(equalToConstant: 32)
        ])
        updateIcon()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func updateIcon() {
        let imageName: String
        switch (kind, isTabSelected) {
        case (.home, true):
            imageName = "tab_home_selected"
        case (.home, false):
            imageName = "tab_home_normal"
        case (.inbox, true):
            imageName = "tab_inbox_selected"
        case (.inbox, false):
            imageName = "tab_inbox_normal"
        }
        icon.image = UIImage(named: imageName)?.withRenderingMode(.alwaysOriginal)
    }
}

final class PaperPlaneMarkView: UIView {
    override func draw(_ rect: CGRect) {
        UIColor.black.setFill()
        let body = UIBezierPath()
        body.move(to: CGPoint(x: rect.width * 0.06, y: rect.height * 0.5))
        body.addLine(to: CGPoint(x: rect.width * 0.92, y: rect.height * 0.08))
        body.addLine(to: CGPoint(x: rect.width * 0.62, y: rect.height * 0.92))
        body.addLine(to: CGPoint(x: rect.width * 0.4, y: rect.height * 0.6))
        body.close()
        body.fill()

        UIColor.white.setFill()
        let cut = UIBezierPath()
        cut.move(to: CGPoint(x: rect.width * 0.25, y: rect.height * 0.5))
        cut.addLine(to: CGPoint(x: rect.width * 0.75, y: rect.height * 0.22))
        cut.addLine(to: CGPoint(x: rect.width * 0.43, y: rect.height * 0.58))
        cut.close()
        cut.fill()

        UIColor.black.setFill()
        let checks: [CGRect] = [
            CGRect(x: rect.width * 0.02, y: rect.height * 0.58, width: 6, height: 6),
            CGRect(x: rect.width * 0.12, y: rect.height * 0.68, width: 6, height: 6),
            CGRect(x: rect.width * 0.22, y: rect.height * 0.78, width: 6, height: 6)
        ]
        checks.forEach { UIBezierPath(rect: $0).fill() }
    }
}

final class SlantedPriceBadgeView: UIView {
    private let maskLayer = CAShapeLayer()

    init(price: String) {
        super.init(frame: .zero)
        backgroundColor = .black

        let gem = FacetedCrystalView()
        gem.backgroundColor = .clear

        let label = UILabel()
        label.text = price
        label.textColor = .white
        label.font = Theme.bodyFont(17, weight: .bold)

        [gem, label].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            gem.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 14),
            gem.centerYAnchor.constraint(equalTo: centerYAnchor),
            gem.widthAnchor.constraint(equalToConstant: 28),
            gem.heightAnchor.constraint(equalToConstant: 36),
            label.leadingAnchor.constraint(equalTo: gem.trailingAnchor, constant: 6),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: 18, y: 0))
        path.addLine(to: CGPoint(x: bounds.width, y: 0))
        path.addLine(to: CGPoint(x: bounds.width - 22, y: bounds.height))
        path.addLine(to: CGPoint(x: 0, y: bounds.height))
        path.close()
        maskLayer.path = path.cgPath
        layer.mask = maskLayer
    }
}

final class TabPlusHaloView: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        layer.cornerRadius = 28
        layer.shadowOpacity = 0
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
final class PaddingLabel: UILabel {
    var insets = UIEdgeInsets(top: 10, left: 12, bottom: 10, right: 12)

    override func drawText(in rect: CGRect) {
        super.drawText(in: rect.inset(by: insets))
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + insets.left + insets.right, height: size.height + insets.top + insets.bottom)
    }
}

final class GradientOverlayView: UIView {
    override class var layerClass: AnyClass { CAGradientLayer.self }

    override init(frame: CGRect) {
        super.init(frame: frame)
        let gradient = layer as! CAGradientLayer
        gradient.colors = [
            UIColor.black.withAlphaComponent(0.05).cgColor,
            UIColor.black.withAlphaComponent(0.18).cgColor,
            UIColor.black.withAlphaComponent(0.72).cgColor
        ]
        gradient.locations = [0, 0.6, 1]
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CenterLoadingView: UIView {
    private let spinnerLayer = CAShapeLayer()
    private let rotationKey = "centerLoadingRotation"

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false
        spinnerLayer.fillColor = UIColor.clear.cgColor
        spinnerLayer.strokeColor = Theme.orange.cgColor
        spinnerLayer.lineWidth = 3
        spinnerLayer.lineCap = .round
        layer.addSublayer(spinnerLayer)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let side = min(bounds.width, bounds.height) - spinnerLayer.lineWidth
        let rect = CGRect(
            x: (bounds.width - side) / 2,
            y: (bounds.height - side) / 2,
            width: side,
            height: side
        )
        spinnerLayer.frame = bounds
        spinnerLayer.path = UIBezierPath(
            arcCenter: CGPoint(x: bounds.midX, y: bounds.midY),
            radius: rect.width / 2,
            startAngle: -.pi / 2,
            endAngle: .pi * 1.18,
            clockwise: true
        ).cgPath
    }

    func startAnimating() {
        guard layer.animation(forKey: rotationKey) == nil else { return }
        let animation = CABasicAnimation(keyPath: "transform.rotation.z")
        animation.fromValue = 0
        animation.toValue = CGFloat.pi * 2
        animation.duration = 0.85
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        layer.add(animation, forKey: rotationKey)
        isHidden = false
        alpha = 1
    }

    func stopAnimating() {
        layer.removeAnimation(forKey: rotationKey)
        isHidden = true
    }
}

final class MemberActionListCell: UIView {
    private let actionHandler: () -> Void

    init(name: String, actionTitle: String, avatarImageName: String = "restricted_roster_avatar", onAction: @escaping () -> Void = {}) {
        actionHandler = onAction
        super.init(frame: .zero)
        backgroundColor = .black
        layer.cornerRadius = 4
        clipsToBounds = true

        let avatar = UIImageView(image: UIImage(named: avatarImageName))
        avatar.contentMode = .scaleAspectFill
        avatar.layer.cornerRadius = 19
        avatar.clipsToBounds = true

        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.textColor = .white
        nameLabel.font = Theme.adventorFont(15)

        let actionButton = UIButton(type: .custom)
        actionButton.backgroundColor = Theme.orange
        actionButton.layer.cornerRadius = 4
        actionButton.setTitle(actionTitle, for: .normal)
        actionButton.setTitleColor(.white, for: .normal)
        actionButton.titleLabel?.font = Theme.adventorFont(12)
        actionButton.addTarget(self, action: #selector(actionTapped), for: .touchUpInside)

        [avatar, nameLabel, actionButton].forEach {
            addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            avatar.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 12),
            avatar.centerYAnchor.constraint(equalTo: centerYAnchor),
            avatar.widthAnchor.constraint(equalToConstant: 38),
            avatar.heightAnchor.constraint(equalToConstant: 38),

            nameLabel.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 10),
            nameLabel.centerYAnchor.constraint(equalTo: centerYAnchor),
            nameLabel.trailingAnchor.constraint(lessThanOrEqualTo: actionButton.leadingAnchor, constant: -12),

            actionButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            actionButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            actionButton.widthAnchor.constraint(equalToConstant: 72),
            actionButton.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    @objc private func actionTapped() {
        actionHandler()
    }
}

final class BorderedButton: UIButton {
    private let borderLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBorder()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupBorder() {
        borderLayer.strokeColor = UIColor.black.cgColor
        borderLayer.lineWidth = 1
        borderLayer.fillColor = UIColor.clear.cgColor
        layer.addSublayer(borderLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        borderLayer.path = UIBezierPath(roundedRect: bounds.insetBy(dx: 5, dy: 5), cornerRadius: layer.cornerRadius).cgPath
    }
}

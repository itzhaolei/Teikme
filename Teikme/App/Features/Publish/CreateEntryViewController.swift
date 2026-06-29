import AVFoundation
import UniformTypeIdentifiers
import UIKit

final class CreateEntryViewController: BaseViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private var uploadTile: UIView?
    private let uploadPreview = UIImageView()
    private let uploadPlus = PlusMarkView()
    private var selectedCategory = "Performance"
    private var categoryButtons: [UIButton] = []
    private var entryCopyInput: PlaceholderTextView?
    private var selectedCoverImage: UIImage?
    private var selectedCoverReference: String?
    private var selectedMovieURL: URL?
    private var selectedMediaKind = "image"

    override func viewDidLoad() {
        super.viewDidLoad()
        addTopNavigationBar(
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )
        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderWidth = 0
        upload.layer.cornerRadius = 6
        upload.clipsToBounds = false
        upload.layer.shadowColor = UIColor.black.cgColor
        upload.layer.shadowOpacity = 0.12
        upload.layer.shadowRadius = 3
        upload.layer.shadowOffset = CGSize(width: 0, height: 2)
        upload.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectLocalImage)))
        upload.isUserInteractionEnabled = true
        uploadTile = upload
        uploadPreview.contentMode = .scaleAspectFill
        uploadPreview.clipsToBounds = true
        uploadPreview.layer.cornerRadius = 6
        uploadPreview.isHidden = true
        let uploadStroke = UIView()
        uploadStroke.isUserInteractionEnabled = false
        uploadStroke.layer.borderWidth = 1.2
        uploadStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.38).cgColor
        uploadStroke.layer.cornerRadius = 3
        uploadPlus.backgroundColor = .clear
        uploadPlus.lineWidth = 3
        upload.addSubview(uploadPreview)
        upload.addSubview(uploadStroke)
        upload.addSubview(uploadPlus)
        uploadPreview.translatesAutoresizingMaskIntoConstraints = false
        uploadStroke.translatesAutoresizingMaskIntoConstraints = false
        uploadPlus.translatesAutoresizingMaskIntoConstraints = false

        let copyTitle = bodyLabel("copywriter", size: 15, color: .white)
        copyTitle.font = Theme.titleFont(15)
        let text = PlaceholderTextView(placeholder: "Enter your preferred luxury car brand and model (e.g., Ferrari, Lamborghini, BMW).")
        text.backgroundColor = UIColor.white.withAlphaComponent(0.23)
        text.font = Theme.bodyFont(12)
        text.layer.cornerRadius = 4
        text.textContainerInset = UIEdgeInsets(top: 12, left: 6, bottom: 12, right: 6)
        entryCopyInput = text
        let typeTitle = bodyLabel("Modification Types", size: 15, color: .white)
        typeTitle.font = Theme.titleFont(15)
        let performance = typeChip("Performance", selected: true)
        let appearance = typeChip("Appearance", selected: false)
        let interior = typeChip("Interior", selected: false)
        categoryButtons = [performance, appearance, interior]
        let typeWrap = WrappingChipView(horizontalSpacing: 15, verticalSpacing: 16, itemHeight: 42)
        categoryButtons.forEach { typeWrap.addChip($0) }
        let publishAction = UIButton(type: .system)
        publishAction.backgroundColor = Theme.orange
        publishAction.layer.cornerRadius = 4
        publishAction.layer.borderWidth = 0
        publishAction.setTitle("POST", for: .normal)
        publishAction.setTitleColor(.black, for: .normal)
        publishAction.titleLabel?.font = Theme.bodyFont(14, weight: .bold)
        publishAction.addTarget(self, action: #selector(done), for: .touchUpInside)
        let publishInnerStroke = UIView()
        publishInnerStroke.isUserInteractionEnabled = false
        publishInnerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        publishInnerStroke.layer.borderWidth = 1.3
        publishAction.addSubview(publishInnerStroke)
        publishInnerStroke.translatesAutoresizingMaskIntoConstraints = false
        [upload, copyTitle, text, typeTitle, typeWrap, publishAction].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        NSLayoutConstraint.activate([
            upload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            upload.topAnchor.constraint(equalTo: view.topAnchor, constant: 120),
            upload.widthAnchor.constraint(equalToConstant: 136),
            upload.heightAnchor.constraint(equalToConstant: 136),
            uploadPreview.leadingAnchor.constraint(equalTo: upload.leadingAnchor),
            uploadPreview.trailingAnchor.constraint(equalTo: upload.trailingAnchor),
            uploadPreview.topAnchor.constraint(equalTo: upload.topAnchor),
            uploadPreview.bottomAnchor.constraint(equalTo: upload.bottomAnchor),
            uploadStroke.leadingAnchor.constraint(equalTo: upload.leadingAnchor, constant: 4),
            uploadStroke.trailingAnchor.constraint(equalTo: upload.trailingAnchor, constant: -4),
            uploadStroke.topAnchor.constraint(equalTo: upload.topAnchor, constant: 4),
            uploadStroke.bottomAnchor.constraint(equalTo: upload.bottomAnchor, constant: -4),
            uploadPlus.centerXAnchor.constraint(equalTo: upload.centerXAnchor),
            uploadPlus.centerYAnchor.constraint(equalTo: upload.centerYAnchor),
            uploadPlus.widthAnchor.constraint(equalToConstant: 38),
            uploadPlus.heightAnchor.constraint(equalToConstant: 38),
            copyTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            copyTitle.topAnchor.constraint(equalTo: upload.bottomAnchor, constant: 25),
            text.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            text.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            text.topAnchor.constraint(equalTo: copyTitle.bottomAnchor, constant: 10),
            text.heightAnchor.constraint(equalToConstant: 111),
            typeTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            typeTitle.topAnchor.constraint(equalTo: text.bottomAnchor, constant: 26),
            typeWrap.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            typeWrap.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            typeWrap.topAnchor.constraint(equalTo: typeTitle.bottomAnchor, constant: 12),
            publishAction.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            publishAction.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            publishAction.heightAnchor.constraint(equalToConstant: 50),
            publishAction.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            publishInnerStroke.leadingAnchor.constraint(equalTo: publishAction.leadingAnchor, constant: 8),
            publishInnerStroke.trailingAnchor.constraint(equalTo: publishAction.trailingAnchor, constant: -8),
            publishInnerStroke.topAnchor.constraint(equalTo: publishAction.topAnchor, constant: 8),
            publishInnerStroke.bottomAnchor.constraint(equalTo: publishAction.bottomAnchor, constant: -8)
        ])
    }

    private func typeChip(_ title: String, selected: Bool) -> UIButton {
        let button = UIButton(type: .system)
        button.tag = categoryButtons.count
        button.backgroundColor = selected ? .white : .clear
        button.layer.cornerRadius = 5
        button.layer.borderWidth = 1.2
        button.layer.borderColor = UIColor.white.cgColor
        button.setTitle(title, for: .normal)
        button.setTitleColor(selected ? .black : .white, for: .normal)
        button.titleLabel?.font = Theme.bodyFont(16, weight: selected ? .regular : .medium)
        button.titleLabel?.lineBreakMode = .byTruncatingTail
        button.addTarget(self, action: #selector(selectCategory(_:)), for: .touchUpInside)
        return button
    }

    @objc private func selectLocalImage() {
        view.endEditing(true)
        let sheet = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        sheet.addAction(UIAlertAction(title: "相册", style: .default) { [weak self] _ in
            self?.presentPicker(sourceType: .photoLibrary)
        })
        sheet.addAction(UIAlertAction(title: "相机", style: .default) { [weak self] _ in
            self?.presentPicker(sourceType: .camera)
        })
        if UIImagePickerController.isSourceTypeAvailable(.camera) {
            sheet.addAction(UIAlertAction(title: "拍摄视频", style: .default) { [weak self] _ in
                self?.presentMovieRecorder()
            })
        }
        sheet.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(sheet, animated: true)
    }

    @objc private func selectCategory(_ sender: UIButton) {
        selectedCategory = sender.currentTitle ?? selectedCategory
        categoryButtons.forEach { button in
            let selected = button === sender
            button.backgroundColor = selected ? .white : .clear
            button.setTitleColor(selected ? .black : .white, for: .normal)
        }
    }

    @objc private func done() {
        guard selectedCoverImage != nil || selectedCoverReference != nil || selectedMovieURL != nil else {
            presentInfo(title: "", copy: "Please select a cover image.")
            return
        }

        let caption = entryCopyInput?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !caption.isEmpty else {
            presentInfo(title: "", copy: "Please enter copywriter.")
            return
        }

        let category = selectedCategory.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !category.isEmpty else {
            presentInfo(title: "", copy: "Please select a modification type.")
            return
        }

        runAfterCenterLoading { [weak self] in
            guard let self else { return }
            let mediaKind = self.selectedMediaKind
            let movieResource: String?
            if mediaKind == "video" {
                guard let selectedMovieURL = self.selectedMovieURL,
                      let storedMovie = storeAppMovie(from: selectedMovieURL, prefix: "entry_movie") else {
                    self.presentInfo(title: "", copy: "Save failed. Please try again.")
                    return
                }
                movieResource = storedMovie
            } else {
                movieResource = nil
            }
            let coverImage = self.selectedCoverImage ?? self.selectedMovieURL.flatMap { self.thumbnail(from: $0) }
            let imageResource = coverImage.flatMap { storeAppVisual($0, prefix: "entry_cover") }
                ?? self.selectedCoverReference
                ?? "trends_cell_main_image"
            let saved = AppState.shared.addPublicEntry(
                imageResource: imageResource,
                movieResource: movieResource,
                mediaKind: mediaKind,
                typeKey: category,
                copyText: caption
            )
            guard saved else {
                self.presentInfo(title: "", copy: "Save failed. Please try again.")
                return
            }
            UIApplication.shared.topNavigationController?.popViewController(animated: true)
        }
    }

    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else {
            presentInfo(title: "", copy: "Camera is not available.")
            return
        }
        let accessHandler: (@escaping (Bool) -> Void) -> Void
        if sourceType == .camera {
            accessHandler = { [weak self] completion in
                self?.ensureCameraAccess(copy: "Camera access is required to take photos for your entry. Please enable camera access in Settings.") { completion($0) }
            }
        } else {
            accessHandler = { [weak self] completion in
                self?.ensurePhotoLibraryAccess(copy: "Photo library access is required to choose photos or videos for your entry. Please enable photo access in Settings.") { completion($0) }
            }
        }

        accessHandler { [weak self] allowed in
            guard let self, allowed else { return }
            self.showEntryPicker(sourceType: sourceType)
        }
    }

    private func showEntryPicker(sourceType: UIImagePickerController.SourceType) {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.mediaTypes = sourceType == .photoLibrary
            ? [UTType.image.identifier, UTType.movie.identifier]
            : [UTType.image.identifier]
        picker.allowsEditing = sourceType != .camera
        if sourceType == .camera {
            picker.cameraCaptureMode = .photo
            picker.cameraDevice = .rear
            picker.modalPresentationStyle = .fullScreen
        }
        picker.delegate = self
        presentSystemControllerWithLoading(picker)
    }

    private func presentMovieRecorder() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera),
              UIImagePickerController.availableMediaTypes(for: .camera)?.contains(UTType.movie.identifier) == true else {
            presentInfo(title: "", copy: "Camera is not available.")
            return
        }
        ensureCameraAccess(copy: "Camera access is required to record videos for your entry. Please enable camera access in Settings.") { [weak self] cameraAllowed in
            guard let self, cameraAllowed else { return }
            self.ensureMicrophoneAccess(copy: "Microphone access is required to record video audio. Please enable microphone access in Settings.") { [weak self] microphoneAllowed in
                guard let self, microphoneAllowed else { return }
                self.showMovieRecorder()
            }
        }
    }

    private func showMovieRecorder() {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.mediaTypes = [UTType.movie.identifier]
        picker.cameraCaptureMode = .video
        picker.cameraDevice = .rear
        picker.videoQuality = .typeHigh
        picker.delegate = self
        picker.modalPresentationStyle = .fullScreen
        presentSystemControllerWithLoading(picker)
    }

    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        let mediaType = info[.mediaType] as? String
        let movieURL = info[.mediaURL] as? URL
        let image = (info[.editedImage] as? UIImage) ?? (info[.originalImage] as? UIImage)
        picker.dismiss(animated: true) { [weak self] in
            guard let self else { return }
            if mediaType == UTType.movie.identifier, let movieURL {
                let thumbnail = self.thumbnail(from: movieURL)
                self.selectedMediaKind = "video"
                self.selectedMovieURL = movieURL
                self.selectedCoverImage = thumbnail
                self.selectedCoverReference = nil
                self.uploadPreview.image = thumbnail
            } else if let image {
                self.selectedMediaKind = "image"
                self.selectedMovieURL = nil
                self.selectedCoverImage = image
                self.selectedCoverReference = nil
                self.uploadPreview.image = image
            } else {
                return
            }
            self.uploadPreview.isHidden = false
            self.uploadPlus.isHidden = true
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }

    private func thumbnail(from url: URL) -> UIImage? {
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        guard let cgImage = try? generator.copyCGImage(at: CMTime(seconds: 0.2, preferredTimescale: 600), actualTime: nil) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
}

private final class WrappingChipView: UIView {
    private let horizontalSpacing: CGFloat
    private let verticalSpacing: CGFloat
    private let itemHeight: CGFloat
    private var chips: [UIButton] = []

    init(horizontalSpacing: CGFloat, verticalSpacing: CGFloat, itemHeight: CGFloat) {
        self.horizontalSpacing = horizontalSpacing
        self.verticalSpacing = verticalSpacing
        self.itemHeight = itemHeight
        super.init(frame: .zero)
    }

    func addChip(_ chip: UIButton) {
        chips.append(chip)
        addSubview(chip)
        invalidateIntrinsicContentSize()
    }

    override var intrinsicContentSize: CGSize {
        CGSize(width: UIView.noIntrinsicMetric, height: measuredHeight(for: bounds.width > 0 ? bounds.width : UIScreen.main.bounds.width - 40))
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        layoutChips()
        invalidateIntrinsicContentSize()
    }

    private func layoutChips() {
        let maxWidth = max(0, bounds.width)
        guard maxWidth > 0 else { return }

        var x: CGFloat = 0
        var y: CGFloat = 0
        chips.forEach { chip in
            let idealWidth = idealWidth(for: chip)
            let width = min(ceil(idealWidth), maxWidth)
            if x > 0, x + width > maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            }
            chip.frame = CGRect(x: x, y: y, width: width, height: itemHeight)
            if width >= maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            } else {
                x += width + horizontalSpacing
            }
        }
    }

    private func measuredHeight(for maxWidth: CGFloat) -> CGFloat {
        guard !chips.isEmpty, maxWidth > 0 else { return 0 }
        var x: CGFloat = 0
        var y: CGFloat = 0
        for (index, chip) in chips.enumerated() {
            let idealWidth = idealWidth(for: chip)
            let width = min(ceil(idealWidth), maxWidth)
            if x > 0, x + width > maxWidth {
                x = 0
                y += itemHeight + verticalSpacing
            }
            if width >= maxWidth {
                x = 0
                if index < chips.count - 1 {
                    y += itemHeight + verticalSpacing
                }
            } else {
                x += width + horizontalSpacing
            }
        }
        return y + itemHeight
    }

    private func idealWidth(for chip: UIButton) -> CGFloat {
        let titleWidth = chip.titleLabel?.sizeThatFits(
            CGSize(width: CGFloat.greatestFiniteMagnitude, height: itemHeight)
        ).width ?? 0
        return titleWidth + 38
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

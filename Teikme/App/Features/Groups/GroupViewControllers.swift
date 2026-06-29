import UIKit

final class GroupMoreViewController: BasicListViewController {
    init() {
        super.init(title: "Ride Group", rows: ["Members 128", "Create Group Chat", "Mute Notifications", "Leave Room"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CreateGroupDialogViewController: BaseViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    private let requiredAmount = 100
    private var descriptionTextView: PlaceholderTextView?
    private let uploadPreview = UIImageView()
    private let uploadPlus = PlusMarkView()
    private var selectedCoverImage: UIImage?

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        let navigationBar = addTopNavigationBar(
            title: "Create",
            leftImage: UIImage(named: "goback")?.withRenderingMode(.alwaysOriginal),
            onLeftTap: { [weak self] in self?.navigationController?.popViewController(animated: true) }
        )

        let decoration = UIImageView(image: UIImage(named: "ai_corner_pattern"))
        decoration.contentMode = .scaleAspectFit

        let upload = UIView()
        upload.backgroundColor = Theme.orange
        upload.layer.borderWidth = 0
        upload.layer.cornerRadius = 6
        upload.clipsToBounds = false
        upload.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(selectLocalImage)))
        upload.isUserInteractionEnabled = true

        uploadPreview.contentMode = .scaleAspectFill
        uploadPreview.clipsToBounds = true
        uploadPreview.layer.cornerRadius = 6
        uploadPreview.isHidden = true

        let uploadStroke = UIView()
        uploadStroke.isUserInteractionEnabled = false
        uploadStroke.layer.borderWidth = 1.2
        uploadStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.6).cgColor
        uploadStroke.layer.cornerRadius = 3

        uploadPlus.backgroundColor = .clear
        uploadPlus.lineWidth = 3
        upload.addSubview(uploadPreview)
        upload.addSubview(uploadStroke)
        upload.addSubview(uploadPlus)

        let descriptionTitle = bodyLabel("Add a description", size: 15, color: .white)
        descriptionTitle.font = Theme.titleFont(15)

        let description = PlaceholderTextView(placeholder: "RideChat room description")
        description.backgroundColor = UIColor.white.withAlphaComponent(0.23)
        description.font = Theme.bodyFont(12)
        description.layer.cornerRadius = 4
        description.textContainerInset = UIEdgeInsets(top: 12, left: 6, bottom: 12, right: 6)
        descriptionTextView = description

        let createButton = UIButton(type: .system)
        createButton.backgroundColor = Theme.orange
        createButton.layer.cornerRadius = 4
        createButton.layer.borderWidth = 0
        createButton.setTitle("Create", for: .normal)
        createButton.setTitleColor(.black, for: .normal)
        createButton.titleLabel?.font = Theme.titleFont(14)
        createButton.addTarget(self, action: #selector(createTapped), for: .touchUpInside)

        let createInnerStroke = UIView()
        createInnerStroke.isUserInteractionEnabled = false
        createInnerStroke.layer.borderColor = UIColor.black.withAlphaComponent(0.5).cgColor
        createInnerStroke.layer.borderWidth = 1.3
        createButton.addSubview(createInnerStroke)

        [decoration, upload, descriptionTitle, description, createButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        [uploadPreview, uploadStroke, uploadPlus, createInnerStroke].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            decoration.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            decoration.topAnchor.constraint(equalTo: view.topAnchor),
            decoration.widthAnchor.constraint(equalToConstant: 176),
            decoration.heightAnchor.constraint(equalToConstant: 154),

            upload.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            upload.topAnchor.constraint(equalTo: view.topAnchor, constant: 123),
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

            descriptionTitle.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            descriptionTitle.topAnchor.constraint(equalTo: upload.bottomAnchor, constant: 25),
            description.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            description.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            description.topAnchor.constraint(equalTo: descriptionTitle.bottomAnchor, constant: 10),
            description.heightAnchor.constraint(equalToConstant: 111),

            createButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 72),
            createButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -72),
            createButton.heightAnchor.constraint(equalToConstant: 50),
            createButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            createInnerStroke.leadingAnchor.constraint(equalTo: createButton.leadingAnchor, constant: 8),
            createInnerStroke.trailingAnchor.constraint(equalTo: createButton.trailingAnchor, constant: -8),
            createInnerStroke.topAnchor.constraint(equalTo: createButton.topAnchor, constant: 8),
            createInnerStroke.bottomAnchor.constraint(equalTo: createButton.bottomAnchor, constant: -8)
        ])

        view.insertSubview(decoration, belowSubview: navigationBar)
    }

    @objc private func createTapped() {
        view.endEditing(true)

        guard let selectedCoverImage else {
            presentInfo(title: "", copy: "Please select a cover image.")
            return
        }

        let description = descriptionTextView?.text.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !description.isEmpty else {
            presentInfo(title: "", copy: "Please enter a room description.")
            return
        }

        guard AppState.shared.hasEnoughWalletBalance(requiredAmount) else {
            showInsufficientBalancePrompt(requiredAmount: requiredAmount)
            return
        }

        runAfterCenterLoading { [weak self] in
            guard let self else { return }
            let coverResource = storeAppVisual(selectedCoverImage, prefix: "room_cover") ?? ""
            guard !coverResource.isEmpty else {
                self.presentInfo(title: "", copy: "Save failed. Please try again.")
                return
            }

            let saved = AppState.shared.createRiderRoom(
                coverResource: coverResource,
                descriptionText: description,
                spendingAmount: self.requiredAmount
            )
            guard saved else {
                if AppState.shared.hasEnoughWalletBalance(self.requiredAmount) {
                    self.presentInfo(title: "", copy: "Save failed. Please try again.")
                } else {
                    self.showInsufficientBalancePrompt(requiredAmount: self.requiredAmount)
                }
                return
            }
            self.navigationController?.popViewController(animated: true)
        }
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
        sheet.addAction(UIAlertAction(title: "取消", style: .cancel))
        present(sheet, animated: true)
    }

    private func presentPicker(sourceType: UIImagePickerController.SourceType) {
        guard UIImagePickerController.isSourceTypeAvailable(sourceType) else {
            presentInfo(title: "", copy: "Camera is not available.")
            return
        }
        let accessHandler: (@escaping (Bool) -> Void) -> Void
        if sourceType == .camera {
            accessHandler = { [weak self] completion in
                self?.ensureCameraAccess(copy: "Camera access is required to take a room cover photo. Please enable camera access in Settings.") { completion($0) }
            }
        } else {
            accessHandler = { [weak self] completion in
                self?.ensurePhotoLibraryAccess(copy: "Photo library access is required to choose a room cover image. Please enable photo access in Settings.") { completion($0) }
            }
        }

        accessHandler { [weak self] allowed in
            guard let self, allowed else { return }
            self.showGroupCoverPicker(sourceType: sourceType)
        }
    }

    private func showGroupCoverPicker(sourceType: UIImagePickerController.SourceType) {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.allowsEditing = true
        picker.delegate = self
        presentSystemControllerWithLoading(picker)
    }

    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
    ) {
        let image = (info[.editedImage] as? UIImage) ?? (info[.originalImage] as? UIImage)
        picker.dismiss(animated: true) { [weak self] in
            guard let self, let image else { return }
            self.selectedCoverImage = image
            self.uploadPreview.image = image
            self.uploadPreview.isHidden = false
            self.uploadPlus.isHidden = true
        }
    }

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true)
    }
}

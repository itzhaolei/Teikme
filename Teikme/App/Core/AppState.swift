import Foundation

extension Notification.Name {
    static let riderCreationsDidChange = Notification.Name("teikme.riderCreationsDidChange")
    static let riderEntriesDidChange = Notification.Name("teikme.riderEntriesDidChange")
    static let riderEntryRemarksDidChange = Notification.Name("teikme.riderEntryRemarksDidChange")
    static let riderLinksDidChange = Notification.Name("teikme.riderLinksDidChange")
    static let riderRoomsDidChange = Notification.Name("teikme.riderRoomsDidChange")
    static let riderRoomDialogsDidChange = Notification.Name("teikme.riderRoomDialogsDidChange")
    static let riderPrivateDialogsDidChange = Notification.Name("teikme.riderPrivateDialogsDidChange")
    static let riderPrivateDialogLinesDidChange = Notification.Name("teikme.riderPrivateDialogLinesDidChange")
    static let walletBalanceDidChange = Notification.Name("teikme.walletBalanceDidChange")
}

@MainActor
final class AppState {
    static let shared = AppState()

    private let defaults = UserDefaults.standard

    var walletBalance: Int {
        get { AppDatabase.shared.currentWalletBalance() }
        set { AppDatabase.shared.setCurrentWalletBalance(newValue) }
    }

    var isLoggedIn: Bool {
        get { AppDatabase.shared.isSessionActive() }
        set {
            if newValue {
                AppDatabase.shared.activateVisitorSession()
            } else {
                AppDatabase.shared.endSession()
            }
        }
    }

    var displayAlias: String {
        AppDatabase.shared.currentDisplayAlias()
    }

    var activeAccountToken: String? {
        AppDatabase.shared.activeSessionAccountToken()
    }

    var isVisitorSession: Bool {
        AppDatabase.shared.activeSessionKind() == "visitor"
    }

    var riderIdentity: RiderIdentitySnapshot {
        AppDatabase.shared.currentRiderIdentity()
    }

    var riderStats: RiderStatsSnapshot {
        AppDatabase.shared.currentRiderStats()
    }

    var outboundConnectionAliases: [String] {
        AppDatabase.shared.currentOutboundConnectionAliases()
    }

    var inboundConnectionAliases: [String] {
        AppDatabase.shared.currentInboundConnectionAliases()
    }

    func removeOutboundPeer(_ alias: String) {
        AppDatabase.shared.releaseOutboundPeer(alias)
        NotificationCenter.default.post(name: .riderLinksDidChange, object: nil)
    }

    func hasOutboundPeer(accountToken: String) -> Bool {
        AppDatabase.shared.currentHasOutboundPeer(accountToken: accountToken)
    }

    @discardableResult
    func toggleOutboundPeer(accountToken: String) -> Bool {
        let active = AppDatabase.shared.toggleOutboundPeer(accountToken: accountToken)
        NotificationCenter.default.post(name: .riderLinksDidChange, object: nil)
        return active
    }

    var riderCreations: [RiderCreationSnapshot] {
        AppDatabase.shared.currentRiderCreations()
    }

    func riderProfile(accountToken: String) -> RiderProfileSnapshot? {
        AppDatabase.shared.riderProfile(accountToken: accountToken)
    }

    func riderCreations(accountToken: String) -> [RiderCreationSnapshot] {
        AppDatabase.shared.riderCreations(accountToken: accountToken)
    }

    func seededRiderDirectory(limit: Int = 8) -> [RiderDirectorySnapshot] {
        AppDatabase.shared.seededRiderDirectory(limit: limit)
    }

    var privateDialogThreads: [RiderDialogThreadSnapshot] {
        AppDatabase.shared.privateDialogThreads()
    }

    func privateDialogThread(dialogToken: String) -> RiderDialogThreadSnapshot? {
        AppDatabase.shared.privateDialogThread(dialogToken: dialogToken)
    }

    func privateDialogLines(dialogToken: String) -> [RiderPrivateDialogLineSnapshot] {
        AppDatabase.shared.privateDialogLines(dialogToken: dialogToken)
    }

    @discardableResult
    func addPrivateDialogTextLine(dialogToken: String, bodyText: String) -> Bool {
        let saved = AppDatabase.shared.addPrivateDialogTextLine(dialogToken: dialogToken, bodyText: bodyText)
        if saved {
            NotificationCenter.default.post(name: .riderPrivateDialogLinesDidChange, object: dialogToken)
            NotificationCenter.default.post(name: .riderPrivateDialogsDidChange, object: nil)
        }
        return saved
    }

    @discardableResult
    func addPrivateDialogVoiceLine(dialogToken: String, durationText: String, audioResource: String?) -> Bool {
        let saved = AppDatabase.shared.addPrivateDialogVoiceLine(dialogToken: dialogToken, durationText: durationText, audioResource: audioResource)
        if saved {
            NotificationCenter.default.post(name: .riderPrivateDialogLinesDidChange, object: dialogToken)
            NotificationCenter.default.post(name: .riderPrivateDialogsDidChange, object: nil)
        }
        return saved
    }

    @discardableResult
    func registerPrivateDialog(peerAccountToken: String, previewText: String = "") -> RiderDialogThreadSnapshot? {
        let item = AppDatabase.shared.registerPrivateDialog(peerAccountToken: peerAccountToken, previewText: previewText)
        if item != nil {
            NotificationCenter.default.post(name: .riderPrivateDialogsDidChange, object: nil)
        }
        return item
    }

    @discardableResult
    func registerPrivateDialog(peerAlias: String, previewText: String = "") -> RiderDialogThreadSnapshot? {
        let item = AppDatabase.shared.registerPrivateDialog(peerAlias: peerAlias, previewText: previewText)
        if item != nil {
            NotificationCenter.default.post(name: .riderPrivateDialogsDidChange, object: nil)
        }
        return item
    }

    func publicEntries(typeKey: String) -> [RiderEntrySnapshot] {
        AppDatabase.shared.publicRiderEntries(typeKey: typeKey)
    }

    func entryRemarks(entryToken: String) -> [RiderEntryRemarkSnapshot] {
        AppDatabase.shared.entryRemarks(entryToken: entryToken)
    }

    @discardableResult
    func addEntryRemark(entryToken: String, bodyText: String) -> Bool {
        let saved = AppDatabase.shared.addEntryRemark(entryToken: entryToken, bodyText: bodyText)
        if saved {
            NotificationCenter.default.post(name: .riderEntryRemarksDidChange, object: entryToken)
        }
        return saved
    }

    var riderRooms: [RiderRoomSnapshot] {
        AppDatabase.shared.publicRiderRooms()
    }

    func riderRoomRoster(roomToken: String, limit: Int = 3) -> [RiderRoomRosterSnapshot] {
        AppDatabase.shared.riderRoomRoster(roomToken: roomToken, limit: limit)
    }

    func riderRoomDialogs(roomToken: String) -> [RiderRoomDialogSnapshot] {
        AppDatabase.shared.riderRoomDialogs(roomToken: roomToken)
    }

    @discardableResult
    func addRiderRoomTextDialog(roomToken: String, bodyText: String) -> Bool {
        let saved = AppDatabase.shared.addRiderRoomTextDialog(roomToken: roomToken, bodyText: bodyText)
        if saved {
            NotificationCenter.default.post(name: .riderRoomDialogsDidChange, object: roomToken)
            NotificationCenter.default.post(name: .riderRoomsDidChange, object: nil)
        }
        return saved
    }

    @discardableResult
    func addRiderRoomVoiceDialog(roomToken: String, durationText: String, audioResource: String?) -> Bool {
        let saved = AppDatabase.shared.addRiderRoomVoiceDialog(roomToken: roomToken, durationText: durationText, audioResource: audioResource)
        if saved {
            NotificationCenter.default.post(name: .riderRoomDialogsDidChange, object: roomToken)
            NotificationCenter.default.post(name: .riderRoomsDidChange, object: nil)
        }
        return saved
    }

    func hasAcclaimedEntry(_ entryToken: String) -> Bool {
        AppDatabase.shared.currentHasAcclaimedEntry(entryToken)
    }

    @discardableResult
    func toggleEntryAcclaim(_ entryToken: String) -> Bool {
        let active = AppDatabase.shared.toggleCurrentEntryAcclaim(entryToken)
        NotificationCenter.default.post(name: .riderEntriesDidChange, object: nil)
        return active
    }

    var restrictedMembers: [String] {
        get { AppDatabase.shared.currentRestrictedAliases() }
        set {
            newValue.forEach { AppDatabase.shared.restrictAlias($0) }
        }
    }

    var reportedReasons: [String] {
        get { defaults.stringArray(forKey: "reportedReasons") ?? [] }
        set { defaults.set(newValue, forKey: "reportedReasons") }
    }

    var localEntries: [String] {
        get { defaults.stringArray(forKey: "localPosts") ?? [] }
        set { defaults.set(newValue, forKey: "localPosts") }
    }

    var localRemarks: [String] {
        get { defaults.stringArray(forKey: "localComments") ?? [] }
        set { defaults.set(newValue, forKey: "localComments") }
    }

    func isRestricted(_ member: String) -> Bool {
        AppDatabase.shared.currentHasRestrictedAlias(member)
    }

    func isRestricted(accountToken: String?) -> Bool {
        guard let accountToken else { return false }
        return AppDatabase.shared.currentHasRestrictedAccount(accountToken: accountToken)
    }

    func visibleMembers(_ members: [String]) -> [String] {
        members.filter { !isRestricted($0) }
    }

    func restrict(member: String) {
        AppDatabase.shared.restrictAlias(member)
    }

    func restrict(accountToken: String?, alias: String) {
        guard let accountToken else {
            AppDatabase.shared.restrictAlias(alias)
            return
        }
        AppDatabase.shared.restrictAccount(accountToken: accountToken, alias: alias)
    }

    func releaseRestriction(member: String) {
        AppDatabase.shared.releaseRestrictedAlias(member)
    }

    func releaseRestriction(accountToken: String?, alias: String) {
        guard let accountToken else {
            AppDatabase.shared.releaseRestrictedAlias(alias)
            return
        }
        AppDatabase.shared.releaseRestrictedAccount(accountToken: accountToken)
    }

    func isRestrictedBy(member: String) -> Bool {
        AppDatabase.shared.currentIsRestrictedByAlias(member)
    }

    func recordFlag(member: String, content: String?, reason: String) {
        let trimmedContent = content?.trimmingCharacters(in: .whitespacesAndNewlines)
        let summary = trimmedContent?.isEmpty == false ? " - \(trimmedContent!)" : ""
        reportedReasons = reportedReasons + ["\(member): \(reason)\(summary)"]
    }

    func hasEnoughWalletBalance(_ amount: Int) -> Bool {
        AppDatabase.shared.currentWalletHasAtLeast(amount)
    }

    func addWalletBalance(_ amount: Int) {
        AppDatabase.shared.addCurrentWalletBalance(amount)
        NotificationCenter.default.post(name: .walletBalanceDidChange, object: nil)
    }

    @discardableResult
    func addRiderCreation(
        imageResource: String,
        modelText: String,
        bodyKit: String,
        styleText: String,
        copyText: String
    ) -> RiderCreationSnapshot? {
        let creation = AppDatabase.shared.addCurrentRiderCreation(
            imageResource: imageResource,
            modelText: modelText,
            bodyKit: bodyKit,
            styleText: styleText,
            copyText: copyText
        )
        if creation != nil {
            NotificationCenter.default.post(name: .riderCreationsDidChange, object: nil)
            NotificationCenter.default.post(name: .walletBalanceDidChange, object: nil)
        }
        return creation
    }

    @discardableResult
    func createAICarFitWork(
        imageResource: String,
        modelText: String,
        bodyKit: String,
        styleText: String,
        copyText: String,
        spendingAmount: Int
    ) -> RiderCreationSnapshot? {
        let creation = AppDatabase.shared.addCurrentRiderCreation(
            imageResource: imageResource,
            modelText: modelText,
            bodyKit: bodyKit,
            styleText: styleText,
            copyText: copyText,
            spendingAmount: spendingAmount
        )
        if creation != nil {
            NotificationCenter.default.post(name: .riderCreationsDidChange, object: nil)
        }
        return creation
    }

    @discardableResult
    func addPublicEntry(
        imageResource: String,
        movieResource: String? = nil,
        mediaKind: String = "image",
        typeKey: String,
        copyText: String
    ) -> Bool {
        let saved = AppDatabase.shared.addPublicRiderEntry(
            imageResource: imageResource,
            movieResource: movieResource,
            mediaKind: mediaKind,
            typeKey: typeKey,
            copyText: copyText
        )
        if saved {
            NotificationCenter.default.post(name: .riderEntriesDidChange, object: nil)
        }
        return saved
    }

    @discardableResult
    func createRiderRoom(
        coverResource: String,
        descriptionText: String,
        spendingAmount: Int
    ) -> Bool {
        let saved = AppDatabase.shared.addRiderRoom(
            coverResource: coverResource,
            descriptionText: descriptionText,
            spendingAmount: spendingAmount
        )
        if saved {
            NotificationCenter.default.post(name: .riderRoomsDidChange, object: nil)
            NotificationCenter.default.post(name: .walletBalanceDidChange, object: nil)
        }
        return saved
    }

    @discardableResult
    func updateRiderIdentity(
        displayAlias: String,
        bioText: String,
        avatarAsset: String?,
        backgroundAsset: String?
    ) -> Bool {
        AppDatabase.shared.updateCurrentRiderIdentity(
            displayAlias: displayAlias,
            bioText: bioText,
            avatarAsset: avatarAsset,
            backgroundAsset: backgroundAsset
        )
    }

    @discardableResult
    func activateEmailSession(address: String, secret: String) -> Bool {
        AppDatabase.shared.activateEmailSession(address: address, secret: secret)
    }

    func activateVisitorSession() {
        AppDatabase.shared.activateVisitorSession()
    }

    func endSession() {
        AppDatabase.shared.endSession()
    }

    func clearAccountData() {
        [
            "walletBalance",
            "blockedUsers",
            "reportedReasons",
            "localPosts",
            "localComments",
        ].forEach {
            defaults.removeObject(forKey: $0)
        }
        AppDatabase.shared.clearAccountData()
    }

    private init() {}
}

import Foundation

@MainActor
final class AppState {
    static let shared = AppState()

    private let defaults = UserDefaults.standard

    var walletBalance: Int {
        get { defaults.object(forKey: "walletBalance") as? Int ?? 7890 }
        set { defaults.set(newValue, forKey: "walletBalance") }
    }

    var isLoggedIn: Bool {
        get { defaults.bool(forKey: "isLoggedIn") }
        set { defaults.set(newValue, forKey: "isLoggedIn") }
    }

    var displayAlias: String {
        ensureLocalPersona()
        return defaults.string(forKey: "localDisplayAlias") ?? "Rider"
    }

    var restrictedMembers: [String] {
        get { defaults.stringArray(forKey: "blockedUsers") ?? [] }
        set { defaults.set(newValue, forKey: "blockedUsers") }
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
        restrictedMembers.contains { $0.caseInsensitiveCompare(member) == .orderedSame }
    }

    func visibleMembers(_ members: [String]) -> [String] {
        members.filter { !isRestricted($0) }
    }

    func restrict(member: String) {
        guard !isRestricted(member) else { return }
        restrictedMembers = restrictedMembers + [member]
    }

    func recordFlag(member: String, content: String?, reason: String) {
        let trimmedContent = content?.trimmingCharacters(in: .whitespacesAndNewlines)
        let summary = trimmedContent?.isEmpty == false ? " - \(trimmedContent!)" : ""
        reportedReasons = reportedReasons + ["\(member): \(reason)\(summary)"]
    }

    func activateSession() {
        ensureLocalPersona()
        isLoggedIn = true
    }

    func endSession() {
        isLoggedIn = false
    }

    func clearAccountData() {
        [
            "walletBalance",
            "blockedUsers",
            "reportedReasons",
            "localPosts",
            "localComments",
            "localPersonaToken",
            "localDisplayAlias"
        ].forEach {
            defaults.removeObject(forKey: $0)
        }
        isLoggedIn = false
    }

    private func ensureLocalPersona() {
        guard defaults.string(forKey: "localPersonaToken") == nil ||
            defaults.string(forKey: "localDisplayAlias") == nil
        else { return }

        let token = UUID().uuidString
        defaults.set(token, forKey: "localPersonaToken")
        defaults.set(makeAlias(from: token), forKey: "localDisplayAlias")
    }

    private func makeAlias(from token: String) -> String {
        let compact = token.replacingOccurrences(of: "-", with: "")
        let suffix = String(compact.prefix(6)).uppercased()
        return "Rider-\(suffix)"
    }

    private init() {}
}

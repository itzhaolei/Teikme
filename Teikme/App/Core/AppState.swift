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

    var restrictedMembers: [String] {
        get { defaults.stringArray(forKey: "restrictedMembers") ?? [] }
        set { defaults.set(newValue, forKey: "restrictedMembers") }
    }

    var reportedReasons: [String] {
        get { defaults.stringArray(forKey: "reportedReasons") ?? [] }
        set { defaults.set(newValue, forKey: "reportedReasons") }
    }

    var localEntries: [String] {
        get { defaults.stringArray(forKey: "localEntries") ?? [] }
        set { defaults.set(newValue, forKey: "localEntries") }
    }

    var localRemarks: [String] {
        get { defaults.stringArray(forKey: "localRemarks") ?? [] }
        set { defaults.set(newValue, forKey: "localRemarks") }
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

    func clearAccountData() {
        ["walletBalance", "restrictedMembers", "reportedReasons", "localEntries", "localRemarks"].forEach {
            defaults.removeObject(forKey: $0)
        }
        isLoggedIn = false
    }

    private init() {}
}

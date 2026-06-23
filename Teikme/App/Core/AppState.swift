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

    var blockedUsers: [String] {
        get { defaults.stringArray(forKey: "blockedUsers") ?? [] }
        set { defaults.set(newValue, forKey: "blockedUsers") }
    }

    var reportedReasons: [String] {
        get { defaults.stringArray(forKey: "reportedReasons") ?? [] }
        set { defaults.set(newValue, forKey: "reportedReasons") }
    }

    var localPosts: [String] {
        get { defaults.stringArray(forKey: "localPosts") ?? [] }
        set { defaults.set(newValue, forKey: "localPosts") }
    }

    var localComments: [String] {
        get { defaults.stringArray(forKey: "localComments") ?? [] }
        set { defaults.set(newValue, forKey: "localComments") }
    }

    func isBlocked(_ user: String) -> Bool {
        blockedUsers.contains { $0.caseInsensitiveCompare(user) == .orderedSame }
    }

    func visibleUsers(_ users: [String]) -> [String] {
        users.filter { !isBlocked($0) }
    }

    func block(user: String) {
        guard !isBlocked(user) else { return }
        blockedUsers = blockedUsers + [user]
    }

    func report(user: String, content: String?, reason: String) {
        let trimmedContent = content?.trimmingCharacters(in: .whitespacesAndNewlines)
        let summary = trimmedContent?.isEmpty == false ? " - \(trimmedContent!)" : ""
        reportedReasons = reportedReasons + ["\(user): \(reason)\(summary)"]
    }

    func clearAccountData() {
        ["walletBalance", "blockedUsers", "reportedReasons", "localPosts", "localComments"].forEach {
            defaults.removeObject(forKey: $0)
        }
        isLoggedIn = false
    }

    func clearLoginState() {
        isLoggedIn = false
    }

    private init() {}
}

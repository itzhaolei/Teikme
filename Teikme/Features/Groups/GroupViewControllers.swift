import UIKit

final class GroupMoreViewController: BasicListViewController {
    init() {
        super.init(title: "Ride Group", rows: ["Members 128", "Create Group Chat", "Mute Notifications", "Leave Room"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

final class CreateGroupChatViewController: BasicListViewController {
    init() {
        super.init(title: "Create Group Chat", rows: ["Nolly", "Zara", "Jax", "Lyra", "Create"])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

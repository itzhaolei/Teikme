import Foundation

struct DialogLine {
    let lineToken: String
    let name: String
    let avatarName: String?
    let content: DialogLineContent
    let isMine: Bool
    let isPlaying: Bool

    init(
        lineToken: String = UUID().uuidString,
        name: String = "",
        avatarName: String? = nil,
        content: DialogLineContent,
        isMine: Bool,
        isPlaying: Bool = false
    ) {
        self.lineToken = lineToken
        self.name = name
        self.avatarName = avatarName
        self.content = content
        self.isMine = isMine
        self.isPlaying = isPlaying
    }
}

enum DialogLineContent {
    case text(String)
    case voice(duration: String, audioResource: String?)
}

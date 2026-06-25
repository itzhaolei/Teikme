import Foundation

struct DialogLine {
    let content: DialogLineContent
    let isMine: Bool
}

enum DialogLineContent {
    case text(String)
    case voice(duration: String)
}

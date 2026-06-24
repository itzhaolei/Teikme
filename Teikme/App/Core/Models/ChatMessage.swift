import Foundation

struct ChatMessage {
    let content: ChatMessageContent
    let isMine: Bool
}

enum ChatMessageContent {
    case text(String)
    case voice(duration: String)
}

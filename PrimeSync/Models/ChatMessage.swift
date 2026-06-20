import Foundation

/// A single turn in the conversation — either spoken by the user or by the assistant.
struct ChatMessage: Identifiable, Equatable {
    enum Role {
        case user
        case assistant
    }

    let id = UUID()
    let role: Role
    var text: String
    let timestamp: Date = Date()

    var isUser: Bool { role == .user }
}

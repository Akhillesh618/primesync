import Foundation

/// Answers questions from the on-device `KnowledgeBase` (pre-written Q&A). Used now, before the real
/// AI API is connected. No network required.
struct LocalAIResponder: AIResponder {
    func answer(to prompt: String) async -> String {
        // A tiny delay makes the "thinking…" state visible, like a real assistant.
        try? await Task.sleep(nanoseconds: 350_000_000)
        return KnowledgeBase.answer(for: prompt)
    }
}

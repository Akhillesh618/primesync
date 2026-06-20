import Foundation

/// The local "brain" used until the real AI API is connected.
///
/// Edit `entries` to add / change the pre-written questions and answers. Matching is keyword based:
/// the user's spoken text is normalized (lowercased, punctuation stripped) and the first entry whose
/// keyword set is contained in that text wins. A couple of answers (date / time) are generated
/// dynamically so they are always current.
struct KnowledgeBase {

    /// One pre-written question → answer rule.
    struct Entry {
        /// Lowercase keywords. If ALL keywords in any one group are present, the entry matches.
        /// Each `keywordGroup` is an OR alternative, e.g. ["prime minister"] OR ["our", "pm"].
        let keywordGroups: [[String]]
        /// Returns the answer text. A closure so answers like the date can be computed on the fly.
        let answer: () -> String
    }

    /// Message spoken when nothing matches (hints that the full AI is coming soon).
    static let fallbackAnswer =
        "I don't know that one just yet. Once I'm connected to the AI, I'll be able to answer anything you ask."

    /// All the pre-written questions. Add your own here.
    static let entries: [Entry] = [
        Entry(keywordGroups: [["date"], ["today"], ["what day"]],
              answer: { "Today is " + formattedDate() + "." }),

        Entry(keywordGroups: [["time"]],
              answer: { "The time is " + formattedTime() + "." }),

        Entry(keywordGroups: [["how are you"], ["how do you do"]],
              answer: { "I'm doing great, thanks for asking! How can I help you today?" }),

        // "Who is our PM" / "who is the prime minister"
        Entry(keywordGroups: [["prime minister"], ["our", "pm"], ["who is pm"]],
              answer: { "The Prime Minister of India is Narendra Modi." }),

        Entry(keywordGroups: [["your name"], ["who are you"], ["what are you"]],
              answer: { "I'm PrimeSync, your voice assistant." }),

        Entry(keywordGroups: [["hello"], ["hi"], ["hey"]],
              answer: { "Hi there! Ask me anything." }),

        Entry(keywordGroups: [["what can you do"], ["help me"], ["your features"]],
              answer: { "I can tell you the date and time, answer a few basic questions, and soon I'll answer anything once I'm connected to the AI." }),

        Entry(keywordGroups: [["who made you"], ["who created you"], ["who built you"]],
              answer: { "I was built by the PrimeSync team." }),

        Entry(keywordGroups: [["thank you"], ["thanks"]],
              answer: { "You're welcome!" }),

        Entry(keywordGroups: [["bye"], ["goodbye"], ["see you"]],
              answer: { "Goodbye! Talk to you soon." })
    ]

    /// Finds an answer for the given spoken text, or the fallback if nothing matches.
    static func answer(for spokenText: String) -> String {
        let normalized = normalize(spokenText)
        guard !normalized.isEmpty else { return fallbackAnswer }

        for entry in entries {
            for group in entry.keywordGroups {
                if group.allSatisfy({ normalized.contains($0) }) {
                    return entry.answer()
                }
            }
        }
        return fallbackAnswer
    }

    // MARK: - Helpers

    private static func normalize(_ text: String) -> String {
        let lowered = text.lowercased()
        let allowed = CharacterSet.alphanumerics.union(.whitespaces)
        let stripped = String(lowered.unicodeScalars.filter { allowed.contains($0) })
        return stripped.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: Date())
    }

    private static func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: Date())
    }
}

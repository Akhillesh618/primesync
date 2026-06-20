import Foundation

/// The "brain" of the app. Given a question, returns an answer.
///
/// This protocol is the swap seam between the local pre-written answers (used now) and the real
/// backend AI API (wired in later). The UI / view model only ever talks to `AIResponder`, so moving
/// from local to remote is a one-line change where the responder is created.
protocol AIResponder {
    /// Returns an answer for the given prompt. `async` so a network-backed implementation fits the
    /// same shape as the local one.
    func answer(to prompt: String) async -> String
}

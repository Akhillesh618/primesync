import Foundation

/// Calls your backend AI API ("send a prompt, get the answer"). This is a ready-to-use scaffold —
/// it is NOT wired into the app yet. When your API is ready:
///
///   1. Set `endpoint` to your API URL and add your auth token below.
///   2. Adjust `RequestBody` / `ResponseBody` to match your API's JSON shape.
///   3. In `ConversationViewModel`, change `responder = LocalAIResponder()`
///      to `responder = RemoteAIResponder()`.
///
/// Everything else (voice in, voice out, the UI) stays exactly the same.
struct RemoteAIResponder: AIResponder {

    /// TODO: replace with your real API endpoint.
    private let endpoint = URL(string: "https://your-api.example.com/v1/chat")!

    /// TODO: replace with your real API key / token, ideally loaded from a secure store, not hardcoded.
    private let apiToken = "REPLACE_WITH_YOUR_TOKEN"

    private struct RequestBody: Encodable {
        let prompt: String
    }

    private struct ResponseBody: Decodable {
        let answer: String
    }

    func answer(to prompt: String) async -> String {
        do {
            var request = URLRequest(url: endpoint)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("Bearer \(apiToken)", forHTTPHeaderField: "Authorization")
            request.httpBody = try JSONEncoder().encode(RequestBody(prompt: prompt))

            let (data, response) = try await URLSession.shared.data(for: request)

            guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
                return "Sorry, I couldn't reach the AI service right now."
            }

            let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
            return decoded.answer
        } catch {
            return "Sorry, something went wrong while getting an answer."
        }
    }
}

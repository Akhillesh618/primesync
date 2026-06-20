import Foundation
import SwiftUI

/// Drives the whole voice conversation: it owns the state machine and wires the speech recognizer,
/// the AI responder, and the speech synthesizer together.
///
/// Flow:  idle → listening → thinking → speaking → idle
@MainActor
final class ConversationViewModel: ObservableObject {

    enum State: Equatable {
        case idle          // waiting for the user to tap the mic
        case listening     // mic is open, transcribing speech
        case thinking      // getting an answer from the responder
        case speaking      // reading the answer aloud
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var messages: [ChatMessage] = []
    @Published private(set) var liveTranscript: String = ""
    @Published var errorMessage: String?
    @Published private(set) var micAuthorized = false

    /// Swap this to `RemoteAIResponder()` when your AI API is ready — nothing else changes.
    private let responder: AIResponder = LocalAIResponder()
    private let recognizer = SpeechRecognizer()
    private let synthesizer = SpeechSynthesizer()

    /// Example questions surfaced in the UI so users know what they can ask.
    let suggestedQuestions = [
        "What is the date today?",
        "How are you?",
        "Who is our PM?",
        "What time is it?"
    ]

    init() {
        configureCallbacks()
    }

    /// Ask for mic + speech permission up front (call from the view's `.onAppear`).
    func requestPermissions() {
        recognizer.requestAuthorization { [weak self] granted in
            self?.micAuthorized = granted
            if !granted {
                self?.errorMessage = "Please enable Microphone and Speech Recognition in Settings to use voice."
            }
        }
    }

    /// The single button the UI calls. Behaves like ChatGPT voice / Siri: tap to talk, tap to stop.
    func toggleListening() {
        switch state {
        case .idle:
            startListening()
        case .listening:
            recognizer.stop()   // user tapped to finish — final result triggers the answer
        case .speaking:
            stopSpeaking()      // barge-in: stop talking and go back to idle
        case .thinking:
            break               // ignore taps while fetching an answer
        }
    }

    // MARK: - State transitions

    private func startListening() {
        guard micAuthorized else {
            requestPermissions()
            return
        }
        errorMessage = nil
        liveTranscript = ""
        state = .listening
        recognizer.start()
    }

    private func handleFinalTranscript(_ text: String) {
        let question = text.trimmingCharacters(in: .whitespacesAndNewlines)
        liveTranscript = ""

        guard !question.isEmpty else {
            state = .idle
            return
        }

        messages.append(ChatMessage(role: .user, text: question))
        state = .thinking

        Task {
            let reply = await responder.answer(to: question)
            messages.append(ChatMessage(role: .assistant, text: reply))
            state = .speaking
            synthesizer.speak(reply)
        }
    }

    private func stopSpeaking() {
        synthesizer.stop()
        state = .idle
    }

    // MARK: - Wiring

    private func configureCallbacks() {
        recognizer.onPartialResult = { [weak self] partial in
            Task { @MainActor in self?.liveTranscript = partial }
        }
        recognizer.onFinalResult = { [weak self] final in
            Task { @MainActor in self?.handleFinalTranscript(final) }
        }
        recognizer.onError = { [weak self] message in
            Task { @MainActor in
                self?.errorMessage = message
                self?.state = .idle
            }
        }
        synthesizer.onFinish = { [weak self] in
            Task { @MainActor in
                if self?.state == .speaking { self?.state = .idle }
            }
        }
    }
}

import SwiftUI

/// The main screen: a transcript of the conversation, an animated voice orb, a status line, and a
/// big tap-to-talk button — modeled after ChatGPT / Gemini voice mode.
struct ConversationView: View {
    @StateObject private var viewModel = ConversationViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                transcript
                Divider()
                controls
            }
            .navigationTitle("PrimeSync")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { viewModel.requestPermissions() }
            .alert("Notice",
                   isPresented: Binding(get: { viewModel.errorMessage != nil },
                                        set: { if !$0 { viewModel.errorMessage = nil } })) {
                Button("OK", role: .cancel) { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    // MARK: - Transcript

    private var transcript: some View {
        ScrollViewReader { proxy in
            ScrollView {
                if viewModel.messages.isEmpty {
                    emptyState
                        .padding(.top, 40)
                }

                LazyVStack(spacing: 10) {
                    ForEach(viewModel.messages) { message in
                        MessageBubbleView(message: message)
                            .id(message.id)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)

                Color.clear.frame(height: 1).id("bottom")
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                withAnimation { proxy.scrollTo("bottom", anchor: .bottom) }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Text("Tap the mic and ask me something")
                .font(.headline)
                .foregroundStyle(.secondary)

            VStack(alignment: .leading, spacing: 8) {
                ForEach(viewModel.suggestedQuestions, id: \.self) { question in
                    Label(question, systemImage: "quote.bubble")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .padding(.horizontal)
    }

    // MARK: - Controls

    private var controls: some View {
        VStack(spacing: 16) {
            VoiceOrbView(state: viewModel.state)
                .padding(.top, 20)

            Text(statusText)
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(minHeight: 22)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Button(action: viewModel.toggleListening) {
                Text(buttonTitle)
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(buttonColor)
                    .foregroundStyle(.white)
                    .clipShape(Capsule())
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
            .disabled(viewModel.state == .thinking)
        }
    }

    private var statusText: String {
        switch viewModel.state {
        case .idle:      return "Tap to talk"
        case .listening: return viewModel.liveTranscript.isEmpty ? "Listening…" : viewModel.liveTranscript
        case .thinking:  return "Thinking…"
        case .speaking:  return "Speaking…"
        }
    }

    private var buttonTitle: String {
        switch viewModel.state {
        case .idle:      return "Start Talking"
        case .listening: return "Stop & Answer"
        case .thinking:  return "Thinking…"
        case .speaking:  return "Stop"
        }
    }

    private var buttonColor: Color {
        switch viewModel.state {
        case .idle:      return .blue
        case .listening: return .red
        case .thinking:  return .gray
        case .speaking:  return .purple
        }
    }
}

#Preview {
    ConversationView()
}

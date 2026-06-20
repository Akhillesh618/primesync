import SwiftUI

/// An animated gradient orb (ChatGPT-voice style) that reflects the assistant's state:
/// it sits calm when idle, pulses while listening, shimmers while thinking, and breathes while speaking.
struct VoiceOrbView: View {
    let state: ConversationViewModel.State

    @State private var animate = false

    private var colors: [Color] {
        switch state {
        case .idle:      return [Color.blue.opacity(0.7), Color.purple.opacity(0.7)]
        case .listening: return [Color.green, Color.teal]
        case .thinking:  return [Color.orange, Color.pink]
        case .speaking:  return [Color.purple, Color.indigo]
        }
    }

    private var isActive: Bool { state != .idle }

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(colors: colors,
                                   center: .center,
                                   startRadius: 5,
                                   endRadius: 130)
                )
                .frame(width: 200, height: 200)
                .scaleEffect(animate && isActive ? 1.08 : 0.92)
                .shadow(color: colors.first?.opacity(0.6) ?? .clear, radius: 30)
                .blur(radius: 0.5)

            Image(systemName: iconName)
                .font(.system(size: 56, weight: .semibold))
                .foregroundStyle(.white)
                .symbolEffect(.pulse, isActive: isActive)
        }
        .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: animate)
        .onAppear { animate = true }
    }

    private var iconName: String {
        switch state {
        case .idle:      return "mic.fill"
        case .listening: return "waveform"
        case .thinking:  return "ellipsis"
        case .speaking:  return "speaker.wave.3.fill"
        }
    }
}

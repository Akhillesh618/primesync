# PrimeSync — iOS Voice AI Chat

A native iOS app that works like ChatGPT / Gemini voice mode (and feels like "Hey Siri"): tap the
mic, ask a question by voice, and PrimeSync **transcribes it, finds an answer, and speaks it back**
while showing the conversation on screen.

This first version answers a set of **pre-written questions** locally (no internet needed). The real
AI backend can be wired in later with a one-line change (see *Connecting your AI API* below).

## Which voice APIs it uses

| Capability | Used now (native, free) | Easy upgrade later (more natural) |
|---|---|---|
| **Speech-to-Text** (hear the user) | Apple `Speech` framework — `SFSpeechRecognizer` + `AVAudioEngine` | OpenAI Whisper, Google Cloud Speech-to-Text, Deepgram |
| **Text-to-Speech** (speak the answer) | Apple `AVFoundation` — `AVSpeechSynthesizer` | ElevenLabs, OpenAI TTS, Google Cloud TTS, Amazon Polly |

The Apple frameworks are free, run on-device, need no API key, and behave like Siri. The cloud
options sound more natural (closer to ChatGPT voice) but add cost, network, and latency.

## Requirements
- **Xcode 16 or newer** (the project uses file-system-synchronized groups).
- iOS 17+ device. **Use a real iPhone** — the microphone and Speech recognition are unreliable on the
  Simulator.

## How to run
1. Open **`PrimeSync.xcodeproj`** in Xcode.
2. Select the **PrimeSync** target → **Signing & Capabilities** → choose your **Team** (and change the
   Bundle Identifier from `com.primesync.app` to something unique if needed).
3. Plug in an iPhone, select it as the run destination, and press **Run** (⌘R).
4. On first launch, allow **Microphone** and **Speech Recognition** when prompted.
5. Tap **Start Talking** and try: *"What is the date today?"*, *"How are you?"*, *"Who is our PM?"*,
   *"What time is it?"* — the app shows the transcript and speaks the answer.

## How it works (architecture)
- **State machine:** `idle → listening → thinking → speaking → idle` (in `ConversationViewModel`).
- `Services/SpeechRecognizer.swift` — microphone → text (STT).
- `Services/SpeechSynthesizer.swift` — text → spoken audio (TTS).
- `Services/AIResponder.swift` — the "brain" protocol. `LocalAIResponder` (pre-written answers) is
  used now; `RemoteAIResponder` (your API) is ready for later.
- `Models/KnowledgeBase.swift` — **edit this file** to add or change the pre-written questions/answers.
- `Views/` — `ConversationView` (main screen), `VoiceOrbView` (animated orb), `MessageBubbleView`.

## Editing the pre-written questions
Open `Models/KnowledgeBase.swift` and edit the `entries` array. Each entry has keyword groups (if all
keywords in any group appear in what the user said, it matches) and an answer. Date and time answers
are generated live.

## Connecting your AI API (later)
1. Open `Services/RemoteAIResponder.swift` and set `endpoint`, the auth token, and adjust
   `RequestBody` / `ResponseBody` to match your API's JSON.
2. In `ViewModels/ConversationViewModel.swift`, change:
   ```swift
   private let responder: AIResponder = LocalAIResponder()
   ```
   to:
   ```swift
   private let responder: AIResponder = RemoteAIResponder()
   ```
   Nothing else changes — voice in, voice out, and the UI stay the same.

## Roadmap ideas
- Swap Apple TTS for ElevenLabs/OpenAI for a more natural voice (inside `SpeechSynthesizer`).
- Streaming answers, conversation history, and barge-in (interrupt while it's speaking).

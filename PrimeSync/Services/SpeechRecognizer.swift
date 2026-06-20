import Foundation
import Speech
import AVFoundation

/// Speech-to-Text using Apple's on-device `Speech` framework (`SFSpeechRecognizer`) fed by the live
/// microphone via `AVAudioEngine`. Free, no API key, works like Siri.
///
/// To swap in a cloud STT later (e.g. OpenAI Whisper), replace the internals of `start`/`stop` while
/// keeping `onPartialResult` / `onFinalResult` — the rest of the app won't change.
final class SpeechRecognizer {

    /// Called repeatedly with the latest transcription while the user speaks.
    var onPartialResult: ((String) -> Void)?
    /// Called once with the final transcription when recognition stops.
    var onFinalResult: ((String) -> Void)?
    /// Called if something goes wrong (permissions, audio, recognition).
    var onError: ((String) -> Void)?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var latestTranscript = ""

    /// Requests microphone + speech-recognition permission. Call once before the first recording.
    func requestAuthorization(completion: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { speechStatus in
            guard speechStatus == .authorized else {
                DispatchQueue.main.async { completion(false) }
                return
            }
            AVAudioApplication.requestRecordPermission { micGranted in
                DispatchQueue.main.async { completion(micGranted) }
            }
        }
    }

    /// Begins listening and transcribing. Results arrive via `onPartialResult`.
    func start() {
        // Reset any previous session.
        task?.cancel()
        task = nil
        latestTranscript = ""

        guard let recognizer, recognizer.isAvailable else {
            onError?("Speech recognition isn't available right now.")
            return
        }

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            onError?("Couldn't start the audio session.")
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            request.requiresOnDeviceRecognition = true
        }
        self.request = request

        let inputNode = audioEngine.inputNode
        task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                self.latestTranscript = result.bestTranscription.formattedString
                self.onPartialResult?(self.latestTranscript)
            }
            if error != nil || (result?.isFinal ?? false) {
                self.finish()
            }
        }

        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            self?.request?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            onError?("Couldn't start the microphone.")
            finish()
        }
    }

    /// Stops listening and delivers the final transcript via `onFinalResult`.
    func stop() {
        guard audioEngine.isRunning else { return }
        audioEngine.stop()
        request?.endAudio()
    }

    private func finish() {
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        request = nil
        task = nil

        // Release the audio session so the synthesizer can play cleanly.
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        onFinalResult?(latestTranscript)
    }
}

import Foundation
import Speech
import AVFoundation
import Combine

@MainActor
final class SpeechInputController: NSObject, ObservableObject {
    @Published var transcript: String = ""
    @Published var isListening = false
    @Published var isAvailable = false
    @Published var lastError: String?

    /// es-ES by default; switch to es-MX later if desired.
    var localeIdentifier: String = "es-ES"

    private var audioEngine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var recognizer: SFSpeechRecognizer?

    func prepare() async {
        let speechStatus = await withCheckedContinuation { (cont: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { cont.resume(returning: $0) }
        }
        let micGranted = await withCheckedContinuation { (cont: CheckedContinuation<Bool, Never>) in
            AVAudioSession.sharedInstance().requestRecordPermission { cont.resume(returning: $0) }
        }
        recognizer = SFSpeechRecognizer(locale: Locale(identifier: localeIdentifier))
        isAvailable = speechStatus == .authorized && micGranted && (recognizer?.isAvailable ?? false)
        if !isAvailable {
            lastError = "Microphone/speech unavailable — use keyboard"
        }
    }

    func toggle() {
        if isListening {
            stop()
        } else {
            start()
        }
    }

    func start() {
        guard isAvailable else {
            lastError = "Speech not available — type instead"
            return
        }
        stop()

        let engine = AVAudioEngine()
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true

        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            lastError = error.localizedDescription
            return
        }

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            req.append(buffer)
        }

        engine.prepare()
        do {
            try engine.start()
        } catch {
            lastError = error.localizedDescription
            return
        }

        audioEngine = engine
        request = req
        isListening = true

        task = recognizer?.recognitionTask(with: req) { [weak self] result, error in
            Task { @MainActor in
                guard let self else { return }
                if let result {
                    self.transcript = result.bestTranscription.formattedString
                }
                if error != nil || (result?.isFinal ?? false) {
                    self.stop()
                }
            }
        }
    }

    func stop() {
        audioEngine?.stop()
        audioEngine?.inputNode.removeTap(onBus: 0)
        request?.endAudio()
        task?.cancel()
        audioEngine = nil
        request = nil
        task = nil
        isListening = false
    }

    func consumeTranscript() -> String {
        let value = transcript
        transcript = ""
        return value
    }
}

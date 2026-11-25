import AVFoundation
import Speech
import SwiftUI
import UIKit

enum VisionTab: Hashable {
    case home, describe, text, depth, facetime, faces
}

final class VoiceCommands: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published private(set) var isEnabled = false

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let engine = AVAudioEngine()
    private let synthesizer = AVSpeechSynthesizer()
    private var tappedInput: AVAudioInputNode?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var captureID: UUID?
    private var restoreAudioSession: (() -> Void)?
    private var feedbackFinished: (() -> Void)?
    private var voiceOverMessage: String?

    override init() {
        super.init()
        synthesizer.usesApplicationAudioSession = false
        synthesizer.delegate = self
        NotificationCenter.default.addObserver(
            self, selector: #selector(announcementFinished(_:)),
            name: UIAccessibility.announcementDidFinishNotification, object: nil
        )
    }

    func toggle(open: @escaping (VisionTab) -> Void) {
        if isEnabled {
            stop(message: "Stopped listening")
            return
        }

        isEnabled = true
        let permissionID = UUID()
        captureID = permissionID
        Task { @MainActor in
            let speech = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
            }
            guard captureID == permissionID else { return }
            guard speech == SFSpeechRecognizerAuthorizationStatus.authorized else {
                stop(message: "Speech recognition permission is needed for voice control. You can still use the app controls.")
                return
            }

            let microphone: Bool
            if #available(iOS 17.0, *) {
                microphone = await AVAudioApplication.requestRecordPermission()
            } else {
                microphone = await withCheckedContinuation { continuation in
                    AVAudioSession.sharedInstance().requestRecordPermission {
                        continuation.resume(returning: $0)
                    }
                }
            }
            guard captureID == permissionID else { return }
            guard microphone else {
                stop(message: "Microphone permission is needed for voice control. You can still use the app controls.")
                return
            }
            announce("Listening") { [weak self] in self?.listen(open: open) }
        }
    }

    func stop(message: String? = nil) {
        isEnabled = false
        endCapture()
        feedbackFinished = nil
        voiceOverMessage = nil
        synthesizer.stopSpeaking(at: .immediate)
        if let message = message { announce(message) }
    }

    private func listen(open: @escaping (VisionTab) -> Void) {
        guard isEnabled else { return }
        guard let recognizer = recognizer, recognizer.isAvailable else {
            stop(message: "Speech recognition is currently unavailable.")
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        request.shouldReportPartialResults = true
        request.taskHint = .search
        let session = AVAudioSession.sharedInstance()
        let category = session.category
        let mode = session.mode
        let options = session.categoryOptions
        restoreAudioSession = {
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            try? session.setCategory(category, mode: mode, options: options)
        }

        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .mixWithOthers])
            try session.setActive(true)
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                stop(message: "The microphone is currently unavailable.")
                return
            }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }
            tappedInput = input
            let id = UUID()
            captureID = id
            try engine.start()
            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                DispatchQueue.main.async {
                    guard let self = self, self.captureID == id else { return }
                    let phrase = result?.bestTranscription.formattedString ?? ""
                    if self.handle(phrase, open: open) { return }
                    if error != nil || result?.isFinal == true {
                        self.stop(message: "Listening ended. Use the microphone button on Home to start again.")
                    }
                }
            }
        } catch {
            stop(message: "The microphone is currently unavailable.")
        }
    }

    private func endCapture() {
        if let input = tappedInput {
            engine.stop()
            input.removeTap(onBus: 0)
            tappedInput = nil
        }
        captureID = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        restoreAudioSession?()
        restoreAudioSession = nil
    }

    private func handle(_ transcription: String, open: @escaping (VisionTab) -> Void) -> Bool {
        let phrase = transcription.lowercased()
            .replacingOccurrences(of: "’", with: "'")
            .trimmingCharacters(in: .punctuationCharacters.union(.whitespacesAndNewlines))
        let tab: VisionTab
        let message: String
        switch phrase {
        case "read text", "read": (tab, message) = (.text, "Opening text reader")
        case "describe", "what's in front of me": (tab, message) = (.describe, "Opening scene description")
        case "depth", "how far": (tab, message) = (.depth, "Opening depth perception")
        case "faces", "who is this": (tab, message) = (.faces, "Opening facial recognition")
        case "home": (tab, message) = (.home, "Going home")
        case "stop listening":
            stop(message: "Stopped listening")
            return true
        default:
            return false
        }

        // Pause the microphone so the spoken confirmation cannot become a command.
        endCapture()
        announce(message) { [weak self] in
            open(tab)
            self?.listen(open: open)
        }
        return true
    }

    private func announce(_ message: String, then completion: (() -> Void)? = nil) {
        feedbackFinished = completion
        let voiceOver = UIAccessibility.isVoiceOverRunning
        voiceOverMessage = voiceOver ? message : nil
        UIAccessibility.post(notification: .announcement, argument: message)
        if !voiceOver {
            synthesizer.speak(AVSpeechUtterance(string: message))
        }
    }

    @objc private func announcementFinished(_ notification: Notification) {
        guard let message = voiceOverMessage,
              notification.userInfo?[UIAccessibility.announcementStringValueUserInfoKey] as? String == message
        else { return }
        voiceOverMessage = nil
        finishFeedback()
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finishFeedback()
    }

    private func finishFeedback() {
        let completion = feedbackFinished
        feedbackFinished = nil
        completion?()
    }
}

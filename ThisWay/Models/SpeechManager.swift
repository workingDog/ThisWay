//
//  SpeechManager.swift
//  ThisWay
//
//  Created by Ringo Wathelet on 2026/12/07.
//
import SwiftUI
import Speech
import AVFoundation


@MainActor
@Observable
final class SpeechManager {
    var isListening = false
    var transcript = ""
    var error: String?
    
    private var recordingTask: Task<Void, Never>?
    
    func toggle() {
        if isListening {
            stop()
        } else {
            start()
        }
    }
    
    func start() {
        guard recordingTask == nil else { return }
        
        transcript = ""
        error = nil
        isListening = true
        
        recordingTask = Task {
            await runSession()
        }
    }
    
    func stop() {
        isListening = false
        recordingTask?.cancel()
    }
    
    private func runSession() async {
        var finalTranscript = ""
        
        do {
            guard await AVCaptureDevice.requestAccess(for: .audio) else {
                throw SpeechError.microphonePermission
            }
            
            guard let locale = await DictationTranscriber.supportedLocale(equivalentTo: Locale.current) else {
                throw SpeechError.unsupportedLocale
            }
            
            let preset = DictationTranscriber.Preset.progressiveLongDictation
            var reportingOptions = preset.reportingOptions
            reportingOptions.remove(.volatileResults)
            
            let transcriber = DictationTranscriber(
                locale: locale,
                contentHints: preset.contentHints,
                transcriptionOptions: preset.transcriptionOptions,
                reportingOptions: reportingOptions,
                attributeOptions: preset.attributeOptions
            )
            
            let modules: [any SpeechModule] = [transcriber]
            
            if let request = try await AssetInventory.assetInstallationRequest(supporting: modules) {
                try await request.downloadAndInstall()
            }
            
            try Task.checkCancellation()
            
            guard let device = AVCaptureDevice.default(.microphone, for: .audio, position: .unspecified) else {
                throw SpeechError.microphoneUnavailable
            }

            let provider = try await CaptureInputSequenceProvider.providerWithSession(
                from: device,
                compatibleWith: modules
            )
            let capture = CaptureSessionController(provider.captureSession)
            await capture.start()
            
            defer {
                Task {
                    await capture.stop()
                }
            }
            
            let analyzer = SpeechAnalyzer(modules: modules)
            
            try await withThrowingTaskGroup(of: String.self) { group in
                
                // Task 1: Capture and analyse audio
                group.addTask {
                    let lastAudioTime = try await analyzer.analyzeSequence(provider.analyzerInputs)
                    if let lastAudioTime {
                        try await analyzer.finalizeAndFinish(through: lastAudioTime)
                    } else {
                        await analyzer.cancelAndFinishNow()
                    }
                    return ""
                }
                
                // Task 2: Receive transcription results
                group.addTask {
                    try await withTaskCancellationShield {
                        var text = ""
                        for try await result in transcriber.results {
                            text += String(result.text.characters)
                        }
                        return text
                    }
                }
                
                for try await result in group {
                    if !result.isEmpty {
                        finalTranscript = result
                    }
                }
            }
            
            await capture.stop()
            
        } catch is CancellationError {
            // Normal when the user presses the microphone button to stop.
        } catch {
            self.error = error.localizedDescription
        }
        
        // Publish the final transcription only after recognition has finished.
        isListening = false
        transcript = finalTranscript.trim()
        recordingTask = nil
    }
    
    private enum SpeechError: LocalizedError {
        case microphonePermission
        case unsupportedLocale
        case microphoneUnavailable
        
        var errorDescription: String? {
            switch self {
            case .microphonePermission: "Microphone permission denied."
            case .unsupportedLocale: "Speech recognition is not available for this language."
            case .microphoneUnavailable: "No microphone is available."
            }
        }
    }
    
    private actor CaptureSessionController {
        private let session: AVCaptureSession
        
        init(_ session: AVCaptureSession) {
            self.session = session
        }
        
        func start() {
            session.startRunning()
        }
        
        func stop() {
            session.stopRunning()
        }
    }
}


//
//  AudioProcessor.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 4/4/26.
//

import UIKit
import Speech

class AudioProcessor: NSObject {

    // MARK: Private
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    
    var isListening: Bool = false

    var recognitionTaskCompletion: ((SFSpeechRecognitionResult?,Error?) -> Void)?
    var audioBufferLevel: ((_ level: Float)-> Void)?
    // MARK: - Setup

    func setupSpeechRecognizer() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        speechRecognizer?.defaultTaskHint = .dictation
    }

    func requestPermissions(completion:@escaping(_ status: Bool )-> Void) {
        
        var isAuthorized = true
        
        let dispatchGroup = DispatchGroup()
        
        dispatchGroup.enter()
        
        SFSpeechRecognizer.requestAuthorization { status in
            switch status {
            case .authorized:
                isAuthorized = isAuthorized && true
            default:
                isAuthorized = isAuthorized && false
            }
            
            dispatchGroup.leave()
        }
        
        dispatchGroup.enter()

        AVAudioApplication.requestRecordPermission { success in
            
            isAuthorized = isAuthorized && success
            dispatchGroup.leave()
            
        }
        
        dispatchGroup.notify(queue: .main) {
            completion(isAuthorized)
        }

    }
    
    func stopListening() {
        guard isListening else { return }
        audioEngine.stop()
        recognitionRequest?.endAudio()

        isListening = false

    }
    
    func startAudioRecognizer() throws{
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else { throw CalculatorError.recognitionFailed("Could not create request") }
        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self else { return }

            if let result {
                print("transcribed: \(result.bestTranscription.formattedString)")
                recognitionTaskCompletion?(result,error)
                
                if result.isFinal {
                    self.stopListening()
                }
            }
            if let error {
                // Ignore cancellation errors
                let nsErr = error as NSError
                if nsErr.code != 301 && nsErr.domain != "kAFAssistantErrorDomain" {
//                        self.errorMessage = error.localizedDescription
                }
                self.stopListening()
                recognitionTaskCompletion?(result,error)

            }
            
            
        }
        
    }
    
    func startAudioEngine() throws {
        // Cancel any previous task
        recognitionTask?.cancel()
        recognitionTask = nil

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            guard let self else {
                return
            }
            
            recognitionRequest?.append(buffer)

            // Compute audio level
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frames = Int(buffer.frameLength)
            let rms = sqrt((0..<frames).reduce(0.0) { $0 + Double(channelData[$1] * channelData[$1]) } / Double(frames))
            audioBufferLevel?( Float(min(rms * 20, 1.0)))

        }

        audioEngine.prepare()
        try audioEngine.start()
        try startAudioRecognizer()
    }
    
}

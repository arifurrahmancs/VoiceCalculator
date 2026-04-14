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
    typealias RecognizedText = (fullText: String,newText: String)
    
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
        guard isListening || audioEngine.isRunning else { return }

        // Stop audio engine and remove taps
        audioEngine.stop()
        if audioEngine.inputNode.numberOfInputs > 0 {
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        
        // Deactivate audio session if active
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setActive(false, options: .notifyOthersOnDeactivation)
        } catch {
            // Swallow errors during cleanup
        }

        stopRecognition()
        
        isListening = false
    }
    
    /// Completely clears the current speech recognition pipeline and audio session.
    func stopRecognition() {

        // End and nil out the request
        recognitionRequest?.endAudio()
        recognitionRequest = nil

        // Cancel and nil out the task
        recognitionTask?.cancel()
        recognitionTask = nil

    }
    
    var lastSegmentCount = 0
    
    func startAudioRecognizer() throws{
        // Clear any previous recognition state to avoid residual results
        stopRecognition()
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        guard let recognitionRequest else { throw CalculatorError.recognitionFailed("Could not create request") }
        recognitionRequest.shouldReportPartialResults = true

        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self else { return }

            guard let result = result else {
                if let error {
                    // Ignore cancellation errors
                    let nsErr = error as NSError
                    if nsErr.code != 301 && nsErr.domain != "kAFAssistantErrorDomain" {
    //                        self.errorMessage = error.localizedDescription
                    }
                    self.stopListening()
                    recognitionTaskCompletion?(nil,error)

                }
                return
            }

            let segments = result.bestTranscription.segments

            if segments.count > lastSegmentCount {
                let newSegments = segments[lastSegmentCount...]
                let newText = newSegments.map { $0.substring }.joined(separator: " ")
                
                let bestTranscription = result.bestTranscription.formattedString
                
                recognitionTaskCompletion?(result,error)
                
                for i in lastSegmentCount..<segments.count {
                    let prevSeg = (i > 0 && (i - 1) < segments.count) ? segments[i - 1].substring : ""
                    print("segment \(i - 1):: \(prevSeg); \(i):: \(segments[i].substring)")
                }
                
                print("New text \(segments.count - lastSegmentCount):", newText)
                print("full text:", bestTranscription)

                
            }
            lastSegmentCount = segments.count
            
            
            if result.isFinal {
                self.stopListening()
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
        
        // Ensure no previous tap remains
        try? AVAudioSession.sharedInstance().setActive(true, options: [])
        if inputNode.outputFormat(forBus: 0).channelCount > 0 {
            inputNode.removeTap(onBus: 0)
        }
        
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

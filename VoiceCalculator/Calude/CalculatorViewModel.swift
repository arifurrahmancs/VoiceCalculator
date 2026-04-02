import Foundation
import Speech
import AVFoundation
import Combine
import SwiftUI

// MARK: - Data Models

struct CalcEntry: Identifiable {
    let id = UUID()
    let expression: String   // e.g. "12 + 7"
    let result: Double
    let timestamp: Date

    var formattedResult: String {
        if result.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", result)
        }
        return String(format: "%.4g", result)
    }
}

enum CalculatorError: LocalizedError {
    case permissionDenied
    case recognitionFailed(String)
    case parseError(String)
    case divisionByZero

    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Microphone permission denied. Please enable in Settings."
        case .recognitionFailed(let msg):
            return "Recognition failed: \(msg)"
        case .parseError(let text):
            return "Could not parse: \"\(text)\". Try saying something like \"twelve plus seven\"."
        case .divisionByZero:
            return "Cannot divide by zero."
        }
    }
}

// MARK: - ViewModel

@MainActor
class CalculatorViewModel: ObservableObject {

    // MARK: Published State
    @Published var transcribedText: String = ""
    @Published var currentExpression: String = ""
    @Published var currentResult: String = ""
    @Published var entries: [CalcEntry] = []
    @Published var isListening: Bool = false
    @Published var errorMessage: String? = nil
    @Published var speechPermissionGranted: Bool = false
    @Published var audioLevel: Float = 0.0
    @Published var statusMessage: String = "Tap 'Listen' to start"

    // MARK: Private
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private var audioLevelTimer: Timer?

    init() {
        setupSpeechRecognizer()
        requestPermissions()
    }

    // MARK: - Setup

    private func setupSpeechRecognizer() {
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
        speechRecognizer?.defaultTaskHint = .dictation
    }

    func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                switch status {
                case .authorized:
                    self?.speechPermissionGranted = true
                    self?.statusMessage = "Ready — tap 'Listen'"
                default:
                    self?.speechPermissionGranted = false
                    self?.errorMessage = CalculatorError.permissionDenied.errorDescription
                    self?.statusMessage = "Permission required"
                }
            }
        }
        AVAudioApplication.requestRecordPermission { success in
            
        }

    }

    // MARK: - Recording

    func startListening() {
        guard !isListening else { return }
        guard speechPermissionGranted else {
            errorMessage = CalculatorError.permissionDenied.errorDescription
            return
        }

        clearError()
        transcribedText = ""
        currentExpression = ""
        currentResult = ""

        do {
            try startAudioEngine()
            isListening = true
            statusMessage = "Listening…"
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func stopListening() {
        guard isListening else { return }
        audioEngine.stop()
        recognitionRequest?.endAudio()
        audioLevelTimer?.invalidate()
        audioLevelTimer = nil
        isListening = false
        audioLevel = 0
        statusMessage = transcribedText.isEmpty ? "Ready — tap 'Listen'" : "Processing…"
    }

    private func startAudioEngine() throws {
        // Cancel any previous task
        recognitionTask?.cancel()
        recognitionTask = nil

        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest else { throw CalculatorError.recognitionFailed("Could not create request") }
        recognitionRequest.shouldReportPartialResults = true

        let inputNode = audioEngine.inputNode
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self else { return }
            Task { @MainActor in
                if let result {
                    self.transcribedText = result.bestTranscription.formattedString
                    if result.isFinal {
                        self.processTranscription(self.transcribedText)
                        self.stopListening()
                    }
                }
                if let error {
                    // Ignore cancellation errors
                    let nsErr = error as NSError
                    if nsErr.code != 301 && nsErr.domain != "kAFAssistantErrorDomain" {
                        self.errorMessage = error.localizedDescription
                    }
                    self.stopListening()
                }
            }
        }

        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)

            // Compute audio level
            guard let channelData = buffer.floatChannelData?[0] else { return }
            let frames = Int(buffer.frameLength)
            let rms = sqrt((0..<frames).reduce(0.0) { $0 + Double(channelData[$1] * channelData[$1]) } / Double(frames))
            Task { @MainActor [weak self] in
                self?.audioLevel = Float(min(rms * 20, 1.0))
            }
        }

        audioEngine.prepare()
        try audioEngine.start()
    }

    // MARK: - Expression Parsing

    func processTranscription(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let normalized = normalizeText(text)
        currentExpression = normalized

        do {
            let value = try evaluate(normalized)
            currentResult = formatNumber(value)
            statusMessage = "Result ready"
            addEntry(expression: normalized, result: value)
        } catch CalculatorError.divisionByZero {
            currentResult = "Error"
            errorMessage = CalculatorError.divisionByZero.errorDescription
            statusMessage = "Math error"
        } catch {
            errorMessage = CalculatorError.parseError(text).errorDescription
            currentResult = ""
            statusMessage = "Could not parse — try again"
        }
    }

    /// Converts spoken text to a math expression string
    private func normalizeText(_ raw: String) -> String {
        var t = raw.lowercased()

        // Number words → digits
        let wordMap: [(String, String)] = [
            ("zero", "0"), ("one", "1"), ("two", "2"), ("three", "3"), ("four", "4"),
            ("five", "5"), ("six", "6"), ("seven", "7"), ("eight", "8"), ("nine", "9"),
            ("ten", "10"), ("eleven", "11"), ("twelve", "12"), ("thirteen", "13"),
            ("fourteen", "14"), ("fifteen", "15"), ("sixteen", "16"), ("seventeen", "17"),
            ("eighteen", "18"), ("nineteen", "19"), ("twenty", "20"), ("thirty", "30"),
            ("forty", "40"), ("fifty", "50"), ("sixty", "60"), ("seventy", "70"),
            ("eighty", "80"), ("ninety", "90"), ("hundred", "00"), ("thousand", "000"),
        ]
        for (word, digit) in wordMap {
            t = t.replacingOccurrences(of: "\\b\(word)\\b", with: digit, options: .regularExpression)
        }

        // Operators
        let opMap: [(String, String)] = [
            ("plus", "+"), ("add", "+"), ("and", "+"),
            ("minus", "-"), ("subtract", "-"), ("take away", "-"),
            ("times", "*"), ("multiplied by", "*"), ("multiply", "*"), ("x", "*"),
            ("divided by", "/"), ("divide by", "/"), ("over", "/"), ("divide", "/"),
            ("modulo", "%"), ("mod", "%"),
            ("point", "."), ("dot", "."),
        ]
        for (word, op) in opMap {
            t = t.replacingOccurrences(of: "\\b\(word)\\b", with: " \(op) ", options: .regularExpression)
        }

        // Clean up whitespace
        t = t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)

        // Remove stray non-math characters
        t = t.components(separatedBy: CharacterSet(charactersIn: "0123456789+-*/.% ").inverted).joined()
        t = t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)

        return t
    }

    /// Simple recursive-descent evaluator
    private func evaluate(_ expr: String) throws -> Double {
        let tokens = tokenize(expr)
        var idx = 0
        let result = try parseAddSub(tokens, &idx)
        if idx < tokens.count { throw CalculatorError.parseError(expr) }
        return result
    }

    private func tokenize(_ expr: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        for ch in expr {
            if ch.isWhitespace {
                if !current.isEmpty { tokens.append(current); current = "" }
            } else if "+-*/%".contains(ch) {
                if !current.isEmpty { tokens.append(current); current = "" }
                tokens.append(String(ch))
            } else {
                current.append(ch)
            }
        }
        if !current.isEmpty { tokens.append(current) }
        return tokens
    }

    private func parseAddSub(_ tokens: [String], _ idx: inout Int) throws -> Double {
        var left = try parseMulDiv(tokens, &idx)
        while idx < tokens.count, tokens[idx] == "+" || tokens[idx] == "-" {
            let op = tokens[idx]; idx += 1
            let right = try parseMulDiv(tokens, &idx)
            left = op == "+" ? left + right : left - right
        }
        return left
    }

    private func parseMulDiv(_ tokens: [String], _ idx: inout Int) throws -> Double {
        var left = try parseUnary(tokens, &idx)
        while idx < tokens.count, ["*", "/", "%"].contains(tokens[idx]) {
            let op = tokens[idx]; idx += 1
            let right = try parseUnary(tokens, &idx)
            if (op == "/" || op == "%") && right == 0 { throw CalculatorError.divisionByZero }
            switch op {
            case "*": left *= right
            case "/": left /= right
            case "%": left = left.truncatingRemainder(dividingBy: right)
            default: break
            }
        }
        return left
    }

    private func parseUnary(_ tokens: [String], _ idx: inout Int) throws -> Double {
        if idx < tokens.count && tokens[idx] == "-" {
            idx += 1
            return -(try parseAtom(tokens, &idx))
        }
        if idx < tokens.count && tokens[idx] == "+" { idx += 1 }
        return try parseAtom(tokens, &idx)
    }

    private func parseAtom(_ tokens: [String], _ idx: inout Int) throws -> Double {
        guard idx < tokens.count else { throw CalculatorError.parseError("Unexpected end") }
        let tok = tokens[idx]; idx += 1
        guard let val = Double(tok) else { throw CalculatorError.parseError(tok) }
        return val
    }

    // MARK: - Entry Management

    func addEntry(expression: String, result: Double) {
        let entry = CalcEntry(expression: expression, result: result, timestamp: Date())
        entries.append(entry)
    }

    func deleteEntry(_ entry: CalcEntry) {
        entries.removeAll { $0.id == entry.id }
    }

    func deleteEntries(at offsets: IndexSet) {
        entries.remove(atOffsets: offsets)
    }

    func clearAll() {
        entries.removeAll()
        transcribedText = ""
        currentExpression = ""
        currentResult = ""
        errorMessage = nil
        statusMessage = "Cleared — tap 'Listen'"
    }

    func clearError() {
        errorMessage = nil
    }

    // MARK: - Computed Values

    var total: Double {
        entries.reduce(0) { $0 + $1.result }
    }

    var formattedTotal: String {
        formatNumber(total)
    }

    private func formatNumber(_ n: Double) -> String {
        if n.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", n)
        }
        return String(format: "%.6g", n)
    }
}

import Foundation
import Combine
import SwiftUI
import Speech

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
class VoiceCalculatorViewModel: ObservableObject {

    let LOW_CONFIDENT_SEGMENT_NO = 2
    
    let calViewModel = CalViewModel()
    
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
    @Published var selectedTab: ContentView.Tab = .listen{
        didSet{
            
            switch selectedTab {
            case .listen:
                
                if isListening {
                    stopListening()
                } else {
                    startListening()
                }
                
            case .read:
                break
            case .clear:
                break

            case .delete:
                break

            case .equals:
                break

            }
            
        }
    }

    let audioProcessor = AudioProcessor()
    let evaluator = Evaluator()
    
    init() {
        
        calViewModel.expressionTextDidChanged = expressionTextDidChanged
        calViewModel.displayedValueDidChanged = displayValueDidChanged
        
        audioProcessor.setupSpeechRecognizer()
        audioProcessor.requestPermissions(completion: {[weak self] success in
        
            DispatchQueue.main.async {
                switch success {
                case true:
                    self?.speechPermissionGranted = true
                    self?.statusMessage = "Ready — tap 'Listen'"
                default:
                    self?.speechPermissionGranted = false
                    self?.errorMessage = CalculatorError.permissionDenied.errorDescription
                    self?.statusMessage = "Permission required"
                }
            }
            
        })
    }

    func expressionTextDidChanged() -> Void {
        print("\(calViewModel.expressionAttributedString)")
    }
    
    func displayValueDidChanged() -> Void {
        if !calViewModel.shouldShowResult || !GROUP_USERDEFAULTS.bool(forKey: REAL_TIME_RESULT){
        }else{
        }
        print("\(calViewModel.displayedValue.toSimpleNumericString(for: .fullDisplay))")

    }

    
    // MARK: - Recording
    private var currentOperatorSegmentIndex = 0
    private var lowConfidenceSegmentIndex = 0

    private var lastSegmentNo = 0
    private var lowConfidentSegmentTexts = [String]()
    private var currentNumber = ""
    private var currentOperator = ""
    
    private var removeCountOnNextRecognition = 0
    private var elementEntryCount = 0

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
            audioProcessor.recognitionTaskCompletion = {[weak self] result,error in
                
                guard let self, let result, error == nil else{
                    print("Error: \(error!.localizedDescription)")
                    return
                }
                
//                for segment in lowConfidentSegmentTexts {
//                    for text in segment{
//                        self.calViewModel.buttonPressed = .other(.delete)
//                    }
//                }
//                
//                (confidentSegmentNo..<lastSegmentNo).forEach { i in
//                    self.deleteEntries(at: IndexSet(self.confidentSegmentNo..<self.lastSegmentNo))
//                }
                
                for _ in 0..<elementEntryCount{
                    calViewModel.buttonPressed = .other(.delete)
                }
                
                let segments = result.bestTranscription.segments
                elementEntryCount = 0
                
                var elementCount = 1
                var lastDigitElementCount = 0
                var checked = false
                
                for i in (lowConfidenceSegmentIndex)..<segments.count {
                    
                    if checked == false, (segments.count - i) <= LOW_CONFIDENT_SEGMENT_NO{
                        checked = true
                        if calViewModel.currentExpressionState != .zero{
                            
                            elementCount = calViewModel.expressionElements.count
                            lastDigitElementCount = calViewModel.expressionElements.last?.count ?? 0
                            
                        }
                        
                    }
                    
                    let text = segments[i].substring
                    let mathText = evaluator.normalizeText(text)
                    
                    if mathText.isEmpty == false{
                        
                        for key in mathText{
                            if let button = CalButton.generate(with: String(key)){
                                
                                if case .digit(let number) = button {
                                    currentNumber += button.rawValue
                                    calViewModel.buttonPressed = button
                                }else if case .function(let calFunction) = button {
                                    calViewModel.buttonPressed = button
                                    currentOperatorSegmentIndex = i
                                }
                                
                            }
                        }

                        
//                        insert(equation: mathText)
//                        
//                        let ans = calViewModel.displayedValue.toSimpleNumericString(for: .fullDisplay)
//                        
//                        addEntry(expression: mathText, result: Double(ans) ?? 0)
                    }
                }
                
                elementEntryCount = calViewModel.expressionElements.count - elementCount
                elementEntryCount += (calViewModel.expressionElements.last?.count ?? 0) - lastDigitElementCount
                lowConfidenceSegmentIndex = segments.count - LOW_CONFIDENT_SEGMENT_NO
                lowConfidenceSegmentIndex = lowConfidenceSegmentIndex < 0 ? 0 : lowConfidenceSegmentIndex
                lastSegmentNo = segments.count
                print("lowConfidenceSegmentIndex: \(lowConfidenceSegmentIndex) elementEntryCount: \(elementEntryCount)")

                DispatchQueue.main.async {
                    
                    self.transcribedText = self.calViewModel.expressionText
//                    self.processTranscription(self.transcribedText)
                    
//                    print("transcribed text: \(self.transcribedText)")
                }

            }
            
            audioProcessor.audioBufferLevel = {[weak self] level in
            
                DispatchQueue.main.async {
//                    self?.audioLevel = level
                }
                
            }
            
            try audioProcessor.startAudioEngine()
            isListening = true
            statusMessage = "Listening…"
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func insert(equation: String){
        
        var noKey = ""
        for key in equation{
            
            if key == " "{
                continue
            }
            
            if noKey.isEmpty == false{
                let tempKey = noKey + String(key)
                
                if let button = CalButton.generate(with: tempKey){
                    calViewModel.buttonPressed = button
                    noKey = ""
                    continue
                }
            }
            
            if let button = CalButton.generate(with: String(key)){
                calViewModel.buttonPressed = button
            }else{
                noKey.append(key)
            }
        }
        
    }
    
    func stopListening() {
        guard isListening else { return }
        
        audioProcessor.stopListening()

        isListening = false
        audioLevel = 0
        statusMessage = transcribedText.isEmpty ? "Ready — tap 'Listen'" : "Processing…"
    }

   

    // MARK: - Expression Parsing

    func processTranscription(_ text: String) {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        let normalized = evaluator.normalizeText(text)
        currentExpression = normalized

        do {
            let value = try evaluator.evaluate(normalized)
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
//        formatNumber(total)
        let ans = calViewModel.displayedValue.toSimpleNumericString(for: .fullDisplay)
        return ans
    }

    private func formatNumber(_ n: Double) -> String {
        if n.truncatingRemainder(dividingBy: 1) == 0 {
            return String(format: "%.0f", n)
        }
        return String(format: "%.6g", n)
    }
}

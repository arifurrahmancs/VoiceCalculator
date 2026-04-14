//
//  CalculatorViewModel.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 12/2/25.
//  Copyright © 2025 Arifur Rahman. All rights reserved.
//

import SwiftUI

enum CalStatus {
    case zero
    case normal
    case error

    @MainActor var colour: Color {
        switch self {
        case .zero:
                .gray
        case .normal:
                .black
        case .error:
                .red
        }
    }
}

enum CalMode {
    case normal
    case alternate
    case full
}

typealias CalButtonMappings = [CalButton : CalButton]
typealias CalVariableValueDict = [CalVariable : CalMaxPrecisionNumber]

final class CalViewModel : NSObject {
    enum ExpressionState: Equatable {
        case zero
        case properNumber
        case signNumber
        case modifiedNumber
        case variable
        case openParenthesis
        case closeParenthesis
        case leftFunction
        case middleFunction
        case rightFunction
    }

    var expressionTextDidChanged : (()->Void)?
    var displayedValueDidChanged : (()->Void)?
    var variableValueDictDidChanged : (()->Void)?
    var textDisplayStatusDidChanged : (()->Void)?
    var textDisplayHintDidChanged : (()->Void)?
    var buttonDisplayViewModeDidChanged : (()->Void)?

    var expressionText: String = "0"{
        didSet{
            expressionTextDidChanged?()
        }
    }
    
    var expressionAttributedString: NSMutableAttributedString{
        return expressionElements.toExpressionAttributedString(fontSize: 50)
    }
    var displayedValue: CalMaxPrecisionNumber = 0{
        didSet{
            displayedValueDidChanged?()
        }
    }
    var variableValueDict: CalVariableValueDict = CalVariable.defaultVariableValueDict{
        didSet{
            variableValueDictDidChanged?()
        }
    }
    var textDisplayStatus: CalStatus = .zero{
        didSet{
            textDisplayHintDidChanged?()
        }
    }
    var textDisplayHint: String? = nil{
        didSet{
            textDisplayHintDidChanged?()
        }
    }
    var buttonDisplayViewMode: CalMode = .normal{
        didSet{
            buttonDisplayViewModeDidChanged?()
        }
    }
    
    var buttonLongPressed: CalButton? {
        didSet {
            guard
                let button = buttonLongPressed,
                let mapping = button.longPressMapping
            else {
                return
            }

            buttonPressed = mapping
        }
    }
    
    var buttonPressed: CalButton? {
        didSet {
            switch (buttonPressed, currentExpressionState) {
            case (.modifier(.decimal), .openParenthesis), (.modifier(.decimal), .leftFunction), (.modifier(.decimal), .middleFunction):
                simulate(buttonPresses: [.digit(.zero), .modifier(.decimal)])
            case (.function(.middle(.subtract)), .zero), (.function(.middle(.subtract)), .openParenthesis), (.function(.middle(.subtract)), .leftFunction), (.function(.middle(.subtract)), .middleFunction):
                modifiedButtonPressed = .function(.left(.negate))
            case (.function(.left(.sqrt)), .properNumber), (.function(.left(.sqrt)), .variable), (.function(.left(.sqrt)), .closeParenthesis), (.function(.left(.sqrt)), .rightFunction):
                                
                expressionElements.insert( CalButton.function(.left(.sqrt)).rawValue, at: expressionElements.count - 1)
            case (.function(.left), .properNumber):
                simulate(
                    buttonPresses: [
                        .function(.middle(.multiply)),
                        buttonPressed!
                    ]
                )
                
            case (.convenience(let convenience), _):
                switch convenience {
                case .fraction:
                    simulate(
                        buttonPresses: [
                            .parenthesis(.open),
                            .digit(.one),
                            .function(.middle(.divide))
                        ]
                    )
                case .square:
                    simulate(
                        buttonPresses: [
                            .function(.middle(.exponent)),
                            .digit(.two)
                        ]
                    )
                case .qube:
                    simulate(
                        buttonPresses: [
                            .function(.middle(.exponent)),
                            .digit(.three)
                        ]
                    )
                case .xPowerY:
                    break
                case .ePowerY:
                    
                    guard currentExpressionState == .properNumber else { return }
                    
                    var lastNumber = ""
                    
                    lastNumber = expressionElements.last ?? ""
                    for digit in lastNumber{
                        goToDelete()
                    }
                    
                    var buttonPresses: [CalButton] = [
                        .signNumber(.epsilon),
                        .function(.middle(.exponent))
                    ]
                    
                    for digit in lastNumber{
                        if let digit = CalDigit(rawValue: String(digit)){
                            buttonPresses.append(.digit(digit))
                        }
                    }
                    
                    simulate(buttonPresses: buttonPresses)

                    break
                case .xRooty:
                    break
                case .plusMinus:
                    guard currentExpressionState == .properNumber else { return }
                    
                    let negateIndex = (expressionElements.count - 2)
                    
                    if negateIndex < 0{
                        expressionElements.insert( CalButton.function(.left(.negate)).rawValue, at: expressionElements.count - 1)
                    }
                    else if expressionElements[negateIndex] == CalButton.function(.middle(.add)).rawValue{
                        expressionElements[negateIndex] = CalButton.function(.middle(.subtract)).rawValue

                    }
                    else if expressionElements[negateIndex] == CalButton.function(.middle(.subtract)).rawValue{
                        expressionElements[negateIndex] = CalButton.function(.middle(.add)).rawValue

                    }else if expressionElements[negateIndex] != CalButton.function(.left(.negate)).rawValue{
                        expressionElements.insert( CalButton.function(.left(.negate)).rawValue, at: expressionElements.count - 1)
                    }
                    else{
                        expressionElements.remove(at: negateIndex)
                    }
                    
                    break
                }
            case (.other(let other), _):
                switch other {
                case .alternate:
                    buttonDisplayViewMode = buttonDisplayViewMode == .alternate ? .normal : .alternate
                case .clear:
                    goToZero()
                case .delete:
                    goToDelete()
                case .equal:
                    variableValueDict[.answer] = valueStack.peek() ?? currentValue
                    expressionElements = expressionElements + []
                    goToResult()
                case .set:
                    variableValueDict[.memory] = valueStack.peek() ?? currentValue
                    expressionElements = expressionElements + []
                case .degree:
                    CalArithmeticExpression.isDegreeSelected.toggle()
                }
            default:
                modifiedButtonPressed = buttonPressed
            }
        }
    }
    internal var modifiedButtonPressed: CalButton? {
        didSet {
            guard let modifiedButtonPressed else { return }
            transferFunction?(modifiedButtonPressed)
        }
    }

    private let generator = CalGenerator()

    private var valueStack: Stack<CalMaxPrecisionNumber> = Stack(from: [0])
    private var currentValue: CalMaxPrecisionNumber = 0 {
        didSet {
            displayedValue = valueStack.peek() ?? currentValue
        }
    }
    
    var shouldShowResult : Bool{
        return lastMappedElements != .defaultList && expressionElements != .defaultList
    }
    
    private var lastMappedElements: CalExpressionList = .defaultList
    private(set) var expressionElements: CalExpressionList = .defaultList {
        didSet {
            guard !expressionElements.isEmpty else { return }

            expressionText = expressionElements.toExpressionString()

            var mappedElements: [String] = expressionElements.map({ element in
                switch CalVariable(rawValue: element) {
                case .some(let variable):
                    return String(variableValueDict[variable, default: 0])
                case .none:
                    return element
                }
            })

            // Soft balance the parentheses so that users can preview the current value
            mappedElements += Array(repeating: CalButton.parenthesis(.close).rawValue, count: parenBalance)

            let nextValue: CalMaxPrecisionNumber = {
                do {
                    textDisplayHint = nil
                    return try generator.startGenerator(with: mappedElements).value.evaluate()
                } catch CalArithmeticExpression.ExpressionError.nan(let hint) {
                    textDisplayHint = hint
                } catch let error {
                    print(error.localizedDescription)
                }

                return .nan
            }()

            let mappedExpressionString = mappedElements.toExpressionString()
            let lastMappedExpressionString = lastMappedElements.toExpressionString()

            if nextValue.isNaN {
                textDisplayStatus = .error
            } else if currentExpressionState == .zero {
                textDisplayStatus = .zero
            } else {
                textDisplayStatus = .normal
            }

            if mappedExpressionString == "0" {
                valueStack = Stack<CalMaxPrecisionNumber>(from: [0])
            } else if !currentValue.isNaN && mappedExpressionString.count < lastMappedExpressionString.count {
                valueStack.pop()
            } else if !nextValue.isNaN && mappedExpressionString.count >= lastMappedExpressionString.count && mappedExpressionString != lastMappedExpressionString {
                valueStack.push(nextValue)
            }

            currentValue = nextValue
            lastMappedElements = mappedElements
        }
    }

    private var lastExpressionState: ExpressionState = .zero
    internal var currentExpressionState: ExpressionState = .zero {
        didSet {
            lastExpressionState = oldValue
        }
    }
    private var transferFunction: ((CalButton) -> Void)? = nil

    internal var parenBalance = 0 {
        didSet {
            assert(parenBalance >= 0, "There is a bug in the parenthesis matching code!")
        }
    }

    override init() {
        super.init()
        goToZero()
    }

    private func addExpressionElement(from button: CalButton) {
        
        guard let lastElement = expressionElements.last else { return }

        let lastElementIndex = expressionElements.count - 1

        switch (button, lastExpressionState) {
        case (.digit, .zero),(.signNumber,.zero),(.parenthesis(.open), .zero), (.function(.left), .zero), (.variable, .zero):
            guard lastElement.count < MAX_DIGIT_NUMBER else { return }
            expressionElements[lastElementIndex] = button.rawValue
        case (.digit, .properNumber),(.signNumber, .properNumber), (.digit, .modifiedNumber):
            guard lastElement.count < MAX_DIGIT_NUMBER else { return }
            expressionElements[lastElementIndex] = lastElement == "0" ? button.rawValue : lastElement + button.rawValue
        case (.modifier(.decimal), .properNumber):
            guard lastElement.count < MAX_DIGIT_NUMBER else { return }
            expressionElements[lastElementIndex] = lastElement + button.rawValue
        default:
            expressionElements += [button.rawValue]
        }
    }
}

// MARK: - State Machine

extension CalViewModel {
    func simulate(buttonPress: CalButton) {
        simulate(buttonPresses: [buttonPress])
    }

    func simulate(buttonPresses: [CalButton], wasZeroed: Bool = false) {
        guard let firstButton = buttonPresses.first else { return }

        let lastExpressionElements = expressionElements
        buttonPressed = firstButton

        if expressionElements != lastExpressionElements || buttonPressed == .digit(.zero) && wasZeroed {
            for pressedButton in buttonPresses.dropFirst() {
                buttonPressed = pressedButton
            }
        }
    }
    
    func goToResult() -> Void {
        currentExpressionState = .properNumber

        parenBalance = 0
        
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 0
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = GROUP_USERDEFAULTS.integer(forKey: DECIMAL_NUMBERS)
        formatter.usesGroupingSeparator = false

        lastMappedElements = .defaultList

        let resultString = formatter.string(from: NSNumber(value: displayedValue)) ?? "0"
        
        expressionElements = [resultString]
        
        valueStack = Stack<CalMaxPrecisionNumber>(from: [0])

        var number = ""
        for digit in resultString{
            if digit == "."{
                continue
            }
            number += String(digit)
            valueStack.push(Double(number) ?? 0)
        }
        
        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .signNumber:
                goToSignNumber(with: pressedButton)
            case .modifier:
                goToModifiedNumber(with: pressedButton)
            case .parenthesis(.open):
                goToOpenParenthesis(with: pressedButton)
            case .function(.left):
                goToLeftFunction(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            case .variable:
                goToVariable(with: pressedButton)
            default:
                return
            }
        }
    }

    func goToZero() {
        currentExpressionState = .zero

        parenBalance = 0
        expressionElements = .defaultList

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .signNumber:
                goToSignNumber(with: pressedButton)
            case .modifier:
                goToModifiedNumber(with: pressedButton)
            case .parenthesis(.open):
                goToOpenParenthesis(with: pressedButton)
            case .function(.left):
                goToLeftFunction(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            case .variable:
                goToVariable(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToSignNumber(with buttonElement: CalButton? = nil) {
        currentExpressionState = .signNumber

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                simulate(buttonPress: .function(.middle(.multiply)))
                goToProperNumber(with: pressedButton)
            case .signNumber:
                simulate(buttonPress: .function(.middle(.multiply)))
                goToSignNumber(with: pressedButton)
            case .parenthesis(.close):
                goToCloseParenthesis(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            default:
                return
            }
        }
    }
    
    private func goToProperNumber(with buttonElement: CalButton? = nil) {
        currentExpressionState = .properNumber

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .signNumber:
                goToSignNumber(with: pressedButton)
            case .modifier:
                if let lastElement = expressionElements.last, lastElement.isInteger() {
                    goToModifiedNumber(with: pressedButton)
                }
            case .parenthesis(.close):
                goToCloseParenthesis(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToModifiedNumber(with buttonElement: CalButton? = nil) {
        currentExpressionState = .modifiedNumber

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToVariable(with buttonElement: CalButton? = nil) {
        currentExpressionState = .variable

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            case .parenthesis(.close):
                goToCloseParenthesis(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToOpenParenthesis(with buttonElement: CalButton? = nil) {
        currentExpressionState = .openParenthesis

        if let button = buttonElement {
            parenBalance += 1
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .modifier(.decimal):
                goToModifiedNumber(with: pressedButton)
            case .parenthesis(.open):
                goToOpenParenthesis(with: pressedButton)
            case .function(.left):
                goToLeftFunction(with: pressedButton)
            case .variable:
                goToVariable(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToCloseParenthesis(with buttonElement: CalButton? = nil) {
        guard parenBalance > 0 || buttonElement == nil else { return }

        currentExpressionState = .closeParenthesis

        if let button = buttonElement {
            parenBalance -= 1
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .parenthesis(.close):
                goToCloseParenthesis(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToLeftFunction(with buttonElement: CalButton? = nil) {
        currentExpressionState = .leftFunction

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .modifier(.decimal):
                goToModifiedNumber(with: pressedButton)
            case .parenthesis(.open):
                goToOpenParenthesis(with: pressedButton)
            case .function(.left(.negate)):
                guard
                    let lastElement = expressionElements.last,
                    let button = CalButton.from(rawValue: lastElement),
                    button != pressedButton
                else {
                    return
                }

                goToLeftFunction(with: pressedButton)
            case .function(.left):
                goToLeftFunction(with: pressedButton)
            case .variable:
                goToVariable(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToMiddleFunction(with buttonElement: CalButton? = nil) {
        currentExpressionState = .middleFunction

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .digit:
                goToProperNumber(with: pressedButton)
            case .signNumber:
                goToSignNumber(with: pressedButton)
            case .modifier(.decimal):
                goToModifiedNumber(with: pressedButton)
            case .parenthesis(.open):
                goToOpenParenthesis(with: pressedButton)
            case .function(.left):
                goToLeftFunction(with: pressedButton)
            case .variable:
                goToVariable(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToRightFunction(with buttonElement: CalButton? = nil) {
        currentExpressionState = .rightFunction

        if let button = buttonElement {
            addExpressionElement(from: button)
        }

        transferFunction = { [unowned self] pressedButton in
            switch pressedButton {
            case .parenthesis(.close):
                goToCloseParenthesis(with: pressedButton)
            case .function(.middle):
                goToMiddleFunction(with: pressedButton)
            case .function(.right):
                goToRightFunction(with: pressedButton)
            default:
                return
            }
        }
    }

    private func goToDelete() {
        if let lastElement = expressionElements.last, lastElement.isOpenParen() || lastElement.isCloseParen() {
            parenBalance += lastElement.isCloseParen() ? 1 : -1
        }

        if var lastElement = expressionElements.last, (lastElement.isNumber() || (String(lastElement.last ?? " ").isSignNumber())) && lastElement.count > 1 {
            lastElement.removeLast(1)

            if let lastCharacter = lastElement.last {
                expressionElements[expressionElements.count - 1] = lastElement

                switch String(lastCharacter) {
                case CalButton.modifier(.decimal).rawValue:
                    goToModifiedNumber()
                default:
                    goToProperNumber()
                }

                return
            }
        }

        expressionElements.removeLast(1)

        guard let currentExpression = expressionElements.last, expressionElements != .defaultList else {
            goToZero()
            return
        }

        guard let button = CalButton.from(rawValue: currentExpression) else {
            
            if String(currentExpression.last ?? " ").isSignNumber(){
                goToSignNumber()
            }else{
                goToProperNumber()
            }
            
            return
        }
        
        if button == .function(.middle(.exponent)){
            goToDelete()
            return
        }

        switch button {
        case .digit:
            goToProperNumber()
        case .signNumber:
            goToSignNumber()
        case .parenthesis(let parenthesis):
            switch parenthesis {
            case .open:
                goToOpenParenthesis()
            case .close:
                goToCloseParenthesis()
            }
        case .function(let function):
            switch function {
            case .left:
                goToLeftFunction()
            case .middle:
                goToMiddleFunction()
            case .right:
                goToRightFunction()
            }
        case .variable:
            goToVariable()
        default:
            return
        }
    }
}

// MARK: - CalButton Extension

extension CalButton {
    private static var longPressMappings: CalButtonMappings {
        [.other(.delete) : .other(.clear), .other(.equal) : .other(.set)]
    }

    var hasLongPressMapping: Bool {
        longPressMapping != nil
    }

    var longPressMapping: CalButton? {
        CalButton.longPressMappings[self]
    }
}


// MARK: - Variable Extension

extension CalVariable {
    static var defaultVariableValueDict: CalVariableValueDict {
        var variableValueDict: CalVariableValueDict = [:]

        for variable in allCases {
            variableValueDict[variable] = 0
        }

        return variableValueDict
    }
}

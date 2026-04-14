//
//  CalButton.swift
//  Calculator
//
//  Created by Arifur Rahman on 2019-10-04.
//  Copyright © 2019 Arifur Rahman. All rights reserved.
//

import Foundation

enum CalDigit: String, CaseIterable {
    case zero = "0"
    case one = "1"
    case two = "2"
    case three = "3"
    case four = "4"
    case five = "5"
    case six = "6"
    case seven = "7"
    case eight = "8"
    case nine = "9"

}

enum CalSignNumber: String, CaseIterable {
case pi = "π",epsilon = "e"
    var value: Double{
        if self == .pi{
            return Double.pi
        }else if self == .epsilon{
            return M_E
        }
        return 0
    }
}

enum CalModifier: String, CaseIterable {
    case decimal = "."
}

enum CalParenthesis: String, CaseIterable {
    case open = "("
    case close = ")"
}

enum CalLeft: String, CaseIterable {
    case negate = "-"
    case sqrt = "√"
    case abs = "~"
    case sum = "∑"
    case sin = "sin"
    case cos = "cos"
    case tan = "tan"
    case sinh = "sinh"
    case cosh = "cosh"
    case tanh = "tanh"
    case logx = "log"
    case log2 = "log₂"
    case ln = "ln"
    
    var buttonDisplayValue: String {
        let value = self.rawValue
        
        switch self {
        case .abs:
            return "\(value)x"
        case .sum:
            return "\(value)i"
        case .negate, .sqrt:
            return value
        case .sin:
            return value
        case .cos:
            return value
        case .tan:
            return value
        case .sinh:
            return value
        case .cosh:
            return value
        case .tanh:
            return value
            
        case .logx:
            return value
        case .log2:
            return value
        case .ln:
            return value
        }
    }
}

enum CalMiddle: String, CaseIterable {
    case add = "+"
    case subtract = "–"
    case modulo = "%%"
    case multiply = "x"
    case divide = "÷"
    case exponent = "^"
    case root = "*√"
    case dExponent = "E"
    
    var buttonDisplayValue: String {
        let value = self.rawValue
        
        switch self {
        case .exponent, .modulo:
            return "x\(value)y"
        case .add, .subtract, .multiply, .divide, .root,.dExponent:
            return value
        }
    }
}

enum CalRight: String, CaseIterable {
    case factorial = "!"
    case percent = "%"
    var buttonDisplayValue: String {
        let value = self.rawValue
        
        switch self {
        case .factorial:
            return "i\(value)"
        case .percent:
            return "i\(value)"

        }
    }
}

enum CalFunction: Equatable {
    case left(CalLeft)
    case middle(CalMiddle)
    case right(CalRight)
    
    static var allCases: [CalFunction] {
        var functions: [CalFunction] = []
        
        functions += CalLeft.allCases.map({ CalFunction.left($0) })
        functions += CalMiddle.allCases.map({ CalFunction.middle($0) })
        functions += CalRight.allCases.map({ CalFunction.right($0) })
        
        return functions
    }
    
    var buttonDisplayValue: String {
        switch self {
        case .left(let function):
            return function.buttonDisplayValue
        case .middle(let function):
            return function.buttonDisplayValue
        case .right(let function):
            return function.buttonDisplayValue
        }
    }
    
    // This is important, as 2^3^2 = 2^(3^2) and 2*√2*√10000 = √(√10000)
    // That's why we need to mark these functions as greedy, otherwise it would end up
    // like 2^3^2 = (2^3)^2 and 2*√2*√10000 = 1000^(1/√2), which is incorrect.
    var isGreedy: Bool {
        return [.middle(.exponent), .middle(.root)].contains(self)
    }
    
    /** Rank (from most important to least):
     *  0. abs, sum
     *  1. factorial
     *  2. exponent
     *  3. root
     *  4. sqrt
     *  5. negate, multiply, divide
     *  6. modulo
     *  7. add, subtract
     *  ∞. default level
     **/
    var rank: Int {
        switch self {
        case .left(let function):
            switch function {
            case .negate:
                return 5
            case .sqrt:
                return 4
            case .abs, .sum:
                return 0
            case .sin:
                return 4
            case .cos:
                return 4
            case .tan:
                return 4
            case .sinh:
                return 4
            case .cosh:
                return 4
            case .tanh:
                return 4
            case .logx:
                return 4
            case .log2:
                return 4
            case .ln:
                return 4
            }
        case .middle(let function):
            switch function {
            case .add, .subtract:
                return 7
            case .modulo:
                return 6
            case .multiply, .divide:
                return 5
            case .root:
                return 3
            case .exponent:
                return 2
            case .dExponent:
                return 3
            }
        case .right(let function):
            switch function {
            case .factorial,.percent:
                return 1
            }
        }
    }
    
    var rawValue: String {
        switch self {
        case .left(let function):
            function.rawValue
        case .middle(let function):
            function.rawValue
        case .right(let function):
            function.rawValue
        }
    }
    
    static func from(rawValue: String) -> CalFunction? {
        if let left = CalLeft(rawValue: rawValue) {
            .left(left)
        } else if let middle = CalMiddle(rawValue: rawValue) {
            .middle(middle)
        } else if let right = CalRight(rawValue: rawValue) {
            .right(right)
        } else {
            nil
        }
    }
}

enum CalVariable: String, CaseIterable {
    case answer = "ANS"
    case memory = "MEM"
}

enum CalConvenience: String, CaseIterable {
    case square = "^2"
    case qube = "^3"
    case fraction = "1/x"
    case plusMinus = "+/-"
    case xPowerY = "x^"
    case ePowerY = "e^"
    case xRooty = "x√y"

}

enum CalOther: String, CaseIterable {
    case equal = "="
    case degree = "DEG"
    case set = "SET"
    case alternate = "ALT"
    case delete = "DEL"
    case clear = "CLR"
}

enum CalButton: Equatable {
    case digit(CalDigit)
    case signNumber(CalSignNumber)
    case modifier(CalModifier)
    case parenthesis(CalParenthesis)
    case function(CalFunction)
    case variable(CalVariable)
    case convenience(CalConvenience)
    case other(CalOther)
    
    static var allCases: [CalButton] {
        var buttons: [CalButton] = []
        
        buttons += CalDigit.allCases.map { CalButton.digit($0) }
        buttons += CalSignNumber.allCases.map { CalButton.signNumber($0) }
        buttons += CalModifier.allCases.map { CalButton.modifier($0) }
        buttons += CalParenthesis.allCases.map { CalButton.parenthesis($0) }
        buttons += CalFunction.allCases.map { CalButton.function($0) }
        buttons += CalVariable.allCases.map { CalButton.variable($0) }
        buttons += CalConvenience.allCases.map { CalButton.convenience($0) }
        buttons += CalOther.allCases.map { CalButton.other($0) }

        return buttons
    }
    
    var buttonDisplayValue: String {
        switch self {
        case .function(let button):
            return button.buttonDisplayValue
        default:
            return self.rawValue
        }
    }
    
    var rawValue: String {
        switch self {
        case .digit(let button):
            button.rawValue
        case .signNumber(let button):
            button.rawValue
        case .modifier(let button):
            button.rawValue
        case .parenthesis(let button):
            button.rawValue
        case .function(let button):
            button.rawValue
        case .variable(let button):
            button.rawValue
        case .convenience(let button):
            button.rawValue
        case .other(let button):
            button.rawValue
        }
    }
    
    static func from(rawValue: String) -> CalButton? {
        if let digit = CalDigit(rawValue: rawValue) {
            .digit(digit)
        } else if let number = CalSignNumber(rawValue: rawValue) {
            .signNumber(number)
        }else if let modifier = CalModifier(rawValue: rawValue) {
            .modifier(modifier)
        } else if let parenthesis = CalParenthesis(rawValue: rawValue) {
            .parenthesis(parenthesis)
        } else if let function = CalFunction.from(rawValue: rawValue) {
            .function(function)
        } else if let variable = CalVariable(rawValue: rawValue) {
            .variable(variable)
        } else if let convenience = CalConvenience(rawValue: rawValue) {
            .convenience(convenience)
        } else if let other = CalOther(rawValue: rawValue) {
            .other(other)
        } else {
            nil
        }
    }
    
    
    static func generate(with key: String) -> CalButton? {
        
        if let button = CalDigit(rawValue: String(key)){
            return .digit(button)
        }else if let button = CalSignNumber(rawValue: String(key)){
            return .signNumber(button)
        }else if let button = CalModifier(rawValue: String(key)){
            return .modifier(button)
        }else if let button = CalParenthesis(rawValue: String(key)){
            return .parenthesis(button)
        }else if let button = CalSignNumber(rawValue: String(key)){
            return .signNumber(button)
        }else if let button = CalLeft(rawValue: String(key)){
            return .function(.left(button))
        }else if let button = CalMiddle(rawValue: String(key)){
            return .function(.middle(button))
        }else if let button = CalRight(rawValue: String(key)){
            return .function(.right(button))
        }else if let button = CalConvenience(rawValue: String(key)){
            return .convenience(button)
        }else if let button = CalSignNumber(rawValue: String(key)){
            return .signNumber(button)
        }else if let button = CalOther(rawValue: String(key)){
            return .other(button)
        }
        
        return nil
        
    }
    
}

extension CalButton: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.rawValue)
    }
}

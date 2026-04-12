//
//  CalButton.swift
//  Calculator
//
//  Created by Arifur Rahman on 2019-10-04.
//  Copyright © 2019 Arifur Rahman. All rights reserved.
//

import Foundation

enum Digit: String, CaseIterable {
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

enum SignNumber: String, CaseIterable {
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

enum Modifier: String, CaseIterable {
    case decimal = "."
}

enum Parenthesis: String, CaseIterable {
    case open = "("
    case close = ")"
}

enum Left: String, CaseIterable {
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

enum Middle: String, CaseIterable {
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

enum Right: String, CaseIterable {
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

enum Function: Equatable {
    case left(Left)
    case middle(Middle)
    case right(Right)
    
    static var allCases: [Function] {
        var functions: [Function] = []
        
        functions += Left.allCases.map({ Function.left($0) })
        functions += Middle.allCases.map({ Function.middle($0) })
        functions += Right.allCases.map({ Function.right($0) })
        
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
    
    static func from(rawValue: String) -> Function? {
        if let left = Left(rawValue: rawValue) {
            .left(left)
        } else if let middle = Middle(rawValue: rawValue) {
            .middle(middle)
        } else if let right = Right(rawValue: rawValue) {
            .right(right)
        } else {
            nil
        }
    }
}

enum Variable: String, CaseIterable {
    case answer = "ANS"
    case memory = "MEM"
}

enum Convenience: String, CaseIterable {
    case square = "^2"
    case qube = "^3"
    case fraction = "1/x"
    case plusMinus = "+/-"
    case xPowerY = "x^"
    case ePowerY = "e^"
    case xRooty = "x√y"

}

enum Other: String, CaseIterable {
    case equal = "="
    case degree = "DEG"
    case set = "SET"
    case alternate = "ALT"
    case delete = "DEL"
    case clear = "CLR"
}

enum CalButton: Equatable {
    case digit(Digit)
    case signNumber(SignNumber)
    case modifier(Modifier)
    case parenthesis(Parenthesis)
    case function(Function)
    case variable(Variable)
    case convenience(Convenience)
    case other(Other)
    
    static var allCases: [CalButton] {
        var buttons: [CalButton] = []
        
        buttons += Digit.allCases.map { CalButton.digit($0) }
        buttons += SignNumber.allCases.map { CalButton.signNumber($0) }
        buttons += Modifier.allCases.map { CalButton.modifier($0) }
        buttons += Parenthesis.allCases.map { CalButton.parenthesis($0) }
        buttons += Function.allCases.map { CalButton.function($0) }
        buttons += Variable.allCases.map { CalButton.variable($0) }
        buttons += Convenience.allCases.map { CalButton.convenience($0) }
        buttons += Other.allCases.map { CalButton.other($0) }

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
        if let digit = Digit(rawValue: rawValue) {
            .digit(digit)
        } else if let number = SignNumber(rawValue: rawValue) {
            .signNumber(number)
        }else if let modifier = Modifier(rawValue: rawValue) {
            .modifier(modifier)
        } else if let parenthesis = Parenthesis(rawValue: rawValue) {
            .parenthesis(parenthesis)
        } else if let function = Function.from(rawValue: rawValue) {
            .function(function)
        } else if let variable = Variable(rawValue: rawValue) {
            .variable(variable)
        } else if let convenience = Convenience(rawValue: rawValue) {
            .convenience(convenience)
        } else if let other = Other(rawValue: rawValue) {
            .other(other)
        } else {
            nil
        }
    }
}

extension CalButton: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.rawValue)
    }
}

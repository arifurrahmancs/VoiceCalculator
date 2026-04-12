//
//  Generator.swift
//  Calculator
//
//  Created by Arifur Rahman on 2020-03-24.
//  Copyright © 2020 Arifur Rahman. All rights reserved.
//

import Foundation

typealias GeneratorReturnType = (value: CalArithmeticExpression, newElementStack: [String])

class CalGenerator {
    private var previousFunction: CalFunction? = nil {
        didSet {
            guard let function = previousFunction else {
                return
            }
            
            rank = function.rank
        }
    }
    
    private var rank: Int = .max
    private var elementStack: [String] = []
    
    // MARK: - State Machine Functions:
    
    func startGenerator(with elementStack: [String], function: CalFunction? = nil) -> GeneratorReturnType {
        previousFunction = function
        self.elementStack = elementStack
        return goToStart()
    }
    
    private func goToStart() -> GeneratorReturnType {
        guard let element = elementStack.popLast() else {
            return goToError(with: .empty)
        }
        
        if element.isProperDouble() {
            if !element.toMaxPrecisionNumber().isZero && !element.isInteger() && element.toMaxPrecisionNumber().isWhole() {
                return goToError(with: .error(.decimalPrecisionLoss))
            }

            return goToRightValue(with: .number(element.toMaxPrecisionNumber()))
        }else if let lastCharacter = element.last,String(lastCharacter).isSignNumber(){

            let signValue = CalSignNumber(rawValue: String(lastCharacter))?.value ?? 0
            let number = element.dropLast()
            if number.isEmpty{
                return goToRightValue(with: .number(signValue))
            }else{
                return goToRightValue(with: .number(String(number).toMaxPrecisionNumber() * signValue))
            }

        }
        
        if let button = CalButton.from(rawValue: element) {
            switch button {
            case .parenthesis(let parenthesis):
                if parenthesis == .close {
                    let (rightValue, newElementStack) = CalGenerator().startGenerator(with: elementStack)
                    elementStack = newElementStack.dropLast()
                    return goToRightValue(with: rightValue)
                }
            case .function(let function):
                switch function {
                case .right:
                    let (leftValue, newElementStack) = CalGenerator().startGenerator(with: elementStack, function: function)
                    elementStack = newElementStack
                    return goToRightValue(with: CalArithmeticExpression.from(function: function, leftValue: leftValue))
                default:
                    break
                }
            default:
                break
            }
        }
        
        return goToError(with: .error(.incompleteExpression))
    }
    
    private func goToRightValue(with expression: CalArithmeticExpression) -> GeneratorReturnType {
        let rightValue = expression
        
        if let element = elementStack.popLast(), let button = CalButton.from(rawValue: element) {
            switch button {
            case .parenthesis(let parenthesis):
                if parenthesis == .open {
                    return GeneratorReturnType(value: rightValue, newElementStack: elementStack + [element])
                }
            case .function(let function):
                switch function {
                case .left:
                    if rank < function.rank {
                        elementStack += [element]
                        break
                    }
                    
                    return goToRightValue(with: CalArithmeticExpression.from(function: function, leftValue: .empty, rightValue: rightValue))
                case .middle:
                    if let previous = previousFunction, rank < function.rank || previous == function && previous.isGreedy {
                        elementStack += [element]
                        break
                    }
                    
                    let (leftValue, newElementStack) = rank == function.rank ? goToStart() : CalGenerator().startGenerator(with: elementStack, function: function)
                    elementStack = newElementStack
                    return goToRightValue(with: CalArithmeticExpression.from(function: function, leftValue: leftValue, rightValue: rightValue))
                default:
                    return goToError(with: .error(.invalidExpression))
                }
            default:
                break
            }
        }
        
        return GeneratorReturnType(value: rightValue, newElementStack: elementStack)
    }
    
    private func goToError(with result: CalArithmeticExpression) -> GeneratorReturnType {
        return GeneratorReturnType(value: result, newElementStack: [])
    }
}

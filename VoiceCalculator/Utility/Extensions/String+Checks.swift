//
//  String+Checks.swift
//  Calculator
//
//  Created by Arifur Rahman on 2019-09-10.
//  Copyright © 2019 Arifur Rahman. All rights reserved.
//

import Foundation

extension String {
    func isProperDouble() -> Bool {
        guard let lastCharacter: Character = last else {
            return false
        }
        
        return isVariable() || isDouble() && lastCharacter != Character(CalModifier.decimal.rawValue)
    }
    
    func isVariable() -> Bool {
        return CalVariable.allCases.map({$0.rawValue}).contains(self)
    }
    
    func isNumber() -> Bool {
        return !toMaxPrecisionNumber().isNaN
    }
    
    func isSignNumber() -> Bool {
        return CalSignNumber.allCases.map({$0.rawValue}).contains(self)
    }
    
    func isDouble() -> Bool {
        return Double(self) != nil
    }
    
    func isInteger() -> Bool {
        return hasSuffix(".0") || !contains(".") && toMaxPrecisionNumber().isWhole()
    }
    
    func isOpenParen() -> Bool {
        return self == CalParenthesis.open.rawValue
    }
    
    func isCloseParen() -> Bool {
        return self == CalParenthesis.close.rawValue
    }
    
    func toMaxPrecisionNumber() -> CalMaxPrecisionNumber {
        return CalMaxPrecisionNumber(self) ?? .nan
    }
}


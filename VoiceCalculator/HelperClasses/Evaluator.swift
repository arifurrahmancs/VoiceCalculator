//
//  Evaluator.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 8/4/26.
//

/// Converts spoken text to a math expression string
import Foundation

class Evaluator: NSObject {
    
    
    func normalizeText(_ raw: String) -> String {
        var t = raw.lowercased()
        
        // Number words → digits
        let wordMap: [(String, String)] = [
            ("zero", "0"), ("one", "1"), ("two", "2"), ("three", "3"), ("four", "4"),
            ("five", "5"), ("six", "6"), ("seven", "7"), ("eight", "8"), ("nine", "9"),
            ("ten", "10"), ("eleven", "11"), ("twelve", "12"), ("thirteen", "13"),
            ("fourteen", "14"), ("fifteen", "15"), ("sixteen", "16"), ("seventeen", "17"),
            ("eighteen", "18"), ("nineteen", "19"), ("twenty", "20"), ("thirty", "30"),
            ("forty", "40"), ("fifty", "50"), ("sixty", "60"), ("seventy", "70"),
            ("eighty", "80"), ("ninety", "90"), ("hundred", "00"), ("thousand", "000"), ("lakh", "00000"),
            ("crore", "0000000")
        ]
        for (word, digit) in wordMap {
            t = t.replacingOccurrences(of: "\\b\(word)\\b", with: digit, options: .regularExpression)
        }
        
        // Operators
        let opMap: [(String, String)] = [
            ("plus", "+"), ("add", "+"), ("and", "+"),
            ("minus", "–"), ("subtract", "–"), ("take away", "–"),("less", "–"),("-", "–"),
            ("times", "x"),("into", "x"), ("multiplied by", "x"), ("multiply", "x"), ("*", "x"),
            ("divided by", "÷"), ("divide by", "÷"), ("over", "÷"), ("divide", "÷"),("divided", "÷"),
            ("modulo", "%"), ("mod", "%"), ("percent", "%"),
            ("point", "."), ("dot", "."),
        ]
        for (word, op) in opMap {
            t = t.replacingOccurrences(of: "\\b\(word)\\b", with: " \(op) ", options: .regularExpression)
        }
        
        // Clean up whitespace
        t = t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)
        
        // Remove stray non-math characters
        //t = t.components(separatedBy: CharacterSet(charactersIn: "0123456789+-*/.% ").inverted).joined()
        t = t.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)
        
        return t
    }
    
    /// Simple recursive-descent evaluator
    func evaluate(_ expr: String) throws -> Double {
        let tokens = tokenize(expr)
        var idx = 0
        let result = try parseAddSub(tokens, &idx)
        if idx < tokens.count { throw CalculatorError.parseError(expr) }
        return result
    }
    
    func tokenize(_ expr: String) -> [String] {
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
    
    func parseAddSub(_ tokens: [String], _ idx: inout Int) throws -> Double {
        var left = try parseMulDiv(tokens, &idx)
        while idx < tokens.count, tokens[idx] == "+" || tokens[idx] == "-" {
            let op = tokens[idx]; idx += 1
            let right = try parseMulDiv(tokens, &idx)
            left = op == "+" ? left + right : left - right
        }
        return left
    }
    
    func parseMulDiv(_ tokens: [String], _ idx: inout Int) throws -> Double {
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
    
    func parseUnary(_ tokens: [String], _ idx: inout Int) throws -> Double {
        if idx < tokens.count && tokens[idx] == "-" {
            idx += 1
            return -(try parseAtom(tokens, &idx))
        }
        if idx < tokens.count && tokens[idx] == "+" { idx += 1 }
        return try parseAtom(tokens, &idx)
    }
    
    func parseAtom(_ tokens: [String], _ idx: inout Int) throws -> Double {
        guard idx < tokens.count else { throw CalculatorError.parseError("Unexpected end") }
        let tok = tokens[idx]; idx += 1
        guard let val = Double(tok) else { throw CalculatorError.parseError(tok) }
        return val
    }
    
    
}

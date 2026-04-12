//
//  ExpressionList.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 2021-04-23.
//  Copyright © 2021 Arifur Rahman. All rights reserved.
//

import Foundation
import UIKit

typealias CalExpressionList = [String]

enum CalExpressionType {
case Live,History
}

extension CalExpressionList {
    static var defaultList: CalExpressionList { ["0"] }
    
    func toExpressionString() -> String {
        var expressionString = ""
        
        for element in self {
            if let function = CalFunction.from(rawValue: String(element)) {
                switch function {
                case .middle(.add), .middle(.subtract):
                    expressionString += " " + element + " "
                default:
                    expressionString += element
                }
                
                continue
            }
            
            expressionString += element
        }
        
        return expressionString
    }
    
    func toExpressionAttributedString(fontSize: CGFloat) -> NSMutableAttributedString {
        
        let expressionString = NSMutableAttributedString()
        var exponentFound = false
        
        let subFontSize: CGFloat = CGFloat(fontSize) * 0.4
        let rootBaseOffset = CGFloat(fontSize) * 0.4
        let powerBaseOffset = CGFloat(fontSize) * 0.5
        
        for (index,element) in self.enumerated() {

            if let function = CalFunction.from(rawValue: String(element)) {
                
                var newString : NSAttributedString
                
                switch function {
                case .middle(.add), .middle(.subtract), .middle(.multiply),.middle(.divide):
                    newString = NSAttributedString(
                        string: " " + element + " ",
                        attributes: [.foregroundColor: UIColor.orange]
                    )
                    expressionString.append(newString)
                    exponentFound = false
                    continue

                case .middle(.exponent):
                    exponentFound = true
                    continue
                case .middle(.root):

                    let endLoc = expressionString.length
                    var startLoc = endLoc - self[index - 1].count
                    startLoc = startLoc < 0 ? 0: startLoc
                    expressionString.append(NSAttributedString(string: "√"))
                    
                    let subscriptRange = NSRange(location: startLoc, length: self[index - 1].count)
                    expressionString.addAttribute(.font, value: UIFont.systemFont(ofSize: subFontSize), range: subscriptRange)
                    expressionString.addAttribute(.baselineOffset, value: rootBaseOffset, range: subscriptRange)
                    
                    continue
                case .left(.negate):
                    break
                default:
                    newString = NSAttributedString(string: element)
                    expressionString.append(newString)
                    exponentFound = false
                    continue

                }
            }else if element == "="{
                let newString = NSAttributedString(string: element)
                expressionString.append(newString)
                exponentFound = false
                continue
            }
            
            let startLoc = expressionString.length
            
            expressionString.append(NSAttributedString(string: element))
            
            if exponentFound{
                let superscriptRange = NSRange(location: startLoc, length: element.count)
                expressionString.addAttribute(.font, value: UIFont.systemFont(ofSize: subFontSize), range: superscriptRange)
                expressionString.addAttribute(.baselineOffset, value: powerBaseOffset, range: superscriptRange)
            }

        }
        
        return expressionString
    }
}

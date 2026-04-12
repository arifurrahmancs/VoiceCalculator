//
//  MaxPrecisionNumber+Helpers.swift
//  Calculator
//
//  Created by Arifur Rahman on 2020-05-31.
//  Copyright © 2020 Arifur Rahman. All rights reserved.
//

import Foundation

enum CalMaxDisplayLength: Int {
    case buttonDisplay = 8
    case fullDisplay = 12
    case highestLimit = 20
}

extension CalMaxPrecisionNumber {
    // TODO: isWhole is basically useless if the value is so great that the precision loses the decimal places
    func isWhole() -> Bool {
        self.remainder(dividingBy: 1) == 0 || self.isInfinite
    }
    
    func isEven() -> Bool {
        self.truncatingRemainder(dividingBy: 2.0) == 0
    }
    
    func getSign() -> Double {
        self >= 0 ? 1.0 : -1.0
    }
    
    
    
    // Forces the displayed number to be the appropriate character length depending on the display type
    func toSimpleNumericString(for displayLimit: CalMaxDisplayLength = .highestLimit) -> String {
        guard !self.isNaN else {
            return String("NaN")
        }
        
        var value = String(self).removeFirstContainedSuffix([".0", "E0", "e0"])
        
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.usesGroupingSeparator = GROUP_USERDEFAULTS.bool(forKey: THOUSAND_SEPARATOR_KEY)
        
        if value.count > displayLimit.rawValue && (displayLimit == .buttonDisplay || self.remainder(dividingBy: 1) == 0) {
            formatter.maximumSignificantDigits = displayLimit.rawValue
            formatter.usesSignificantDigits = false
            var formattedValue = formatter.string(from: NSNumber(value: self)) ?? "NaN"

            if formattedValue.count > displayLimit.rawValue {
                let eLength = max(formattedValue.distance(from: (formattedValue.firstIndex(where: {["E", "e"].contains($0)}) ?? formattedValue.endIndex), to: formattedValue.endIndex), 0)
                formatter.maximumSignificantDigits = displayLimit.rawValue - formattedValue.countCharacters(["-", "."], until: ["E", "e"]) - eLength
                formattedValue = formatter.string(from: NSNumber(value: self)) ?? "NaN"
            }
            
            value = formattedValue
        }else{
            formatter.maximumFractionDigits = GROUP_USERDEFAULTS.integer(forKey: DECIMAL_NUMBERS)
            value = formatter.string(from: NSNumber(value: self)) ?? "NaN"
        }
        
        if ("+∞" == value) {
            return "inf"
        } else if ("-∞" == value) {
            return "-inf"
        } else if ("-0" == value) {
            return "0"
        }
        
        return value.removeFirstContainedSuffix([".0", "E0", "e0"])
    }
}

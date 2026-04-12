//
//  String+Helpers.swift
//  Calculator
//
//  Created by Arifur Rahman on 2019-10-04.
//  Copyright © 2019 Arifur Rahman. All rights reserved.
//

import Foundation

extension String {
    func countCharacters(_ characters: [Character], until stopCharacters: [Character] = []) -> Int {
        var count = 0
        
        for character in self {
            if stopCharacters.contains(character) {
                return count
            }
            
            count += characters.contains(character) ? 1 : 0
        }
        
        return count
    }
    
    func removeFirstContainedSuffix(_ suffixes: [String]) -> String {
        for suffix in suffixes {
            if self.hasSuffix(suffix) {
                return String(self.prefix(self.count - suffix.count))
            }
        }
        
        return self
    }
}

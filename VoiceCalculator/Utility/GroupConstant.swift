//
//  GroupConstant.swift
//  CalculatorKey
//
//  Created by Arifur Rahman on 21/6/25.
//

import Foundation
import UIKit

//USERDEFAULT KEY
let DECIMAL_NUMBERS = "DECIMAL_NUMBERS"
let HISTORY_FONT_SIZE_KEY = "HISTORY_FONT_SIZE_KEY"
let THOUSAND_SEPARATOR_KEY = "THOUSAND_SEPARATOR_KEY"
let REAL_TIME_RESULT = "REAL_TIME_RESULT"
let VIBRATION = "VIBRATION"
let SAVE_HISTORY = "SAVE_HISTORY"
let KEEP_RESULT_ONLY = "KEEP_RESULT_ONLY"

let KEYBOARD_HEIGHT:CGFloat = 260
let HISTORY_EQUATIONS = "HISTORY_EQUATIONS"
let GROUP_NAME = "group.com.birdseye.CalculatorKey"
let GROUP_USERDEFAULTS = UserDefaults(suiteName: GROUP_NAME)!
let MAX_DIGIT_NUMBER = 12
let MAX_HOSTORY_COUNT = 100
let SCREEN_SIZE = UIScreen.main.bounds.size

func storeHistories(_ histories: [CalExpressionList]) -> Void {
    
    do {
        let data = try NSKeyedArchiver.archivedData(withRootObject: histories, requiringSecureCoding: false)
        GROUP_USERDEFAULTS.set(data, forKey: HISTORY_EQUATIONS)
        GROUP_USERDEFAULTS.synchronize()
    } catch  {
        print("Failed to archive histories \(error.localizedDescription)")
    }
    
}

func loadHistoryExpressionList() -> [CalExpressionList] {
    
    guard let retrievedData = GROUP_USERDEFAULTS.data(forKey: HISTORY_EQUATIONS) else {
        return []
    }
       
    do {
        let histories = try NSKeyedUnarchiver.unarchiveTopLevelObjectWithData(retrievedData) as? [CalExpressionList]
        return histories ?? []
    } catch {
        print("Failed to decode history \(error.localizedDescription)")
    }
    
    return []
    
}

func deleteHistory() -> Void {
    GROUP_USERDEFAULTS.removeObject(forKey: HISTORY_EQUATIONS)
}


func isRunningInAppExtension() -> Bool {
    return Bundle.main.bundlePath.hasSuffix(".appex")
}

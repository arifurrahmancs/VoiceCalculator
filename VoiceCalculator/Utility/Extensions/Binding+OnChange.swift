//
//  Binding+onChange.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 04.09.24.
//  Copyright © 2024 Arifur Rahman. All rights reserved.
//

import Foundation
import SwiftUI

extension Binding {
    @MainActor
    func onChange(_ handler: @escaping () -> Void) -> Binding<Value> {
        Binding(
            get: { self.wrappedValue },
            set: { newValue in
                self.wrappedValue = newValue
                handler()
            }
        )
    }

    @MainActor
    func onChange(_ handler: @escaping (Value) -> Void) -> Binding<Value> {
        Binding(
            get: { self.wrappedValue },
            set: { newValue in
                self.wrappedValue = newValue
                handler(newValue)
            }
        )
    }
}

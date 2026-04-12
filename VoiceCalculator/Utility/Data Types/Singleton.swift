//
//  Singleton.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 05.09.24.
//  Copyright © 2024 Arifur Rahman. All rights reserved.
//

import Foundation

@MainActor
protocol Singleton {
    static var shared: Self { get }
}

//
//  File.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 05.09.24.
//  Copyright © 2024 Arifur Rahman. All rights reserved.
//

import Foundation

protocol Storable {
    static func fileURL() throws -> URL

    func load() async throws
    func save() async throws
}

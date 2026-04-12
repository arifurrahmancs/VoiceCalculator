//
//  MaxPrecisionNumber.swift
//  Calculator
//
//  Created by Arifur Rahman on 2020-11-24.
//  Copyright © 2020 Arifur Rahman. All rights reserved.
//

import Foundation

#if !os(Windows) && (arch(i386) || arch(x86_64))
    typealias MaxPrecisionNumber = Float80
#else
    typealias CalMaxPrecisionNumber = Double
#endif


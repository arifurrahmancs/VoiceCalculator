//
//  Font+SystemForGeometry.swift
//  Swift Calculator
//
//  Created by Arifur Rahman on 1/3/25.
//  Copyright © 2025 Arifur Rahman. All rights reserved.
//

import SwiftUI

extension Font {
    static func system(for geometry: GeometryProxy, scale: Double = 1, bold: Bool = false) -> Font {
        let font: Font = .system(size: geometry.size.height * CalConstants.labelFontToHeightRatio * scale)

        if bold {
            return font.bold()
        }

        return font
    }
}

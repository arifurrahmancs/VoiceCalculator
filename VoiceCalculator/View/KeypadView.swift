//
//  Untitled.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 10/4/26.
//

import SwiftUI

// MARK: - Keypad

struct KeypadView: View {
    let rows: [[CalcKey]] = [
        [.ac, .plusMinus, .percent, .divide],
        [.digit("7"), .digit("8"), .digit("9"), .multiply],
        [.digit("4"), .digit("5"), .digit("6"), .subtract],
        [.digit("1"), .digit("2"), .digit("3"), .add],
        [.zero, .decimal, .equals]
    ]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(rows.indices, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(rows[row]) { key in
                        CalcKeyButton(key: key)
                    }
                }
            }
        }
    }
}

struct CalcKeyButton: View {
    let key: CalcKey
    private let size: CGFloat = (SCREEN_WIDTH - 32 - 36) / 4

    var body: some View {
        Button {
            // no action
        } label: {
            Text(key.label)
                .font(.system(size: key == .zero ? 32 : 32, weight: .regular))
                .foregroundStyle(key.textColor)
                .frame(
                    width: key == .zero ? size * 2 + 12 : size,
                    height: size
                )
                .background(key.backgroundColor)
                .clipShape(key == .zero ? AnyShape(Capsule()) : AnyShape(Circle()))
                .frame(maxWidth: key == .zero ? .infinity : nil, alignment: .leading)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Models

enum CalcKey: Identifiable, Hashable {
    case ac, plusMinus, percent
    case divide, multiply, subtract, add, equals
    case digit(String), zero, decimal

    var id: String { label }

    var label: String {
        switch self {
        case .ac:         return "AC"
        case .plusMinus:  return "+/-"
        case .percent:    return "%"
        case .divide:     return "÷"
        case .multiply:   return "×"
        case .subtract:   return "−"
        case .add:        return "+"
        case .equals:     return "="
        case .zero:       return "0"
        case .decimal:    return "."
        case .digit(let d): return d
        }
    }

    var backgroundColor: Color {
        switch self {
        case .ac, .plusMinus, .percent: return Color(uiColor: .systemGray)
        case .divide, .multiply, .subtract, .add, .equals: return .orange
        default: return Color(white: 0.2)
        }
    }

    var textColor: Color {
        switch self {
        case .ac, .plusMinus, .percent: return .black
        default: return .white
        }
    }
}

//
//  EntryTableView.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 10/4/26.
//

import SwiftUI

struct EntryTableView: View {
    @ObservedObject var calculatorVM: CalculatorViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Header hint
            HStack {
                Image(systemName: "hand.draw.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.3))
                Text("Swipe left to delete an entry")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundColor(.white.opacity(0.3))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color(hex: "0D1117"))

            if calculatorVM.entries.isEmpty {
                EmptyTableState()
            } else {
                List {
                    ForEach(Array(calculatorVM.entries.enumerated()), id: \.element.id) { index, entry in
                        NumberEntryRow(entry: entry, index: index + 1)
                            .listRowBackground(
                                index % 2 == 0
                                    ? Color(hex: "0D1117")
                                    : Color(hex: "0A0A0F")
                            )
                            .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                            .listRowSeparatorTint(.white.opacity(0.06))
                    }
                    .onDelete { offsets in
                        withAnimation {
                            calculatorVM.deleteEntries(at: offsets)
                        }
                    }
                }
                .listStyle(.plain)
                .background(Color(hex: "0A0A0F"))
                .scrollContentBackground(.hidden)

                // Mini total
                HStack {
                    Text("TOTAL")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.3))
                        .kerning(2)
                    Spacer()
                    Text(calculatorVM.formattedTotal)
                        .font(.system(size: 20, weight: .thin, design: .monospaced))
                        .foregroundColor(Color(hex: "5A9FFF"))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color(hex: "111520"))
                .overlay(Rectangle().frame(height: 1).foregroundColor(Color(hex: "5A9FFF").opacity(0.2)), alignment: .top)
            }
        }
    }
}


struct NumberEntryRow: View {
    let entry: CalcEntry
    let index: Int

    var body: some View {
        HStack {
            Text("\(index)")
                .font(.system(size: 11, design: .monospaced))
                .foregroundColor(.white.opacity(0.25))
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.expression)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
            }

            Spacer()

            Text(entry.formattedResult)
                .font(.system(size: 17, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: "5A9FFF"))
        }
        .padding(.vertical, 12)
    }
}

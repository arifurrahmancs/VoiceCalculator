import SwiftUI

// MARK: - Clear Tab

struct ClearView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel
    @State private var showConfirm = false
    @State private var shakeOffset: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 32) {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color(hex: "FF3B5C").opacity(0.1))
                        .frame(width: 100, height: 100)
                    Image(systemName: "trash.fill")
                        .font(.system(size: 40))
                        .foregroundColor(Color(hex: "FF3B5C").opacity(0.8))
                }
                .offset(x: shakeOffset)

                // Info
                VStack(spacing: 8) {
                    Text("CLEAR ALL")
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.8))
                        .kerning(3)
                    Text("\(calculatorVM.entries.count) entr\(calculatorVM.entries.count == 1 ? "y" : "ies") will be removed")
                        .font(.system(size: 14, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                }

                // Confirm / Action buttons
                if showConfirm {
                    VStack(spacing: 12) {
                        Text("Are you sure?")
                            .font(.system(size: 14, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.6))

                        HStack(spacing: 16) {
                            Button {
                                withAnimation { showConfirm = false }
                            } label: {
                                Text("CANCEL")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white.opacity(0.6))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color.white.opacity(0.06))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            Button {
                                withAnimation {
                                    calculatorVM.clearAll()
                                    showConfirm = false
                                }
                            } label: {
                                Text("DELETE ALL")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(Color(hex: "FF3B5C"))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    Button {
                        if calculatorVM.entries.isEmpty {
                            shake()
                        } else {
                            withAnimation(.spring()) { showConfirm = true }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "trash")
                                .font(.system(size: 16))
                            Text("CLEAR ALL ENTRIES")
                                .font(.system(size: 15, weight: .bold, design: .monospaced))
                                .kerning(1)
                        }
                        .foregroundColor(calculatorVM.entries.isEmpty ? .white.opacity(0.2) : Color(hex: "FF3B5C"))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color(hex: "FF3B5C").opacity(calculatorVM.entries.isEmpty ? 0.03 : 0.12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(
                                    calculatorVM.entries.isEmpty ? Color.white.opacity(0.05) : Color(hex: "FF3B5C").opacity(0.4),
                                    lineWidth: 1
                                )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .padding(.horizontal, 40)
                    .disabled(calculatorVM.entries.isEmpty)
                }
            }

            Spacer()
        }
    }

    private func shake() {
        withAnimation(.default) {
            shakeOffset = -8
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.07) {
            withAnimation(.default) { shakeOffset = 8 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) {
            withAnimation(.default) { shakeOffset = -5 }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.21) {
            withAnimation(.default) { shakeOffset = 0 }
        }
    }
}

// MARK: - Delete Tab (per-entry deletion)

struct DeleteView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel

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
                        DeleteEntryRow(entry: entry, index: index + 1)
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

struct DeleteEntryRow: View {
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

// MARK: - Equals Tab

struct EqualsView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel
    @State private var bounce = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 36) {
                // Big equals symbol
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(hex: "5A9FFF").opacity(0.15), Color.clear],
                                center: .center, startRadius: 0, endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)

                    Text("=")
                        .font(.system(size: 80, weight: .thin, design: .monospaced))
                        .foregroundColor(Color(hex: "5A9FFF"))
                        .scaleEffect(bounce ? 1.05 : 1.0)
                        .onAppear {
                            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                                bounce = true
                            }
                        }
                }

                // Stats summary
                VStack(spacing: 20) {
                    StatRow(label: "ENTRIES", value: "\(calculatorVM.entries.count)", color: .white.opacity(0.6))

                    Divider()
                        .background(Color(hex: "5A9FFF").opacity(0.15))
                        .padding(.horizontal, 40)

                    StatRow(label: "TOTAL SUM", value: calculatorVM.formattedTotal, color: Color(hex: "5A9FFF"), large: true)

                    if !calculatorVM.entries.isEmpty {
                        Divider()
                            .background(Color(hex: "5A9FFF").opacity(0.15))
                            .padding(.horizontal, 40)

                        let avg = calculatorVM.entries.reduce(0.0) { $0 + $1.result } / Double(calculatorVM.entries.count)
                        let formatted = avg.truncatingRemainder(dividingBy: 1) == 0
                            ? String(format: "%.0f", avg)
                            : String(format: "%.4g", avg)
                        StatRow(label: "AVERAGE", value: formatted, color: Color(hex: "5A9FFF").opacity(0.7))

                        let maxVal = calculatorVM.entries.max(by: { $0.result < $1.result })?.formattedResult ?? "—"
                        let minVal = calculatorVM.entries.min(by: { $0.result < $1.result })?.formattedResult ?? "—"

                        HStack(spacing: 0) {
                            MiniStat(label: "MAX", value: maxVal)
                            Divider()
                                .frame(height: 30)
                                .background(Color(hex: "5A9FFF").opacity(0.1))
                            MiniStat(label: "MIN", value: minVal)
                        }
                        .padding(.horizontal, 40)
                    }
                }
                .padding(.horizontal, 20)
            }

            Spacer()
        }
    }
}

struct StatRow: View {
    let label: String
    let value: String
    let color: Color
    var large: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.3))
                .kerning(2)
            Spacer()
            Text(value)
                .font(.system(size: large ? 34 : 22, weight: large ? .thin : .medium, design: .monospaced))
                .foregroundColor(color)
                .minimumScaleFactor(0.5)
                .lineLimit(1)
        }
        .padding(.horizontal, 40)
    }
}

struct MiniStat: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(.white.opacity(0.25))
                .kerning(2)
            Text(value)
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .foregroundColor(Color(hex: "5A9FFF").opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
    }
}

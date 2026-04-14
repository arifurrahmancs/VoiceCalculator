import SwiftUI

// MARK: - Read Tab (Entries Table)

struct ReadView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Table header
            HStack {
                Text("#")
                    .frame(width: 28, alignment: .center)
                Text("EXPRESSION")
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("RESULT")
                    .frame(width: 110, alignment: .trailing)
            }
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundColor(.white.opacity(0.3))
            .kerning(2)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(Color(hex: "0D1117"))
            .overlay(
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(Color(hex: "5A9FFF").opacity(0.15)),
                alignment: .bottom
            )

            if calculatorVM.entries.isEmpty {
                EmptyTableState()
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(Array(calculatorVM.entries.enumerated()), id: \.element.id) { index, entry in
                            EntryRow(entry: entry, index: index + 1)
                                .transition(.asymmetric(
                                    insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .move(edge: .leading).combined(with: .opacity)
                                ))
                        }
                    }
                    .animation(.spring(response: 0.35, dampingFraction: 0.8), value: calculatorVM.entries.count)
                }

                // Total footer
                TotalFooter(total: calculatorVM.formattedTotal, count: calculatorVM.entries.count)
            }
        }
    }
}

// MARK: - Entry Row

struct EntryRow: View {
    let entry: CalcEntry
    let index: Int
    @State private var appeared = false

    var body: some View {
        HStack(spacing: 0) {
            Text("\(index)")
                .font(.system(size: 11, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.25))
                .frame(width: 28, alignment: .center)

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.expression)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(1)
                Text(timeString(entry.timestamp))
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundColor(.white.opacity(0.2))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)

            Text(entry.formattedResult)
                .font(.system(size: 18, weight: .semibold, design: .monospaced))
                .foregroundColor(Color(hex: "5A9FFF"))
                .frame(width: 110, alignment: .trailing)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            index % 2 == 0
                ? Color(hex: "0D1117")
                : Color(hex: "0A0A0F")
        )
        .overlay(
            Rectangle()
                .frame(height: 0.5)
                .foregroundColor(.white.opacity(0.04)),
            alignment: .bottom
        )
        .opacity(appeared ? 1 : 0)
        .offset(x: appeared ? 0 : 20)
        .onAppear {
            withAnimation(.easeOut(duration: 0.3)) {
                appeared = true
            }
        }
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter()
        f.timeStyle = .medium
        return f.string(from: date)
    }
}

// MARK: - Total Footer

struct TotalFooter: View {
    let total: String
    let count: Int

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(count) ENTR\(count == 1 ? "Y" : "IES")")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.3))
                    .kerning(2)
                Text("TOTAL SUM")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.5))
                    .kerning(1)
            }
            Spacer()
            Text(total)
                .font(.system(size: 28, weight: .thin, design: .monospaced))
                .foregroundColor(Color(hex: "5A9FFF"))
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(hex: "111520"))
        .overlay(
            Rectangle()
                .frame(height: 1)
                .foregroundColor(Color(hex: "5A9FFF").opacity(0.3)),
            alignment: .top
        )
    }
}

// MARK: - Empty State

struct EmptyTableState: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "tablecells")
                .font(.system(size: 44))
                .foregroundColor(.white.opacity(0.1))
            Text("No entries yet")
                .font(.system(size: 16, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.2))
            Text("Use the Listen tab to add\ncalculations")
                .font(.system(size: 13, design: .monospaced))
                .foregroundColor(.white.opacity(0.15))
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
}

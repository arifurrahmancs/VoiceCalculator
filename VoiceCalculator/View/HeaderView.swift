import SwiftUI

struct HeaderView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel

    var body: some View {
        VStack(spacing: 0) {
            // App title bar
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("VOICE CALC")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(hex: "5A9FFF").opacity(0.7))
                        .kerning(3)
                    Text(calculatorVM.statusMessage)
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(.white.opacity(0.5))
                }
                Spacer()
                // Live mic indicator
                if calculatorVM.isListening {
                    HStack(spacing: 5) {
                        Circle()
                            .fill(Color(hex: "FF3B5C"))
                            .frame(width: 8, height: 8)
                            .shadow(color: Color(hex: "FF3B5C"), radius: 4)
                            .scaleEffect(calculatorVM.isListening ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: calculatorVM.isListening)
                        Text("REC")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(hex: "FF3B5C"))
                            .kerning(2)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color(hex: "FF3B5C").opacity(0.12))
                    .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 12)

            // Display panel
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: "111520"))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [Color(hex: "5A9FFF").opacity(0.3), Color(hex: "5A9FFF").opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )

                VStack(spacing: 10) {
                    // Transcription
                    HStack {
                        Image(systemName: "waveform")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "5A9FFF").opacity(0.6))
                        Text(calculatorVM.transcribedText.isEmpty ? "Say a math expression…" : calculatorVM.transcribedText)
                            .font(.system(size: 14, weight: .regular, design: .monospaced))
                            .foregroundColor(calculatorVM.transcribedText.isEmpty ? .white.opacity(0.2) : .white.opacity(0.7))
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        Spacer()
                    }

                    Divider()
                        .background(Color(hex: "5A9FFF").opacity(0.15))

                    // Expression
                    HStack {
                        Text(calculatorVM.currentExpression.isEmpty ? "—" : calculatorVM.currentExpression)
                            .font(.system(size: 16, weight: .medium, design: .monospaced))
                            .foregroundColor(.white.opacity(0.6))
                            .lineLimit(1)
                        Spacer()
                    }

                    // Result
                    HStack {
                        Spacer()
                        Text(calculatorVM.currentResult.isEmpty ? "0" : calculatorVM.currentResult)
                            .font(.system(size: 42, weight: .thin, design: .monospaced))
                            .foregroundColor(calculatorVM.currentResult.isEmpty ? .white.opacity(0.15) : Color(hex: "5A9FFF"))
                            .minimumScaleFactor(0.4)
                            .lineLimit(1)
                    }
                }
                .padding(16)
            }
            .frame(height: 150)
            .padding(.horizontal, 16)
            .padding(.bottom, 12)

            // Error banner
            if let error = calculatorVM.errorMessage {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(Color(hex: "FF3B5C"))
                        .font(.system(size: 12))
                    Text(error)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundColor(Color(hex: "FF3B5C"))
                        .lineLimit(2)
                    Spacer()
                    Button {
                        calculatorVM.clearError()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(Color(hex: "FF3B5C"))
                    }
                }
                .padding(12)
                .background(Color(hex: "FF3B5C").opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color(hex: "FF3B5C").opacity(0.3), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(Color(hex: "0A0A0F"))
    }
}

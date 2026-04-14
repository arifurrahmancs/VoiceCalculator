import SwiftUI

// MARK: - Listen Tab

struct ListenView: View {
    @ObservedObject var calculatorVM: VoiceCalculatorViewModel
    @State private var pulseScale: CGFloat = 1.0
    @State private var wavePhase: Double = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Waveform visualizer
            WaveformView(audioLevel: calculatorVM.audioLevel, isActive: calculatorVM.isListening)
                .frame(height: 80)
                .padding(.horizontal, 40)

            Spacer().frame(height: 40)

            // Mic button
            ZStack {
                // Outer pulse rings
                if calculatorVM.isListening {
                    ForEach(0..<3) { i in
                        Circle()
                            .strokeBorder(Color(hex: "5A9FFF").opacity(0.15 - Double(i) * 0.04), lineWidth: 1.5)
                            .frame(width: 140 + CGFloat(i) * 30, height: 140 + CGFloat(i) * 30)
                            .scaleEffect(pulseScale)
                            .animation(
                                .easeOut(duration: 1.2)
                                .repeatForever(autoreverses: false)
                                .delay(Double(i) * 0.3),
                                value: pulseScale
                            )
                    }
                }

                // Button glow
                Circle()
                    .fill(
                        RadialGradient(
                            colors: calculatorVM.isListening
                                ? [Color(hex: "5A9FFF").opacity(0.3), Color(hex: "5A9FFF").opacity(0)]
                                : [Color.white.opacity(0.05), Color.clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 70
                        )
                    )
                    .frame(width: 140, height: 140)

                // Main button
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        if calculatorVM.isListening {
                            calculatorVM.stopListening()
                        } else {
                            calculatorVM.startListening()
                        }
                    }
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                calculatorVM.isListening
                                    ? LinearGradient(colors: [Color(hex: "5A9FFF"), Color(hex: "3D7AE3")], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    : LinearGradient(colors: [Color(hex: "1C2133"), Color(hex: "141926")], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 110, height: 110)
                            .overlay(
                                Circle()
                                    .strokeBorder(
                                        calculatorVM.isListening
                                            ? Color(hex: "5A9FFF").opacity(0.6)
                                            : Color.white.opacity(0.1),
                                        lineWidth: 1.5
                                    )
                            )
                            .shadow(color: calculatorVM.isListening ? Color(hex: "5A9FFF").opacity(0.5) : .clear, radius: 20)

                        VStack(spacing: 6) {
                            Image(systemName: calculatorVM.isListening ? "stop.fill" : "mic.fill")
                                .font(.system(size: 34))
                                .foregroundColor(calculatorVM.isListening ? .white : .white.opacity(0.6))

                            Text(calculatorVM.isListening ? "STOP" : "TAP")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(calculatorVM.isListening ? .white.opacity(0.9) : .white.opacity(0.3))
                                .kerning(2)
                        }
                    }
                }
            }
            .frame(width: 200, height: 200)
            .onAppear {
                pulseScale = 1.5
            }

            Spacer().frame(height: 30)

            // Instructions
            VStack(spacing: 8) {
                Text("EXAMPLES")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(.white.opacity(0.25))
                    .kerning(3)

                let examples = ["\"twelve plus seven\"", "\"one hundred divided by four\"", "\"fifty times three minus eight\""]
                ForEach(examples, id: \.self) { ex in
                    Text(ex)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                        .foregroundColor(.white.opacity(0.4))
                        .italic()
                }
            }

            Spacer()
        }
    }
}

// MARK: - Waveform Visualizer

struct WaveformView: View {
    let audioLevel: Float
    let isActive: Bool

    private let barCount = 32

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 3) {
                ForEach(0..<barCount, id: \.self) { i in
                    WaveformBar(
                        index: i,
                        total: barCount,
                        audioLevel: audioLevel,
                        isActive: isActive
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct WaveformBar: View {
    let index: Int
    let total: Int
    let audioLevel: Float
    let isActive: Bool

    @State private var height: CGFloat = 4

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(
                LinearGradient(
                    colors: [Color(hex: "5A9FFF"), Color(hex: "3D7AE3")],
                    startPoint: .bottom,
                    endPoint: .top
                )
            )
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .opacity(isActive ? 0.8 : 0.2)
            .onAppear { animateBar() }
            .onChange(of: audioLevel) { _, _ in animateBar() }
            .onChange(of: isActive) { _, _ in animateBar() }
    }

    private func animateBar() {
        let base: CGFloat = 4
        let maxH: CGFloat = 70

        let level = CGFloat(audioLevel)
        let position = CGFloat(index) / CGFloat(total)
        let centerBoost = 1 - abs(position - 0.5) * 2
        let randomFactor = CGFloat.random(in: 0.3...1.0)

        let target: CGFloat
        if isActive {
            target = base + (level * maxH * centerBoost * randomFactor + CGFloat.random(in: 0...8))
        } else {
            target = base + CGFloat.random(in: 0...3)
        }

        withAnimation(.easeInOut(duration: Double.random(in: 0.1...0.25))) {
            height = max(base, min(maxH, target))
        }

        if isActive {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double.random(in: 0.08...0.2)) {
                animateBar()
            }
        }
    }
}


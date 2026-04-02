import SwiftUI

struct ContentView: View {
    @StateObject private var calculatorVM = CalculatorViewModel()
    @State private var selectedTab: Tab = .listen

    enum Tab {
        case clear, read, listen, delete, equals
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    Color(hex: "0A0A0F"),
                    Color(hex: "0D1117"),
                    Color(hex: "0A0A0F")
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HeaderView(calculatorVM: calculatorVM)

                // Main content area
                ZStack {
                    switch selectedTab {
                    case .listen:
                        ListenView(calculatorVM: calculatorVM)
                    case .read:
                        ReadView(calculatorVM: calculatorVM)
                    case .clear:
                        ClearView(calculatorVM: calculatorVM)
                    case .delete:
                        DeleteView(calculatorVM: calculatorVM)
                    case .equals:
                        EqualsView(calculatorVM: calculatorVM)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Bottom Tab Bar
                BottomTabBar(selectedTab: $selectedTab)
            }
        }
        .preferredColorScheme(.dark)
    }
}

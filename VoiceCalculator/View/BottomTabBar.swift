import SwiftUI

struct BottomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Binding var isListening: Bool

    private let tabs: [ContentView.Tab] = [
        .clear,
        .read,
        .listen,
        .delete,
        .equals
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.label) { item in
                TabButton(
                    tab:item,
                    isSelected: selectedTab == item,
                    isListening: isListening
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = item
                    }
                }
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 10)
        .padding(.bottom, 28)
        .background(
            Color(hex: "0D1117")
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(Color(hex: "5A9FFF").opacity(0.15)),
                    alignment: .top
                )
        )
    }
}

struct TabButton: View {
    var tab: ContentView.Tab
    let isSelected: Bool
    let isListening: Bool
    let action: () -> Void

    @State private var pressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    // Selection background
                    Circle()
                        .fill(tab.color.opacity(pressed ? 0.35 : 0.15))
                        .frame(width: tab == .listen ? 64 : 44, height: tab == .listen ? 64 : 44)

                    Image(systemName: tab.icon)
                        .font(.system(size: isSelected ? 22 : 20, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? tab.color : .white.opacity(0.3))
                        .shadow(color: isSelected ? tab.color.opacity(0.5) : .clear, radius: 6)
                }

                Text( tab == .listen ?(isListening ? "LISTENING" : tab.label) : tab.label)
                    .font(.system(size: 9, weight: isSelected ? .bold : .regular, design: .default))
                    .foregroundColor(isSelected ? tab.color : .white.opacity(0.25))
                    .kerning(isSelected ? 0.5 : 0)
            }
            .frame(maxWidth: .infinity)
            .scaleEffect(pressed ? 0.9 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) { pressed = true }
                }
                .onEnded { _ in
                    withAnimation(.spring()) { pressed = false }
                }
        )
    }
}

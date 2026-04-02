import SwiftUI

struct BottomTabBar: View {
    @Binding var selectedTab: ContentView.Tab

    private let tabs: [(tab: ContentView.Tab, icon: String, label: String, color: Color)] = [
        (.clear,  "trash",         "CLEAR",  Color(hex: "FF3B5C")),
        (.read,   "tablecells",    "READ",   Color(hex: "5A9FFF")),
        (.listen, "mic.fill",      "LISTEN", Color(hex: "30D158")),
        (.delete, "minus.circle",  "DELETE", Color(hex: "FF9F0A")),
        (.equals, "equal",         "EQUALS", Color(hex: "BF5AF2")),
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(tabs, id: \.label) { item in
                TabButton(
                    icon: item.icon,
                    label: item.label,
                    accentColor: item.color,
                    isSelected: selectedTab == item.tab
                ) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selectedTab = item.tab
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
    let icon: String
    let label: String
    let accentColor: Color
    let isSelected: Bool
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                ZStack {
                    // Selection background
                    RoundedRectangle(cornerRadius: 10)
                        .fill(accentColor.opacity(isSelected ? 0.15 : 0))
                        .frame(width: 44, height: 34)

                    Image(systemName: icon)
                        .font(.system(size: isSelected ? 22 : 20, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? accentColor : .white.opacity(0.3))
                        .shadow(color: isSelected ? accentColor.opacity(0.5) : .clear, radius: 6)
                }

                Text(label)
                    .font(.system(size: 9, weight: isSelected ? .bold : .regular, design: .monospaced))
                    .foregroundColor(isSelected ? accentColor : .white.opacity(0.25))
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

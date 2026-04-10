//
//  NewContentView.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 10/4/26.
//

import SwiftUI

struct NewContentView: View {
    
    @StateObject private var calculatorVM = CalculatorViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                // Display
                VStack(alignment: .trailing, spacing: 4) {
                    Text("3 × 12,899 =")
                        .font(.title2)
                        .foregroundStyle(.secondary)
                    Text("38,697")
                        .font(.system(size: 80, weight: .light))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
                
                Spacer()

                EntryTableView(calculatorVM: calculatorVM)
                BottomTabBar(selectedTab: $calculatorVM.selectedTab)
                
            }
            .background(Color.black)
            .navigationTitle("Calculator")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        // history action
                    } label: {
                        Label("History", systemImage: "clock.arrow.circlepath")
                    }
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        // share action
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                    Button {
                        // settings action
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
//        .safeAreaInset(edge: .bottom, spacing: 0) {
//            TabBarView()
//        }
    }
}


// MARK: - Tab Bar

struct TabBarView: View {
    @State private var selected: TabItem = .listen

    var body: some View {
        HStack(spacing: 0) {
            ForEach(TabItem.allCases) { item in
                Button {
                    selected = item
                    
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 22))
                            .symbolVariant(selected == item ? .fill : .none)
                        Text(item.rawValue)
                            .font(.system(size: 10, weight: .medium))
                    }
                    .foregroundStyle(selected == item ? Color.orange : Color(uiColor: .systemGray))
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(height: 50)
        .background(.ultraThinMaterial)
        .overlay(alignment: .top) {
            Divider()
        }
    }
}



enum TabItem: String, CaseIterable, Identifiable {
    case clear  = "Clear"
    case read   = "Read"
    case listen = "Listen"
    case delete = "Delete"
    case equals = "Equals"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .clear:  return "trash"
        case .read:   return "book"
        case .listen: return "headphones"
        case .delete: return "delete.left"
        case .equals: return "equal"
        }
    }
}

//
//  NewContentView.swift
//  VoiceCalculator
//
//  Created by Arifur Rahman on 10/4/26.
//

import SwiftUI

struct ContentView: View {
    
    
    enum Tab {
        case clear, read, listen, delete, equals
        
        var label: String{
            
            switch self {
            case .clear:
                "CLEAR"
            case .read:
                "READ"
            case .listen:
                "LISTEN"
            case .delete:
                "DELETE"
            case .equals:
                "EQUALS"
            }
            
        }
        
        var icon: String{
            switch self {
            case .clear:
                "trash"
            case .read:
                "tablecells"
            case .listen:
                "mic.fill"
            case .delete:
                "minus.circle"
            case .equals:
                "equal"
            }
        }
        
        var color: Color{
            switch self {
            case .clear:
                Color(hex: "FF3B5C")
            case .read:
                Color(hex: "5A9FFF")
            case .listen:
                Color(hex: "30D158")
            case .delete:
                Color(hex: "FF9F0A")
            case .equals:
                Color(hex: "BF5AF2")
            }
        }
    }
    
    @StateObject private var calculatorVM = VoiceCalculatorViewModel()

    var body: some View {
        NavigationStack {
            VStack {
                // Display
                VStack(alignment: .trailing, spacing: 4) {

                    Text(calculatorVM.transcribedText)
                        .font(.system(size: 80, weight: .light))
                        .foregroundStyle(.white)
                }
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
                
                Spacer()

                EntryTableView(calculatorVM: calculatorVM)
                BottomTabBar(selectedTab: $calculatorVM.selectedTab, isListening: $calculatorVM.isListening)
                
            }
            .background(Color.black)
            .ignoresSafeArea(edges:.bottom)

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

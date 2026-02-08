//
//  MainView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct MainView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            MindfulWalksView()
                .tabItem {
                    Label("Walks", systemImage: "figure.walk")
                }
                .tag(0)
            
            HobbySchedulerView()
                .tabItem {
                    Label("Hobbies", systemImage: "star.fill")
                }
                .tag(1)
            
            SkillTrackerView()
                .tabItem {
                    Label("Skills", systemImage: "chart.line.uptrend.xyaxis")
                }
                .tag(2)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .accentColor(Theme.primary)
    }
}

#Preview("iPhone 15 Pro Max") {
    MainView()
}

#Preview("iPhone SE") {
    MainView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPad Air 11-inch") {
    MainView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M2)"))
}

//
//  ContentView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("routiva_onboardingComplete") private var onboardingComplete = false
    
    var body: some View {
        if onboardingComplete {
            MainView()
        } else {
            OnboardingView(isOnboardingComplete: $onboardingComplete)
        }
    }
}

#Preview {
    ContentView()
}

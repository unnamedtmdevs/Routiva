//
//  RoutivaApp.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

@main
struct RoutivaApp: App {
    @StateObject private var dataService = DataService.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(dataService)
        }
    }
}

//
//  MindfulWalksViewModel.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation
import Combine

class MindfulWalksViewModel: ObservableObject {
    @Published var routes: [Route] = []
    @Published var selectedRoute: Route?
    @Published var isWalking = false
    @Published var currentDistance: Double = 0
    @Published var elapsedTime: TimeInterval = 0
    @Published var filterCategory: String = "All"
    
    private let dataService = DataService.shared
    private var walkTimer: Timer?
    private var distancePerSecond: Double = 0
    
    var categories: [String] {
        var cats = Set(routes.map { $0.category })
        cats.insert("All")
        return Array(cats).sorted()
    }
    
    var filteredRoutes: [Route] {
        if filterCategory == "All" {
            return routes
        }
        return routes.filter { $0.category == filterCategory }
    }
    
    var completedRoutes: [Route] {
        routes.filter { $0.isCompleted }
    }
    
    var availableRoutes: [Route] {
        routes.filter { !$0.isCompleted }
    }
    
    init() {
        loadRoutes()
    }
    
    func loadRoutes() {
        routes = dataService.routes
    }
    
    func startWalk(route: Route) {
        selectedRoute = route
        isWalking = true
        currentDistance = 0
        elapsedTime = 0
        
        // Simulate walking speed: distance divided by estimated duration
        distancePerSecond = route.distance / route.estimatedDuration
        
        walkTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.elapsedTime += 1
            // Simulate distance progress
            self.currentDistance += self.distancePerSecond
            
            // Cap at route distance
            if let route = self.selectedRoute {
                self.currentDistance = min(self.currentDistance, route.distance)
            }
        }
    }
    
    func completeWalk() {
        guard let route = selectedRoute else { return }
        
        walkTimer?.invalidate()
        
        dataService.completeRoute(route)
        loadRoutes()
        
        isWalking = false
        selectedRoute = nil
        currentDistance = 0
        elapsedTime = 0
    }
    
    func cancelWalk() {
        walkTimer?.invalidate()
        
        isWalking = false
        selectedRoute = nil
        currentDistance = 0
        elapsedTime = 0
    }
    
    func formattedElapsedTime() -> String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}

//
//  Route.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation
import CoreLocation

struct Route: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var description: String
    var distance: Double // in meters
    var estimatedDuration: TimeInterval // in seconds
    var difficulty: Difficulty
    var pointsReward: Int
    var coordinates: [Coordinate]
    var isCompleted: Bool
    var completedDate: Date?
    var category: String
    
    enum Difficulty: String, Codable, CaseIterable {
        case easy = "Easy"
        case moderate = "Moderate"
        case challenging = "Challenging"
        
        var emoji: String {
            switch self {
            case .easy: return "🟢"
            case .moderate: return "🟡"
            case .challenging: return "🔴"
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        distance: Double,
        estimatedDuration: TimeInterval,
        difficulty: Difficulty,
        pointsReward: Int,
        coordinates: [Coordinate],
        isCompleted: Bool = false,
        completedDate: Date? = nil,
        category: String = "General"
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.distance = distance
        self.estimatedDuration = estimatedDuration
        self.difficulty = difficulty
        self.pointsReward = pointsReward
        self.coordinates = coordinates
        self.isCompleted = isCompleted
        self.completedDate = completedDate
        self.category = category
    }
    
    var formattedDistance: String {
        distance.formatDistance()
    }
    
    var formattedDuration: String {
        let minutes = Int(estimatedDuration / 60)
        return "\(minutes) min"
    }
}

struct Coordinate: Codable, Hashable {
    let latitude: Double
    let longitude: Double
    
    var clCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }
    
    init(coordinate: CLLocationCoordinate2D) {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
    }
}

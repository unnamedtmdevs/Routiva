//
//  User.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation

struct User: Codable, Identifiable {
    let id: UUID
    var name: String
    var totalPoints: Int
    var completedWalks: Int
    var activitiesCompleted: Int
    var skillsTracked: Int
    var joinedDate: Date
    var preferences: UserPreferences
    
    init(
        id: UUID = UUID(),
        name: String = "User",
        totalPoints: Int = 0,
        completedWalks: Int = 0,
        activitiesCompleted: Int = 0,
        skillsTracked: Int = 0,
        joinedDate: Date = Date(),
        preferences: UserPreferences = UserPreferences()
    ) {
        self.id = id
        self.name = name
        self.totalPoints = totalPoints
        self.completedWalks = completedWalks
        self.activitiesCompleted = activitiesCompleted
        self.skillsTracked = skillsTracked
        self.joinedDate = joinedDate
        self.preferences = preferences
    }
}

struct UserPreferences: Codable {
    var preferredWalkTime: String = "Morning"
    var dailyGoal: Int = 5000
    var selectedHobbies: [String] = []
    
    init(
        preferredWalkTime: String = "Morning",
        dailyGoal: Int = 5000,
        selectedHobbies: [String] = []
    ) {
        self.preferredWalkTime = preferredWalkTime
        self.dailyGoal = dailyGoal
        self.selectedHobbies = selectedHobbies
    }
}

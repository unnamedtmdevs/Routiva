//
//  Skill.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation

struct Skill: Identifiable, Codable {
    let id: UUID
    var name: String
    var category: String
    var currentLevel: Int
    var totalXP: Int
    var dailyGoal: Int
    var streak: Int
    var challenges: [Challenge]
    var completedChallenges: [Challenge]
    var tips: [String]
    var lastPracticed: Date?
    var startedDate: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        category: String,
        currentLevel: Int = 1,
        totalXP: Int = 0,
        dailyGoal: Int = 100,
        streak: Int = 0,
        challenges: [Challenge] = [],
        completedChallenges: [Challenge] = [],
        tips: [String] = [],
        lastPracticed: Date? = nil,
        startedDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.currentLevel = currentLevel
        self.totalXP = totalXP
        self.dailyGoal = dailyGoal
        self.streak = streak
        self.challenges = challenges
        self.completedChallenges = completedChallenges
        self.tips = tips
        self.lastPracticed = lastPracticed
        self.startedDate = startedDate
    }
    
    var progress: Double {
        let xpForNextLevel = currentLevel * 100
        let xpInCurrentLevel = totalXP % 100
        return Double(xpInCurrentLevel) / Double(xpForNextLevel)
    }
    
    var xpForNextLevel: Int {
        currentLevel * 100
    }
    
    var currentLevelXP: Int {
        totalXP % 100
    }
}

struct Challenge: Identifiable, Codable {
    let id: UUID
    var title: String
    var description: String
    var xpReward: Int
    var isCompleted: Bool
    var completedDate: Date?
    var difficulty: ChallengeDifficulty
    
    enum ChallengeDifficulty: String, Codable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        
        var emoji: String {
            switch self {
            case .beginner: return "⭐"
            case .intermediate: return "⭐⭐"
            case .advanced: return "⭐⭐⭐"
            }
        }
    }
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String,
        xpReward: Int,
        isCompleted: Bool = false,
        completedDate: Date? = nil,
        difficulty: ChallengeDifficulty = .beginner
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.xpReward = xpReward
        self.isCompleted = isCompleted
        self.completedDate = completedDate
        self.difficulty = difficulty
    }
}

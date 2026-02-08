//
//  SkillTrackerViewModel.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation
import Combine

class SkillTrackerViewModel: ObservableObject {
    @Published var skills: [Skill] = []
    @Published var selectedSkill: Skill?
    @Published var showingAddSkill = false
    
    private let dataService = DataService.shared
    
    let skillCategories = ["Language", "Music", "Art", "Sports", "Cooking", "Technology", "Writing", "Other"]
    
    init() {
        loadSkills()
    }
    
    func loadSkills() {
        skills = dataService.skills
    }
    
    func addSkill(_ skill: Skill) {
        var newSkill = skill
        newSkill.challenges = generateChallenges(for: skill.category)
        newSkill.tips = generateTips(for: skill.category)
        
        dataService.addSkill(newSkill)
        loadSkills()
    }
    
    func updateSkill(_ skill: Skill) {
        dataService.updateSkill(skill)
        loadSkills()
    }
    
    func deleteSkill(_ skill: Skill) {
        dataService.deleteSkill(skill)
        loadSkills()
    }
    
    func completeChallenge(skillId: UUID, challengeId: UUID) {
        dataService.completeChallenge(skillId: skillId, challengeId: challengeId)
        loadSkills()
    }
    
    func getDailyTip(for skill: Skill) -> String {
        let dayIndex = Calendar.current.component(.day, from: Date()) % skill.tips.count
        return skill.tips[dayIndex]
    }
    
    private func generateChallenges(for category: String) -> [Challenge] {
        switch category {
        case "Language":
            return [
                Challenge(title: "Learn 10 new words", description: "Expand your vocabulary by learning 10 new words today.", xpReward: 20, difficulty: .beginner),
                Challenge(title: "Practice conversation", description: "Have a 5-minute conversation in your target language.", xpReward: 50, difficulty: .intermediate),
                Challenge(title: "Write a short story", description: "Write a 200-word story in your target language.", xpReward: 100, difficulty: .advanced)
            ]
        case "Music":
            return [
                Challenge(title: "Practice scales", description: "Practice major and minor scales for 15 minutes.", xpReward: 20, difficulty: .beginner),
                Challenge(title: "Learn a new song", description: "Learn to play a complete song from start to finish.", xpReward: 75, difficulty: .intermediate),
                Challenge(title: "Compose original piece", description: "Create your own original musical composition.", xpReward: 150, difficulty: .advanced)
            ]
        case "Art":
            return [
                Challenge(title: "Daily sketch", description: "Complete a quick sketch or drawing today.", xpReward: 15, difficulty: .beginner),
                Challenge(title: "Color theory practice", description: "Create a piece focusing on complementary colors.", xpReward: 60, difficulty: .intermediate),
                Challenge(title: "Portfolio piece", description: "Create a finished piece worthy of your portfolio.", xpReward: 120, difficulty: .advanced)
            ]
        case "Sports":
            return [
                Challenge(title: "Warm-up routine", description: "Complete a full warm-up and stretching routine.", xpReward: 15, difficulty: .beginner),
                Challenge(title: "Skill drill session", description: "Practice specific skills for 30 minutes.", xpReward: 50, difficulty: .intermediate),
                Challenge(title: "Personal best", description: "Beat your personal record in your sport.", xpReward: 100, difficulty: .advanced)
            ]
        case "Cooking":
            return [
                Challenge(title: "Try a new recipe", description: "Cook a dish you've never made before.", xpReward: 25, difficulty: .beginner),
                Challenge(title: "Master a technique", description: "Perfect a specific cooking technique like knife skills.", xpReward: 60, difficulty: .intermediate),
                Challenge(title: "Create original dish", description: "Design and cook your own original recipe.", xpReward: 120, difficulty: .advanced)
            ]
        case "Technology":
            return [
                Challenge(title: "Complete a tutorial", description: "Finish a beginner-friendly coding tutorial.", xpReward: 30, difficulty: .beginner),
                Challenge(title: "Build a small project", description: "Create a functional mini-project or app.", xpReward: 80, difficulty: .intermediate),
                Challenge(title: "Contribute to open source", description: "Make a meaningful contribution to an open source project.", xpReward: 150, difficulty: .advanced)
            ]
        case "Writing":
            return [
                Challenge(title: "Daily journal entry", description: "Write a 300-word journal entry.", xpReward: 15, difficulty: .beginner),
                Challenge(title: "Short story draft", description: "Complete a first draft of a short story.", xpReward: 70, difficulty: .intermediate),
                Challenge(title: "Submit for publication", description: "Submit your work to a publication or contest.", xpReward: 140, difficulty: .advanced)
            ]
        default:
            return [
                Challenge(title: "Practice basics", description: "Spend 20 minutes on fundamental skills.", xpReward: 20, difficulty: .beginner),
                Challenge(title: "Intermediate challenge", description: "Complete an intermediate-level task.", xpReward: 60, difficulty: .intermediate),
                Challenge(title: "Master challenge", description: "Accomplish an advanced goal in your skill.", xpReward: 120, difficulty: .advanced)
            ]
        }
    }
    
    private func generateTips(for category: String) -> [String] {
        switch category {
        case "Language":
            return [
                "Practice listening to native speakers daily",
                "Use flashcards for vocabulary retention",
                "Think in your target language throughout the day",
                "Watch movies or shows with subtitles",
                "Practice speaking out loud, even alone",
                "Read children's books to build confidence",
                "Join language exchange communities online"
            ]
        case "Music":
            return [
                "Practice at the same time each day for consistency",
                "Start slow and gradually increase tempo",
                "Record yourself to identify areas for improvement",
                "Break complex pieces into smaller sections",
                "Focus on proper posture and technique",
                "Listen to diverse musical styles for inspiration",
                "Take breaks to avoid mental fatigue"
            ]
        case "Art":
            return [
                "Draw from life whenever possible",
                "Study the fundamentals of light and shadow",
                "Keep a sketchbook with you at all times",
                "Analyze the work of artists you admire",
                "Experiment with different mediums regularly",
                "Don't be afraid to make mistakes",
                "Share your work for constructive feedback"
            ]
        case "Sports":
            return [
                "Always warm up before intense activity",
                "Focus on form over speed or weight",
                "Stay hydrated throughout your practice",
                "Set specific, measurable goals",
                "Rest and recovery are essential for progress",
                "Visualize success before performing",
                "Track your progress to stay motivated"
            ]
        case "Cooking":
            return [
                "Mise en place: prep all ingredients before cooking",
                "Taste and adjust seasoning as you cook",
                "Keep your knives sharp for safety and precision",
                "Learn to control heat for better results",
                "Read recipes fully before starting",
                "Experiment with flavor combinations",
                "Clean as you go to stay organized"
            ]
        case "Technology":
            return [
                "Break complex problems into smaller steps",
                "Read documentation thoroughly",
                "Practice coding daily, even for short periods",
                "Learn from others' code and projects",
                "Don't be afraid to ask for help",
                "Keep up with industry trends and updates",
                "Build projects that interest you personally"
            ]
        case "Writing":
            return [
                "Write every day, even if just for 10 minutes",
                "Read widely in your genre",
                "Show, don't tell in your descriptions",
                "Edit ruthlessly; kill your darlings",
                "Join a writing group for accountability",
                "Study grammar and punctuation fundamentals",
                "Keep an idea journal for inspiration"
            ]
        default:
            return [
                "Consistency is key to improvement",
                "Set realistic, achievable goals",
                "Track your progress over time",
                "Learn from your mistakes",
                "Celebrate small victories",
                "Find a community of fellow learners",
                "Practice with intention and focus"
            ]
        }
    }
}

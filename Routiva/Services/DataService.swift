//
//  DataService.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation
import Combine

class DataService: ObservableObject {
    static let shared = DataService()
    
    @Published var user: User
    @Published var routes: [Route]
    @Published var geoNotes: [GeoNote]
    @Published var hobbies: [Hobby]
    @Published var skills: [Skill]
    
    private let userKey = "routiva_user"
    private let routesKey = "routiva_routes"
    private let geoNotesKey = "routiva_geoNotes"
    private let hobbiesKey = "routiva_hobbies"
    private let skillsKey = "routiva_skills"
    
    init() {
        // Load or create user
        if let userData = UserDefaults.standard.data(forKey: userKey),
           let decoded = try? JSONDecoder().decode(User.self, from: userData) {
            self.user = decoded
        } else {
            self.user = User()
        }
        
        // Load routes or create sample routes
        if let routesData = UserDefaults.standard.data(forKey: routesKey),
           let decoded = try? JSONDecoder().decode([Route].self, from: routesData) {
            self.routes = decoded
        } else {
            self.routes = DataService.createSampleRoutes()
        }
        
        // Load geo notes
        if let notesData = UserDefaults.standard.data(forKey: geoNotesKey),
           let decoded = try? JSONDecoder().decode([GeoNote].self, from: notesData) {
            self.geoNotes = decoded
        } else {
            self.geoNotes = []
        }
        
        // Load hobbies
        if let hobbiesData = UserDefaults.standard.data(forKey: hobbiesKey),
           let decoded = try? JSONDecoder().decode([Hobby].self, from: hobbiesData) {
            self.hobbies = decoded
        } else {
            self.hobbies = []
        }
        
        // Load skills
        if let skillsData = UserDefaults.standard.data(forKey: skillsKey),
           let decoded = try? JSONDecoder().decode([Skill].self, from: skillsData) {
            self.skills = decoded
        } else {
            self.skills = []
        }
    }
    
    // MARK: - User Methods
    func updateUser(_ user: User) {
        self.user = user
        saveUser()
    }
    
    func addPoints(_ points: Int) {
        user.totalPoints += points
        saveUser()
    }
    
    private func saveUser() {
        if let encoded = try? JSONEncoder().encode(user) {
            UserDefaults.standard.set(encoded, forKey: userKey)
        }
    }
    
    // MARK: - Route Methods
    func completeRoute(_ route: Route) {
        if let index = routes.firstIndex(where: { $0.id == route.id }) {
            routes[index].isCompleted = true
            routes[index].completedDate = Date()
            user.completedWalks += 1
            user.totalPoints += route.pointsReward
            saveRoutes()
            saveUser()
        }
    }
    
    func addRoute(_ route: Route) {
        routes.append(route)
        saveRoutes()
    }
    
    private func saveRoutes() {
        if let encoded = try? JSONEncoder().encode(routes) {
            UserDefaults.standard.set(encoded, forKey: routesKey)
        }
    }
    
    // MARK: - GeoNote Methods
    func addGeoNote(_ note: GeoNote) {
        geoNotes.append(note)
        saveGeoNotes()
    }
    
    func deleteGeoNote(_ note: GeoNote) {
        geoNotes.removeAll { $0.id == note.id }
        saveGeoNotes()
    }
    
    func updateGeoNote(_ note: GeoNote) {
        if let index = geoNotes.firstIndex(where: { $0.id == note.id }) {
            geoNotes[index] = note
            saveGeoNotes()
        }
    }
    
    private func saveGeoNotes() {
        if let encoded = try? JSONEncoder().encode(geoNotes) {
            UserDefaults.standard.set(encoded, forKey: geoNotesKey)
        }
    }
    
    // MARK: - Hobby Methods
    func addHobby(_ hobby: Hobby) {
        hobbies.append(hobby)
        saveHobbies()
    }
    
    func updateHobby(_ hobby: Hobby) {
        if let index = hobbies.firstIndex(where: { $0.id == hobby.id }) {
            hobbies[index] = hobby
            saveHobbies()
        }
    }
    
    func deleteHobby(_ hobby: Hobby) {
        hobbies.removeAll { $0.id == hobby.id }
        saveHobbies()
    }
    
    func completeHobbySession(_ hobby: Hobby) {
        if let index = hobbies.firstIndex(where: { $0.id == hobby.id }) {
            hobbies[index].totalSessions += 1
            hobbies[index].lastSession = Date()
            user.activitiesCompleted += 1
            user.totalPoints += 10
            saveHobbies()
            saveUser()
        }
    }
    
    private func saveHobbies() {
        if let encoded = try? JSONEncoder().encode(hobbies) {
            UserDefaults.standard.set(encoded, forKey: hobbiesKey)
        }
    }
    
    // MARK: - Skill Methods
    func addSkill(_ skill: Skill) {
        skills.append(skill)
        user.skillsTracked += 1
        saveSkills()
        saveUser()
    }
    
    func updateSkill(_ skill: Skill) {
        if let index = skills.firstIndex(where: { $0.id == skill.id }) {
            skills[index] = skill
            saveSkills()
        }
    }
    
    func deleteSkill(_ skill: Skill) {
        skills.removeAll { $0.id == skill.id }
        saveSkills()
    }
    
    func completeChallenge(skillId: UUID, challengeId: UUID) {
        if let skillIndex = skills.firstIndex(where: { $0.id == skillId }),
           let challengeIndex = skills[skillIndex].challenges.firstIndex(where: { $0.id == challengeId }) {
            var challenge = skills[skillIndex].challenges[challengeIndex]
            challenge.isCompleted = true
            challenge.completedDate = Date()
            
            skills[skillIndex].challenges.remove(at: challengeIndex)
            skills[skillIndex].completedChallenges.append(challenge)
            skills[skillIndex].totalXP += challenge.xpReward
            skills[skillIndex].lastPracticed = Date()
            
            // Level up logic
            let newLevel = (skills[skillIndex].totalXP / 100) + 1
            if newLevel > skills[skillIndex].currentLevel {
                skills[skillIndex].currentLevel = newLevel
            }
            
            user.totalPoints += challenge.xpReward
            saveSkills()
            saveUser()
        }
    }
    
    private func saveSkills() {
        if let encoded = try? JSONEncoder().encode(skills) {
            UserDefaults.standard.set(encoded, forKey: skillsKey)
        }
    }
    
    // MARK: - Sample Data
    static func createSampleRoutes() -> [Route] {
        return [
            Route(
                name: "Morning Park Loop",
                description: "A refreshing morning walk through the local park with scenic views.",
                distance: 2500,
                estimatedDuration: 1800,
                difficulty: .easy,
                pointsReward: 50,
                coordinates: [
                    Coordinate(latitude: 37.7749, longitude: -122.4194),
                    Coordinate(latitude: 37.7759, longitude: -122.4184),
                    Coordinate(latitude: 37.7769, longitude: -122.4174),
                    Coordinate(latitude: 37.7779, longitude: -122.4164)
                ],
                category: "Nature"
            ),
            Route(
                name: "Riverside Trail",
                description: "Follow the river and enjoy the peaceful sounds of flowing water.",
                distance: 5000,
                estimatedDuration: 3600,
                difficulty: .moderate,
                pointsReward: 100,
                coordinates: [
                    Coordinate(latitude: 37.7849, longitude: -122.4094),
                    Coordinate(latitude: 37.7859, longitude: -122.4084),
                    Coordinate(latitude: 37.7869, longitude: -122.4074),
                    Coordinate(latitude: 37.7879, longitude: -122.4064),
                    Coordinate(latitude: 37.7889, longitude: -122.4054)
                ],
                category: "Nature"
            ),
            Route(
                name: "City Explorer",
                description: "Discover hidden gems in the urban landscape with this city route.",
                distance: 3500,
                estimatedDuration: 2400,
                difficulty: .easy,
                pointsReward: 75,
                coordinates: [
                    Coordinate(latitude: 37.7649, longitude: -122.4294),
                    Coordinate(latitude: 37.7659, longitude: -122.4284),
                    Coordinate(latitude: 37.7669, longitude: -122.4274)
                ],
                category: "Urban"
            ),
            Route(
                name: "Mountain View Challenge",
                description: "A challenging route with elevation gain and stunning mountain views.",
                distance: 7500,
                estimatedDuration: 5400,
                difficulty: .challenging,
                pointsReward: 150,
                coordinates: [
                    Coordinate(latitude: 37.7949, longitude: -122.3994),
                    Coordinate(latitude: 37.7959, longitude: -122.3984),
                    Coordinate(latitude: 37.7969, longitude: -122.3974),
                    Coordinate(latitude: 37.7979, longitude: -122.3964),
                    Coordinate(latitude: 37.7989, longitude: -122.3954),
                    Coordinate(latitude: 37.7999, longitude: -122.3944)
                ],
                category: "Adventure"
            ),
            Route(
                name: "Sunset Beach Walk",
                description: "Perfect evening stroll along the beach to watch the sunset.",
                distance: 4000,
                estimatedDuration: 2700,
                difficulty: .easy,
                pointsReward: 80,
                coordinates: [
                    Coordinate(latitude: 37.7549, longitude: -122.4394),
                    Coordinate(latitude: 37.7559, longitude: -122.4384),
                    Coordinate(latitude: 37.7569, longitude: -122.4374),
                    Coordinate(latitude: 37.7579, longitude: -122.4364)
                ],
                category: "Beach"
            )
        ]
    }
}

//
//  HobbySchedulerViewModel.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation
import Combine

class HobbySchedulerViewModel: ObservableObject {
    @Published var hobbies: [Hobby] = []
    @Published var showingAddHobby = false
    
    private let dataService = DataService.shared
    
    var upcomingHobbies: [Hobby] {
        hobbies.filter { !$0.scheduledTimes.isEmpty }
    }
    
    init() {
        loadHobbies()
    }
    
    func loadHobbies() {
        hobbies = dataService.hobbies
    }
    
    func addHobby(_ hobby: Hobby) {
        dataService.addHobby(hobby)
        loadHobbies()
    }
    
    func updateHobby(_ hobby: Hobby) {
        dataService.updateHobby(hobby)
        loadHobbies()
    }
    
    func deleteHobby(_ hobby: Hobby) {
        dataService.deleteHobby(hobby)
        loadHobbies()
    }
    
    func completeSession(_ hobby: Hobby) {
        dataService.completeHobbySession(hobby)
        loadHobbies()
    }
}

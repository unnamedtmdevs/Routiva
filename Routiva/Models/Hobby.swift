//
//  Hobby.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import Foundation

struct Hobby: Identifiable, Codable {
    let id: UUID
    var name: String
    var icon: String
    var scheduledTimes: [ScheduledTime]
    var totalSessions: Int
    var lastSession: Date?
    var notes: String
    
    init(
        id: UUID = UUID(),
        name: String,
        icon: String = "star.fill",
        scheduledTimes: [ScheduledTime] = [],
        totalSessions: Int = 0,
        lastSession: Date? = nil,
        notes: String = ""
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.scheduledTimes = scheduledTimes
        self.totalSessions = totalSessions
        self.lastSession = lastSession
        self.notes = notes
    }
}

struct ScheduledTime: Identifiable, Codable {
    let id: UUID
    var dayOfWeek: Int // 1-7, Sunday = 1
    var hour: Int
    var minute: Int
    var isEnabled: Bool
    
    init(
        id: UUID = UUID(),
        dayOfWeek: Int,
        hour: Int,
        minute: Int,
        isEnabled: Bool = true
    ) {
        self.id = id
        self.dayOfWeek = dayOfWeek
        self.hour = hour
        self.minute = minute
        self.isEnabled = isEnabled
    }
    
    var formattedTime: String {
        String(format: "%02d:%02d", hour, minute)
    }
    
    var dayName: String {
        let calendar = Calendar.current
        let weekdaySymbols = calendar.shortWeekdaySymbols
        return weekdaySymbols[dayOfWeek - 1]
    }
}

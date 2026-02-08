//
//  Extensions.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

// MARK: - View Extensions
extension View {
    /// Apply standard card styling
    func cardStyle() -> some View {
        self
            .background(Theme.cardBackground)
            .cornerRadius(Theme.CornerRadius.md)
    }
    
    /// Apply primary button styling
    func primaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.headline)
            .foregroundColor(Theme.background)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Theme.primary)
            .cornerRadius(Theme.CornerRadius.md)
    }
    
    /// Apply secondary button styling
    func secondaryButtonStyle() -> some View {
        self
            .font(Theme.Typography.headline)
            .foregroundColor(Theme.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Theme.cardBackground)
            .cornerRadius(Theme.CornerRadius.md)
            .overlay(
                RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                    .stroke(Theme.primary, lineWidth: 2)
            )
    }
}

// MARK: - Date Extensions
extension Date {
    func timeAgo() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
}

// MARK: - Double Extensions
extension Double {
    func formatDistance() -> String {
        if self < 1000 {
            return String(format: "%.0f m", self)
        } else {
            return String(format: "%.2f km", self / 1000)
        }
    }
}

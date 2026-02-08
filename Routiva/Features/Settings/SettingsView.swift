//
//  SettingsView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject private var dataService = DataService.shared
    @State private var userName = ""
    @State private var showingResetAlert = false
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    headerSection
                    profileSection
                    statsSection
                    aboutSection
                    dangerZoneSection
                }
                .padding()
            }
        }
        .onAppear {
            userName = dataService.user.name
        }
        .alert("Reset All Data", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetAllData()
            }
        } message: {
            Text("This will delete all your data including routes, skills, hobbies, and notes. This action cannot be undone.")
        }
    }
    
    private var headerSection: some View {
        Text("Settings")
            .font(Theme.Typography.largeTitle)
            .foregroundColor(Theme.textPrimary)
    }
    
    private var profileSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Profile")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Name")
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.textSecondary)
                
                TextField("Your name", text: $userName)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textPrimary)
                    .padding()
                    .background(Theme.cardBackground)
                    .cornerRadius(Theme.CornerRadius.md)
                    .onChange(of: userName) { newValue in
                        var updatedUser = dataService.user
                        updatedUser.name = newValue
                        dataService.updateUser(updatedUser)
                    }
            }
            .padding()
            .cardStyle()
        }
    }
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Your Stats")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            VStack(spacing: Theme.Spacing.sm) {
                StatRow(label: "Total Points", value: "\(dataService.user.totalPoints)")
                StatRow(label: "Completed Walks", value: "\(dataService.user.completedWalks)")
                StatRow(label: "Activities Completed", value: "\(dataService.user.activitiesCompleted)")
                StatRow(label: "Skills Tracked", value: "\(dataService.user.skillsTracked)")
                StatRow(label: "Member Since", value: formatDate(dataService.user.joinedDate))
            }
            .padding()
            .cardStyle()
        }
    }
    
    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("About")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    Text("Version")
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    Text("1.0.0")
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Divider()
                    .background(Theme.textSecondary.opacity(0.3))
                
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Routiva")
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("Enhance your daily life through mindful walks, hobby scheduling, and skill development.")
                        .font(Theme.Typography.footnote)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            .padding()
            .cardStyle()
        }
    }
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Danger Zone")
                .font(Theme.Typography.title3)
                .foregroundColor(.red)
            
            Button(action: {
                showingResetAlert = true
            }) {
                Text("Reset All Data")
                    .font(Theme.Typography.headline)
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Theme.cardBackground)
                    .cornerRadius(Theme.CornerRadius.md)
                    .overlay(
                        RoundedRectangle(cornerRadius: Theme.CornerRadius.md)
                            .stroke(Color.red, lineWidth: 2)
                    )
            }
        }
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
    
    private func resetAllData() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "routiva_user")
        defaults.removeObject(forKey: "routiva_routes")
        defaults.removeObject(forKey: "routiva_geoNotes")
        defaults.removeObject(forKey: "routiva_hobbies")
        defaults.removeObject(forKey: "routiva_skills")
        defaults.removeObject(forKey: "routiva_onboardingComplete")
        
        exit(0)
    }
}

struct StatRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.primary)
        }
    }
}

#Preview("iPhone 15 Pro Max") {
    SettingsView()
}

#Preview("iPhone SE") {
    SettingsView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPad Air 11-inch") {
    SettingsView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M2)"))
}

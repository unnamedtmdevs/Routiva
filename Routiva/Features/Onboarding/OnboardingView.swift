//
//  OnboardingView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct OnboardingView: View {
    @Binding var isOnboardingComplete: Bool
    @State private var currentPage = 0
    @State private var userName = ""
    @State private var selectedWalkTime = "Morning"
    @State private var selectedHobbies: Set<String> = []
    
    private let walkTimes = ["Morning", "Afternoon", "Evening"]
    private let hobbyOptions = ["Reading", "Painting", "Music", "Cooking", "Photography", "Writing", "Gardening", "Fitness"]
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            VStack(spacing: 0) {
                if currentPage < 4 {
                    HStack {
                        Spacer()
                        Button(action: skipOnboarding) {
                            Text("Skip")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                        }
                        .padding()
                    }
                }
                
                TabView(selection: $currentPage) {
                    welcomePage.tag(0)
                    namePage.tag(1)
                    walkPreferencesPage.tag(2)
                    hobbyPreferencesPage.tag(3)
                    skillTrackingPage.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                pageIndicator
                    .padding(.bottom, Theme.Spacing.xl)
                
                navigationButtons
                    .padding(.horizontal, Theme.Spacing.xl)
                    .padding(.bottom, Theme.Spacing.xxl)
            }
        }
    }
    
    private var welcomePage: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            Image(systemName: "figure.walk")
                .resizable()
                .scaledToFit()
                .frame(width: 120, height: 120)
                .foregroundColor(Theme.primary)
            
            Text("Welcome to Routiva")
                .font(Theme.Typography.largeTitle)
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
            
            Text("Enhance your daily life through mindful walks, hobby scheduling, and skill development")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xxl)
            
            Spacer()
        }
    }
    
    private var namePage: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            Image(systemName: "person.circle.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(Theme.primary)
            
            Text("What's your name?")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.textPrimary)
            
            Text("Let's personalize your experience")
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.textSecondary)
            
            TextField("Enter your name", text: $userName)
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textPrimary)
                .padding()
                .background(Theme.cardBackground)
                .cornerRadius(Theme.CornerRadius.md)
                .padding(.horizontal, Theme.Spacing.xxl)
            
            Spacer()
        }
    }
    
    private var walkPreferencesPage: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            Image(systemName: "map.fill")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(Theme.primary)
            
            Text("Mindful Walks")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.textPrimary)
            
            Text("When do you prefer to take your walks?")
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xxl)
            
            VStack(spacing: Theme.Spacing.md) {
                ForEach(walkTimes, id: \.self) { time in
                    Button(action: {
                        selectedWalkTime = time
                    }) {
                        HStack {
                            Text(time)
                                .font(Theme.Typography.headline)
                                .foregroundColor(selectedWalkTime == time ? Theme.background : Theme.textPrimary)
                            Spacer()
                            if selectedWalkTime == time {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.background)
                            }
                        }
                        .padding()
                        .background(selectedWalkTime == time ? Theme.primary : Theme.cardBackground)
                        .cornerRadius(Theme.CornerRadius.md)
                    }
                }
            }
            .padding(.horizontal, Theme.Spacing.xxl)
            
            Spacer()
        }
    }
    
    private var hobbyPreferencesPage: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.xl) {
                Image(systemName: "star.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)
                    .foregroundColor(Theme.primary)
                    .padding(.top, Theme.Spacing.xxl)
                
                Text("Your Hobbies")
                    .font(Theme.Typography.title)
                    .foregroundColor(Theme.textPrimary)
                
                Text("Select hobbies you'd like to schedule")
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Theme.Spacing.xxl)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: Theme.Spacing.md) {
                    ForEach(hobbyOptions, id: \.self) { hobby in
                        Button(action: {
                            if selectedHobbies.contains(hobby) {
                                selectedHobbies.remove(hobby)
                            } else {
                                selectedHobbies.insert(hobby)
                            }
                        }) {
                            VStack(spacing: Theme.Spacing.sm) {
                                Image(systemName: iconForHobby(hobby))
                                    .font(.system(size: 30))
                                    .foregroundColor(selectedHobbies.contains(hobby) ? Theme.background : Theme.primary)
                                
                                Text(hobby)
                                    .font(Theme.Typography.footnote)
                                    .foregroundColor(selectedHobbies.contains(hobby) ? Theme.background : Theme.textPrimary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(selectedHobbies.contains(hobby) ? Theme.primary : Theme.cardBackground)
                            .cornerRadius(Theme.CornerRadius.md)
                        }
                    }
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .padding(.bottom, Theme.Spacing.xxl)
            }
        }
    }
    
    private var skillTrackingPage: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            Image(systemName: "chart.line.uptrend.xyaxis")
                .resizable()
                .scaledToFit()
                .frame(width: 100, height: 100)
                .foregroundColor(Theme.primary)
            
            Text("Skill Tracking")
                .font(Theme.Typography.title)
                .foregroundColor(Theme.textPrimary)
            
            Text("Track your progress with interactive challenges and daily tips to enhance your personal development")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Theme.Spacing.xxl)
            
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                featureItem(icon: "target", title: "Set Goals", description: "Define and track your skill goals")
                featureItem(icon: "trophy.fill", title: "Complete Challenges", description: "Earn XP and level up your skills")
                featureItem(icon: "lightbulb.fill", title: "Daily Tips", description: "Get personalized tips every day")
            }
            .padding(.horizontal, Theme.Spacing.xxl)
            
            Spacer()
        }
    }
    
    private func featureItem(icon: String, title: String, description: String) -> some View {
        HStack(spacing: Theme.Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Theme.primary)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(Theme.Typography.headline)
                    .foregroundColor(Theme.textPrimary)
                Text(description)
                    .font(Theme.Typography.footnote)
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }
    
    private var pageIndicator: some View {
        HStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<5) { index in
                Circle()
                    .fill(index == currentPage ? Theme.primary : Theme.textSecondary.opacity(0.3))
                    .frame(width: 8, height: 8)
            }
        }
    }
    
    private var navigationButtons: some View {
        HStack(spacing: Theme.Spacing.md) {
            if currentPage > 0 {
                Button(action: previousPage) {
                    Text("Back")
                        .secondaryButtonStyle()
                }
            }
            
            Button(action: nextPage) {
                Text(currentPage == 4 ? "Get Started" : "Next")
                    .primaryButtonStyle()
            }
        }
    }
    
    private func nextPage() {
        if currentPage < 4 {
            currentPage += 1
        } else {
            completeOnboarding()
        }
    }
    
    private func previousPage() {
        if currentPage > 0 {
            currentPage -= 1
        }
    }
    
    private func skipOnboarding() {
        completeOnboarding()
    }
    
    private func completeOnboarding() {
        var preferences = UserPreferences()
        preferences.preferredWalkTime = selectedWalkTime
        preferences.selectedHobbies = Array(selectedHobbies)
        
        let user = User(name: userName.isEmpty ? "User" : userName, preferences: preferences)
        DataService.shared.updateUser(user)
        
        isOnboardingComplete = true
    }
    
    private func iconForHobby(_ hobby: String) -> String {
        switch hobby {
        case "Reading": return "book.fill"
        case "Painting": return "paintbrush.fill"
        case "Music": return "music.note"
        case "Cooking": return "frying.pan"
        case "Photography": return "camera.fill"
        case "Writing": return "pencil"
        case "Gardening": return "leaf.fill"
        case "Fitness": return "figure.run"
        default: return "star.fill"
        }
    }
}

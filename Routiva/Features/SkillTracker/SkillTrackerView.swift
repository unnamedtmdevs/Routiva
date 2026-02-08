//
//  SkillTrackerView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct SkillTrackerView: View {
    @StateObject private var viewModel = SkillTrackerViewModel()
    @State private var selectedSkill: Skill?
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    headerSection
                    
                    if viewModel.skills.isEmpty {
                        emptyStateView
                    } else {
                        skillsSection
                    }
                }
                .padding()
            }
        }
        .sheet(item: $selectedSkill) { skill in
            SkillDetailView(skill: skill, viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingAddSkill) {
            AddSkillView(viewModel: viewModel)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Skill Tracker")
                    .font(Theme.Typography.largeTitle)
                    .foregroundColor(Theme.textPrimary)
                
                Text("Track progress and complete challenges")
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Button(action: {
                viewModel.showingAddSkill = true
            }) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(Theme.primary)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: Theme.Spacing.xl) {
            Spacer()
            
            Image(systemName: "chart.line.uptrend.xyaxis.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(Theme.textSecondary)
            
            Text("No Skills Yet")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.textPrimary)
            
            Text("Start tracking your first skill and unlock your potential")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.showingAddSkill = true
            }) {
                Text("Add Skill")
                    .primaryButtonStyle()
            }
            .padding(.top)
            
            Spacer()
        }
        .padding()
    }
    
    private var skillsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(viewModel.skills) { skill in
                SkillCard(skill: skill) {
                    selectedSkill = skill
                }
            }
        }
    }
}

struct SkillCard: View {
    let skill: Skill
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(skill.name)
                            .font(Theme.Typography.headline)
                            .foregroundColor(Theme.textPrimary)
                        
                        Text(skill.category)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                    
                    Spacer()
                    
                    VStack(spacing: 4) {
                        Text("Level \(skill.currentLevel)")
                            .font(Theme.Typography.title3)
                            .foregroundColor(Theme.primary)
                        
                        if skill.streak > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "flame.fill")
                                    .foregroundColor(.orange)
                                Text("\(skill.streak)")
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.textSecondary)
                            }
                        }
                    }
                }
                
                VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                    HStack {
                        Text("XP: \(skill.currentLevelXP) / \(skill.xpForNextLevel)")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                        
                        Spacer()
                        
                        Text("\(Int(skill.progress * 100))%")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                    
                    ProgressView(value: skill.progress)
                        .tint(Theme.primary)
                }
                
                HStack {
                    Label("\(skill.challenges.count) challenges", systemImage: "target")
                    
                    Spacer()
                    
                    if let lastPracticed = skill.lastPracticed {
                        Text("Last: \(lastPracticed.timeAgo())")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.textSecondary)
            }
            .padding()
            .cardStyle()
        }
    }
}

struct AddSkillView: View {
    @ObservedObject var viewModel: SkillTrackerViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var skillName = ""
    @State private var selectedCategory = "Language"
    @State private var dailyGoal = 100
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Skill Name")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            TextField("e.g., Spanish, Guitar, Painting", text: $skillName)
                                .font(Theme.Typography.body)
                                .foregroundColor(Theme.textPrimary)
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(Theme.CornerRadius.md)
                        }
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Category")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: Theme.Spacing.sm) {
                                    ForEach(viewModel.skillCategories, id: \.self) { category in
                                        Button(action: {
                                            selectedCategory = category
                                        }) {
                                            Text(category)
                                                .font(Theme.Typography.callout)
                                                .foregroundColor(selectedCategory == category ? Theme.background : Theme.textPrimary)
                                                .padding(.horizontal, Theme.Spacing.lg)
                                                .padding(.vertical, Theme.Spacing.sm)
                                                .background(selectedCategory == category ? Theme.primary : Theme.cardBackground)
                                                .cornerRadius(Theme.CornerRadius.xl)
                                        }
                                    }
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Daily XP Goal")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            HStack {
                                Text("\(dailyGoal) XP")
                                    .font(Theme.Typography.headline)
                                    .foregroundColor(Theme.primary)
                                
                                Spacer()
                            }
                            .padding()
                            .cardStyle()
                            
                            Slider(value: Binding(
                                get: { Double(dailyGoal) },
                                set: { dailyGoal = Int($0) }
                            ), in: 50...500, step: 50)
                            .tint(Theme.primary)
                        }
                        
                        Button(action: saveSkill) {
                            Text("Start Tracking")
                                .primaryButtonStyle()
                        }
                        .disabled(skillName.isEmpty)
                        .opacity(skillName.isEmpty ? 0.5 : 1.0)
                    }
                    .padding()
                }
            }
            .navigationTitle("New Skill")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
    
    private func saveSkill() {
        let skill = Skill(
            name: skillName,
            category: selectedCategory,
            dailyGoal: dailyGoal
        )
        viewModel.addSkill(skill)
        dismiss()
    }
}

struct SkillDetailView: View {
    let skill: Skill
    @ObservedObject var viewModel: SkillTrackerViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        progressSection
                        dailyTipSection
                        challengesSection
                        completedChallengesSection
                        
                        Button(action: {
                            viewModel.deleteSkill(skill)
                            dismiss()
                        }) {
                            Text("Delete Skill")
                                .font(Theme.Typography.headline)
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Theme.cardBackground)
                                .cornerRadius(Theme.CornerRadius.md)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle(skill.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                    .foregroundColor(Theme.textSecondary)
                }
            }
        }
    }
    
    private var progressSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Level \(skill.currentLevel)")
                        .font(Theme.Typography.largeTitle)
                        .foregroundColor(Theme.primary)
                    
                    Text(skill.category)
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                if skill.streak > 0 {
                    VStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 32))
                            .foregroundColor(.orange)
                        
                        Text("\(skill.streak) day streak")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
            }
            
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                HStack {
                    Text("Progress to Level \(skill.currentLevel + 1)")
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.textPrimary)
                    
                    Spacer()
                    
                    Text("\(skill.currentLevelXP) / \(skill.xpForNextLevel) XP")
                        .font(Theme.Typography.callout)
                        .foregroundColor(Theme.textSecondary)
                }
                
                ProgressView(value: skill.progress)
                    .tint(Theme.primary)
                    .scaleEffect(y: 2)
            }
            .padding()
            .cardStyle()
            
            HStack(spacing: Theme.Spacing.md) {
                StatBox(label: "Total XP", value: "\(skill.totalXP)")
                StatBox(label: "Daily Goal", value: "\(skill.dailyGoal)")
            }
        }
    }
    
    private var dailyTipSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(Theme.primary)
                
                Text("Daily Tip")
                    .font(Theme.Typography.title3)
                    .foregroundColor(Theme.textPrimary)
            }
            
            Text(viewModel.getDailyTip(for: skill))
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textPrimary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardStyle()
        }
    }
    
    private var challengesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Active Challenges")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            if skill.challenges.isEmpty {
                Text("No active challenges")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            } else {
                ForEach(skill.challenges) { challenge in
                    ChallengeCard(challenge: challenge) {
                        viewModel.completeChallenge(skillId: skill.id, challengeId: challenge.id)
                    }
                }
            }
        }
    }
    
    private var completedChallengesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Completed Challenges")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            if skill.completedChallenges.isEmpty {
                Text("No completed challenges yet")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            } else {
                ForEach(skill.completedChallenges.prefix(5)) { challenge in
                    CompletedChallengeCard(challenge: challenge)
                }
            }
        }
    }
}

struct ChallengeCard: View {
    let challenge: Challenge
    let onComplete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Text(challenge.difficulty.emoji)
                    .font(.system(size: 20))
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text(challenge.difficulty.rawValue)
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(Theme.primary)
                    Text("+\(challenge.xpReward) XP")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            
            Text(challenge.description)
                .font(Theme.Typography.footnote)
                .foregroundColor(Theme.textSecondary)
            
            Button(action: onComplete) {
                Text("Complete Challenge")
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.background)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Theme.Spacing.md)
                    .background(Theme.primary)
                    .cornerRadius(Theme.CornerRadius.md)
            }
        }
        .padding()
        .cardStyle()
    }
}

struct CompletedChallengeCard: View {
    let challenge: Challenge
    
    var body: some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(Theme.primary)
                .font(.system(size: 24))
            
            VStack(alignment: .leading, spacing: 4) {
                Text(challenge.title)
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.textPrimary)
                
                if let completedDate = challenge.completedDate {
                    Text("Completed \(completedDate.timeAgo())")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.textSecondary)
                }
            }
            
            Spacer()
            
            Text("+\(challenge.xpReward) XP")
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.textSecondary)
        }
        .padding()
        .cardStyle()
    }
}

#Preview("iPhone 15 Pro Max") {
    SkillTrackerView()
}

#Preview("iPhone SE") {
    SkillTrackerView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPad Air 11-inch") {
    SkillTrackerView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M2)"))
}

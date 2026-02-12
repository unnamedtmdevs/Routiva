//
//  HobbySchedulerView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI

struct HobbySchedulerView: View {
    @StateObject private var viewModel = HobbySchedulerViewModel()
    @State private var selectedHobby: Hobby?
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                    headerSection
                    
                    if viewModel.hobbies.isEmpty {
                        emptyStateView
                    } else {
                        hobbiesSection
                    }
                }
                .padding()
            }
        }
        .sheet(item: $selectedHobby) { hobby in
            HobbyDetailView(hobby: hobby, viewModel: viewModel)
        }
        .sheet(isPresented: $viewModel.showingAddHobby) {
            AddHobbyView(viewModel: viewModel)
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                Text("Hobby Scheduler")
                    .font(Theme.Typography.largeTitle)
                    .foregroundColor(Theme.textPrimary)
                
                Text("Schedule and track your hobbies")
                    .font(Theme.Typography.callout)
                    .foregroundColor(Theme.textSecondary)
            }
            
            Spacer()
            
            Button(action: {
                viewModel.showingAddHobby = true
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
            
            Image(systemName: "star.circle")
                .resizable()
                .scaledToFit()
                .frame(width: 80, height: 80)
                .foregroundColor(Theme.textSecondary)
            
            Text("No Hobbies Yet")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.textPrimary)
            
            Text("Add your first hobby to start scheduling activities")
                .font(Theme.Typography.body)
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.showingAddHobby = true
            }) {
                Text("Add Hobby")
                    .primaryButtonStyle()
            }
            .padding(.top)
            
            Spacer()
        }
        .padding()
    }
    
    private var hobbiesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            ForEach(viewModel.hobbies) { hobby in
                HobbyCard(hobby: hobby) {
                    selectedHobby = hobby
                } onComplete: {
                    viewModel.completeSession(hobby)
                }
            }
        }
    }
}

struct HobbyCard: View {
    let hobby: Hobby
    let action: () -> Void
    let onComplete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            HStack {
                Image(systemName: hobby.icon)
                    .font(.system(size: 28))
                    .foregroundColor(Theme.primary)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(hobby.name)
                        .font(Theme.Typography.headline)
                        .foregroundColor(Theme.textPrimary)
                    
                    Text("\(hobby.totalSessions) sessions completed")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.textSecondary)
                }
                
                Spacer()
                
                Button(action: action) {
                    Image(systemName: "chevron.right")
                        .foregroundColor(Theme.textSecondary)
                }
            }
            
            if !hobby.scheduledTimes.isEmpty {
                Divider()
                    .background(Theme.textSecondary.opacity(0.3))
                
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    Text("Scheduled Times")
                        .font(Theme.Typography.caption)
                        .foregroundColor(Theme.textSecondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Theme.Spacing.sm) {
                            ForEach(hobby.scheduledTimes.prefix(3)) { time in
                                if time.isEnabled {
                                    HStack(spacing: 4) {
                                        Text(time.dayName)
                                        Text(time.formattedTime)
                                    }
                                    .font(Theme.Typography.caption)
                                    .foregroundColor(Theme.background)
                                    .padding(.horizontal, Theme.Spacing.sm)
                                    .padding(.vertical, 4)
                                    .background(Theme.primary)
                                    .cornerRadius(Theme.CornerRadius.sm)
                                }
                            }
                        }
                    }
                }
            }
            
            Button(action: onComplete) {
                Text("Complete Session")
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

struct AddHobbyView: View {
    @ObservedObject var viewModel: HobbySchedulerViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var hobbyName = ""
    @State private var selectedIcon = "star.fill"
    @State private var notes = ""
    
    let icons = ["star.fill", "book.fill", "paintbrush.fill", "music.note", "camera.fill", "leaf.fill", "figure.run", "frying.pan", "pencil", "heart.fill"]
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Hobby Name")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            TextField("Enter hobby name", text: $hobbyName)
                                .font(Theme.Typography.body)
                                .foregroundColor(Theme.textPrimary)
                                .padding()
                                .background(Theme.cardBackground)
                                .cornerRadius(Theme.CornerRadius.md)
                        }
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Icon")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 60))], spacing: Theme.Spacing.md) {
                                ForEach(icons, id: \.self) { icon in
                                    Button(action: {
                                        selectedIcon = icon
                                    }) {
                                        Image(systemName: icon)
                                            .font(.system(size: 28))
                                            .foregroundColor(selectedIcon == icon ? Theme.background : Theme.primary)
                                            .frame(width: 60, height: 60)
                                            .background(selectedIcon == icon ? Theme.primary : Theme.cardBackground)
                                            .cornerRadius(Theme.CornerRadius.md)
                                    }
                                }
                            }
                        }
                        
                        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                            Text("Notes (Optional)")
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                            
                            ZStack(alignment: .topLeading) {
                                Theme.cardBackground
                                    .cornerRadius(Theme.CornerRadius.md)
                                
                                if #available(iOS 16.0, *) {
                                    TextEditor(text: $notes)
                                        .font(Theme.Typography.body)
                                        .foregroundColor(Theme.textPrimary)
                                        .scrollContentBackground(.hidden)
                                        .background(Color.clear)
                                        .frame(height: 100)
                                        .padding(8)
                                } else {
                                    TextEditor(text: $notes)
                                        .font(Theme.Typography.body)
                                        .foregroundColor(Theme.textPrimary)
                                        .frame(height: 100)
                                        .padding(8)
                                        .onAppear {
                                            UITextView.appearance().backgroundColor = .clear
                                        }
                                }
                            }
                            .frame(height: 100)
                        }
                        
                        Button(action: saveHobby) {
                            Text("Add Hobby")
                                .primaryButtonStyle()
                        }
                        .disabled(hobbyName.isEmpty)
                        .opacity(hobbyName.isEmpty ? 0.5 : 1.0)
                    }
                    .padding()
                }
            }
            .navigationTitle("New Hobby")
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
    
    private func saveHobby() {
        let hobby = Hobby(name: hobbyName, icon: selectedIcon, notes: notes)
        viewModel.addHobby(hobby)
        dismiss()
    }
}

struct HobbyDetailView: View {
    let hobby: Hobby
    @ObservedObject var viewModel: HobbySchedulerViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var editedHobby: Hobby
    @State private var isEditing = false
    
    init(hobby: Hobby, viewModel: HobbySchedulerViewModel) {
        self.hobby = hobby
        self.viewModel = viewModel
        _editedHobby = State(initialValue: hobby)
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Theme.background.ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                        statsSection
                        scheduledTimesSection
                        notesSection
                        
                        Button(action: {
                            viewModel.completeSession(hobby)
                            dismiss()
                        }) {
                            Text("Complete Session")
                                .primaryButtonStyle()
                        }
                        
                        Button(action: {
                            viewModel.deleteHobby(hobby)
                            dismiss()
                        }) {
                            Text("Delete Hobby")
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
            .navigationTitle(hobby.name)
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
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Statistics")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            HStack(spacing: Theme.Spacing.md) {
                StatBox(label: "Total Sessions", value: "\(hobby.totalSessions)")
                
                if let lastSession = hobby.lastSession {
                    StatBox(label: "Last Session", value: lastSession.timeAgo())
                }
            }
        }
    }
    
    private var scheduledTimesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Scheduled Times")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            if hobby.scheduledTimes.isEmpty {
                Text("No scheduled times yet")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            } else {
                ForEach(hobby.scheduledTimes) { time in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(time.dayName)
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textPrimary)
                            Text(time.formattedTime)
                                .font(Theme.Typography.headline)
                                .foregroundColor(Theme.primary)
                        }
                        
                        Spacer()
                        
                        Image(systemName: time.isEnabled ? "bell.fill" : "bell.slash.fill")
                            .foregroundColor(time.isEnabled ? Theme.primary : Theme.textSecondary)
                    }
                    .padding()
                    .cardStyle()
                }
            }
        }
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Notes")
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.textPrimary)
            
            if hobby.notes.isEmpty {
                Text("No notes")
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textSecondary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            } else {
                Text(hobby.notes)
                    .font(Theme.Typography.body)
                    .foregroundColor(Theme.textPrimary)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardStyle()
            }
        }
    }
}

struct StatBox: View {
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text(label)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.textSecondary)
            
            Text(value)
                .font(Theme.Typography.title3)
                .foregroundColor(Theme.primary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }
}

#Preview("iPhone 15 Pro Max") {
    HobbySchedulerView()
}

#Preview("iPhone SE") {
    HobbySchedulerView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPad Air 11-inch") {
    HobbySchedulerView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M2)"))
}

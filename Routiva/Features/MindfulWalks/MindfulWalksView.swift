//
//  MindfulWalksView.swift
//  Routiva
//
//  Created by Simon Bakhanets on 08.02.2026.
//

import SwiftUI
import MapKit

struct MindfulWalksView: View {
    @StateObject private var viewModel = MindfulWalksViewModel()
    @State private var selectedRouteForDetail: Route?
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            if viewModel.isWalking {
                activeWalkView
            } else {
                routeListView
            }
        }
    }
    
    private var routeListView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Theme.Spacing.lg) {
                headerSection
                statsSection
                filterSection
                routesSection
            }
            .padding()
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            Text("Mindful Walks")
                .font(Theme.Typography.largeTitle)
                .foregroundColor(Theme.textPrimary)
            
            Text("Discover routes and earn points")
                .font(Theme.Typography.callout)
                .foregroundColor(Theme.textSecondary)
        }
    }
    
    private var statsSection: some View {
        HStack(spacing: Theme.Spacing.md) {
            StatCard(
                icon: "checkmark.circle.fill",
                value: "\(viewModel.completedRoutes.count)",
                label: "Completed"
            )
            
            StatCard(
                icon: "map.fill",
                value: "\(viewModel.availableRoutes.count)",
                label: "Available"
            )
            
            StatCard(
                icon: "star.fill",
                value: "\(DataService.shared.user.totalPoints)",
                label: "Points"
            )
        }
    }
    
    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Theme.Spacing.sm) {
                ForEach(viewModel.categories, id: \.self) { category in
                    Button(action: {
                        viewModel.filterCategory = category
                    }) {
                        Text(category)
                            .font(Theme.Typography.callout)
                            .foregroundColor(viewModel.filterCategory == category ? Theme.background : Theme.textPrimary)
                            .padding(.horizontal, Theme.Spacing.lg)
                            .padding(.vertical, Theme.Spacing.sm)
                            .background(viewModel.filterCategory == category ? Theme.primary : Theme.cardBackground)
                            .cornerRadius(Theme.CornerRadius.xl)
                    }
                }
            }
        }
    }
    
    private var routesSection: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.md) {
            Text("Available Routes")
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.textPrimary)
            
            ForEach(viewModel.filteredRoutes) { route in
                RouteCard(route: route) {
                    selectedRouteForDetail = route
                }
            }
        }
        .sheet(item: $selectedRouteForDetail) { route in
            RouteDetailView(route: route, viewModel: viewModel)
        }
    }
    
    private var activeWalkView: some View {
        VStack(spacing: 0) {
            MapViewContainer(route: viewModel.selectedRoute)
                .frame(height: 400)
                .cornerRadius(Theme.CornerRadius.lg)
                .padding()
            
            VStack(spacing: Theme.Spacing.xl) {
                if let route = viewModel.selectedRoute {
                    Text(route.name)
                        .font(Theme.Typography.title)
                        .foregroundColor(Theme.textPrimary)
                }
                
                HStack(spacing: Theme.Spacing.xxl) {
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("Distance")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                        Text(viewModel.currentDistance.formatDistance())
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.primary)
                    }
                    
                    VStack(spacing: Theme.Spacing.sm) {
                        Text("Time")
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                        Text(viewModel.formattedElapsedTime())
                            .font(Theme.Typography.title2)
                            .foregroundColor(Theme.primary)
                    }
                    
                    if let route = viewModel.selectedRoute {
                        VStack(spacing: Theme.Spacing.sm) {
                            Text("Target")
                                .font(Theme.Typography.caption)
                                .foregroundColor(Theme.textSecondary)
                            Text(route.formattedDistance)
                                .font(Theme.Typography.title2)
                                .foregroundColor(Theme.textPrimary)
                        }
                    }
                }
                .padding()
                .cardStyle()
                
                if let route = viewModel.selectedRoute {
                    ProgressView(value: min(viewModel.currentDistance / route.distance, 1.0))
                        .tint(Theme.primary)
                        .scaleEffect(y: 2)
                        .padding(.horizontal)
                }
                
                VStack(spacing: Theme.Spacing.md) {
                    if let route = viewModel.selectedRoute, viewModel.currentDistance >= route.distance {
                        Button(action: {
                            viewModel.completeWalk()
                        }) {
                            Text("Complete Walk")
                                .primaryButtonStyle()
                        }
                    }
                    
                    Button(action: {
                        viewModel.cancelWalk()
                    }) {
                        Text("Cancel")
                            .secondaryButtonStyle()
                    }
                }
                .padding(.horizontal)
            }
            .padding()
            
            Spacer()
        }
    }
}

struct StatCard: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(Theme.primary)
            
            Text(value)
                .font(Theme.Typography.title2)
                .foregroundColor(Theme.textPrimary)
            
            Text(label)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .cardStyle()
    }
}

struct RouteCard: View {
    let route: Route
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: Theme.Spacing.md) {
                VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
                    HStack {
                        Text(route.name)
                            .font(Theme.Typography.headline)
                            .foregroundColor(Theme.textPrimary)
                        
                        if route.isCompleted {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundColor(Theme.primary)
                        }
                    }
                    
                    Text(route.description)
                        .font(Theme.Typography.footnote)
                        .foregroundColor(Theme.textSecondary)
                        .lineLimit(2)
                    
                    HStack(spacing: Theme.Spacing.lg) {
                        Label(route.formattedDistance, systemImage: "location.fill")
                        Label(route.formattedDuration, systemImage: "clock.fill")
                        Label("\(route.pointsReward) pts", systemImage: "star.fill")
                    }
                    .font(Theme.Typography.caption)
                    .foregroundColor(Theme.textSecondary)
                    
                    HStack {
                        Text(route.difficulty.emoji)
                        Text(route.difficulty.rawValue)
                            .font(Theme.Typography.caption)
                            .foregroundColor(Theme.textSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(Theme.textSecondary)
            }
            .padding()
            .cardStyle()
        }
    }
}

struct RouteDetailView: View {
    let route: Route
    @ObservedObject var viewModel: MindfulWalksViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: Theme.Spacing.xl) {
                    MapViewContainer(route: route)
                        .frame(height: 300)
                        .cornerRadius(Theme.CornerRadius.lg)
                    
                    VStack(alignment: .leading, spacing: Theme.Spacing.md) {
                        Text(route.name)
                            .font(Theme.Typography.largeTitle)
                            .foregroundColor(Theme.textPrimary)
                        
                        HStack {
                            Text(route.difficulty.emoji)
                            Text(route.difficulty.rawValue)
                                .font(Theme.Typography.callout)
                                .foregroundColor(Theme.textSecondary)
                        }
                        
                        Text(route.description)
                            .font(Theme.Typography.body)
                            .foregroundColor(Theme.textSecondary)
                        
                        Divider()
                            .background(Theme.textSecondary)
                        
                        HStack(spacing: Theme.Spacing.xl) {
                            DetailRow(icon: "location.fill", label: "Distance", value: route.formattedDistance)
                            DetailRow(icon: "clock.fill", label: "Duration", value: route.formattedDuration)
                        }
                        
                        HStack(spacing: Theme.Spacing.xl) {
                            DetailRow(icon: "star.fill", label: "Points", value: "\(route.pointsReward)")
                            DetailRow(icon: "tag.fill", label: "Category", value: route.category)
                        }
                        
                        if route.isCompleted, let completedDate = route.completedDate {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(Theme.primary)
                                Text("Completed \(completedDate.timeAgo())")
                                    .font(Theme.Typography.footnote)
                                    .foregroundColor(Theme.textSecondary)
                            }
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .cardStyle()
                        }
                    }
                    .padding()
                    
                    if !route.isCompleted {
                        Button(action: {
                            dismiss()
                            viewModel.startWalk(route: route)
                        }) {
                            Text("Start Walk")
                                .primaryButtonStyle()
                        }
                        .padding()
                    }
                }
            }
        }
    }
}

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            Label(label, systemImage: icon)
                .font(Theme.Typography.caption)
                .foregroundColor(Theme.textSecondary)
            
            Text(value)
                .font(Theme.Typography.headline)
                .foregroundColor(Theme.textPrimary)
        }
    }
}

struct MapViewContainer: View {
    let route: Route?
    
    init(route: Route?) {
        self.route = route
    }
    
    var body: some View {
        Map(coordinateRegion: .constant(region), annotationItems: annotations) { item in
            MapMarker(coordinate: item.coordinate, tint: .yellow)
        }
        .cornerRadius(Theme.CornerRadius.md)
    }
    
    private var region: MKCoordinateRegion {
        guard let route = route, let firstCoordinate = route.coordinates.first else {
            return MKCoordinateRegion(
                center: CLLocationCoordinate2D(latitude: 37.7749, longitude: -122.4194),
                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
            )
        }
        
        return MKCoordinateRegion(
            center: firstCoordinate.clCoordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        )
    }
    
    private var annotations: [MapAnnotation] {
        guard let route = route else { return [] }
        return route.coordinates.enumerated().map { index, coord in
            MapAnnotation(id: index, coordinate: coord.clCoordinate)
        }
    }
}

struct MapAnnotation: Identifiable {
    let id: Int
    let coordinate: CLLocationCoordinate2D
}

#Preview("iPhone 15 Pro Max") {
    MindfulWalksView()
}

#Preview("iPhone SE") {
    MindfulWalksView()
        .previewDevice(PreviewDevice(rawValue: "iPhone SE (3rd generation)"))
}

#Preview("iPad Air 11-inch") {
    MindfulWalksView()
        .previewDevice(PreviewDevice(rawValue: "iPad Air 11-inch (M2)"))
}

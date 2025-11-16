//
//  MainTabView.swift
//  IOSv2app
//
//  Created for WriterMood App - Main Tab Navigation
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Bindable var appState: AppState
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView(appState: appState)
                .tabItem {
                    Label("Notes", systemImage: "note.text")
                }
                .tag(0)
            
            NavigationStack {
                AnalyticsView(notes: [], appState: appState)
            }
            .tabItem {
                Label("Analytics", systemImage: "chart.bar.fill")
            }
            .tag(1)
            
            SettingsView(appState: appState)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .accentColor(appState.currentAccentColor)
        .onAppear {
            // Customize tab bar appearance
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = .black
            appearance.shadowColor = .clear
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    MainTabView(appState: AppState())
        .modelContainer(for: Note.self, inMemory: true)
}

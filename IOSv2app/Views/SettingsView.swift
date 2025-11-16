//
//  SettingsView.swift
//  IOSv2app
//
//  Settings and customization
//

import SwiftUI

struct SettingsView: View {
    @Bindable var appState: AppState
    @State private var isEditingName = false
    @State private var tempName = ""
    
    var body: some View {
        List {
            // Profile Section
            Section {
                HStack {
                    Image(systemName: "person.circle.fill")
                        .font(.largeTitle)
                        .foregroundColor(appState.currentAccentColor)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        if isEditingName {
                            TextField("Your name", text: $tempName)
                                .textFieldStyle(.roundedBorder)
                                .onSubmit {
                                    appState.userName = tempName
                                    isEditingName = false
                                }
                        } else {
                            Text(appState.userName)
                                .font(.title3.bold())
                            
                            Button("Update your name") {
                                tempName = appState.userName
                                isEditingName = true
                            }
                            .font(.caption)
                            .foregroundColor(appState.currentAccentColor)
                        }
                    }
                }
                .padding(.vertical, 8)
            } header: {
                Text("Profile")
            }
            
            // Theme Section
            Section {
                ForEach(AppState.ThemeOption.allCases, id: \.self) { theme in
                    Button {
                        withAnimation(.easeInOut(duration: 0.3)) {
                            appState.selectedTheme = theme
                        }
                    } label: {
                        HStack {
                            Circle()
                                .fill(theme.color)
                                .frame(width: 24, height: 24)
                            
                            Text(theme.rawValue)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            if appState.selectedTheme == theme {
                                Image(systemName: "checkmark")
                                    .foregroundColor(appState.currentAccentColor)
                            }
                        }
                    }
                }
            } header: {
                Text("Choose Theme")
            } footer: {
                Text("Adaptive theme changes colors based on your detected writing mood")
            }
            
            // Appearance
            Section {
                HStack {
                    Image(systemName: "moon.fill")
                        .foregroundColor(appState.currentAccentColor)
                    
                    Text("Dark Mode")
                    
                    Spacer()
                    
                    Text("System")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text("Appearance")
            }
            
            // About
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Build")
                    Spacer()
                    Text("2025.11.08")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text("About WriterMood")
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    Text("WriterMood - Your AI-Powered Creative Companion")
                        .font(.caption.bold())
                    
                    Text("Discover your emotional patterns through writing with real-time mood detection and beautiful analytics.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.top, 8)
            }
            
            // Data Management
            Section {
                Button {
                    // Export functionality would go here
                } label: {
                    HStack {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(appState.currentAccentColor)
                        Text("Export Notes")
                    }
                }
                
                Button {
                    // Backup functionality would go here
                } label: {
                    HStack {
                        Image(systemName: "icloud.and.arrow.up")
                            .foregroundColor(appState.currentAccentColor)
                        Text("Backup to iCloud")
                    }
                }
            } header: {
                Text("Data")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}


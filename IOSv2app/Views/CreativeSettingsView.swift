//
//  CreativeSettingsView.swift
//  IOSv2app
//
//  Creative writer-focused settings page
//

import SwiftUI
import StoreKit
import UIKit
import HealthKit
import SwiftData

struct CreativeSettingsView: View {
    @Bindable var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.modifiedAt, order: .reverse) private var allNotes: [Note]
    @State private var healthKitManager = HealthKitManager()
    @State private var isEditingName = false
    @State private var tempName = ""
    @State private var showReviewPrompt = false
    @State private var healthKitEnabled = false
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                profileHeader
                writingStatsCard
                personalizationSection
                writingPreferences
                healthKitSection
                aboutSection
            }
            .padding(20)
        }
        .background(BackgroundCanvas(color: appState.currentAccentColor))
        .navigationTitle("Writer's Studio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundStyle(appState.currentAccentColor.gradient)
            }
        }
        .sheet(isPresented: $showReviewPrompt) {
            ReviewSheet(accent: appState.currentAccentColor)
        }
        .task {
            await healthKitManager.checkAuthorizationStatus()
            healthKitEnabled = healthKitManager.isAuthorized
        }
    }
    
    // MARK: - Sections
    
    private var profileHeader: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                appState.currentAccentColor,
                                appState.currentAccentColor.opacity(0.7)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .shadow(color: appState.currentAccentColor.opacity(0.3), radius: 20, y: 10)
                
                Text(String(appState.userName.prefix(1)).uppercased())
                    .font(.system(size: 42, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            
            if isEditingName {
                VStack(spacing: 12) {
                    TextField("Your name", text: $tempName)
                        .font(.title3.bold())
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 14)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(colorScheme == .dark ? Color(.systemGray6) : Color(.systemBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(appState.currentAccentColor.opacity(0.3), lineWidth: 2)
                                )
                        )
                        .submitLabel(.done)
                        .onSubmit(commitNameChange)
                    
                    HStack(spacing: 12) {
                        Button("Cancel") {
                            withAnimation {
                                isEditingName = false
                            }
                        }
                        .buttonStyle(GhostButtonStyle(accent: appState.currentAccentColor))
                        
                        Button("Save") {
                            commitNameChange()
                        }
                        .buttonStyle(PrimaryButtonStyle(accent: appState.currentAccentColor))
                    }
                }
            } else {
                VStack(spacing: 8) {
                    Text(appState.userName)
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                            tempName = appState.userName
                            isEditingName = true
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "pencil")
                                .font(.caption)
                            Text("Edit name")
                                .font(.subheadline)
                        }
                        .foregroundStyle(appState.currentAccentColor.gradient)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(appState.currentAccentColor.opacity(0.12))
                        )
                    }
                }
            }
        }
        .padding(.vertical, 20)
    }
    
    private var writingStatsCard: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "chart.line.uptrend.xyaxis")
                    .font(.title2)
                    .foregroundStyle(appState.currentAccentColor.gradient)
                Text("Your Writing Journey")
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                Spacer()
            }
            
            HStack(spacing: 20) {
                StatItem(
                    icon: "note.text",
                    value: formatNumber(allNotes.count),
                    label: "Notes",
                    color: appState.currentAccentColor
                )
                
                StatItem(
                    icon: "text.word.spacing",
                    value: formatNumber(totalWords),
                    label: "Words",
                    color: appState.currentAccentColor
                )
                
                StatItem(
                    icon: "calendar",
                    value: formatNumber(activeDays),
                    label: "Days",
                    color: appState.currentAccentColor
                )
            }
            
            if let favoriteMood = favoriteMood {
                HStack(spacing: 8) {
                    Image(systemName: "star.fill")
                        .foregroundColor(favoriteMood.color)
                    Text("Favorite mood: \(favoriteMood.rawValue)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? Color(.systemGray6).opacity(0.8)
                        : Color.white.opacity(0.9)
                )
                .shadow(color: appState.currentAccentColor.opacity(0.15), radius: 20, y: 10)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(appState.currentAccentColor.opacity(0.2), lineWidth: 1.5)
        )
    }
    
    private var personalizationSection: some View {
        SettingsCard(title: "Visual Style", icon: "paintpalette.fill", accent: appState.currentAccentColor) {
            VStack(alignment: .leading, spacing: 16) {
                Text("Theme Color")
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(AppState.ThemeOption.allCases, id: \.self) { theme in
                        ThemeCard(theme: theme, isSelected: appState.selectedTheme == theme, appState: appState)
                    }
                }
            }
        }
    }
    
    private var writingPreferences: some View {
        SettingsCard(title: "Writing Preferences", icon: "pencil.and.outline", accent: appState.currentAccentColor) {
            VStack(spacing: 16) {
                Toggle(isOn: $appState.autoDetectMood) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Auto-detect Mood")
                            .foregroundColor(.primary)
                        Text("Automatically detect mood from your writing")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Default Mood")
                        .font(.subheadline.bold())
                        .foregroundColor(.primary)
                    Text("Starting mood when auto-detection is off")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(Mood.allCases, id: \.self) { mood in
                                MoodPickerButton(
                                    mood: mood,
                                    isSelected: appState.defaultMood == mood
                                ) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        appState.defaultMood = mood
                                    }
                                }
                            }
                        }
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Font Size")
                        .font(.subheadline.bold())
                        .foregroundColor(.primary)
                    
                    Picker("Font Size", selection: $appState.fontSize) {
                        ForEach(AppState.FontSize.allCases, id: \.self) { size in
                            Text(size.rawValue).tag(size)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Daily Word Goal")
                        .font(.subheadline.bold())
                        .foregroundColor(.primary)
                    
                    HStack {
                        Stepper(value: $appState.dailyWordGoal, in: 100...5000, step: 50) {
                            Text("\(appState.dailyWordGoal) words")
                                .foregroundColor(.primary)
                        }
                    }
                }
            }
        }
    }
    
    private var healthKitSection: some View {
        SettingsCard(title: "Wellness Tracking", icon: "heart.fill", accent: appState.currentAccentColor) {
            if healthKitManager.isHealthKitAvailable {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(isOn: $healthKitEnabled) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Track Writing in Health")
                                .foregroundColor(.primary)
                            Text("Save writing sessions as mindful activities")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .onChange(of: healthKitEnabled) { _, value in
                        if value {
                            Task {
                                await healthKitManager.requestAuthorization()
                            }
                        }
                    }
                    
                    if healthKitManager.isAuthorized {
                        HStack(spacing: 8) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("Connected to Health")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 4)
                    }
                }
            } else {
                Text("HealthKit is not available on this device")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var aboutSection: some View {
        SettingsCard(title: "About WriterMood", icon: "brain.head.profile", accent: appState.currentAccentColor) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("WriterMood")
                            .font(.headline.bold())
                            .foregroundColor(.primary)
                        Text("Version 1.0.0")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 40))
                        .foregroundStyle(appState.currentAccentColor.gradient)
                }
                
                Text("Your emotional writing companion. Capture thoughts, track moods, and discover your writing patterns.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                
                Divider()
                
                Button {
                    showReviewPrompt = true
                } label: {
                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(appState.currentAccentColor)
                        Text("Rate WriterMood")
                            .foregroundColor(.primary)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var totalWords: Int {
        allNotes.reduce(0) { total, note in
            let combined = "\(note.title) \(note.content)"
            return total + combined.split { $0.isWhitespace || $0.isNewline }.count
        }
    }
    
    private var activeDays: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(allNotes.map { calendar.startOfDay(for: $0.createdAt) })
        return uniqueDays.count
    }
    
    private var favoriteMood: Mood? {
        let moodCounts = Dictionary(grouping: allNotes, by: { $0.mood })
            .mapValues { $0.count }
        return moodCounts.max(by: { $0.value < $1.value })?.key
    }
    
    // MARK: - Helpers
    
    private func commitNameChange() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            appState.userName = tempName.isEmpty ? "Writer" : tempName
            isEditingName = false
        }
    }
    
    private func formatNumber(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

// MARK: - Reusable Components

private struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color.gradient)
            Text(value)
                .font(.title2.bold())
                .foregroundColor(.primary)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.08))
        )
    }
}

private struct SettingsCard<Content: View>: View {
    let title: String
    let icon: String
    let accent: Color
    let content: Content
    @Environment(\.colorScheme) private var colorScheme
    
    init(title: String, icon: String, accent: Color, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.accent = accent
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(accent.gradient)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(accent.opacity(0.15))
                    )
                Text(title)
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                Spacer()
            }
            content
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    colorScheme == .dark
                        ? Color(.systemGray6).opacity(0.6)
                        : Color.white.opacity(0.8)
                )
                .shadow(color: .black.opacity(0.08), radius: 20, y: 8)
        )
    }
}

private struct ThemeCard: View {
    let theme: AppState.ThemeOption
    let isSelected: Bool
    @Bindable var appState: AppState
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                appState.selectedTheme = theme
            }
        } label: {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(theme.color.gradient)
                        .frame(width: 50, height: 50)
                    if isSelected {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 18, weight: .bold))
                    }
                }
                Text(theme.rawValue.components(separatedBy: " ").first ?? theme.rawValue)
                    .font(.caption.bold())
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        isSelected
                            ? theme.color.opacity(colorScheme == .dark ? 0.25 : 0.15)
                            : Color.clear
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(
                                isSelected ? theme.color : Color.secondary.opacity(0.2),
                                lineWidth: isSelected ? 2.5 : 1
                            )
                    )
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
    }
}

private struct MoodPickerButton: View {
    let mood: Mood
    let isSelected: Bool
    let action: () -> Void
    @Environment(\.colorScheme) private var colorScheme
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: mood.icon)
                    .font(.caption)
                Text(mood.rawValue)
                    .font(.caption.bold())
            }
            .foregroundColor(isSelected ? .white : mood.color)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(
                        isSelected
                            ? AnyShapeStyle(mood.color.gradient)
                            : AnyShapeStyle(colorScheme == .dark ? Color(.systemGray6) : Color(.systemGray5))
                    )
            )
            .overlay(
                Capsule()
                    .strokeBorder(
                        isSelected ? Color.clear : mood.color.opacity(0.3),
                        lineWidth: 1.5
                    )
            )
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
    }
}

private struct GhostButtonStyle: ButtonStyle {
    let accent: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .stroke(accent, lineWidth: 1.5)
            )
            .foregroundColor(accent)
            .opacity(configuration.isPressed ? 0.6 : 1.0)
    }
}

private struct PrimaryButtonStyle: ButtonStyle {
    let accent: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(accent.gradient)
            )
            .foregroundColor(.white)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}

private struct ReviewSheet: View {
    let accent: Color
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "star.circle.fill")
                .font(.system(size: 64))
                .foregroundStyle(accent.gradient)
            Text("Love WriterMood?")
                .font(.title2.bold())
                .foregroundColor(.primary)
            Text("Your feedback helps us improve and helps other writers discover their emotional rhythm.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            HStack(spacing: 12) {
                Button("Not now") {}
                    .buttonStyle(GhostButtonStyle(accent: accent))
                Button("Review") {
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                        if #available(iOS 18.0, *) {
                            AppStore.requestReview(in: scene)
                        } else {
                            SKStoreReviewController.requestReview(in: scene)
                        }
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
            }
        }
        .padding(32)
        .presentationDetents([.height(320)])
    }
}

private struct BackgroundCanvas: View {
    @Environment(\.colorScheme) private var colorScheme
    let color: Color
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    color.opacity(colorScheme == .dark ? 0.08 : 0.15),
                    Color(.systemBackground),
                    color.opacity(colorScheme == .dark ? 0.05 : 0.08)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            Circle()
                .fill(color.opacity(colorScheme == .dark ? 0.06 : 0.12))
                .blur(radius: 90)
                .frame(width: 320)
                .offset(x: -160, y: -260)
            Circle()
                .fill(color.opacity(colorScheme == .dark ? 0.04 : 0.08))
                .blur(radius: 110)
                .frame(width: 260)
                .offset(x: 200, y: 320)
        }
    }
}

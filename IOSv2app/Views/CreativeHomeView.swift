//
//  CreativeHomeView.swift
//  IOSv2app
//
//  Modern iOS 26-inspired dashboard for WriterMood
//

import SwiftUI
import SwiftData

struct CreativeHomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.modifiedAt, order: .reverse) private var notes: [Note]
    @Bindable var appState: AppState
    
    @State private var selectedMood: Mood? = nil
    @State private var searchText = ""
    @State private var showingNewNote = false
    @State private var showSettings = false
    @State private var showAnalytics = false
    @State private var showSuggestions = true
    @State private var currentPrompt = WritingPrompt.daily()
    @State private var filteredNotes: [Note] = []
    @State private var appear = false
    @State private var searchWorkItem: DispatchWorkItem?
    @Namespace private var homeNamespace
    @State private var backgroundShift: CGFloat = 0
    @State private var promptGlow = false
    @State private var fabPulse = false
    @FocusState private var searchFocused: Bool
    
    var body: some View {
        NavigationStack {
            ZStack {
                backgroundView
                    .onTapGesture {
                        if searchFocused {
                            withAnimation(.easeOut(duration: 0.25)) {
                                searchFocused = false
                            }
                        }
                    }
                
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 28) {
                        headerSection
                        searchSection
                        moodChipsSection
                        suggestionsSection
                        notesSection
                    }
                    .padding(.horizontal, 22)
                    .padding(.bottom, 140)
                    .padding(.top, 24)
                }
                
                addButton
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 10) {
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showAnalytics = true
                            }
                        } label: {
                            Image(systemName: "chart.pie.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(appState.currentAccentColor)
                                .frame(width: 38, height: 38)
                                .background(
                                    Circle()
                                        .fill(
                                            colorScheme == .dark
                                                ? appState.currentAccentColor.opacity(0.2)
                                                : appState.currentAccentColor.opacity(0.15)
                                        )
                                )
                                .contentShape(Circle())
                        }
                        .buttonStyle(ScaleButtonStyle(scale: 0.92))
                        .accessibilityLabel("Analytics")
                        .accessibilityHint("View your writing statistics and insights")
                        
                        Button {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                showSettings = true
                            }
                        } label: {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(
                                    colorScheme == .dark
                                        ? Color.primary.opacity(0.8)
                                        : Color.secondary
                                )
                                .frame(width: 38, height: 38)
                                .background(
                                    Circle()
                                        .fill(
                                            colorScheme == .dark
                                                ? Color.secondary.opacity(0.15)
                                                : Color.secondary.opacity(0.12)
                                        )
                                )
                                .contentShape(Circle())
                        }
                        .buttonStyle(ScaleButtonStyle(scale: 0.92))
                        .accessibilityLabel("Settings")
                        .accessibilityHint("Configure app preferences")
                    }
                }
            }
            .sheet(isPresented: $showingNewNote) {
                NavigationStack {
                    CreativeNoteEditorView(note: nil, appState: appState)
                }
                .presentationDetents([.large])
            }
            .sheet(isPresented: $showAnalytics) {
                NavigationStack {
                    CreativeAnalyticsView(notes: notes, appState: appState)
                }
                .presentationCornerRadius(28)
            }
            .sheet(isPresented: $showSettings) {
                NavigationStack {
                    CreativeSettingsView(appState: appState)
                }
                .presentationCornerRadius(28)
            }
            .animation(.spring(response: 0.65, dampingFraction: 0.8), value: filteredNotes.count)
        }
        .onAppear {
            if !appear {
                appear = true
                refreshFilteredNotes(debounced: false)
            } else {
                refreshFilteredNotes(debounced: false)
            }
            startBackgroundAnimation()
            startFloatingAnimations()
        }
        .onChange(of: notes) { _, _ in
            refreshFilteredNotes(debounced: false)
        }
        .onChange(of: selectedMood) { _, _ in
            refreshFilteredNotes(debounced: false)
        }
        .onChange(of: searchText) { _, _ in
            refreshFilteredNotes(debounced: true)
        }
    }
    
    // MARK: - Sections
    
    @Environment(\.colorScheme) private var colorScheme
    
    private var backgroundView: some View {
        ZStack {
            // Clean, minimalist background that adapts to dark mode
            Color(.systemBackground)
                .ignoresSafeArea()
            
            // Very subtle accent lines - cleaner in dark mode
            VStack(spacing: 32) {
                ForEach(0..<12) { index in
                    Capsule()
                        .fill(
                            // Much more subtle in dark mode for cleaner look
                            appState.currentAccentColor.opacity(
                                colorScheme == .dark ? 0.04 : 0.12
                            )
                        )
                        .frame(height: 1)
                        .padding(.horizontal, CGFloat(index % 2 == 0 ? 40 : 20))
                        .offset(x: CGFloat(index % 3 - 1) * 18 + CGFloat(sin(Double(backgroundShift * 2 * .pi) + Double(index))) * 12,
                                y: CGFloat(cos(Double(backgroundShift * 2 * .pi) + Double(index))) * 4)
                        .opacity(appear ? 1 : 0)
                        .animation(.easeOut(duration: 0.6).delay(Double(index) * 0.05), value: appear)
                        .animation(.easeInOut(duration: 4).repeatForever(autoreverses: true), value: backgroundShift)
                }
            }
            .ignoresSafeArea()
        }
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("My Notes")
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .foregroundColor(.primary)
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 12)
            
            Text(summarySubtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 12)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var searchSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(appState.currentAccentColor)
                        .font(.headline)
                    
                    TextField("Search notes, moods, keywords…", text: $searchText)
                        .textFieldStyle(.plain)
                        .focused($searchFocused)
                        .submitLabel(.done)
                        .onSubmit {
                            withAnimation(.easeOut(duration: 0.25)) {
                                searchFocused = false
                            }
                        }
                    
                    if !searchText.isEmpty {
                        Button {
                            withAnimation(.easeOut(duration: 0.2)) {
                                searchText = ""
                                searchFocused = false
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary.opacity(0.6))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(Color(.secondarySystemBackground))
                        .shadow(
                            color: colorScheme == .dark 
                                ? Color.black.opacity(0.3) 
                                : appState.currentAccentColor.opacity(searchFocused ? 0.2 : 0.1), 
                            radius: searchFocused ? 18 : 10, 
                            y: searchFocused ? 10 : 6
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(
                                    appState.currentAccentColor.opacity(
                                        colorScheme == .dark 
                                            ? (searchFocused ? 0.4 : 0.2) 
                                            : (searchFocused ? 0.6 : 0.25)
                                    ), 
                                    lineWidth: 1.5
                                )
                        )
                )
                .animation(.spring(response: 0.35, dampingFraction: 0.8), value: searchFocused)
            }
        }
    }
    
    private var moodChipsSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                MoodChip(
                    title: "All notes",
                    icon: "square.grid.2x2",
                    color: appState.currentAccentColor,
                    isSelected: selectedMood == nil
                ) {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                        selectedMood = nil
                    }
                }
                
                ForEach(Mood.allCases.filter { $0 != .neutral }, id: \.self) { mood in
                    let isSelected = selectedMood == mood
                    MoodChip(
                        title: mood.rawValue,
                        icon: mood.icon,
                        color: mood.color,
                        isSelected: isSelected
                    ) {
                        withAnimation(.spring(response: 0.45, dampingFraction: 0.75)) {
                            selectedMood = isSelected ? nil : mood
                        }
                    }
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    private var suggestionsSection: some View {
        Group {
            if showSuggestions {
                WritingPromptCard(
                    prompt: currentPrompt,
                    accent: appState.currentAccentColor,
                    onRefresh: {
                        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                            currentPrompt = WritingPrompt.random()
                        }
                    },
                    onStart: {
                        showingNewNote = true
                    },
                    onDismiss: {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showSuggestions = false
                        }
                    }
                )
                .scaleEffect(promptGlow ? 1.02 : 1.0)
                .shadow(color: appState.currentAccentColor.opacity(promptGlow ? 0.18 : 0.1), radius: promptGlow ? 18 : 12, y: 10)
                .animation(Animation.easeInOut(duration: 3).repeatForever(autoreverses: true), value: promptGlow)
                .transition(AnyTransition.move(edge: .top).combined(with: .opacity))
            }
        }
    }
    
    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Text("Recent notes")
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                Spacer()
                Text("\(filteredNotes.count) shown")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .contentTransition(.numericText())
            }
            
            if filteredNotes.isEmpty {
                EmptyStateView(accent: appState.currentAccentColor)
                    .padding(.top, 10)
            } else {
                LazyVStack(spacing: 14) {
                    ForEach(filteredNotes) { note in
                        NavigationLink {
                            CreativeNoteEditorView(note: note, appState: appState)
                        } label: {
                            NoteDashboardCard(note: note)
                                .contentShape(Rectangle())
                                .matchedGeometryEffect(id: note.id, in: homeNamespace)
                                .transition(.asymmetric(insertion: AnyTransition.move(edge: .bottom).combined(with: .opacity), removal: .opacity))
                                .accessibility(label: "Note: \(note.title.isEmpty ? "Untitled" : note.title)", hint: "Double tap to open, swipe left to delete")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                deleteNote(note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .contextMenu {
                            Button(role: .destructive) {
                                deleteNote(note)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                        .onLongPress(perform: {
                            // Haptic feedback on long press
                            let generator = UIImpactFeedbackGenerator(style: .medium)
                            generator.impactOccurred()
                        })
                    }
                   .animation(.spring(response: 0.6, dampingFraction: 0.85), value: filteredNotes.map(\.id))
                }
            }
        }
    }
    
    private var addButton: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                Button {
                    showingNewNote = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(appState.currentAccentColor.opacity(0.18))
                            .frame(width: 78, height: 78)
                            .blur(radius: 12)
                        
                        Circle()
                            .fill(appState.currentAccentColor.gradient)
                            .frame(width: 68, height: 68)
                            .overlay(
                                Circle()
                                    .stroke(Color.white.opacity(0.4), lineWidth: 1.2)
                            )
                            .shadow(color: appState.currentAccentColor.opacity(0.35), radius: 18, y: 10)
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: 28, weight: .semibold))
                                    .foregroundColor(.white)
                            )
                    }
                    .scaleEffect(fabPulse ? 1.06 : 0.98)
                    .animation(Animation.easeInOut(duration: 2.4).repeatForever(autoreverses: true), value: fabPulse)
                }
                .buttonStyle(ScaleButtonStyle())
                .padding(.trailing, 26)
                .padding(.bottom, 30)
            }
        }
    }
    
    // MARK: - Helpers
    
    private var summarySubtitle: String {
        if notes.isEmpty {
            return "Start your creative journey today"
        }
        if let mood = dominantMood {
            return "You’ve been feeling \(mood.rawValue.lowercased()) lately"
        }
        return "Capture ideas, reflections & sparks"
    }
    
    private var dominantMood: Mood? {
        let counts = Dictionary(grouping: notes, by: { $0.mood })
            .mapValues { $0.count }
        return counts.sorted { $0.value > $1.value }.first?.key
    }
    
    private func refreshFilteredNotes(debounced: Bool) {
        searchWorkItem?.cancel()
        
        let work = DispatchWorkItem { [notes] in
            var result = notes
            
            if let selectedMood {
                result = result.filter { $0.mood == selectedMood }
            }
            
            let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                let keyword = trimmed.lowercased()
                result = result.filter {
                    $0.title.lowercased().contains(keyword) ||
                    $0.content.lowercased().contains(keyword) ||
                    $0.mood.rawValue.lowercased().contains(keyword)
                }
            }
            
            result.sort { $0.modifiedAt > $1.modifiedAt }
            let identifiers = result.map(\.id)
            
            DispatchQueue.main.async {
                if filteredNotes.map(\.id) != identifiers {
                    filteredNotes = result
                } else if filteredNotes.count != result.count {
                    filteredNotes = result
                }
            }
        }
        
        if debounced {
            searchWorkItem = work
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.2, execute: work)
        } else {
            DispatchQueue.global(qos: .userInitiated).async(execute: work)
        }
    }
    
    private func deleteNote(_ note: Note) {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            modelContext.delete(note)
        }
        refreshFilteredNotes(debounced: false)
    }
    
    private func startBackgroundAnimation() {
        guard backgroundShift == 0 else { return }
        withAnimation(.easeInOut(duration: 6).repeatForever(autoreverses: true)) {
            backgroundShift = 1
        }
    }
    
    private func startFloatingAnimations() {
        if !promptGlow {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                promptGlow = true
            }
        }
        if !fabPulse {
            withAnimation(.easeInOut(duration: 2.6).repeatForever(autoreverses: true)) {
                fabPulse = true
            }
        }
    }
}

// MARK: - Supporting Views

private struct MoodChip: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.caption)
                Text(title)
                    .font(.footnote.bold())
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                ZStack {
                    if isSelected {
                        Capsule(style: .continuous)
                            .fill(color.gradient)
                    } else {
                        Capsule(style: .continuous)
                            .fill(
                                colorScheme == .dark 
                                    ? Color(.tertiarySystemBackground) 
                                    : Color(.secondarySystemBackground).opacity(0.9)
                            )
                    }
                }
                .shadow(color: color.opacity(isSelected ? 0.24 : 0.08), radius: 10, y: 5)
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(color.opacity(isSelected ? 0.0 : (colorScheme == .dark ? 0.15 : 0.24)), lineWidth: 1)
            )
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

private struct WritingPromptCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let prompt: WritingPrompt
    let accent: Color
    let onRefresh: () -> Void
    let onStart: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center) {
                HStack(spacing: 10) {
                    Image(systemName: prompt.icon)
                        .font(.subheadline)
                        .foregroundStyle(accent)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Daily prompt")
                            .font(.caption2.bold())
                            .foregroundColor(.secondary)
                        Text(prompt.category)
                            .font(.footnote.bold())
                            .foregroundColor(accent)
                    }
                }
                
                Spacer()
                
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary.opacity(0.4))
                        .font(.system(size: 18, weight: .semibold))
                }
                .buttonStyle(.plain)
            }
            
            Text(prompt.text)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .lineLimit(3)
                .minimumScaleFactor(0.9)
                .fixedSize(horizontal: false, vertical: true)
            
            HStack {
                Button(action: onStart) {
                    HStack(spacing: 8) {
                        Image(systemName: "pencil.line")
                        Text("Start writing")
                            .font(.subheadline.bold())
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .background(
                        Capsule(style: .continuous)
                            .fill(accent.gradient)
                            .shadow(color: accent.opacity(0.28), radius: 16, y: 8)
                    )
                }
                .buttonStyle(ScaleButtonStyle())
                
                Spacer()
                
                Button(action: onRefresh) {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                        Text("Another idea")
                    }
                    .font(.footnote.bold())
                    .foregroundColor(accent)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        Capsule(style: .continuous)
                            .fill(accent.opacity(0.12))
                    )
                }
                .buttonStyle(ScaleButtonStyle())
            }
        }
        .padding(22)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    colorScheme == .dark 
                        ? Color(.systemGray5).opacity(0.9)
                        : Color(.secondarySystemBackground)
                )
                .shadow(
                    color: colorScheme == .dark 
                        ? Color.black.opacity(0.5) 
                        : accent.opacity(0.15), 
                    radius: 20, 
                    y: 12
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(
                    accent.opacity(colorScheme == .dark ? 0.25 : 0.3), 
                    lineWidth: 1
                )
        )
    }
}

private struct NoteDashboardCard: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var animated = false
    let note: Note
    
    private var wordCount: Int {
        note.content.split { $0.isWhitespace || $0.isNewline }.count
    }
    
    private var formattedDate: String {
        note.modifiedAt.formatted(.dateTime.month(.abbreviated).day())
    }
    
    private var formattedTime: String {
        note.modifiedAt.formatted(.dateTime.hour().minute())
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Capsule()
                    .fill(note.mood.color)
                    .frame(width: 4)
                    .opacity(0.8)
                
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Image(systemName: note.mood.icon)
                            .font(.caption)
                            .foregroundStyle(note.mood.color)
                        Text(note.mood.rawValue)
                            .font(.caption.bold())
                            .foregroundStyle(note.mood.color)
                    }
                    
                    if !note.title.isEmpty {
                        Text(note.title)
                            .font(.system(size: 18, weight: .semibold, design: .rounded))
                            .foregroundStyle(Color.primary)
                            .lineLimit(2)
                    }
                    
                    Text(note.preview)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                        .lineLimit(3)
                }
            }
            
            Rectangle()
                .fill(Color(.separator))
                .frame(height: 1)
                .padding(.leading, 16)
            
            HStack(spacing: 12) {
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                    Text("\(formattedDate) · \(formattedTime)")
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                }
                HStack(spacing: 4) {
                    Image(systemName: "character.cursor.ibeam")
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                    Text("\(wordCount) words")
                        .font(.caption)
                        .foregroundStyle(Color.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(
                    colorScheme == .dark 
                        ? Color(.systemGray5).opacity(0.8)
                        : Color(.secondarySystemBackground)
                )
                .shadow(
                    color: colorScheme == .dark 
                        ? Color.black.opacity(0.6) 
                        : Color.black.opacity(0.08), 
                    radius: 12, 
                    y: 6
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(
                    Color(.separator).opacity(colorScheme == .dark ? 0.5 : 0.3), 
                    lineWidth: 0.5
                )
        )
        .scaleEffect(animated ? 1.0 : 0.95)
        .opacity(animated ? 1.0 : 0.0)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) {
                animated = true
            }
        }
    }
}

private struct EmptyStateView: View {
    @Environment(\.colorScheme) private var colorScheme
    let accent: Color
    
    var body: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(accent.opacity(colorScheme == .dark ? 0.12 : 0.18))
                    .frame(width: 120, height: 120)
                Image(systemName: "square.and.pencil")
                    .font(.system(size: 46, weight: .thin))
                    .foregroundColor(accent)
            }
            
            Text("No notes yet")
                .font(.title3.bold())
                .foregroundColor(.primary)
            
            Text("Tap the plus button to capture your first thought.")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(accent.opacity(colorScheme == .dark ? 0.1 : 0.18), lineWidth: 1)
        )
    }
}

//
//  CreativeNoteEditorView.swift
//  IOSv2app
//
//  Apple Notes inspired editor with WriterMood theming
//

import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct CreativeNoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var appState: AppState
    
    let note: Note?
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var detectedMood: Mood = .neutral
    @State private var moodConfidence: Double = 0.0
    @State private var wordCount: Int = 0
    @State private var charCount: Int = 0
    @State private var moodDetectionWorkItem: DispatchWorkItem?
    @FocusState private var titleFocused: Bool
    @FocusState private var contentFocused: Bool
    @State private var isChecklistMode: Bool = false
    @State private var showAdditionalActions = false
    @State private var useSerifBody = false
    @State private var attachments: [NoteAttachment] = []
    @State private var selectedPhoto: PhotosPickerItem?
    
    private let moodEngine = CoreMLMoodDetector()
    @State private var healthKitManager = HealthKitManager()
    @State private var writingStartTime: Date?
    private let formatter: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .medium
        df.timeStyle = .short
        return df
    }()
    
    init(note: Note?, appState: AppState) {
        self.note = note
        self.appState = appState
        
        let initialTitle = note?.title ?? ""
        let initialContent = note?.content ?? ""
        _title = State(initialValue: initialTitle)
        _content = State(initialValue: initialContent)
        _detectedMood = State(initialValue: note?.mood ?? .neutral)
        _wordCount = State(initialValue: initialContent.split { $0.isWhitespace }.count)
        _charCount = State(initialValue: initialContent.count)
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            Color(.systemBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerInfo
                    if !attachments.isEmpty {
                        attachmentsStrip
                    }
                    titleField
                    bodyField
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 160)
            }
            .scrollDismissesKeyboard(.interactively)
            
            accessoryBar
        }
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(Color(.systemBackground), for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(action: handleLeadingAction) {
                    if note == nil {
                        Text("Cancel")
                            .dynamicType(style: .body)
                    } else {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.backward")
                            Text("Back")
                                .dynamicType(style: .body)
                        }
                    }
                }
                .accessibility(label: note == nil ? "Cancel" : "Back", hint: "Dismisses the note editor")
            }
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {
                    showAdditionalActions.toggle()
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibility(label: "More actions", hint: "Shows additional note actions")
                Button("Done") {
                    saveNote()
                    dismiss()
                }
                .bold()
                .tint(appState.currentAccentColor)
                .dynamicType(style: .body)
                .accessibility(label: "Done", hint: "Saves the note and dismisses the editor")
            }
        }
        .onAppear {
            if writingStartTime == nil {
                writingStartTime = Date()
            }
            scheduleMoodDetection(initial: true)
        }
        .confirmationDialog("More", isPresented: $showAdditionalActions) {
            Button(isChecklistMode ? "Disable Checklist" : "Convert to Checklist") {
                withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                    isChecklistMode.toggle()
                }
            }
            Button(useSerifBody ? "Standard Body" : "Serif Body") {
                withAnimation(.easeInOut(duration: 0.2)) {
                    useSerifBody.toggle()
                }
            }
            if !content.contains(currentTimestamp) {
                Button("Insert Timestamp") {
                    insertTimestamp()
                }
            }
            Button("Duplicate") {
                duplicateNote()
            }
            if note != nil {
                Button("Delete", role: .destructive) {
                    deleteNote()
                }
            }
        }
        .onAppear {
            scheduleMoodDetection(initial: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                if title.isEmpty {
                    titleFocused = true
                } else {
                    contentFocused = true
                }
            }
        }
        .onDisappear {
            moodDetectionWorkItem?.cancel()
        }
        .onChange(of: selectedPhoto) { _, newValue in
            guard let newValue else { return }
            Task {
                if let data = try? await newValue.loadTransferable(type: Data.self),
                   let uiImage = UIImage(data: data) {
                    await MainActor.run {
                        attachments.append(NoteAttachment(image: uiImage))
                    }
                }
            }
        }
    }
    
    private var headerInfo: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(formatter.string(from: note?.modifiedAt ?? Date()))
                .font(.footnote)
                .foregroundColor(.secondary)
            
            HStack(spacing: 10) {
                MoodBadge(mood: detectedMood, confidence: moodConfidence)
                
                // CoreML indicator - shows when mood is detected with confidence
                if moodConfidence > 0.1 {
                    HStack(spacing: 4) {
                        Image(systemName: "brain.head.profile")
                            .font(.caption2)
                        Text("\(Int(moodConfidence * 100))%")
                            .font(.caption2.bold())
                    }
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(
                        Capsule()
                            .fill(Color.secondary.opacity(0.15))
                    )
                }
                
                Divider()
                Text("\(wordCount) words")
                    .font(.footnote)
                    .foregroundColor(.secondary)
                Text("\(charCount) chars")
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.top, 24)
    }
    
    private var attachmentsStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(attachments) { attachment in
                    Image(uiImage: attachment.image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 90, height: 90)
                        .clipped()
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(appState.currentAccentColor.opacity(0.2), lineWidth: 1)
                        )
                }
            }
            .padding(.vertical, 4)
        }
    }
    
    private var titleField: some View {
            TextField("Title", text: $title)
                .dynamicType(style: .largeTitle, weight: .semibold, design: .rounded)
                .textFieldStyle(.plain)
                .padding(.top, 8)
                .focused($titleFocused)
                .onChange(of: title) { _, _ in
                    scheduleMoodDetection()
                }
                .overlay(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(appState.currentAccentColor.opacity(0.12))
                        .frame(height: 1)
                        .offset(y: 12)
                }
                .accessibility(label: "Note title", hint: "Enter the title for your note")
    }
    
    private var bodyField: some View {
        VStack(alignment: .leading, spacing: 12) {
            if isChecklistMode {
                ChecklistEditor(text: $content, accent: appState.currentAccentColor)
                    .focused($contentFocused)
                    .onChange(of: content) { _, _ in
                        scheduleMoodDetection()
                    }
            } else {
                ZStack(alignment: .topLeading) {
                    if content.isEmpty {
                        Text("Start typing…")
                            .foregroundColor(.secondary.opacity(0.5))
                            .padding(.top, 12)
                    }
                    TextEditor(text: $content)
                        .dynamicType(style: .body, design: useSerifBody ? .serif : .default)
                        .focused($contentFocused)
                        .scrollContentBackground(.hidden)
                        .background(Color(.secondarySystemBackground))
                        .cornerRadius(16)
                        .padding(.top, -8)
                        .frame(minHeight: 340)
                        .onChange(of: content) { _, _ in
                            scheduleMoodDetection()
                        }
                        .accessibility(label: "Note content", hint: "Enter the content for your note")
                }
                .padding(.top, 8)
            }
        }
    }
    
    private var accessoryBar: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 18) {
                iconButton("square.and.pencil", tooltip: isChecklistMode ? "Checklist On" : "Checklist", action: toggleChecklist)
                iconButton(useSerifBody ? "textformat.size.larger" : "textformat", tooltip: "Format", action: { useSerifBody.toggle() })
                iconButton("text.append", tooltip: "Bullet", action: { insertPrefix("• ") })
                iconButton("clock.arrow.circlepath", tooltip: "Timestamp", action: insertTimestamp)
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Image(systemName: "photo.on.rectangle")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(appState.currentAccentColor)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle().fill(appState.currentAccentColor.opacity(0.12))
                        )
                }
                .buttonStyle(.plain)
                Spacer()
                Button {
                    saveNote()
                    dismiss()
                } label: {
                    Text("Save")
                        .bold()
                        .padding(.horizontal, 18)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(appState.currentAccentColor)
                        )
                        .foregroundColor(.white)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(.ultraThinMaterial)
        }
    }
    
    private func iconButton(_ systemName: String, tooltip: String? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 18, weight: .regular))
                .foregroundColor(appState.currentAccentColor)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(appState.currentAccentColor.opacity(0.12))
                )
        }
        .buttonStyle(.plain)
    }
    
    private var currentTimestamp: String {
        DateFormatter.localizedString(from: Date(), dateStyle: .medium, timeStyle: .short)
    }
    
    private func handleLeadingAction() {
        if note == nil {
            dismiss()
        } else {
            saveNote()
            dismiss()
        }
    }
    
    private func toggleChecklist() {
        withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
            isChecklistMode.toggle()
        }
        if isChecklistMode && content.isEmpty {
            content = "• "
        }
    }
    
    private func insertPrefix(_ prefix: String) {
        guard !prefix.isEmpty else { return }
        if content.isEmpty {
            content = prefix
        } else if content.last == "\n" {
            content.append(prefix)
        } else {
            content.append("\n" + prefix)
        }
    }
    
    private func insertTimestamp() {
        let stamp = "\n[\(currentTimestamp)]\n"
        if content.contains(stamp) { return }
        content.append(stamp)
    }
    
    private func duplicateNote() {
        let duplicate = Note(
            title: title,
            content: content,
            detectedMood: detectedMood.rawValue
        )
        duplicate.modifiedAt = Date()
        modelContext.insert(duplicate)
        try? modelContext.save()
    }
    
    private func deleteNote() {
        guard let note else { return }
        modelContext.delete(note)
        try? modelContext.save()
        dismiss()
    }
    
    private func scheduleMoodDetection(initial: Bool = false) {
        moodDetectionWorkItem?.cancel()
        
        let currentTitle = title
        let currentContent = content
        
        let detectionBlock = {
            let combined = currentTitle + " " + currentContent
            // Use CoreML detection with confidence
            let result = moodEngine.detectMoodWithConfidence(from: combined)
            let mood = result.mood
            let confidence = result.confidence
            let words = currentContent.split { $0.isWhitespace }.count
            let chars = currentContent.count
            
            DispatchQueue.main.async {
                guard title == currentTitle && content == currentContent else { return }
                
                if detectedMood != mood {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                        detectedMood = mood
                        moodConfidence = confidence
                        appState.currentMood = mood
                    }
                } else if appState.currentMood != mood {
                    withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
                        appState.currentMood = mood
                    }
                } else {
                    // Update confidence even if mood hasn't changed
                    moodConfidence = confidence
                }
                
                if wordCount != words {
                    wordCount = words
                }
                
                if charCount != chars {
                    charCount = chars
                }
            }
        }
        
        if initial {
            DispatchQueue.global(qos: .userInitiated).async(execute: detectionBlock)
        } else {
            let workItem = DispatchWorkItem(block: detectionBlock)
            moodDetectionWorkItem = workItem
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.18, execute: workItem)
        }
    }
    
    private func saveNote() {
        if title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
           content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            dismiss()
            return
        }
        
        let endTime = Date()
        let startTime = writingStartTime ?? endTime
        
        // Save to HealthKit if enabled
        Task {
            if healthKitManager.isHealthKitAvailable && healthKitManager.isAuthorized {
                let duration = endTime.timeIntervalSince(startTime)
                if duration > 10 { // Only track sessions longer than 10 seconds
                    try? await healthKitManager.saveWritingSession(
                        duration: duration,
                        startDate: startTime,
                        endDate: endTime
                    )
                }
            }
        }
        
        if let existingNote = note {
            existingNote.title = title
            existingNote.content = content
            existingNote.detectedMood = detectedMood.rawValue
            existingNote.modifiedAt = Date()
        } else {
            let newNote = Note(
                title: title,
                content: content,
                detectedMood: detectedMood.rawValue
            )
            modelContext.insert(newNote)
        }
        try? modelContext.save()
    }
}

private struct MoodBadge: View {
    let mood: Mood
    let confidence: Double
    
    init(mood: Mood, confidence: Double = 0.0) {
        self.mood = mood
        self.confidence = confidence
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: mood.icon)
                .font(.caption2)
            Text(mood.rawValue)
                .font(.caption.bold())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(mood.color.opacity(0.15))
        )
        .foregroundColor(mood.color)
    }
}

private struct ChecklistEditor: View {
    @Binding var text: String
    let accent: Color
    
    private var items: [String] {
        text.isEmpty ? [""] : text.components(separatedBy: "\n")
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(items.indices, id: \.self) { index in
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: items[index].trimmingCharacters(in: .whitespaces).hasPrefix("[x]") ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(accent)
                        .onTapGesture {
                            toggle(index: index)
                        }
                    TextField("List item", text: binding(for: index))
                        .textFieldStyle(.plain)
                        .font(.body)
                }
                Divider()
            }
        }
        .padding(.top, 4)
    }
    
    private func binding(for index: Int) -> Binding<String> {
        Binding {
            let items = self.items
            return index < items.count ? items[index] : ""
        } set: { newValue in
            var mutable = self.items
            if index < mutable.count {
                mutable[index] = newValue
            }
            if mutable.last?.isEmpty == false {
                mutable.append("")
            }
            text = mutable.joined(separator: "\n")
        }
    }
    
    private func toggle(index: Int) {
        var mutable = items
        guard index < mutable.count else { return }
        let trimmed = mutable[index].trimmingCharacters(in: .whitespaces)
        if trimmed.hasPrefix("[x]") {
            mutable[index] = trimmed.replacingOccurrences(of: "[x]", with: "[ ]")
        } else if trimmed.hasPrefix("[ ]") {
            mutable[index] = trimmed.replacingOccurrences(of: "[ ]", with: "[x]")
        } else {
            mutable[index] = "[x] " + trimmed
        }
        text = mutable.joined(separator: "\n")
    }
}

private struct NoteAttachment: Identifiable {
    let id = UUID()
    let image: UIImage
}


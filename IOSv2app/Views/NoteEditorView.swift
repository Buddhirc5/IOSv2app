//
//  NoteEditorView.swift
//  IOSv2app
//
//  Note Editor with real-time mood detection
//

import SwiftUI
import SwiftData

struct NoteEditorView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @Bindable var appState: AppState
    
    let note: Note?
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var detectedMood: Mood = .neutral
    @State private var showMoodIndicator = false
    
    private let moodEngine = MoodDetectionEngine()
    
    init(note: Note?, appState: AppState) {
        self.note = note
        self.appState = appState
        _title = State(initialValue: note?.title ?? "")
        _content = State(initialValue: note?.content ?? "")
        _detectedMood = State(initialValue: note?.mood ?? .neutral)
    }
    
    var body: some View {
        ZStack {
            // Subtle background gradient
            appState.currentGradient
                .opacity(0.3)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.6), value: detectedMood)
            
            VStack(spacing: 0) {
                // Editor area
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        // Title field
                        TextField("Title", text: $title, axis: .vertical)
                            .font(.title.bold())
                            .textFieldStyle(.plain)
                            .padding(.horizontal)
                            .padding(.top)
                        
                        Divider()
                            .padding(.horizontal)
                        
                        // Content editor
                        TextEditor(text: $content)
                            .font(.body)
                            .scrollContentBackground(.hidden)
                            .background(Color.clear)
                            .frame(minHeight: 400)
                            .padding(.horizontal)
                            .onChange(of: content) { oldValue, newValue in
                                detectMood()
                            }
                    }
                }
                
                // Mood indicator bar
                moodIndicatorBar
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveNote()
                    dismiss()
                }
                .foregroundColor(appState.currentAccentColor)
                .bold()
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                if note == nil {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            if !content.isEmpty {
                detectMood()
            }
        }
    }
    
    private var moodIndicatorBar: some View {
        HStack(spacing: 12) {
            Image(systemName: detectedMood.icon)
                .foregroundColor(detectedMood.color)
                .font(.title3)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Detected Mood")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(detectedMood.rawValue)
                    .font(.subheadline.bold())
                    .foregroundColor(detectedMood.color)
            }
            
            Spacer()
            
            // Word count
            Text("\(content.split(separator: " ").count) words")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: -2)
        )
    }
    
    private func detectMood() {
        let combinedText = title + " " + content
        let newMood = moodEngine.detectMood(from: combinedText)
        
        withAnimation(.easeInOut(duration: 0.3)) {
            detectedMood = newMood
            appState.currentMood = newMood
        }
        
        // Show indicator briefly
        showMoodIndicator = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            showMoodIndicator = false
        }
    }
    
    private func saveNote() {
        if let existingNote = note {
            // Update existing note
            existingNote.title = title
            existingNote.content = content
            existingNote.detectedMood = detectedMood.rawValue
            existingNote.modifiedAt = Date()
        } else {
            // Create new note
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


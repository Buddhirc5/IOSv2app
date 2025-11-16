//
//  HomeView.swift
//  IOSv2app
//
//  WriterMood Home Screen - Note cards with CRUD operations
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Note.modifiedAt, order: .reverse) private var notes: [Note]
    @Bindable var appState: AppState
    
    @State private var showingNewNote = false
    @State private var noteToDelete: Note?
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Adaptive background gradient
                appState.currentGradient
                    .ignoresSafeArea()
                    .animation(.easeInOut(duration: 0.6), value: appState.currentMood)
                
                ScrollView {
                    LazyVStack(spacing: 16) {
                        if notes.isEmpty {
                            emptyStateView
                        } else {
                            ForEach(notes) { note in
                                NavigationLink(destination: NoteEditorView(note: note, appState: appState)) {
                                    NoteCardView(note: note)
                                }
                                .buttonStyle(PlainButtonStyle())
                                .contextMenu {
                                    Button(role: .destructive) {
                                        noteToDelete = note
                                        showDeleteConfirmation = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(role: .destructive) {
                                        noteToDelete = note
                                        showDeleteConfirmation = true
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                    .padding(.bottom, 80)
                }
                
                // Floating Action Button
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button {
                            showingNewNote = true
                        } label: {
                            Image(systemName: "plus")
                                .font(.title2.bold())
                                .foregroundColor(.white)
                                .frame(width: 60, height: 60)
                                .background(
                                    Circle()
                                        .fill(appState.currentAccentColor)
                                        .shadow(color: appState.currentAccentColor.opacity(0.4), radius: 10, x: 0, y: 5)
                                )
                        }
                        .padding(.trailing, 24)
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("WriterMood")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: AnalyticsView(notes: notes, appState: appState)) {
                        Image(systemName: "chart.bar.fill")
                            .foregroundColor(appState.currentAccentColor)
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: SettingsView(appState: appState)) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(appState.currentAccentColor)
                    }
                }
            }
            .sheet(isPresented: $showingNewNote) {
                NavigationStack {
                    NoteEditorView(note: nil, appState: appState)
                }
            }
            .alert("Delete Note?", isPresented: $showDeleteConfirmation, presenting: noteToDelete) { note in
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteNote(note)
                }
            } message: { note in
                Text("Are you sure you want to delete this note? This action cannot be undone.")
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "square.and.pencil")
                .font(.system(size: 80))
                .foregroundColor(appState.currentAccentColor.opacity(0.6))
            
            Text("No Notes Yet")
                .font(.title.bold())
                .foregroundColor(.primary)
            
            Text("Tap the + button to create your first note\nand discover your writing mood")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Spacer()
            Spacer()
        }
        .padding()
    }
    
    private func deleteNote(_ note: Note) {
        withAnimation {
            modelContext.delete(note)
        }
    }
}

struct NoteCardView: View {
    let note: Note
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header with mood indicator
            HStack {
                Image(systemName: note.mood.icon)
                    .foregroundColor(note.mood.color)
                    .font(.title3)
                
                Text(note.mood.rawValue)
                    .font(.subheadline.bold())
                    .foregroundColor(note.mood.color)
                
                Spacer()
                
                Text(note.modifiedAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Note preview
            Text(note.preview)
                .font(.body)
                .foregroundColor(.primary)
                .lineLimit(3)
                .multilineTextAlignment(.leading)
            
            // Timestamp
            Text(note.modifiedAt, style: .time)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(note.mood.color.opacity(0.3), lineWidth: 1)
        )
    }
}


//
//  SharedComponents.swift
//  IOSv2app
//
//  Shared UI components used across the app
//

import SwiftUI

// Animated mesh gradient background
struct MeshGradientBackground: View {
    let color: Color
    @State private var animate = false
    
    var body: some View {
        LinearGradient(
            colors: [
                color.opacity(0.15),
                color.opacity(0.08),
                Color(.systemBackground),
                color.opacity(0.05)
            ],
            startPoint: animate ? .topLeading : .bottomLeading,
            endPoint: animate ? .bottomTrailing : .topTrailing
        )
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                animate = true
            }
        }
    }
}

// Advanced filter chip
struct AdvancedFilterChip: View {
    let title: String
    let icon: String
    var count: Int? = nil
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)
                
                Text(title)
                    .font(.subheadline.bold())
                
                if let count = count {
                    Text("\(count)")
                        .font(.caption.bold())
                        .foregroundColor(isSelected ? .white : color)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(isSelected ? .white.opacity(0.25) : color.opacity(0.15))
                        )
                }
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [color, color.opacity(0.85)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .shadow(color: color.opacity(0.4), radius: 12, y: 6)
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.05), radius: 8, y: 2)
                    }
                }
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

// Advanced note card component
struct AdvancedNoteCard: View {
    let note: Note
    @Bindable var appState: AppState
    @State private var isPressed = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top section with mood and date
            HStack {
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(note.mood.color.opacity(0.2))
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: note.mood.icon)
                            .font(.body)
                            .foregroundStyle(note.mood.color.gradient)
                    }
                    
                    Text(note.mood.rawValue)
                        .font(.subheadline.bold())
                        .foregroundColor(note.mood.color)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(note.modifiedAt, style: .date)
                        .font(.caption.bold())
                        .foregroundColor(.primary)
                    
                    Text(note.modifiedAt, style: .time)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            // Title or preview
            if !note.title.isEmpty {
                Text(note.title)
                    .font(.title3.bold())
                    .foregroundColor(.primary)
                    .lineLimit(2)
            }
            
            // Content preview
            Text(note.content)
                .font(.body)
                .foregroundColor(.secondary)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
            
            // Bottom info
            HStack {
                Text("\(note.content.split(separator: " ").count) words")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text(note.modifiedAt, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .strokeBorder(
                            LinearGradient(
                                colors: [note.mood.color.opacity(0.5), note.mood.color.opacity(0.2)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                )
                .shadow(color: note.mood.color.opacity(0.2), radius: 20, y: 10)
        )
        .scaleEffect(isPressed ? 0.97 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onLongPressGesture(minimumDuration: 0.1) {
        } onPressingChanged: { pressing in
            isPressed = pressing
        }
    }
}

// Stat card component
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color.gradient)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(.ultraThinMaterial)
        )
    }
}


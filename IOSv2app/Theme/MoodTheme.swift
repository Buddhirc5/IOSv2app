//
//  MoodTheme.swift
//  IOSv2app
//
//  Created for WriterMood App - Adaptive color system
//

import SwiftUI

struct MoodColors {
    let primary: Color
    let secondary: Color
    let accent: Color
    let background: Color
    let cardBackground: Color
    
    static func forMood(_ mood: Mood) -> MoodColors {
        switch mood {
        case .calm:
            return MoodColors(
                primary: Color(red: 0.3, green: 0.6, blue: 0.8),
                secondary: Color(red: 0.4, green: 0.7, blue: 0.9),
                accent: Color(red: 0.2, green: 0.5, blue: 0.7),
                background: Color(red: 0.1, green: 0.2, blue: 0.3),
                cardBackground: Color(red: 0.15, green: 0.25, blue: 0.35)
            )
        case .happy:
            return MoodColors(
                primary: Color(red: 1.0, green: 0.8, blue: 0.2),
                secondary: Color(red: 1.0, green: 0.9, blue: 0.4),
                accent: Color(red: 1.0, green: 0.7, blue: 0.3),
                background: Color(red: 0.2, green: 0.15, blue: 0.1),
                cardBackground: Color(red: 0.25, green: 0.2, blue: 0.15)
            )
        case .joyful:
            return MoodColors(
                primary: Color(red: 1.0, green: 0.6, blue: 0.8),
                secondary: Color(red: 1.0, green: 0.7, blue: 0.9),
                accent: Color(red: 1.0, green: 0.5, blue: 0.7),
                background: Color(red: 0.25, green: 0.1, blue: 0.2),
                cardBackground: Color(red: 0.3, green: 0.15, blue: 0.25)
            )
        case .stressed:
            return MoodColors(
                primary: Color(red: 0.8, green: 0.3, blue: 0.3),
                secondary: Color(red: 0.9, green: 0.4, blue: 0.4),
                accent: Color(red: 0.7, green: 0.2, blue: 0.2),
                background: Color(red: 0.2, green: 0.1, blue: 0.1),
                cardBackground: Color(red: 0.25, green: 0.15, blue: 0.15)
            )
        case .inspired:
            return MoodColors(
                primary: Color(red: 0.6, green: 0.3, blue: 0.9),
                secondary: Color(red: 0.7, green: 0.4, blue: 1.0),
                accent: Color(red: 0.5, green: 0.2, blue: 0.8),
                background: Color(red: 0.15, green: 0.1, blue: 0.2),
                cardBackground: Color(red: 0.2, green: 0.15, blue: 0.25)
            )
        case .reflective:
            return MoodColors(
                primary: Color(red: 0.5, green: 0.5, blue: 0.6),
                secondary: Color(red: 0.6, green: 0.6, blue: 0.7),
                accent: Color(red: 0.4, green: 0.4, blue: 0.5),
                background: Color(red: 0.1, green: 0.1, blue: 0.15),
                cardBackground: Color(red: 0.15, green: 0.15, blue: 0.2)
            )
        case .surprised:
            return MoodColors(
                primary: Color(red: 0.9, green: 0.7, blue: 0.2),
                secondary: Color(red: 1.0, green: 0.8, blue: 0.3),
                accent: Color(red: 0.8, green: 0.6, blue: 0.1),
                background: Color(red: 0.2, green: 0.15, blue: 0.1),
                cardBackground: Color(red: 0.25, green: 0.2, blue: 0.15)
            )
        case .energetic:
            return MoodColors(
                primary: Color(red: 1.0, green: 0.5, blue: 0.2),
                secondary: Color(red: 1.0, green: 0.6, blue: 0.3),
                accent: Color(red: 0.9, green: 0.4, blue: 0.1),
                background: Color(red: 0.2, green: 0.1, blue: 0.05),
                cardBackground: Color(red: 0.25, green: 0.15, blue: 0.1)
            )
        case .anxious:
            return MoodColors(
                primary: Color(red: 0.7, green: 0.6, blue: 0.5),
                secondary: Color(red: 0.8, green: 0.7, blue: 0.6),
                accent: Color(red: 0.6, green: 0.5, blue: 0.4),
                background: Color(red: 0.15, green: 0.13, blue: 0.11),
                cardBackground: Color(red: 0.2, green: 0.18, blue: 0.16)
            )
        case .grateful:
            return MoodColors(
                primary: Color(red: 0.9, green: 0.8, blue: 0.5),
                secondary: Color(red: 1.0, green: 0.9, blue: 0.6),
                accent: Color(red: 0.8, green: 0.7, blue: 0.4),
                background: Color(red: 0.18, green: 0.15, blue: 0.1),
                cardBackground: Color(red: 0.23, green: 0.2, blue: 0.15)
            )
        case .neutral:
            return MoodColors(
                primary: Color(red: 0.5, green: 0.5, blue: 0.5),
                secondary: Color(red: 0.6, green: 0.6, blue: 0.6),
                accent: Color(red: 0.4, green: 0.4, blue: 0.4),
                background: Color(red: 0.0, green: 0.0, blue: 0.0),
                cardBackground: Color(red: 0.1, green: 0.1, blue: 0.1)
            )
        }
    }
    
    static func forTheme(_ theme: String) -> MoodColors {
        switch theme.lowercased() {
        case "pink":
            return MoodColors(
                primary: Color(red: 1.0, green: 0.6, blue: 0.8),
                secondary: Color(red: 1.0, green: 0.7, blue: 0.9),
                accent: Color(red: 1.0, green: 0.5, blue: 0.7),
                background: Color(red: 0.0, green: 0.0, blue: 0.0),
                cardBackground: Color(red: 0.1, green: 0.05, blue: 0.08)
            )
        case "blue":
            return MoodColors(
                primary: Color(red: 0.3, green: 0.6, blue: 0.9),
                secondary: Color(red: 0.4, green: 0.7, blue: 1.0),
                accent: Color(red: 0.2, green: 0.5, blue: 0.8),
                background: Color(red: 0.0, green: 0.0, blue: 0.0),
                cardBackground: Color(red: 0.05, green: 0.1, blue: 0.15)
            )
        case "green":
            return MoodColors(
                primary: Color(red: 0.3, green: 0.8, blue: 0.5),
                secondary: Color(red: 0.4, green: 0.9, blue: 0.6),
                accent: Color(red: 0.2, green: 0.7, blue: 0.4),
                background: Color(red: 0.0, green: 0.0, blue: 0.0),
                cardBackground: Color(red: 0.05, green: 0.1, blue: 0.08)
            )
        default: // Adaptive
            return forMood(.neutral)
        }
    }
}

struct GlassmorphismModifier: ViewModifier {
    let material: Material
    
    func body(content: Content) -> some View {
        content
            .background(material)
            .cornerRadius(16)
    }
}

extension View {
    func glassmorphism(material: Material = .ultraThinMaterial) -> some View {
        modifier(GlassmorphismModifier(material: material))
    }
}

//
//  AppState.swift
//  IOSv2app
//
//  Global app state and theme management
//

import Foundation
import SwiftUI

@Observable
class AppState {
    var currentMood: Mood = .happy
    var userName: String = "Writer"
    var selectedTheme: ThemeOption = .adaptive
    var autoDetectMood: Bool = true
    var defaultMood: Mood = .neutral
    var fontSize: FontSize = .medium
    var dailyWordGoal: Int = 500
    
    enum ThemeOption: String, CaseIterable {
        case adaptive = "Adaptive (Mood-Based)"
        case pink = "Pink"
        case blue = "Blue"
        case green = "Green"
        case purple = "Purple"
        case orange = "Orange"
        
        var color: Color {
            switch self {
            case .adaptive:
                return .accentColor
            case .pink:
                return Color(red: 1.0, green: 0.75, blue: 0.8)
            case .blue:
                return Color(red: 0.4, green: 0.7, blue: 0.95)
            case .green:
                return Color(red: 0.4, green: 0.8, blue: 0.6)
            case .purple:
                return Color(red: 0.7, green: 0.5, blue: 0.9)
            case .orange:
                return Color(red: 1.0, green: 0.6, blue: 0.3)
            }
        }
    }
    
    enum FontSize: String, CaseIterable {
        case small = "Small"
        case medium = "Medium"
        case large = "Large"
        case extraLarge = "Extra Large"
        
        var size: CGFloat {
            switch self {
            case .small: return 14
            case .medium: return 16
            case .large: return 18
            case .extraLarge: return 20
            }
        }
    }
    
    var currentAccentColor: Color {
        if selectedTheme == .adaptive {
            return currentMood.color
        }
        return selectedTheme.color
    }
    
    var currentGradient: LinearGradient {
        if selectedTheme == .adaptive {
            return currentMood.gradient
        }
        return LinearGradient(
            colors: [selectedTheme.color.opacity(0.6), selectedTheme.color.opacity(0.3)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}


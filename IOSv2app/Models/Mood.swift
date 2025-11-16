//
//  Mood.swift
//  IOSv2app
//
//  WriterMood - Mood enumeration and detection
//

import Foundation
import SwiftUI

enum Mood: String, Codable, CaseIterable {
    case calm = "Calm"
    case happy = "Happy"
    case joyful = "Joyful"
    case stressed = "Stressed"
    case inspired = "Inspired"
    case reflective = "Reflective"
    case surprised = "Surprised"
    case energetic = "Energetic"
    case anxious = "Anxious"
    case grateful = "Grateful"
    case neutral = "Neutral"
    
    var color: Color {
        switch self {
        case .calm:
            return Color(red: 0.4, green: 0.7, blue: 0.8)
        case .happy:
            return Color(red: 1.0, green: 0.85, blue: 0.4)
        case .joyful:
            return Color(red: 1.0, green: 0.75, blue: 0.8)
        case .stressed:
            return Color(red: 0.9, green: 0.4, blue: 0.4)
        case .inspired:
            return Color(red: 0.7, green: 0.5, blue: 0.9)
        case .reflective:
            return Color(red: 0.5, green: 0.6, blue: 0.75)
        case .surprised:
            return Color(red: 1.0, green: 0.6, blue: 0.3)
        case .energetic:
            return Color(red: 0.95, green: 0.5, blue: 0.3)
        case .anxious:
            return Color(red: 0.7, green: 0.6, blue: 0.5)
        case .grateful:
            return Color(red: 0.9, green: 0.8, blue: 0.5)
        case .neutral:
            return Color.gray
        }
    }
    
    var gradient: LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.6), color.opacity(0.3)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    var icon: String {
        switch self {
        case .calm:
            return "leaf.fill"
        case .happy:
            return "sun.max.fill"
        case .joyful:
            return "heart.fill"
        case .stressed:
            return "bolt.fill"
        case .inspired:
            return "lightbulb.fill"
        case .reflective:
            return "moon.stars.fill"
        case .surprised:
            return "sparkles"
        case .energetic:
            return "flame.fill"
        case .anxious:
            return "cloud.fill"
        case .grateful:
            return "star.fill"
        case .neutral:
            return "circle.fill"
        }
    }
}


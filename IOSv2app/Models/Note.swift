//
//  Note.swift
//  IOSv2app
//
//  WriterMood - Note data model
//

import Foundation
import SwiftData

@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var modifiedAt: Date
    var detectedMood: String
    
    init(title: String = "", content: String = "", detectedMood: String = Mood.neutral.rawValue) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.createdAt = Date()
        self.modifiedAt = Date()
        self.detectedMood = detectedMood
    }
    
    var mood: Mood {
        Mood(rawValue: detectedMood) ?? .neutral
    }
    
    var preview: String {
        if !title.isEmpty {
            return title
        }
        let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
        return String(trimmed.prefix(50)) + (trimmed.count > 50 ? "..." : "")
    }
}


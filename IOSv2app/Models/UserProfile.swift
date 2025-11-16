//
//  UserProfile.swift
//  IOSv2app
//
//  Created for WriterMood App
//

import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var name: String
    var selectedTheme: String // "Pink", "Blue", "Green", or "Adaptive"
    
    init(name: String = "Writer", selectedTheme: String = "Adaptive") {
        self.id = UUID()
        self.name = name
        self.selectedTheme = selectedTheme
    }
}


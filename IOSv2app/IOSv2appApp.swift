//
//  IOSv2appApp.swift
//  IOSv2app
//
//  WriterMood - AI-Powered Creative Companion
//

import SwiftUI
import SwiftData

@main
struct IOSv2appApp: App {
    @State private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            MainAppView(appState: appState)
        }
        .modelContainer(for: Note.self)
    }
}

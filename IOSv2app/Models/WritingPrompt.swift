//
//  WritingPrompt.swift
//  IOSv2app
//
//  Daily writing prompts for inspiration
//

import Foundation

struct WritingPrompt: Identifiable {
    let id = UUID()
    let text: String
    let category: String
    let icon: String
    
    static let prompts = [
        WritingPrompt(text: "What made you smile today?", category: "Gratitude", icon: "sun.max.fill"),
        WritingPrompt(text: "Describe a moment of peace you experienced recently", category: "Reflection", icon: "leaf.fill"),
        WritingPrompt(text: "What creative idea is inspiring you right now?", category: "Inspiration", icon: "lightbulb.fill"),
        WritingPrompt(text: "Write about a challenge you overcame", category: "Growth", icon: "mountain.2.fill"),
        WritingPrompt(text: "Capture a fleeting thought before it disappears", category: "Stream", icon: "wind"),
        WritingPrompt(text: "What are you looking forward to?", category: "Dreams", icon: "star.fill"),
        WritingPrompt(text: "Describe your current mood in vivid detail", category: "Emotion", icon: "heart.fill"),
        WritingPrompt(text: "What would you tell your younger self?", category: "Wisdom", icon: "book.fill"),
        WritingPrompt(text: "Write a letter to someone you appreciate", category: "Connection", icon: "person.2.fill"),
        WritingPrompt(text: "What does success mean to you today?", category: "Purpose", icon: "flag.fill"),
        WritingPrompt(text: "Document a small victory from this week", category: "Celebration", icon: "party.popper.fill"),
        WritingPrompt(text: "What pattern have you noticed in your life lately?", category: "Insight", icon: "chart.line.uptrend.xyaxis"),
        WritingPrompt(text: "Describe your perfect creative day", category: "Vision", icon: "paintbrush.fill"),
        WritingPrompt(text: "What fear are you ready to release?", category: "Courage", icon: "flame.fill"),
        WritingPrompt(text: "Write about a place that brings you calm", category: "Peace", icon: "location.fill"),
    ]
    
    static func random() -> WritingPrompt {
        prompts.randomElement() ?? prompts[0]
    }
    
    static func daily() -> WritingPrompt {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 0
        return prompts[dayOfYear % prompts.count]
    }
}


//
//  MoodDetectionEngine.swift
//  IOSv2app
//
//  Real-time mood detection based on keyword analysis
//

import Foundation

class MoodDetectionEngine {
    
    // Comprehensive mood keyword dictionary
    private let moodKeywords: [Mood: [String]] = [
        .calm: [
            "calm", "peace", "peaceful", "tranquil", "serene", "quiet", "still",
            "relaxed", "rest", "breathe", "gentle", "soft", "soothing", "meditation",
            "zen", "balanced", "centered", "stable", "composed"
        ],
        .happy: [
            "happy", "joy", "glad", "pleased", "content", "cheerful", "smile",
            "good", "great", "wonderful", "nice", "lovely", "pleasant", "delight",
            "enjoy", "fun", "laughter", "bright", "sunshine"
        ],
        .joyful: [
            "joyful", "ecstatic", "elated", "thrilled", "excited", "amazing",
            "fantastic", "awesome", "incredible", "brilliant", "celebration",
            "celebrate", "triumph", "victory", "success", "perfect", "love",
            "loving", "blessed", "bliss"
        ],
        .stressed: [
            "stressed", "stress", "pressure", "overwhelmed", "burden", "difficult",
            "hard", "struggle", "worry", "tense", "tight", "deadline", "rush",
            "hurry", "chaos", "hectic", "demanding", "exhausted", "tired"
        ],
        .inspired: [
            "inspired", "creative", "idea", "innovation", "imagine", "vision",
            "dream", "possibility", "potential", "breakthrough", "discover",
            "revelation", "insight", "genius", "brilliant", "spark", "motivated",
            "passion", "ambitious", "aspire"
        ],
        .reflective: [
            "reflect", "think", "thought", "ponder", "consider", "wonder",
            "contemplate", "meditate", "introspect", "realize", "understand",
            "learn", "lesson", "wisdom", "deep", "meaning", "purpose", "question",
            "philosophy", "mindful"
        ],
        .surprised: [
            "surprised", "unexpected", "sudden", "shock", "astonish", "amaze",
            "wow", "incredible", "unbelievable", "startled", "caught off guard",
            "didn't expect", "never thought", "turns out", "plot twist"
        ],
        .energetic: [
            "energetic", "energy", "powerful", "strong", "dynamic", "active",
            "vigorous", "lively", "vibrant", "pumped", "fired up", "charged",
            "motivated", "drive", "determination", "action", "go", "move", "run"
        ],
        .anxious: [
            "anxious", "anxiety", "nervous", "worry", "worried", "fear", "afraid",
            "scared", "uncertain", "doubt", "concern", "uneasy", "restless",
            "apprehensive", "tense", "panic", "overwhelm"
        ],
        .grateful: [
            "grateful", "thankful", "appreciate", "appreciation", "blessing",
            "fortunate", "lucky", "gratitude", "thank", "thanks", "blessed",
            "privilege", "honor", "gift", "treasure", "value"
        ]
    ]
    
    func detectMood(from text: String) -> Mood {
        guard !text.isEmpty else { return .neutral }
        
        let lowercasedText = text.lowercased()
        var moodScores: [Mood: Int] = [:]
        
        // Score each mood based on keyword matches
        for (mood, keywords) in moodKeywords {
            let score = keywords.reduce(0) { count, keyword in
                count + lowercasedText.components(separatedBy: keyword).count - 1
            }
            if score > 0 {
                moodScores[mood] = score
            }
        }
        
        // Return the mood with the highest score
        if let dominantMood = moodScores.max(by: { $0.value < $1.value })?.key {
            return dominantMood
        }
        
        return .neutral
    }
    
    func detectMoodWithConfidence(from text: String) -> (mood: Mood, confidence: Double) {
        let mood = detectMood(from: text)
        
        // Calculate confidence based on text length and keyword density
        let wordCount = text.split(separator: " ").count
        let confidence = min(Double(wordCount) / 100.0, 1.0)
        
        return (mood, confidence)
    }
}


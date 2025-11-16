# WriterMood - Development Guide

This guide provides detailed information for developers working on or extending the WriterMood app.

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Key Components](#key-components)
4. [Data Flow](#data-flow)
5. [Mood Detection System](#mood-detection-system)
6. [UI/UX Implementation](#uiux-implementation)
7. [Adding New Features](#adding-new-features)
8. [Testing Strategy](#testing-strategy)

---

## 🎯 Project Overview

**WriterMood** is a sophisticated iOS note-taking application that combines:
- Real-time mood analysis using keyword detection
- Adaptive UI that responds to emotional content
- Local-first data storage with SwiftData
- Beautiful analytics powered by Swift Charts

### Core Value Proposition
Unlike traditional note apps, WriterMood acts as an "emotional creative support" tool, helping users understand their creative patterns through intelligent mood tracking.

---

## 🏛️ Architecture

### Design Pattern: MVVM + Observable

```
┌─────────────────────────────────────────┐
│            Views Layer                   │
│  (HomeView, NoteEditorView, etc.)       │
└───────────────┬─────────────────────────┘
                │ Binds to
┌───────────────▼─────────────────────────┐
│        ViewModels Layer                  │
│         (AppState)                       │
└───────────────┬─────────────────────────┘
                │ Uses
┌───────────────▼─────────────────────────┐
│       Models + Services Layer           │
│  (Note, Mood, MoodDetectionEngine)      │
└──────────────────────────────────────────┘
```

### Technology Stack

| Layer | Technology | Purpose |
|-------|-----------|---------|
| UI | SwiftUI | Declarative interface |
| State | @Observable | Reactive state management |
| Data | SwiftData | Local persistence |
| Charts | Swift Charts | Data visualization |
| Detection | Custom Engine | Mood analysis |

---

## 🔑 Key Components

### 1. Models

#### `Mood.swift`
Defines the mood enumeration with 11 emotional states.

```swift
enum Mood: String, Codable, CaseIterable {
    case calm, happy, joyful, stressed, inspired, 
         reflective, surprised, energetic, anxious, 
         grateful, neutral
}
```

**Properties:**
- `color: Color` - Associated color for UI theming
- `gradient: LinearGradient` - Background gradient
- `icon: String` - SF Symbol name

**Usage:**
```swift
let mood = Mood.inspired
view.foregroundColor(mood.color)
```

#### `Note.swift`
SwiftData model for persistent note storage.

```swift
@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var createdAt: Date
    var modifiedAt: Date
    var detectedMood: String  // Stored as String for SwiftData
}
```

**Computed Properties:**
- `mood: Mood` - Converts string to enum
- `preview: String` - Generates preview text (50 chars)

---

### 2. Services

#### `MoodDetectionEngine.swift`
The heart of the mood analysis system.

**Algorithm:**
1. Maintains keyword dictionary: `[Mood: [String]]`
2. Lowercases input text for case-insensitive matching
3. Scores each mood by counting keyword occurrences
4. Returns mood with highest score

**Example:**
```swift
let engine = MoodDetectionEngine()
let text = "I feel so inspired and creative today!"
let mood = engine.detectMood(from: text)  // Returns .inspired
```

**Performance:**
- O(n*m) where n = text length, m = total keywords
- Optimized for real-time performance
- No external API calls (fully local)

---

### 3. ViewModels

#### `AppState.swift`
Global observable state manager.

**Responsibilities:**
- Track current detected mood
- Manage user preferences (name, theme)
- Provide computed accent colors
- Handle theme selection

**Key Properties:**
```swift
@Observable
class AppState {
    var currentMood: Mood = .neutral
    var userName: String = "Writer"
    var selectedTheme: ThemeOption = .adaptive
    
    var currentAccentColor: Color { /* adaptive logic */ }
}
```

**Theme Options:**
- `.adaptive` - Changes with detected mood
- `.pink`, `.blue`, `.green`, `.purple`, `.orange` - Fixed colors

---

### 4. Views

#### `HomeView.swift`
Main dashboard displaying all notes.

**Features:**
- SwiftData `@Query` for automatic updates
- CRUD operations via swipe gestures
- Floating action button (FAB)
- Adaptive background gradient
- Delete confirmation dialog

**Key Code:**
```swift
@Query(sort: \Note.modifiedAt, order: .reverse) 
private var notes: [Note]
```

#### `NoteEditorView.swift`
Rich text editing with real-time mood detection.

**Features:**
- Title and content fields
- Live mood indicator bar
- Word count display
- Auto-save on dismiss
- Adaptive background

**Mood Detection Flow:**
```swift
.onChange(of: content) { oldValue, newValue in
    detectMood()  // Triggers engine
}
```

#### `AnalyticsView.swift`
Data visualization dashboard.

**Charts Implemented:**
1. **Bar Chart** - Last 7 notes mood trend
2. **Donut Chart** - All-time mood distribution
3. **Summary Stats** - Total notes, most common mood

**Data Processing:**
```swift
private var moodDistribution: [(mood: Mood, count: Int, percentage: Double)] {
    let moodCounts = Dictionary(grouping: notes, by: { $0.mood })
    // Calculate percentages...
}
```

#### `SettingsView.swift`
Configuration and customization.

**Sections:**
- Profile (name editing)
- Theme selection with previews
- Appearance (dark mode)
- Data management (export/backup)
- About information

---

## 🔄 Data Flow

### Creating a Note

```
1. User taps FAB in HomeView
   ↓
2. Sheet presents NoteEditorView
   ↓
3. User types → onChange triggers
   ↓
4. MoodDetectionEngine analyzes text
   ↓
5. detectedMood state updates
   ↓
6. UI animates to new mood color
   ↓
7. User taps "Save"
   ↓
8. Note model created/updated
   ↓
9. SwiftData persists automatically
   ↓
10. HomeView @Query refreshes
```

### Real-Time Mood Detection

```
TextEditor content changes
   ↓
.onChange(of: content) fires
   ↓
detectMood() called
   ↓
MoodDetectionEngine.detectMood(from: combinedText)
   ↓
Keyword scoring algorithm runs
   ↓
New Mood returned
   ↓
withAnimation { detectedMood = newMood }
   ↓
AppState.currentMood updates
   ↓
All views observing AppState re-render
   ↓
Colors/gradients animate smoothly
```

---

## 🧠 Mood Detection System

### Keyword Dictionary Structure

```swift
private let moodKeywords: [Mood: [String]] = [
    .calm: [
        "calm", "peace", "peaceful", "tranquil", 
        "serene", "quiet", "still", "relaxed"
        // ... 15+ keywords per mood
    ],
    // ... 11 moods total
]
```

### Detection Algorithm

**Pseudocode:**
```
function detectMood(text):
    lowercaseText = text.lowercased()
    scores = {}
    
    for each (mood, keywords) in moodKeywords:
        score = 0
        for each keyword in keywords:
            occurrences = count(keyword in lowercaseText)
            score += occurrences
        
        if score > 0:
            scores[mood] = score
    
    return mood with max(score) or .neutral
```

### Adding New Moods

1. Add case to `Mood` enum:
```swift
enum Mood: String {
    // ... existing
    case excited = "Excited"
}
```

2. Define color and icon:
```swift
var color: Color {
    // ... existing cases
    case .excited:
        return Color.orange
}

var icon: String {
    // ... existing cases
    case .excited:
        return "star.circle.fill"
}
```

3. Add keywords to engine:
```swift
private let moodKeywords: [Mood: [String]] = [
    // ... existing
    .excited: ["excited", "thrilled", "pumped", "eager"]
]
```

---

## 🎨 UI/UX Implementation

### Glassmorphism Effect

```swift
RoundedRectangle(cornerRadius: 16)
    .fill(.ultraThinMaterial)  // Apple's frosted glass
    .shadow(color: Color.black.opacity(0.1), 
            radius: 8, x: 0, y: 4)
```

### Adaptive Gradients

```swift
appState.currentGradient
    .ignoresSafeArea()
    .animation(.easeInOut(duration: 0.6), 
               value: appState.currentMood)
```

**Effect**: Smooth 0.6s gradient transition when mood changes.

### Mood-Based Color System

```swift
var currentAccentColor: Color {
    if selectedTheme == .adaptive {
        return currentMood.color  // Dynamic
    }
    return selectedTheme.color  // Fixed
}
```

### Animation Best Practices

1. **Use withAnimation for state changes:**
```swift
withAnimation(.easeInOut(duration: 0.3)) {
    detectedMood = newMood
}
```

2. **Animate on value changes:**
```swift
.animation(.easeInOut, value: appState.currentMood)
```

3. **Implicit vs Explicit:**
   - Implicit: For simple property changes
   - Explicit: For complex coordinated changes

---

## ➕ Adding New Features

### Example: Adding a "Favorite" Feature

#### 1. Update Model
```swift
@Model
final class Note {
    // ... existing properties
    var isFavorite: Bool = false
}
```

#### 2. Update UI
```swift
// In NoteCardView
Button {
    note.isFavorite.toggle()
} label: {
    Image(systemName: note.isFavorite ? "star.fill" : "star")
        .foregroundColor(.yellow)
}
```

#### 3. Add Filter in HomeView
```swift
@Query(
    filter: #Predicate<Note> { $0.isFavorite == true },
    sort: \Note.modifiedAt
) 
private var favoriteNotes: [Note]
```

### Example: Adding Search

#### 1. Add State
```swift
@State private var searchText = ""
```

#### 2. Add SearchBar
```swift
.searchable(text: $searchText, prompt: "Search notes")
```

#### 3. Filter Results
```swift
var filteredNotes: [Note] {
    if searchText.isEmpty {
        return notes
    }
    return notes.filter { note in
        note.title.localizedCaseInsensitiveContains(searchText) ||
        note.content.localizedCaseInsensitiveContains(searchText)
    }
}
```

---

## 🧪 Testing Strategy

### Unit Tests

**MoodDetectionEngine Tests:**
```swift
func testCalmDetection() {
    let engine = MoodDetectionEngine()
    let text = "I feel so peaceful and serene today"
    let mood = engine.detectMood(from: text)
    XCTAssertEqual(mood, .calm)
}

func testMultipleMoods() {
    let text = "Calm and happy"  // Test scoring
    // Should return mood with higher keyword count
}
```

**Note Model Tests:**
```swift
func testNotePreview() {
    let note = Note(
        title: "", 
        content: "Very long content that exceeds..."
    )
    XCTAssertEqual(note.preview.count, 53)  // 50 + "..."
}
```

### UI Tests

**Home Screen:**
```swift
func testCreateNote() {
    let app = XCUIApplication()
    app.buttons["plus"].tap()
    
    let editor = app.textEditors.firstMatch
    editor.tap()
    editor.typeText("Test note content")
    
    app.buttons["Save"].tap()
    
    XCTAssertTrue(app.staticTexts["Test note content"].exists)
}
```

**Mood Detection:**
```swift
func testMoodIndicatorUpdates() {
    // Type text with specific mood keywords
    // Verify mood indicator shows correct mood
}
```

### Integration Tests

- Test SwiftData persistence
- Test AppState propagation
- Test chart data accuracy

---

## 📊 Performance Considerations

### SwiftData Optimization

**Use predicates for filtering:**
```swift
#Predicate<Note> { note in
    note.modifiedAt > Date().addingTimeInterval(-7*24*60*60)
}
```

**Limit @Query results:**
```swift
@Query(sort: \Note.modifiedAt, order: .reverse)
private var notes: [Note]  // Lazy loaded
```

### Mood Detection Performance

- Algorithm runs O(n*m) but n is typically small (< 1000 words)
- No debouncing needed for real-time feel
- Consider debouncing for very long documents (5000+ words)

### Chart Rendering

- Limit datasets to reasonable sizes (last 30 days, not all-time for trends)
- Use `.frame(height:)` to control chart size
- Swift Charts handles optimization internally

---

## 🔐 Privacy & Security

### Data Storage
- **All local** - No cloud storage by default
- SwiftData stores in app sandbox
- Not accessible by other apps
- Deleted on app uninstall

### Future Considerations
- End-to-end encryption for iCloud sync
- Biometric lock for app access
- Secure export (password-protected PDFs)

---

## 🚀 Build & Deployment

### Development Build
```bash
# Open in Xcode
open IOSv2app.xcodeproj

# Or from command line
xcodebuild -scheme IOSv2app -configuration Debug
```

### Release Build
1. Update version in project settings
2. Update `Info.plist` if needed
3. Archive in Xcode (Product → Archive)
4. Submit to App Store Connect

### Testing on Device
1. Connect iPhone via USB
2. Select device in Xcode
3. Ensure signing certificate is configured
4. Build & Run (⌘R)

---

## 📝 Code Style Guide

### Swift Conventions
- Use camelCase for properties/methods
- Use PascalCase for types
- Prefer `let` over `var`
- Use trailing closures when possible
- Add `// MARK:` comments for organization

### SwiftUI Best Practices
- Extract complex views into separate structs
- Use `@State` for local state
- Use `@Bindable` for model binding
- Prefer `@Observable` over `ObservableObject`
- Use `@Environment` for dependency injection

### Comments
```swift
// MARK: - Section Name

/// Brief description
/// - Parameter text: The text to analyze
/// - Returns: Detected mood
func detectMood(from text: String) -> Mood {
    // Implementation details
}
```

---

## 🐛 Common Issues & Solutions

### Issue: Colors not updating
**Solution:** Ensure `.animation()` modifier is on correct view:
```swift
.foregroundColor(appState.currentAccentColor)
.animation(.easeInOut, value: appState.currentMood)
```

### Issue: SwiftData not persisting
**Solution:** Verify modelContainer is set on WindowGroup:
```swift
.modelContainer(for: Note.self)
```

### Issue: Chart not displaying
**Solution:** Check data is not empty and frame is set:
```swift
if !notes.isEmpty {
    Chart { /* ... */ }
    .frame(height: 200)
}
```

---

## 📚 Resources

### Apple Documentation
- [SwiftUI](https://developer.apple.com/documentation/swiftui)
- [SwiftData](https://developer.apple.com/documentation/swiftdata)
- [Swift Charts](https://developer.apple.com/documentation/charts)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines)

### WWDC Sessions
- WWDC23: Meet SwiftData
- WWDC23: Build programmatic UI with SwiftUI
- WWDC22: Swift Charts: Raise the bar

---

## 🤝 Contributing

### Code Review Checklist
- [ ] Follows Swift style guide
- [ ] No force unwrapping (!)
- [ ] Proper error handling
- [ ] Comments for complex logic
- [ ] UI tested on multiple screen sizes
- [ ] Dark mode appearance verified
- [ ] Accessibility labels added
- [ ] No hardcoded strings (use localization)

---

<div align="center">

**Happy Coding!** 🚀

For questions or issues, refer to the main README.md

</div>


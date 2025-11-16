# WriterMood - AI-Powered Creative Companion

<div align="center">

**Discover your emotional patterns through writing**

An innovative iOS note-taking app that performs real-time mood detection, providing insights into your creative and emotional patterns.

</div>

---

## ✨ Features

### 🎨 Real-Time Mood Detection
- **Keyword-Based Analysis**: Sophisticated algorithm that analyzes your writing as you type
- **11 Distinct Moods**: Calm, Happy, Joyful, Stressed, Inspired, Reflective, Surprised, Energetic, Anxious, Grateful, and Neutral
- **Live Feedback**: See your detected mood update in real-time as you write

### 🌈 Adaptive UI
- **Mood-Based Colors**: The entire interface adapts its accent colors and gradients based on your currently detected mood
- **Glassmorphism Design**: Beautiful frosted-glass aesthetic using Apple's material design system
- **Dark Mode Support**: Stunning true-black dark mode that also adapts to mood

### 📝 Full CRUD Note Management
- **Create**: Floating action button for quick note creation
- **Read**: Beautiful note cards with mood indicators
- **Update**: Seamless editing experience with real-time mood tracking
- **Delete**: Swipe-to-delete with confirmation dialogs

### 📊 Advanced Analytics Dashboard
- **Summary Statistics**: Total notes and most common mood
- **Mood Trend Chart**: Bar chart showing mood patterns over your last 7 notes
- **Mood Distribution**: Donut chart displaying percentage breakdown of all moods
- **Recent Moods List**: Timeline view of your recent emotional states

### ⚙️ Customizable Settings
- **Theme Chooser**: Select from predefined themes (Pink, Blue, Green, Purple, Orange) or use Adaptive mode
- **Profile Setup**: Personalize your experience
- **Data Management**: Export and backup options

---

## 🏗️ Architecture

### Technology Stack
- **SwiftUI**: Modern declarative UI framework
- **SwiftData**: Apple's latest local-first database
- **Swift Charts**: Beautiful, interactive data visualizations
- **Observable Pattern**: State management using @Observable macro

### Project Structure

```
IOSv2app/
├── Models/
│   ├── Mood.swift              # Mood enumeration with colors & icons
│   └── Note.swift              # SwiftData note model
├── Services/
│   └── MoodDetectionEngine.swift  # Real-time mood analysis
├── ViewModels/
│   └── AppState.swift          # Global app state & theme management
└── Views/
    ├── HomeView.swift          # Main dashboard with note cards
    ├── NoteEditorView.swift    # Rich text editor with mood detection
    ├── AnalyticsView.swift     # Charts and visualizations
    └── SettingsView.swift      # App customization
```

---

## 🎯 Core Features Deep Dive

### Mood Detection Engine

The `MoodDetectionEngine` uses a comprehensive keyword dictionary mapping over 150+ keywords to 11 emotional states. As users type, the engine:

1. Parses the text in real-time
2. Scores each mood based on keyword frequency
3. Returns the dominant mood
4. Updates the UI with smooth animations

**Example Keywords:**
- **Calm**: "peaceful", "tranquil", "serene", "breathe"
- **Inspired**: "creative", "idea", "innovation", "breakthrough"
- **Joyful**: "ecstatic", "elated", "amazing", "celebration"

### Adaptive Color System

Each mood has an associated color palette and icon:

```swift
Mood.calm → Soft blue/green gradient + leaf icon
Mood.happy → Warm yellow + sun icon
Mood.inspired → Purple + lightbulb icon
Mood.energetic → Orange + flame icon
```

The entire app's accent color, backgrounds, and gradients shift smoothly when the detected mood changes, creating an immersive emotional experience.

---

## 🚀 Getting Started

### Requirements
- iOS 17.0+
- Xcode 15.0+
- Swift 5.9+

### Installation

1. Clone the repository
2. Open `IOSv2app.xcodeproj` in Xcode
3. Build and run on your device or simulator

### First Launch

On first launch, you'll see:
1. An empty state encouraging you to create your first note
2. Tap the **+** button to start writing
3. Watch as your mood is detected in real-time
4. Save the note and explore the Analytics dashboard

---

## 🎨 Design Principles

### Apple Human Interface Guidelines Compliance
- Uses system fonts (San Francisco) with dynamic type
- Implements proper hierarchy and spacing
- Supports accessibility features
- Follows iOS navigation patterns

### Glassmorphism Aesthetic
- `.ultraThinMaterial` for card backgrounds
- Subtle shadows for depth
- Frosted glass effects on toolbars and sheets
- Smooth, organic animations

### User Experience
- **Frictionless Writing**: Minimal distractions in the editor
- **Instant Feedback**: Real-time mood updates without lag
- **Visual Delight**: Beautiful charts and color transitions
- **Intuitive Navigation**: Standard iOS patterns

---

## 📱 Screenshots & Features

### Home Screen
- Scrollable grid of note cards
- Each card shows: title/preview, date, detected mood icon
- Floating action button for quick creation
- Toolbar with Analytics and Settings icons

### Note Editor
- Clean, distraction-free writing environment
- Title and content fields
- Real-time mood indicator bar at bottom
- Word count display
- Adaptive background gradient

### Analytics Dashboard
- **Summary Cards**: Key metrics at a glance
- **Bar Chart**: Visual mood trends over time
- **Donut Chart**: Mood distribution percentages
- **Timeline**: Chronological mood history

### Settings Screen
- Profile management with name editing
- Theme picker with color previews
- Appearance settings
- Data export/backup options
- App version info

---

## 🔮 Future Enhancements

- [ ] Export notes as PDF or Markdown
- [ ] iCloud sync across devices
- [ ] Siri shortcuts for quick note creation
- [ ] Widget showing current mood trends
- [ ] Advanced NLP with sentiment analysis
- [ ] Journal prompts based on mood patterns
- [ ] Sharing notes with mood visualizations
- [ ] More chart types (line charts, heatmaps)

---

## 🛠️ Technical Highlights

### SwiftData Integration
```swift
@Model
final class Note {
    var id: UUID
    var title: String
    var content: String
    var detectedMood: String
    var createdAt: Date
    // ... automatic persistence
}
```

### Observable Pattern
```swift
@Observable
class AppState {
    var currentMood: Mood = .neutral
    var selectedTheme: ThemeOption = .adaptive
    // ... automatic UI updates
}
```

### Swift Charts
```swift
Chart {
    ForEach(notes) { note in
        BarMark(x: .value("Note", note.title),
                y: .value("Count", 1))
        .foregroundStyle(note.mood.color)
    }
}
```

---

## 📄 License

This project was created as a demonstration of advanced iOS development techniques combining SwiftUI, SwiftData, and modern design patterns.

---

## 👏 Acknowledgments

- Apple's Human Interface Guidelines
- SwiftUI documentation and WWDC sessions
- Design inspiration from modern note-taking apps
- Mood psychology research

---

<div align="center">

**WriterMood** - Where Writing Meets Emotion ✨

Built with ❤️ using SwiftUI

</div>


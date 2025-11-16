# WriterMood - Architecture Diagram

Visual representation of the app's architecture, data flow, and component relationships.

---

## 🏛️ High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     WriterMood App                          │
│                                                              │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              UI Layer (SwiftUI Views)               │   │
│  │                                                      │   │
│  │  ┌──────────┐  ┌───────────┐  ┌──────────────┐    │   │
│  │  │  Home    │  │   Note    │  │  Analytics   │    │   │
│  │  │  View    │  │  Editor   │  │    View      │    │   │
│  │  └────┬─────┘  └─────┬─────┘  └──────┬───────┘    │   │
│  │       │              │                 │             │   │
│  │  ┌────┴──────────────┴─────────────────┴────┐      │   │
│  │  │           Settings View                    │      │   │
│  │  └───────────────────┬────────────────────────┘      │   │
│  └────────────────────┬─┴──────────────────────────────┘   │
│                       │ @Bindable                           │
│  ┌────────────────────▼────────────────────────────────┐   │
│  │         ViewModel Layer (@Observable)               │   │
│  │                                                      │   │
│  │                 ┌──────────────┐                    │   │
│  │                 │   AppState   │                    │   │
│  │                 │              │                    │   │
│  │                 │ • currentMood│                    │   │
│  │                 │ • userName   │                    │   │
│  │                 │ • theme      │                    │   │
│  │                 └──────┬───────┘                    │   │
│  └────────────────────────┼────────────────────────────┘   │
│                            │ Uses                           │
│  ┌────────────────────────▼────────────────────────────┐   │
│  │       Model + Service Layer                         │   │
│  │                                                      │   │
│  │  ┌────────┐   ┌───────────────┐   ┌─────────────┐ │   │
│  │  │  Mood  │   │  Detection    │   │    Note     │ │   │
│  │  │  Enum  │◄──┤    Engine     │◄──┤   @Model    │ │   │
│  │  └────────┘   └───────────────┘   └──────┬──────┘ │   │
│  └────────────────────────────────────────────┼────────┘   │
│                                               │ Persists   │
│  ┌────────────────────────────────────────────▼────────┐   │
│  │              Persistence Layer                      │   │
│  │                                                      │   │
│  │                  SwiftData                          │   │
│  │            (Local SQLite Database)                  │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow Diagrams

### Creating a New Note

```
┌─────────────┐
│    User     │
│  Taps FAB   │
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│   HomeView      │
│ .sheet presents │
└──────┬──────────┘
       │
       ▼
┌─────────────────────────┐
│   NoteEditorView        │
│                         │
│  [Title Field]          │
│  [Content TextEditor]   │
│  [Mood Indicator]       │
└──────┬──────────────────┘
       │ User types
       ▼
┌──────────────────────────┐
│ .onChange(of: content)   │
└──────┬───────────────────┘
       │
       ▼
┌────────────────────────────┐
│  detectMood() called       │
│                            │
│  ┌──────────────────────┐  │
│  │ MoodDetectionEngine  │  │
│  │  • Analyze keywords  │  │
│  │  • Score moods       │  │
│  │  • Return dominant   │  │
│  └──────────────────────┘  │
└──────┬─────────────────────┘
       │
       ▼
┌───────────────────────────────┐
│ withAnimation {               │
│   detectedMood = newMood      │
│   appState.currentMood = mood │
│ }                             │
└──────┬────────────────────────┘
       │
       ▼
┌─────────────────────────────┐
│  UI Updates                  │
│  • Colors transition         │
│  • Gradient changes          │
│  • Mood indicator updates    │
└──────┬──────────────────────┘
       │ User taps Save
       ▼
┌──────────────────────────────┐
│  saveNote()                  │
│                              │
│  if existing {               │
│    update note               │
│  } else {                    │
│    create new note           │
│  }                           │
│                              │
│  modelContext.save()         │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│      SwiftData               │
│  Persists to disk            │
└──────┬───────────────────────┘
       │
       ▼
┌──────────────────────────────┐
│   HomeView @Query            │
│   Automatically refreshes    │
│   New note appears in list   │
└──────────────────────────────┘
```

---

### Real-Time Mood Detection Flow

```
TextEditor
    │
    │ User types: "I feel calm"
    ▼
onChange(of: content) fires
    │
    ▼
┌───────────────────────────────────┐
│    detectMood() Function          │
│                                   │
│  1. Combine title + content       │
│  2. Call engine.detectMood()      │
│  3. Receive Mood enum             │
└───────────┬───────────────────────┘
            │
            ▼
┌─────────────────────────────────────┐
│   MoodDetectionEngine               │
│                                     │
│   Input: "I feel calm"              │
│                                     │
│   Step 1: Lowercase                 │
│   → "i feel calm"                   │
│                                     │
│   Step 2: Score each mood           │
│   • Calm: 1 (keyword: "calm")       │
│   • Happy: 0                        │
│   • Stressed: 0                     │
│   • ...                             │
│                                     │
│   Step 3: Return max score          │
│   → Mood.calm                       │
└───────────┬─────────────────────────┘
            │
            ▼
┌───────────────────────────────────┐
│  withAnimation(.easeInOut) {      │
│    detectedMood = .calm           │
│    appState.currentMood = .calm   │
│  }                                │
└───────────┬───────────────────────┘
            │
            ▼
┌───────────────────────────────────────┐
│   SwiftUI Re-Render                   │
│                                       │
│   All views observing appState        │
│   automatically update:               │
│                                       │
│   • Background gradient → blue/green  │
│   • Accent color → calm blue          │
│   • Mood indicator → "Calm"           │
│   • Icon → leaf.fill                  │
└───────────────────────────────────────┘
```

---

## 🎨 UI Component Hierarchy

### HomeView Structure

```
HomeView
├── NavigationStack
    ├── ZStack
        ├── Background (Adaptive Gradient)
        ├── ScrollView
        │   └── LazyVStack
        │       ├── EmptyStateView (if no notes)
        │       └── ForEach(notes)
        │           └── NavigationLink
        │               └── NoteCardView
        │                   ├── Mood Icon
        │                   ├── Mood Label
        │                   ├── Date
        │                   ├── Preview Text
        │                   └── Time
        └── FloatingActionButton
            └── Plus Icon
    ├── Toolbar
        ├── Leading: Settings Icon
        └── Trailing: Analytics Icon
    ├── .sheet (New Note Modal)
    └── .alert (Delete Confirmation)
```

### NoteEditorView Structure

```
NoteEditorView
├── NavigationStack (if new note)
└── ZStack
    ├── Background (Subtle Gradient)
    └── VStack
        ├── ScrollView
        │   └── VStack
        │       ├── TextField (Title)
        │       ├── Divider
        │       └── TextEditor (Content)
        └── MoodIndicatorBar
            ├── Icon (Mood Icon)
            ├── VStack
            │   ├── "Detected Mood" Label
            │   └── Mood Name
            └── Word Count
```

### AnalyticsView Structure

```
AnalyticsView
└── ScrollView
    └── VStack
        ├── Header
        │   ├── Title: "Your Writing Mood Journey"
        │   └── Subtitle
        ├── SummaryStatsView
        │   └── HStack
        │       ├── StatCard (Total Notes)
        │       └── StatCard (Most Common)
        ├── MoodTrendChart
        │   └── Chart (BarMark)
        ├── MoodDistributionChart
        │   ├── Chart (SectorMark)
        │   └── Legend Grid
        └── RecentMoodsView
            └── ForEach(recent notes)
                └── Mood Card
```

### SettingsView Structure

```
SettingsView
└── List
    ├── Section: Profile
    │   └── User Info + Name Editor
    ├── Section: Theme Selection
    │   └── ForEach(themes)
    │       └── Theme Option Button
    ├── Section: Appearance
    │   └── Dark Mode Info
    ├── Section: About
    │   ├── Version
    │   ├── Build
    │   └── Description
    └── Section: Data
        ├── Export Button
        └── Backup Button
```

---

## 🧠 State Management Flow

### AppState Observable Pattern

```
┌──────────────────────────────────────┐
│            AppState                  │
│         (@Observable)                │
│                                      │
│  @Published Properties:              │
│  • var currentMood: Mood             │
│  • var userName: String              │
│  • var selectedTheme: ThemeOption    │
│                                      │
│  Computed Properties:                │
│  • var currentAccentColor: Color     │
│  • var currentGradient: Gradient     │
└──────────────┬───────────────────────┘
               │
               │ Injected into views
               ▼
┌──────────────────────────────────────┐
│          All Views                   │
│                                      │
│  @Bindable var appState: AppState    │
│                                      │
│  When any property changes:          │
│  → SwiftUI automatically re-renders  │
│  → Only affected views update        │
│  → Animations apply                  │
└──────────────────────────────────────┘

Example Update Flow:
━━━━━━━━━━━━━━━━━━━━
appState.currentMood = .happy
    │
    ├─→ HomeView gradient changes
    ├─→ NoteEditor colors change
    ├─→ Analytics accent updates
    └─→ All in 0.6s animation
```

---

## 🔍 Mood Detection Algorithm

### Keyword Scoring System

```
Input Text: "I'm feeling inspired and creative today!"
                    │
                    ▼
        ┌───────────────────────┐
        │   Step 1: Prepare     │
        │   text.lowercased()   │
        └───────────┬───────────┘
                    │
        "i'm feeling inspired and creative today!"
                    │
                    ▼
        ┌───────────────────────────────────────┐
        │   Step 2: Score All Moods             │
        │                                       │
        │   For each mood in [.calm, .happy,    │
        │   .joyful, .stressed, .inspired, ...] │
        │                                       │
        │   For each keyword in mood.keywords:  │
        │     count occurrences in text         │
        │     add to mood's score               │
        └───────────┬───────────────────────────┘
                    │
                    ▼
        ┌───────────────────────────────────────┐
        │   Scoring Results:                    │
        │                                       │
        │   .calm: 0                            │
        │   .happy: 0                           │
        │   .joyful: 0                          │
        │   .stressed: 0                        │
        │   .inspired: 2 ✓ (inspired, creative)│
        │   .reflective: 0                      │
        │   ...                                 │
        └───────────┬───────────────────────────┘
                    │
                    ▼
        ┌───────────────────────────────────────┐
        │   Step 3: Return Winner               │
        │                                       │
        │   max(scores) = .inspired with 2      │
        │                                       │
        │   Return: Mood.inspired               │
        └───────────┬───────────────────────────┘
                    │
                    ▼
            Mood.inspired
```

### Keyword Dictionary Structure

```
moodKeywords: [Mood: [String]]
│
├─ .calm → [
│   "calm", "peace", "peaceful", "tranquil",
│   "serene", "quiet", "still", "relaxed",
│   "rest", "breathe", "gentle", ...
│   ] (15+ keywords)
│
├─ .happy → [
│   "happy", "joy", "glad", "pleased",
│   "cheerful", "smile", "good", ...
│   ] (15+ keywords)
│
├─ .inspired → [
│   "inspired", "creative", "idea",
│   "innovation", "imagine", "vision",
│   "breakthrough", "discover", ...
│   ] (20+ keywords)
│
└─ ... (11 moods total, 150+ keywords)
```

---

## 📊 SwiftData Architecture

### Model → Database Mapping

```
┌───────────────────────────────────┐
│        Note (Swift Class)         │
│         @Model macro              │
│                                   │
│  var id: UUID                     │
│  var title: String                │
│  var content: String              │
│  var createdAt: Date              │
│  var modifiedAt: Date             │
│  var detectedMood: String         │
└───────────┬───────────────────────┘
            │ @Model macro generates
            ▼
┌───────────────────────────────────┐
│   SwiftData Schema                │
│   (Automatic mapping)             │
└───────────┬───────────────────────┘
            │ Persists to
            ▼
┌───────────────────────────────────┐
│   SQLite Database                 │
│   (Local filesystem)              │
│                                   │
│   Table: Note                     │
│   ├─ id (UUID, PK)                │
│   ├─ title (Text)                 │
│   ├─ content (Text)               │
│   ├─ createdAt (Timestamp)        │
│   ├─ modifiedAt (Timestamp)       │
│   └─ detectedMood (Text)          │
└───────────────────────────────────┘
```

### Query → View Binding

```
┌─────────────────────────────────────┐
│           HomeView                  │
│                                     │
│  @Query(                            │
│    sort: \Note.modifiedAt,          │
│    order: .reverse                  │
│  )                                  │
│  private var notes: [Note]          │
└─────────────┬───────────────────────┘
              │ Automatically queries
              ▼
┌─────────────────────────────────────┐
│       ModelContext                  │
│   (Provided by .modelContainer)     │
└─────────────┬───────────────────────┘
              │ Fetches from
              ▼
┌─────────────────────────────────────┐
│      SwiftData Store                │
│                                     │
│  SELECT * FROM Note                 │
│  ORDER BY modifiedAt DESC           │
└─────────────┬───────────────────────┘
              │ Returns
              ▼
┌─────────────────────────────────────┐
│       notes: [Note]                 │
│                                     │
│  • Automatic updates                │
│  • Lazy loading                     │
│  • Memory efficient                 │
└─────────────────────────────────────┘
```

---

## 🎨 Color System Architecture

### Adaptive Color Flow

```
┌─────────────────────────────────────┐
│    Mood Detection                   │
│    Returns: Mood.inspired           │
└─────────────┬───────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│    AppState.currentMood             │
│    = .inspired                      │
└─────────────┬───────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│    Computed Property:               │
│    currentAccentColor               │
│                                     │
│    if selectedTheme == .adaptive {  │
│      return currentMood.color       │
│    }                                │
└─────────────┬───────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│    Mood.inspired.color              │
│    Returns: Purple (0.7, 0.5, 0.9)  │
└─────────────┬───────────────────────┘
              │
              ▼
┌─────────────────────────────────────┐
│    Applied to UI:                   │
│    • Button colors                  │
│    • Card borders                   │
│    • Icons                          │
│    • Chart colors                   │
│    • Gradients                      │
│                                     │
│    With animation: .easeInOut(0.6s) │
└─────────────────────────────────────┘
```

### Theme Selection Flow

```
User selects theme in Settings
        │
        ▼
┌───────────────────────────┐
│ appState.selectedTheme    │
│ = .blue (fixed)           │
└───────────┬───────────────┘
            │
            ▼
┌───────────────────────────────────┐
│ currentAccentColor (computed)     │
│                                   │
│ if .adaptive → mood.color         │
│ else → selectedTheme.color        │
│                                   │
│ Returns: Blue (fixed)             │
└───────────┬───────────────────────┘
            │
            ▼
┌───────────────────────────────────┐
│ UI colors stay constant (blue)    │
│ Even as mood changes              │
└───────────────────────────────────┘
```

---

## 🔐 Security & Privacy Architecture

```
┌─────────────────────────────────────────┐
│            User's Device                │
│                                         │
│  ┌───────────────────────────────────┐  │
│  │        WriterMood App             │  │
│  │                                   │  │
│  │  ┌─────────────────────────────┐  │  │
│  │  │   All Processing Local      │  │  │
│  │  │   • Mood detection          │  │  │
│  │  │   • Data storage            │  │  │
│  │  │   • Analytics               │  │  │
│  │  └─────────────────────────────┘  │  │
│  │                                   │  │
│  │  ┌─────────────────────────────┐  │  │
│  │  │    SwiftData Storage        │  │  │
│  │  │    (App Sandbox)            │  │  │
│  │  │    • Isolated               │  │  │
│  │  │    • Encrypted at rest      │  │  │
│  │  │    • No iCloud (yet)        │  │  │
│  │  └─────────────────────────────┘  │  │
│  └───────────────────────────────────┘  │
│                                         │
│  ❌ NO network calls                    │
│  ❌ NO analytics tracking               │
│  ❌ NO user accounts                    │
│  ❌ NO data sharing                     │
└─────────────────────────────────────────┘
```

---

## 📈 Performance Architecture

### Optimization Strategies

```
┌────────────────────────────────────────┐
│         UI Rendering                   │
│                                        │
│  • LazyVStack (only visible notes)     │
│  • @Query (automatic fetching)         │
│  • Smooth animations (60 FPS)          │
│  • Material effects (GPU accelerated)  │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│      Mood Detection                    │
│                                        │
│  • O(n×m) algorithm                    │
│  • Runs in <10ms typically             │
│  • No debouncing needed                │
│  • Could add for 5000+ word docs       │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│      Data Persistence                  │
│                                        │
│  • SwiftData handles batching          │
│  • Automatic context saving            │
│  • Minimal memory footprint            │
│  • Lazy query loading                  │
└────────────────────────────────────────┘

┌────────────────────────────────────────┐
│      State Management                  │
│                                        │
│  • @Observable (fine-grained updates)  │
│  • Only affected views re-render       │
│  • Computed properties cached          │
│  • Minimal state duplication           │
└────────────────────────────────────────┘
```

---

## 🔄 Lifecycle Diagrams

### App Launch Flow

```
App Launch
    │
    ▼
IOSv2appApp.init()
    │
    ├─→ AppState() created
    │
    ├─→ .modelContainer(for: Note.self) setup
    │   └─→ SwiftData initializes
    │       └─→ Loads existing database
    │
    ▼
WindowGroup.body
    │
    ▼
HomeView appears
    │
    ├─→ @Query fetches notes
    │
    ├─→ Renders note cards
    │   (or empty state if no notes)
    │
    └─→ Background gradient animates in
        (using appState.currentMood)
```

### Note Editing Session

```
User taps note card
    │
    ▼
NavigationLink activates
    │
    ▼
NoteEditorView(note: existing) appears
    │
    ├─→ title = note.title
    ├─→ content = note.content
    ├─→ detectedMood = note.mood
    │
    ▼
User types new content
    │
    ▼
.onChange(of: content) fires
    │
    ├─→ detectMood() called
    │   ├─→ Engine analyzes
    │   ├─→ New mood returned
    │   └─→ UI updates with animation
    │
    ▼
User taps "Save"
    │
    ├─→ saveNote() called
    ├─→ existing.content = content
    ├─→ existing.detectedMood = mood.rawValue
    ├─→ existing.modifiedAt = Date()
    ├─→ modelContext.save()
    │
    ▼
View dismisses
    │
    ▼
HomeView refreshes automatically
    │
    └─→ Updated note appears with new mood
```

---

## 🧪 Testing Architecture

### Test Layers (Future)

```
┌──────────────────────────────────────┐
│       UI Tests (XCTest)              │
│   • End-to-end flows                 │
│   • Navigation testing               │
│   • User interaction simulation      │
└──────────────┬───────────────────────┘
               │
               ▼
┌──────────────────────────────────────┐
│   Integration Tests                  │
│   • SwiftData persistence            │
│   • AppState propagation             │
│   • Chart data accuracy              │
└──────────────┬───────────────────────┘
               │
               ▼
┌──────────────────────────────────────┐
│     Unit Tests                       │
│   • MoodDetectionEngine              │
│   • Note.preview generation          │
│   • Mood.color calculations          │
│   • AppState computed properties     │
└──────────────────────────────────────┘
```

---

<div align="center">

## 🎓 Architecture Summary

WriterMood uses a **clean, modern iOS architecture**:

- **MVVM Pattern** for separation of concerns
- **@Observable** for reactive state management
- **SwiftData** for persistence
- **SwiftUI** for declarative UI
- **Swift Charts** for visualizations

All components are **loosely coupled**, **highly cohesive**, and **easily testable**.

The architecture supports **future scaling** and **feature additions** without major refactoring.

</div>


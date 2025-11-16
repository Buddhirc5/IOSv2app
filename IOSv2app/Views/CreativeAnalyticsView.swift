//
//  CreativeAnalyticsView.swift
//  IOSv2app
//

import SwiftUI
import Charts

struct CreativeAnalyticsView: View {
    let notes: [Note]
    @Bindable var appState: AppState
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    
    @State private var selectedMood: Mood? = nil
    @State private var animateCharts = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                heroHeader
                
                if !notes.isEmpty {
                    insightsSection
                    moodDistributionSection
                    moodTimelineSection
                    writingCadenceSection
                    focusMoodsSection
                } else {
                    emptyState
                }
            }
            .padding(20)
        }
        .background(MeshGradientBackground(color: appState.currentAccentColor))
        .navigationTitle("Your Journey")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") {
                    dismiss()
                }
                .foregroundStyle(appState.currentAccentColor.gradient)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.7).delay(0.2)) {
                animateCharts = true
            }
        }
    }
    
    private var heroHeader: some View {
        VStack(spacing: 12) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 50))
                .foregroundStyle(appState.currentAccentColor.gradient)
                .symbolEffect(.pulse.byLayer)
            
            Text("Your Emotional Patterns")
                .font(.title2.bold())
                .foregroundStyle(Color.primary)
            
            Text("Discover insights from your writing")
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
        }
        .padding(.vertical, 20)
    }
    
    private var insightsSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            InsightCard(
                title: "Total Words",
                subtitle: "All time",
                value: formattedNumber(totalWordCount),
                icon: "text.book.closed.fill",
                tint: Color(red: 0.95, green: 0.58, blue: 0.2)
            )
            InsightCard(
                title: "Avg. Words",
                subtitle: "Per note",
                value: formattedNumber(averageWordsPerNote),
                icon: "pencil.and.outline",
                tint: Color(red: 0.38, green: 0.55, blue: 0.95)
            )
            InsightCard(
                title: "Active Days",
                subtitle: "Writing cadence",
                value: formattedNumber(activeWritingDays),
                icon: "calendar.circle.fill",
                tint: Color(red: 0.45, green: 0.78, blue: 0.55)
            )
            InsightCard(
                title: "Streak",
                subtitle: "Best run",
                value: "\(streaks.best)d",
                icon: "flame.fill",
                tint: Color(red: 0.86, green: 0.33, blue: 0.33)
            )
        }
        .animation(.spring(response: 0.7, dampingFraction: 0.8), value: animateCharts)
    }
    
    private var moodDistributionSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mood Distribution")
                .font(.headline)
                .foregroundStyle(Color.primary)
            
            Chart(moodDistribution, id: \.mood) { item in
                SectorMark(
                    angle: .value("Count", animateCharts ? item.count : 0),
                    innerRadius: .ratio(0.6),
                    angularInset: 3
                )
                .foregroundStyle(item.mood.color.gradient)
                .opacity(selectedMood == nil || selectedMood == item.mood ? 1.0 : 0.3)
            }
            .frame(height: 200)
            .animation(.spring(response: 0.8, dampingFraction: 0.7), value: animateCharts)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(moodDistribution, id: \.mood) { item in
                    Button {
                        withAnimation {
                            selectedMood = selectedMood == item.mood ? nil : item.mood
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Circle()
                                .fill(item.mood.color)
                                .frame(width: 12, height: 12)
                            Text(item.mood.rawValue)
                                .font(.caption.bold())
                                .foregroundStyle(Color.primary)
                            Spacer()
                            Text("\(item.count)")
                                .font(.caption2)
                                .foregroundStyle(Color.secondary)
                        }
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedMood == item.mood ? item.mood.color.opacity(0.2) : .clear)
                        )
                    }
                    .foregroundColor(.primary)
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var moodTimelineSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Mood Flow Over Time")
                .font(.headline)
                .foregroundStyle(Color.primary)
            
            Chart {
                ForEach(moodTimeline) { point in
                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Mood score", animateCharts ? point.score : 0)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(point.mood.color.opacity(0.25))
                    
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Mood score", animateCharts ? point.score : 0)
                    )
                    .interpolationMethod(.monotone)
                    .foregroundStyle(point.mood.color.gradient)
                    .symbol(Circle())
                    .symbolSize(40)
                }
            }
            .frame(height: 220)
            .chartYAxis {
                AxisMarks(values: [-1, -0.5, 0, 0.5, 1]) { value in
                    AxisGridLine()
                    AxisValueLabel(MoodScale.label(for: value.as(Double.self) ?? 0.0))
                }
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var writingCadenceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Writing Cadence")
                .font(.headline)
                .foregroundStyle(Color.primary)
            
            Chart(writingCadence, id: \.weekdayIndex) { item in
                BarMark(
                    x: .value("Day", item.label),
                    y: .value("Notes", animateCharts ? item.count : 0)
                )
                .foregroundStyle(appState.currentAccentColor.gradient)
                .cornerRadius(10)
            }
            .frame(height: 200)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var focusMoodsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Focus Moods")
                .font(.headline)
                .foregroundStyle(Color.primary)
            
            ForEach(focusMoods, id: \.mood) { item in
                Button {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                        selectedMood = selectedMood == item.mood ? nil : item.mood
                    }
                } label: {
                    HStack {
                        Circle()
                            .fill(item.mood.color)
                            .frame(width: 12, height: 12)
                        Text(item.mood.rawValue)
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.primary)
                        Spacer()
                        Text("\(formattedNumber(Int(item.percentage)))%")
                            .font(.footnote.monospacedDigit())
                            .foregroundStyle(Color.secondary)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(
                                item.mood == selectedMood 
                                    ? item.mood.color.opacity(0.18) 
                                    : (colorScheme == .dark ? Color(.systemGray6).opacity(0.5) : Color.white.opacity(0.05))
                            )
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(appState.currentAccentColor)
            Text("No data yet")
                .font(.headline)
                .foregroundStyle(Color.primary)
            Text("Start writing a few notes to unlock meaningful insights.")
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .background(
            RoundedRectangle(cornerRadius: 28)
                .fill(.ultraThinMaterial)
        )
    }
    
    private var moodDistribution: [(mood: Mood, count: Int, percentage: Double)] {
        let moodCounts = Dictionary(grouping: notes, by: { $0.mood }).mapValues { $0.count }
        let total = Double(notes.count)
        return moodCounts.map { (mood: $0.key, count: $0.value, percentage: (Double($0.value) / total) * 100) }
            .sorted { $0.count > $1.count }
    }
    
    private var moodTimeline: [MoodTimelinePoint] {
        let sortedNotes = notes.sorted { $0.createdAt < $1.createdAt }
        return sortedNotes.map { note in
            MoodTimelinePoint(
                id: note.id,
                date: note.createdAt,
                mood: note.mood,
                score: MoodScale.score(for: note.mood)
            )
        }
    }
    
    private var writingCadence: [CadencePoint] {
        let calendar = Calendar.current
        let counts = Dictionary(grouping: notes, by: { calendar.component(.weekday, from: $0.createdAt) })
            .mapValues { $0.count }
        let symbols = calendar.shortWeekdaySymbols
        return (1...7).map { index in
            CadencePoint(
                weekdayIndex: index,
                label: symbols[index - 1],
                count: counts[index] ?? 0
            )
        }
    }
    
    private var focusMoods: [(mood: Mood, percentage: Double)] {
        Array(moodDistribution.prefix(3)).map { ($0.mood, $0.percentage) }
    }
    
    private var totalWordCount: Int {
        notes.reduce(0) { $0 + wordCount(for: $1) }
    }
    
    private var averageWordsPerNote: Int {
        guard !notes.isEmpty else { return 0 }
        return totalWordCount / notes.count
    }
    
    private var activeWritingDays: Int {
        let calendar = Calendar.current
        let uniqueDays = Set(notes.map { calendar.startOfDay(for: $0.createdAt) })
        return uniqueDays.count
    }
    
    private var streaks: (current: Int, best: Int) {
        let calendar = Calendar.current
        let days = Array(Set(notes.map { calendar.startOfDay(for: $0.createdAt) })).sorted()
        guard !days.isEmpty else { return (0, 0) }
        
        var best = 1
        var current = 1
        
        for index in 1..<days.count {
            if let diff = calendar.dateComponents([.day], from: days[index - 1], to: days[index]).day, diff == 1 {
                current += 1
                best = max(best, current)
            } else {
                current = 1
            }
        }
        
        // compute current streak ending today
        var currentStreak = 0
        var previousDay = calendar.startOfDay(for: Date())
        for day in days.reversed() {
            let gap = calendar.dateComponents([.day], from: day, to: previousDay).day ?? 2
            if gap == 0 {
                currentStreak += 1
                previousDay = calendar.date(byAdding: .day, value: -1, to: previousDay) ?? previousDay
            } else if gap == 1 {
                previousDay = day
                currentStreak += 1
                previousDay = calendar.date(byAdding: .day, value: -1, to: previousDay) ?? previousDay
            } else {
                break
            }
        }
        
        return (currentStreak, best)
    }
    
    private func wordCount(for note: Note) -> Int {
        let combined = "\(note.title) \(note.content)"
        return combined.split { $0.isWhitespace || $0.isNewline }.count
    }
    
    private func formattedNumber(_ value: Int) -> String {
        NumberFormatter.cached.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

private struct InsightCard: View {
    @Environment(\.colorScheme) private var colorScheme
    let title: String
    let subtitle: String
    let value: String
    let icon: String
    let tint: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint.gradient)
                .symbolEffect(.variableColor, value: value)
            Text(value)
                .font(.title.bold())
                .foregroundStyle(Color.primary)
            Text("\(title) · \(subtitle)")
                .font(.caption)
                .foregroundStyle(Color.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 22)
                .fill(
                    colorScheme == .dark 
                        ? Color(.systemGray5).opacity(0.9)
                        : Color.white.opacity(0.85)
                )
                .shadow(color: tint.opacity(colorScheme == .dark ? 0.25 : 0.18), radius: 14, y: 8)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(tint.opacity(colorScheme == .dark ? 0.3 : 0.2), lineWidth: 1)
        )
    }
}

private struct MoodTimelinePoint: Identifiable {
    let id: UUID
    let date: Date
    let mood: Mood
    let score: Double
}

private struct CadencePoint: Identifiable {
    let weekdayIndex: Int
    let label: String
    let count: Int
    
    var id: Int { weekdayIndex }
}

private enum MoodScale {
    static func score(for mood: Mood) -> Double {
        switch mood {
        case .joyful, .happy:
            return 1.0
        case .inspired, .energetic:
            return 0.7
        case .grateful, .calm:
            return 0.4
        case .reflective:
            return 0.1
        case .surprised:
            return 0.2
        case .neutral:
            return 0.0
        case .anxious:
            return -0.5
        case .stressed:
            return -0.8
        }
    }
    
    static func label(for value: Double) -> String {
        switch value {
        case let x where x >= 0.8:
            return "Uplifted"
        case let x where x >= 0.4:
            return "Positive"
        case let x where x > -0.2:
            return "Balanced"
        case let x where x > -0.6:
            return "Reflective"
        default:
            return "Tense"
        }
    }
}

private extension NumberFormatter {
    static let cached: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}

//
//  AnalyticsView.swift
//  IOSv2app
//
//  Analytics dashboard - "Your Writing Mood Journey"
//

import SwiftUI
import Charts

struct AnalyticsView: View {
    let notes: [Note]
    @Bindable var appState: AppState
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Header
                VStack(spacing: 8) {
                    Text("Your Writing Mood Journey")
                        .font(.title.bold())
                        .foregroundColor(.primary)
                    
                    Text("Discover your emotional patterns")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.top)
                
                // Summary Stats
                summaryStatsView
                
                // Mood Trend Chart
                if !notes.isEmpty {
                    moodTrendChart
                }
                
                // Mood Distribution
                if !notes.isEmpty {
                    moodDistributionChart
                }
                
                // Recent moods list
                if !notes.isEmpty {
                    recentMoodsView
                }
            }
            .padding()
        }
        .background(
            appState.currentGradient
                .opacity(0.2)
                .ignoresSafeArea()
        )
        .navigationTitle("Analytics")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private var summaryStatsView: some View {
        HStack(spacing: 16) {
            StatCard(
                title: "Total Notes",
                value: "\(notes.count)",
                icon: "note.text",
                color: appState.currentAccentColor
            )
            
            StatCard(
                title: "Most Common",
                value: mostCommonMood?.rawValue ?? "N/A",
                icon: mostCommonMood?.icon ?? "circle",
                color: mostCommonMood?.color ?? .gray
            )
        }
    }
    
    private var moodTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Trend")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Last 7 Notes")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Chart {
                ForEach(Array(lastSevenNotes.enumerated()), id: \.element.id) { index, note in
                    BarMark(
                        x: .value("Note", "Note \(index + 1)"),
                        y: .value("Count", 1)
                    )
                    .foregroundStyle(note.mood.color)
                    .annotation(position: .top) {
                        Image(systemName: note.mood.icon)
                            .font(.caption2)
                            .foregroundColor(note.mood.color)
                    }
                }
            }
            .frame(height: 200)
            .chartXAxis {
                AxisMarks { value in
                    AxisValueLabel()
                        .font(.caption2)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private var moodDistributionChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Mood Distribution")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("All Time")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Chart {
                ForEach(moodDistribution, id: \.mood) { item in
                    SectorMark(
                        angle: .value("Count", item.count),
                        innerRadius: .ratio(0.5),
                        angularInset: 2
                    )
                    .foregroundStyle(item.mood.color)
                    .annotation(position: .overlay) {
                        VStack(spacing: 2) {
                            Text("\(item.percentage, specifier: "%.0f")%")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .frame(height: 200)
            
            // Legend
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(moodDistribution, id: \.mood) { item in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(item.mood.color)
                            .frame(width: 12, height: 12)
                        
                        Text(item.mood.rawValue)
                            .font(.caption)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Text("\(item.count)")
                            .font(.caption.bold())
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.top, 8)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    private var recentMoodsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Moods")
                .font(.headline)
                .foregroundColor(.primary)
            
            ForEach(lastSevenNotes) { note in
                HStack(spacing: 12) {
                    Image(systemName: note.mood.icon)
                        .foregroundColor(note.mood.color)
                        .frame(width: 30)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(note.mood.rawValue)
                            .font(.subheadline.bold())
                            .foregroundColor(.primary)
                        
                        Text(note.modifiedAt, style: .date)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(note.modifiedAt, style: .time)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(note.mood.color.opacity(0.1))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
        )
    }
    
    // MARK: - Computed Properties
    
    private var lastSevenNotes: [Note] {
        Array(notes.prefix(7))
    }
    
    private var moodDistribution: [(mood: Mood, count: Int, percentage: Double)] {
        let moodCounts = Dictionary(grouping: notes, by: { $0.mood })
            .mapValues { $0.count }
        
        let total = Double(notes.count)
        
        return moodCounts.map { mood, count in
            (mood: mood, count: count, percentage: (Double(count) / total) * 100)
        }
        .sorted { $0.count > $1.count }
    }
    
    private var mostCommonMood: Mood? {
        moodDistribution.first?.mood
    }
}


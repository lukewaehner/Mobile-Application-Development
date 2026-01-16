//
//  LiftProgressWidget.swift
//  LiftProgressWidget
//
//  Created by Luke Waehner on 5/28/25.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), workoutCount: 12, lastWorkout: "Push Day", streak: 5)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let entry = SimpleEntry(date: Date(), workoutCount: 12, lastWorkout: "Push Day", streak: 5)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        var entries: [SimpleEntry] = []
        
        // Get current data
        let currentDate = Date()
        let entry = fetchWorkoutData()
        entries.append(entry)
        
        // Update every hour
        let nextUpdate = Calendar.current.date(byAdding: .hour, value: 1, to: currentDate)!
        let timeline = Timeline(entries: entries, policy: .after(nextUpdate))
        completion(timeline)
    }
    
    private func fetchWorkoutData() -> SimpleEntry {
        // For now, we'll use sample data since Core Data access from widgets requires App Groups
        // TODO: Implement App Groups to share data between main app and widget
        let sampleWorkoutCount = UserDefaults.standard.integer(forKey: "widget_workout_count")
        let sampleLastWorkout = UserDefaults.standard.string(forKey: "widget_last_workout") ?? "No workouts yet"
        let sampleStreak = UserDefaults.standard.integer(forKey: "widget_streak")
        
        return SimpleEntry(
            date: Date(),
            workoutCount: sampleWorkoutCount > 0 ? sampleWorkoutCount : 12,
            lastWorkout: sampleLastWorkout,
            streak: sampleStreak > 0 ? sampleStreak : 5
        )
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let workoutCount: Int
    let lastWorkout: String
    let streak: Int
}

struct LiftProgressWidgetEntryView: View {
    var entry: Provider.Entry

    var body: some View {
        GeometryReader { geometry in
            if geometry.size.width < 200 {
                // Small widget
                SmallWidgetView(entry: entry)
            } else if geometry.size.width < 400 {
                // Medium widget
                MediumWidgetView(entry: entry)
            } else {
                // Large widget
                LargeWidgetView(entry: entry)
            }
        }
    }
}

struct SmallWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Image(systemName: "dumbbell.fill")
                    .foregroundColor(.orange)
                Spacer()
                Text("\(entry.workoutCount)")
                    .font(.headline)
                    .bold()
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Streak")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                HStack {
                    Text("\(entry.streak)")
                        .font(.title2)
                        .bold()
                        .foregroundColor(.primary)
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
    }
}

struct MediumWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "dumbbell.fill")
                        .foregroundColor(.orange)
                    Text("SetList")
                        .font(.headline)
                        .bold()
                        .foregroundColor(.primary)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Workouts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.workoutCount)")
                        .font(.title)
                        .bold()
                        .foregroundColor(.primary)
                }
                
                Spacer()
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 8) {
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Current Streak")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        Text("\(entry.streak)")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.primary)
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                    }
                }
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Last Workout")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(entry.lastWorkout)
                        .font(.caption)
                        .bold()
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.trailing)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
    }
}

struct LargeWidgetView: View {
    let entry: SimpleEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "dumbbell.fill")
                    .foregroundColor(.orange)
                    .font(.title2)
                Text("LiftProgress")
                    .font(.title2)
                    .bold()
                    .foregroundColor(.primary)
                Spacer()
            }
            
            Divider()
                .background(Color(.quaternaryLabel))
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Workouts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.workoutCount)")
                        .font(.largeTitle)
                        .bold()
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Current Streak")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack {
                        Text("\(entry.streak)")
                            .font(.largeTitle)
                            .bold()
                            .foregroundColor(.primary)
                        Image(systemName: "flame.fill")
                            .foregroundColor(.orange)
                            .font(.title2)
                    }
                }
            }
            
            Spacer()
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Last Workout")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(entry.lastWorkout)
                    .font(.headline)
                    .bold()
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            HStack {
                Spacer()
                Text("Updated \(entry.date, style: .time)")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemBackground))
        )
    }
}

struct LiftProgressWidget: Widget {
    let kind: String = "LiftProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LiftProgressWidgetEntryView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("SetList")
        .description("Track your workout progress at a glance")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

#Preview("Small", as: .systemSmall) {
    LiftProgressWidget()
} timeline: {
    SimpleEntry(date: Date(), workoutCount: 25, lastWorkout: "Push Day", streak: 7)
}

#Preview("Medium", as: .systemMedium) {
    LiftProgressWidget()
} timeline: {
    SimpleEntry(date: Date(), workoutCount: 25, lastWorkout: "Push Day", streak: 7)
}

#Preview("Large", as: .systemLarge) {
    LiftProgressWidget()
} timeline: {
    SimpleEntry(date: Date(), workoutCount: 25, lastWorkout: "Pull Day", streak: 7)
}

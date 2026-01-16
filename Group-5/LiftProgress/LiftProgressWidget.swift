import WidgetKit
import SwiftUI
import CoreData

struct LiftProgressWidget: Widget {
    let kind: String = "LiftProgressWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            LiftProgressWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("SetList")
        .description("Track your workout progress at a glance")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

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
        let context = PersistenceController.shared.container.viewContext
        
        // Fetch workout count
        let sessionRequest: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        let workoutCount = (try? context.count(for: sessionRequest)) ?? 0
        
        // Fetch last workout
        sessionRequest.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)]
        sessionRequest.fetchLimit = 1
        let lastSession = try? context.fetch(sessionRequest).first
        let lastWorkout = lastSession?.name ?? "No workouts yet"
        
        // Calculate streak (simplified)
        let streak = calculateWorkoutStreak(context: context)
        
        return SimpleEntry(
            date: Date(),
            workoutCount: workoutCount,
            lastWorkout: lastWorkout,
            streak: streak
        )
    }
    
    private func calculateWorkoutStreak(context: NSManagedObjectContext) -> Int {
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)]
        request.fetchLimit = 30 // Look at last 30 workouts
        
        guard let sessions = try? context.fetch(request) else { return 0 }
        
        var streak = 0
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: Date())
        
        for session in sessions {
            guard let sessionDate = session.date else { continue }
            let sessionDay = calendar.startOfDay(for: sessionDate)
            
            if calendar.isDate(sessionDay, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if sessionDay < currentDate {
                break
            }
        }
        
        return streak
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
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.caption)
                }
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemBackground))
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
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Workouts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.workoutCount)")
                        .font(.title)
                        .bold()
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
                        .multilineTextAlignment(.trailing)
                }
                
                Spacer()
            }
        }
        .padding()
        .background(Color(.systemBackground))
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
                Spacer()
            }
            
            Divider()
            
            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total Workouts")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(entry.workoutCount)")
                        .font(.largeTitle)
                        .bold()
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
        .background(Color(.systemBackground))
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
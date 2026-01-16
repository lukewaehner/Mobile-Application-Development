import SwiftUI
import CoreData

struct WorkoutHistoryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == YES"),
        animation: .default
    ) private var completedWorkouts: FetchedResults<WorkoutSession>
    
    @State private var searchText = ""
    @State private var selectedWorkout: WorkoutSession?
    @State private var showingEditView = false
    @State private var refreshTrigger = UUID()
    
    var filteredWorkouts: [WorkoutSession] {
        if searchText.isEmpty {
            return Array(completedWorkouts)
        } else {
            return completedWorkouts.filter { workout in
                workout.workoutSplit?.wrappedName.localizedCaseInsensitiveContains(searchText) ?? false ||
                workout.wrappedNotes.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                    .padding(.top)
                
                if filteredWorkouts.isEmpty {
                    emptyStateView
                } else {
                    // Workout list
                    List {
                        ForEach(filteredWorkouts, id: \.wrappedId) { workout in
                            WorkoutHistoryCard(
                                workout: workout,
                                onEdit: {
                                    selectedWorkout = workout
                                    showingEditView = true
                                }
                            )
                            .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                            .listRowSeparator(.hidden)
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("Workout History")
            .sheet(isPresented: $showingEditView) {
                if let workout = selectedWorkout {
                    EditCompletedWorkoutView(workoutSession: workout)
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .workoutDataChanged)) { _ in
                refreshTrigger = UUID()
                print("🔄 Refreshing workout history after workout data change")
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "clock.arrow.circlepath")
                .font(.system(size: 64))
                .foregroundColor(.secondary)
            
            Text("No Workout History")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            
            Text("Complete your first workout to see it here")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct WorkoutHistoryCard: View {
    let workout: WorkoutSession
    let onEdit: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(workout.workoutSplit?.wrappedName ?? "Unknown Workout")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(workout.wrappedDate, style: .date)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button(action: onEdit) {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                        .font(.title3)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Stats
            HStack(spacing: 20) {
                StatPill(
                    icon: "clock",
                    value: formatDuration(workout.duration),
                    label: "Duration"
                )
                
                StatPill(
                    icon: "repeat",
                    value: "\(workout.setCount)",
                    label: "Sets"
                )
                
                StatPill(
                    icon: "dumbbell.fill",
                    value: "\(workout.exerciseCount)",
                    label: "Exercises"
                )
                
                StatPill(
                    icon: "scalemass",
                    value: String(format: "%.0f kg", workout.totalVolume),
                    label: "Volume"
                )
            }
            
            // Notes (if any)
            if !workout.wrappedNotes.isEmpty {
                Text(workout.wrappedNotes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.secondarySystemBackground))
        )
    }
    
    private func formatDuration(_ seconds: Double) -> String {
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

struct StatPill: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(value)
                    .font(.caption)
                    .fontWeight(.semibold)
            }
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create sample workout
    let workout = WorkoutSession(context: context)
    workout.id = UUID()
    workout.date = Date()
    workout.duration = 3600
    workout.totalVolume = 1500
    workout.isCompleted = true
    
    let split = WorkoutSplit(context: context)
    split.id = UUID()
    split.name = "Push Day"
    workout.workoutSplit = split
    
    return WorkoutHistoryView()
        .environment(\.managedObjectContext, context)
} 
import SwiftUI

// Renaming this view to avoid duplicate definition conflict with the one in HomeView.swift
struct WorkoutSelectionView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    @Binding var isPresented: Bool
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSplit.order, ascending: true)],
        animation: .default)
    private var workoutSplits: FetchedResults<WorkoutSplit>
    
    @State private var selectedSplit: WorkoutSplit?
    @State private var showingWorkout = false
    
    var body: some View {
        NavigationView {
            VStack {
                if workoutSplits.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "dumbbell")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 100, height: 100)
                            .foregroundColor(.gray)
                        
                        Text("No Workout Splits")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text("Create your first workout split to get started.")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button("Create Workout Split") {
                            isPresented = false
                            // In a real app, you would need to communicate back to show the create view
                        }
                        .buttonStyle(.bordered)
                        .tint(.blue)
                        .controlSize(.large)
                        .padding(.top)
                    }
                    .padding()
                } else {
                    List {
                        Section(header: Text("Choose a Workout Split")) {
                            ForEach(workoutSplits) { split in
                                Button(action: {
                                    selectedSplit = split
                                    showingWorkout = true
                                }) {
                                    HStack {
                                        VStack(alignment: .leading) {
                                            Text(split.wrappedName)
                                                .font(.headline)
                                            
                                            if !split.wrappedNotes.isEmpty {
                                                Text(split.wrappedNotes)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                            }
                                            
                                            Text("\(split.exercisesArray.count) exercises")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.secondary)
                                            .font(.caption)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        
                        Section(header: Text("Recent Splits")) {
                            ForEachRecentSplits()
                        }
                    }
                }
            }
            .navigationTitle("Select Workout")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                }
            )
            .fullScreenCover(isPresented: $showingWorkout) {
                if let split = selectedSplit {
                    NavigationView {
                        WorkoutStartView(workoutSplit: split)
                    }
                }
            }
        }
    }
}

struct ForEachRecentSplits: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)],
        predicate: NSPredicate(format: "isCompleted == YES"),
        animation: .default)
    private var recentSessions: FetchedResults<WorkoutSession>
    
    @State private var selectedSplit: WorkoutSplit?
    @State private var showingWorkout = false
    
    var body: some View {
        // Keep track of splits we've already shown
        let uniqueSplits = getUniqueSplits()
        
        if uniqueSplits.isEmpty {
            Text("No recent workouts")
                .foregroundColor(.secondary)
                .padding(.vertical, 8)
        } else {
            ForEach(uniqueSplits) { split in
                Button(action: {
                    selectedSplit = split
                    showingWorkout = true
                }) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(split.wrappedName)
                                .font(.headline)
                            
                            if let lastWorkout = split.lastWorkoutDate {
                                Text("Last: \(lastWorkout, formatter: dateFormatter)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Full screen cover for starting workout
            .fullScreenCover(isPresented: $showingWorkout) {
                if let split = selectedSplit {
                    NavigationView {
                        WorkoutStartView(workoutSplit: split)
                    }
                }
            }
        }
    }
    
    private func getUniqueSplits() -> [WorkoutSplit] {
        var uniqueSplits: [WorkoutSplit] = []
        var seenSplitIds = Set<UUID>()
        
        for session in recentSessions {
            if let split = session.workoutSplit, 
               let splitId = split.id,
               !seenSplitIds.contains(splitId) {
                seenSplitIds.insert(splitId)
                uniqueSplits.append(split)
                
                // Limit to 3 recent splits
                if uniqueSplits.count >= 3 {
                    break
                }
            }
        }
        
        return uniqueSplits
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}

#Preview {
    WorkoutSelectionView(isPresented: .constant(true))
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
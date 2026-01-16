import SwiftUI
import CoreData

struct DebugView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    
    @State private var debugOutput: String = ""
    @State private var isRunningTest = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Workout Data Debug")
                    .font(.title)
                    .fontWeight(.bold)
                
                // Current session info
                VStack(alignment: .leading, spacing: 8) {
                    Text("Current Session Status")
                        .font(.headline)
                    
                    Text("Active Session: \(workoutManager.activeSession != nil ? "✅" : "❌")")
                    Text("Timer Running: \(workoutManager.isTimerRunning ? "✅" : "❌")")
                    Text("Elapsed Time: \(workoutManager.formatElapsedTime())")
                    Text("Completed Exercises: \(workoutManager.completedExercises.count)")
                    
                    if let session = workoutManager.activeSession {
                        Text("Session Set Count: \(session.setCount)")
                        Text("Session Exercise Count: \(session.exerciseCount)")
                        Text("Session Volume: \(String(format: "%.1f", session.totalVolume))")
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(10)
                
                // Test buttons
                VStack(spacing: 12) {
                    Button(action: runDataSavingTest) {
                        HStack {
                            if isRunningTest {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isRunningTest ? "Running Test..." : "Run Data Saving Test")
                        }
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(isRunningTest ? Color.gray : Color.blue)
                        .cornerRadius(10)
                    }
                    .disabled(isRunningTest)
                    
                    Button(action: clearAllData) {
                        Text("Clear All Test Data")
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                    
                    Button(action: printCoreDataStats) {
                        Text("Print Core Data Stats")
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .cornerRadius(10)
                    }
                }
                
                // Debug output
                ScrollView {
                    Text(debugOutput)
                        .font(.system(.caption, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                        .background(Color(UIColor.systemGray6))
                        .cornerRadius(10)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("Debug")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    private func runDataSavingTest() {
        isRunningTest = true
        debugOutput = ""
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            performDataSavingTest()
            isRunningTest = false
        }
    }
    
    private func performDataSavingTest() {
        addToDebugOutput("🧪 Starting Data Saving Test")
        addToDebugOutput("=" * 40)
        
        // Create test exercise
        let exercise = Exercise(context: viewContext)
        exercise.id = UUID()
        exercise.name = "Test Exercise \(Date().timeIntervalSince1970)"
        exercise.category = "Test"
        
        // Create test workout split
        let split = WorkoutSplit(context: viewContext)
        split.id = UUID()
        split.name = "Test Split \(Date().timeIntervalSince1970)"
        split.addToExercises(exercise)
        
        addToDebugOutput("📝 Created test exercise and split")
        
        // Start workout
        workoutManager.startWorkout(with: split, context: viewContext)
        addToDebugOutput("🏋️ Started workout")
        addToDebugOutput("   Active session: \(workoutManager.activeSession != nil)")
        
        guard let session = workoutManager.activeSession else {
            addToDebugOutput("❌ No active session created")
            return
        }
        
        // Create test sets
        let set1 = ExerciseSet(context: viewContext)
        set1.id = UUID()
        set1.exercise = exercise
        set1.workoutSession = session
        set1.weight = 100
        set1.reps = 10
        set1.setOrder = 1
        set1.date = Date()
        
        let set2 = ExerciseSet(context: viewContext)
        set2.id = UUID()
        set2.exercise = exercise
        set2.workoutSession = session
        set2.weight = 105
        set2.reps = 8
        set2.setOrder = 2
        set2.date = Date()
        
        addToDebugOutput("📊 Created 2 test sets")
        
        // Save sets using manager
        workoutManager.saveExerciseSets([set1, set2], for: exercise)
        addToDebugOutput("💾 Called saveExerciseSets")
        
        // Check immediate results
        addToDebugOutput("\n📈 Immediate Results:")
        addToDebugOutput("   Session set count: \(session.setCount)")
        addToDebugOutput("   Session exercise count: \(session.exerciseCount)")
        addToDebugOutput("   Completed exercises: \(workoutManager.completedExercises.count)")
        addToDebugOutput("   Exercise sets array: \(session.exerciseSetsArray.count)")
        
        // Try to save context manually
        do {
            try viewContext.save()
            addToDebugOutput("✅ Manual context save successful")
        } catch {
            addToDebugOutput("❌ Manual context save failed: \(error)")
        }
        
        // Fetch from Core Data to verify persistence
        let fetchRequest: NSFetchRequest<ExerciseSet> = ExerciseSet.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "exercise == %@", exercise)
        
        do {
            let savedSets = try viewContext.fetch(fetchRequest)
            addToDebugOutput("🔍 Fetched \(savedSets.count) sets from Core Data")
            
            for (index, set) in savedSets.enumerated() {
                addToDebugOutput("   Set \(index + 1): \(set.weight)kg x \(set.reps) reps")
            }
        } catch {
            addToDebugOutput("❌ Failed to fetch sets: \(error)")
        }
        
        // End workout
        workoutManager.endWorkout()
        addToDebugOutput("\n🏁 Ended workout")
        addToDebugOutput("   Session completed: \(session.isCompleted)")
        addToDebugOutput("   Active session cleared: \(workoutManager.activeSession == nil)")
        
        addToDebugOutput("\n✅ Test completed!")
    }
    
    private func clearAllData() {
        addToDebugOutput("🗑️ Clearing all test data...")
        
        // Clear active session
        workoutManager.endWorkout()
        
        // Delete test data
        let exerciseRequest: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        exerciseRequest.predicate = NSPredicate(format: "name CONTAINS 'Test Exercise'")
        
        let splitRequest: NSFetchRequest<WorkoutSplit> = WorkoutSplit.fetchRequest()
        splitRequest.predicate = NSPredicate(format: "name CONTAINS 'Test Split'")
        
        let sessionRequest: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        
        do {
            let exercises = try viewContext.fetch(exerciseRequest)
            let splits = try viewContext.fetch(splitRequest)
            let sessions = try viewContext.fetch(sessionRequest)
            
            for exercise in exercises {
                viewContext.delete(exercise)
            }
            for split in splits {
                viewContext.delete(split)
            }
            for session in sessions {
                viewContext.delete(session)
            }
            
            try viewContext.save()
            addToDebugOutput("✅ Cleared \(exercises.count) exercises, \(splits.count) splits, \(sessions.count) sessions")
        } catch {
            addToDebugOutput("❌ Failed to clear data: \(error)")
        }
    }
    
    private func printCoreDataStats() {
        addToDebugOutput("📊 Core Data Statistics")
        addToDebugOutput("-" * 30)
        
        let entities = ["Exercise", "WorkoutSplit", "WorkoutSession", "ExerciseSet"]
        
        for entityName in entities {
            let request = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            
            do {
                let count = try viewContext.count(for: request)
                addToDebugOutput("\(entityName): \(count)")
            } catch {
                addToDebugOutput("\(entityName): Error - \(error)")
            }
        }
        
        // Check for incomplete sessions
        let incompleteRequest: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        incompleteRequest.predicate = NSPredicate(format: "isCompleted == NO")
        
        do {
            let incompleteSessions = try viewContext.fetch(incompleteRequest)
            addToDebugOutput("Incomplete sessions: \(incompleteSessions.count)")
        } catch {
            addToDebugOutput("Incomplete sessions: Error - \(error)")
        }
    }
    
    private func addToDebugOutput(_ text: String) {
        DispatchQueue.main.async {
            debugOutput += text + "\n"
        }
    }
}

extension String {
    static func *(lhs: String, rhs: Int) -> String {
        return String(repeating: lhs, count: rhs)
    }
}

#Preview {
    DebugView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
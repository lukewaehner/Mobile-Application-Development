import SwiftUI

// Renaming this view to avoid duplicate definition conflict with the one in HomeView.swift
struct WorkoutStartView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    
    let workoutSplit: WorkoutSplit
    let isResuming: Bool
    
    @State private var showingExerciseView = false
    @State private var selectedExercise: Exercise?
    @State private var showingAlert = false
    @State private var alertTitle: String?
    @State private var alertMessage: String?
    
    init(workoutSplit: WorkoutSplit, isResuming: Bool = false) {
        self.workoutSplit = workoutSplit
        self.isResuming = isResuming
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(alignment: .leading, spacing: 8) {
                Text(workoutSplit.wrappedName)
                    .font(.headline)
                
                if let startTime = workoutManager.startTime {
                    Text("Started at \(startTime, formatter: timeFormatter)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Elapsed: \(workoutManager.formatElapsedTime())")
                        .font(.headline)
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    if workoutManager.hasActiveWorkout {
                        Text("\(workoutManager.completedExercises.count)/\(workoutSplit.exercisesArray.count) Exercises")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                let currentProgressValue = Double(workoutManager.completedExercises.count)
                let totalProgressValue = Double(workoutSplit.exercisesArray.count)
                // Ensure total is at least 1.0 to avoid division by zero or an invalid total for ProgressView.
                // If totalProgressValue is 0, progress is effectively 0 out of 1.
                let effectiveTotal = max(1.0, totalProgressValue)
                
                SwiftUI.ProgressView(value: currentProgressValue, total: effectiveTotal)
                    .padding(.vertical, 4)
            }
            .padding()
            .background(Color(UIColor.secondarySystemBackground))
            
            // Exercise List
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(workoutSplit.exercisesArray, id: \.wrappedId) { exercise in
                        ExerciseCard(
                            exercise: exercise,
                            isCompleted: workoutManager.completedExercises.contains(exercise.wrappedId),
                            onTap: {
                                selectedExercise = exercise
                                showingExerciseView = true
                            }
                        )
                    }
                }
                .padding()
            }
            
            // Complete Workout Button
            if workoutManager.completedExercises.count == workoutSplit.exercisesArray.count && !workoutSplit.exercisesArray.isEmpty {
                Button(action: {
                    showingAlert = true
                }) {
                    Text("Complete Workout")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(10)
                }
                .padding()
            }
        }
        .navigationTitle("Workout")
        .fullScreenCover(isPresented: $showingExerciseView) {
            if let exercise = selectedExercise, let session = workoutManager.activeSession {
                LogExerciseView(
                    exercise: exercise,
                    session: session,
                    isCompleted: workoutManager.completedExercises.contains(exercise.wrappedId),
                    onComplete: {
                        workoutManager.markExerciseCompleted(exercise.wrappedId)
                    }
                )
            }
        }
        .alert(isPresented: $showingAlert) {
            if alertTitle != nil {
                // Error alert
                return Alert(
                    title: Text(alertTitle ?? "Error"),
                    message: Text(alertMessage ?? "An unknown error occurred"),
                    dismissButton: .default(Text("OK"))
                )
            } else {
                // Complete workout alert
                return Alert(
                    title: Text("Complete Workout?"),
                    message: Text("Are you sure you want to complete this workout?"),
                    primaryButton: .default(Text("Complete")) {
                        workoutManager.endWorkout()
                        presentationMode.wrappedValue.dismiss()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
        .onAppear {
            // Only start a new workout if we're not resuming and there's no active session
            if !isResuming && workoutManager.activeSession == nil {
                workoutManager.startWorkout(with: workoutSplit, context: viewContext)
            }
        }
    }
    
    // Format the start time with date formatter
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.dateStyle = .none
        return formatter
    }()
}

struct ExerciseCard: View {
    let exercise: Exercise
    let isCompleted: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                Circle()
                    .fill(isCompleted ? Color.green : Color.blue.opacity(0.2))
                    .frame(width: 10, height: 10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.wrappedName)
                        .font(.headline)
                    
                    Text(exercise.wrappedCategory)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if let lastWorkout = exercise.lastWorkoutData, !lastWorkout.isEmpty {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("Last: \(String(format: "%.1f", lastWorkout.first?.weight ?? 0)) × \(lastWorkout.first?.reps ?? 0)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(UIColor.tertiarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isCompleted ? Color.green : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create a sample workout split
    let split = WorkoutSplit(context: context)
    split.id = UUID()
    split.name = "Push Day"
    
    // Create sample exercises
    let exercise1 = Exercise(context: context)
    exercise1.id = UUID()
    exercise1.name = "Bench Press"
    exercise1.category = "Chest"
    exercise1.notes = "Barbell"
    
    let exercise2 = Exercise(context: context)
    exercise2.id = UUID()
    exercise2.name = "Overhead Press"
    exercise2.category = "Shoulders"
    exercise2.notes = "Dumbbell"
    
    // Add exercises to split
    split.addToExercises(exercise1)
    split.addToExercises(exercise2)
    
    return WorkoutStartView(workoutSplit: split).environment(\.managedObjectContext, context)
} 

import SwiftUI
import CoreData

struct EditCompletedWorkoutView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @ObservedObject var workoutSession: WorkoutSession
    @State private var exercises: [Exercise] = []
    @State private var exerciseSets: [Exercise: [ExerciseSet]] = [:]
    @State private var showingDeleteAlert = false
    @State private var exerciseToDelete: Exercise?
    @State private var showingAddExercise = false
    @State private var hasUnsavedChanges = false
    @State private var showingDiscardAlert = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Workout header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(workoutSession.workoutSplit?.wrappedName ?? "Unknown Workout")
                                .font(.title2)
                                .fontWeight(.bold)
                            
                            Text(workoutSession.wrappedDate, style: .date)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Duration")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(formatDuration(workoutSession.duration))
                                .font(.headline)
                        }
                    }
                    
                    // Workout stats
                    HStack(spacing: 20) {
                        StatCard(title: "Exercises", value: "\(exercises.count)")
                        StatCard(title: "Sets", value: "\(totalSets)")
                        StatCard(title: "Volume", value: String(format: "%.0f kg", workoutSession.totalVolume))
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                
                // Exercises list
                List {
                    ForEach(exercises, id: \.wrappedId) { exercise in
                        ExerciseEditSection(
                            exercise: exercise,
                            sets: Binding(
                                get: { exerciseSets[exercise] ?? [] },
                                set: { newSets in
                                    exerciseSets[exercise] = newSets
                                    hasUnsavedChanges = true
                                }
                            ),
                            onDeleteExercise: {
                                exerciseToDelete = exercise
                                showingDeleteAlert = true
                            },
                            onAddSet: {
                                addSetToExercise(exercise)
                            }
                        )
                    }
                    
                    // Add exercise button
                    Button(action: {
                        showingAddExercise = true
                    }) {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.blue)
                            Text("Add Exercise")
                                .foregroundColor(.blue)
                        }
                        .padding(.vertical, 8)
                    }
                }
                .listStyle(PlainListStyle())
            }
            .navigationTitle("Edit Workout")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        if hasUnsavedChanges {
                            showingDiscardAlert = true
                        } else {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                    .disabled(!hasUnsavedChanges)
                }
            }
            .onAppear {
                loadWorkoutData()
            }
            .alert("Delete Exercise", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    if let exercise = exerciseToDelete {
                        deleteExercise(exercise)
                    }
                }
            } message: {
                Text("Are you sure you want to delete this exercise and all its sets?")
            }
            .alert("Discard Changes", isPresented: $showingDiscardAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Discard", role: .destructive) {
                    presentationMode.wrappedValue.dismiss()
                }
            } message: {
                Text("You have unsaved changes. Are you sure you want to discard them?")
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseToWorkoutView(
                    workoutSession: workoutSession,
                    onExerciseAdded: { exercise in
                        exercises.append(exercise)
                        exerciseSets[exercise] = []
                        hasUnsavedChanges = true
                    }
                )
            }
        }
    }
    
    private var totalSets: Int {
        exerciseSets.values.reduce(0) { $0 + $1.count }
    }
    
    private func loadWorkoutData() {
        // Get all exercises that have sets in this workout
        let allSets = workoutSession.exerciseSetsArray
        let uniqueExercises = Set(allSets.compactMap { $0.exercise })
        exercises = Array(uniqueExercises).sorted { $0.wrappedName < $1.wrappedName }
        
        print("📊 Loading workout data:")
        print("   Total sets in workout: \(allSets.count)")
        print("   Unique exercises: \(exercises.count)")
        
        // Group sets by exercise
        for exercise in exercises {
            let sets = allSets.filter { $0.exercise == exercise }
                .sorted { $0.setOrder < $1.setOrder }
            exerciseSets[exercise] = sets
            print("   \(exercise.wrappedName): \(sets.count) sets")
        }
    }
    
    private func addSetToExercise(_ exercise: Exercise) {
        let newSet = ExerciseSet(context: viewContext)
        newSet.id = UUID()
        newSet.exercise = exercise
        newSet.workoutSession = workoutSession
        newSet.date = workoutSession.wrappedDate
        
        // Set default values based on existing sets
        let existingSets = exerciseSets[exercise] ?? []
        if let lastSet = existingSets.last {
            newSet.weight = lastSet.weight
            newSet.reps = lastSet.reps
        } else {
            newSet.weight = 45.0
            newSet.reps = 10
        }
        
        newSet.setOrder = Int16(existingSets.count + 1)
        
        var updatedSets = existingSets
        updatedSets.append(newSet)
        exerciseSets[exercise] = updatedSets
        hasUnsavedChanges = true
        
        print("🔧 Added new set to \(exercise.wrappedName): \(newSet.weight)kg x \(newSet.reps) reps")
    }
    
    private func deleteExercise(_ exercise: Exercise) {
        // Remove from local arrays
        exercises.removeAll { $0 == exercise }
        
        // Delete all sets for this exercise
        if let sets = exerciseSets[exercise] {
            for set in sets {
                viewContext.delete(set)
            }
        }
        exerciseSets.removeValue(forKey: exercise)
        hasUnsavedChanges = true
    }
    
    private func saveChanges() {
        // Process each exercise and its sets
        for (exercise, sets) in exerciseSets {
            // Get existing sets for this exercise in this workout
            let existingSets = workoutSession.exerciseSetsArray.filter { $0.exercise == exercise }
            let existingSetIds = Set(existingSets.compactMap { $0.id })
            
            // Separate new sets from existing sets
            let newSets = sets.filter { set in
                guard let setId = set.id else { return true }
                return !existingSetIds.contains(setId)
            }
            
            // Update set orders for all sets
            for (index, set) in sets.enumerated() {
                set.setOrder = Int16(index + 1)
                set.exercise = exercise
                set.workoutSession = workoutSession
                set.date = workoutSession.wrappedDate
                
                // Add new sets to the workout session
                if newSets.contains(where: { $0.id == set.id }) {
                    workoutSession.addToExerciseSets(set)
                }
            }
            
            // Remove sets that were deleted (exist in Core Data but not in our local array)
            let currentSetIds = Set(sets.compactMap { $0.id })
            let setsToDelete = existingSets.filter { existingSet in
                guard let setId = existingSet.id else { return false }
                return !currentSetIds.contains(setId)
            }
            
            for setToDelete in setsToDelete {
                workoutSession.removeFromExerciseSets(setToDelete)
                viewContext.delete(setToDelete)
            }
        }
        
        // Recalculate total volume
        let allSets = exerciseSets.values.flatMap { $0 }
        let totalVolume = allSets.reduce(0.0) { $0 + ($1.weight * Double($1.reps)) }
        workoutSession.totalVolume = totalVolume
        
        // Save context
        do {
            try viewContext.save()
            
            // Force refresh the object to ensure computed properties update
            viewContext.refresh(workoutSession, mergeChanges: true)
            
            // Post notification to refresh UI
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .workoutDataChanged, object: nil)
            }
            
            hasUnsavedChanges = false
            presentationMode.wrappedValue.dismiss()
            print("✅ Successfully saved workout changes")
        } catch {
            print("❌ Error saving workout changes: \(error)")
        }
    }
    
    private func formatDuration(_ duration: Double) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return String(format: "%dh %dm", hours, minutes)
        } else {
            return String(format: "%dm", minutes)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Color(UIColor.tertiarySystemBackground))
        .cornerRadius(8)
    }
}

struct ExerciseEditSection: View {
    let exercise: Exercise
    @Binding var sets: [ExerciseSet]
    let onDeleteExercise: () -> Void
    let onAddSet: () -> Void
    
    @State private var isExpanded = true
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Exercise header
            HStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isExpanded.toggle()
                    }
                }) {
                    HStack {
                        Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                            .foregroundColor(.secondary)
                            .font(.caption)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(exercise.wrappedName)
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text(exercise.wrappedCategory)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        Text("\(sets.count) sets")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                Menu {
                    Button(action: onAddSet) {
                        Label("Add Set", systemImage: "plus")
                    }
                    
                    Button(role: .destructive, action: onDeleteExercise) {
                        Label("Delete Exercise", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondary)
                }
            }
            
            // Sets list (expandable)
            if isExpanded {
                VStack(spacing: 8) {
                    ForEach(sets.indices, id: \.self) { index in
                        SetEditRow(
                            setNumber: index + 1,
                            set: $sets[index],
                            onDelete: {
                                sets.remove(at: index)
                                // Update set orders
                                for (newIndex, set) in sets.enumerated() {
                                    set.setOrder = Int16(newIndex + 1)
                                }
                            }
                        )
                    }
                    
                    if sets.isEmpty {
                        Text("No sets recorded")
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .padding(.vertical, 8)
                    }
                }
                .padding(.leading, 20)
            }
        }
        .padding(.vertical, 8)
    }
}

struct SetEditRow: View {
    let setNumber: Int
    @Binding var set: ExerciseSet
    let onDelete: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            // Set header
            HStack {
                Text("Set \(setNumber)")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                // Delete button
                Button(action: onDelete) {
                    Image(systemName: "minus.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Weight and Reps controls
            HStack(spacing: 20) {
                // Weight stepper
                VStack(alignment: .leading, spacing: 8) {
                    Text("Weight")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Button(action: {
                            if set.weight > 2.5 {
                                set.weight -= 2.5
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor(.red)
                                .font(.title2)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                        
                        Text(String(format: "%.1f kg", set.weight))
                            .font(.headline)
                            .fontWeight(.semibold)
                            .frame(minWidth: 70)
                            .multilineTextAlignment(.center)
                        
                        Button(action: {
                            set.weight += 2.5
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.green)
                                .font(.title2)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                }
                
                // Reps stepper
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reps")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    HStack {
                        Button(action: {
                            if set.reps > 1 {
                                set.reps -= 1
                            }
                        }) {
                            Image(systemName: "minus.circle.fill")
                                .foregroundColor(.red)
                                .font(.title2)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                        
                        Text("\(set.reps)")
                            .font(.headline)
                            .fontWeight(.semibold)
                            .frame(minWidth: 50)
                            .multilineTextAlignment(.center)
                        
                        Button(action: {
                            set.reps += 1
                        }) {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(.green)
                                .font(.title2)
                        }
                        .buttonStyle(BorderlessButtonStyle())
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .background(Color(UIColor.quaternarySystemFill))
        .cornerRadius(8)
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create sample data
    let exercise = Exercise(context: context)
    exercise.id = UUID()
    exercise.name = "Bench Press"
    exercise.category = "Chest"
    
    let split = WorkoutSplit(context: context)
    split.id = UUID()
    split.name = "Push Day"
    
    let session = WorkoutSession(context: context)
    session.id = UUID()
    session.date = Date()
    session.duration = 3600
    session.isCompleted = true
    session.totalVolume = 2000
    session.workoutSplit = split
    
    let set1 = ExerciseSet(context: context)
    set1.id = UUID()
    set1.exercise = exercise
    set1.workoutSession = session
    set1.weight = 100
    set1.reps = 10
    set1.setOrder = 1
    set1.date = Date()
    
    let set2 = ExerciseSet(context: context)
    set2.id = UUID()
    set2.exercise = exercise
    set2.workoutSession = session
    set2.weight = 105
    set2.reps = 8
    set2.setOrder = 2
    set2.date = Date()
    
    session.addToExerciseSets(set1)
    session.addToExerciseSets(set2)
    
    return EditCompletedWorkoutView(workoutSession: session)
        .environment(\.managedObjectContext, context)
} 
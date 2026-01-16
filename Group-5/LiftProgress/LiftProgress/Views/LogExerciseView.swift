import SwiftUI

// Lightweight struct for UI performance
struct SetData {
    var id = UUID()
    var weight: Double
    var reps: Int16
    var setOrder: Int16
}

struct LogExerciseView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject private var workoutManager = WorkoutSessionManager.shared
    
    let exercise: Exercise
    let session: WorkoutSession
    let isCompleted: Bool
    let onComplete: () -> Void
    
    @State private var setData: [SetData] = []
    @State private var restTimerActive = false
    @State private var restTimeRemaining: Int = 0
    @State private var restTimer: Timer?
    @State private var showingNotes = false
    @State private var notes: String = ""
    @State private var showingAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    @AppStorage("restTimerDuration") private var defaultRestTimerDuration: Int = 90
    
    var body: some View {
        NavigationView {
            ZStack {
                VStack(spacing: 0) {
                    // Exercise header
                    VStack(alignment: .leading, spacing: 8) {
                        Text(exercise.wrappedName)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        HStack {
                            Text(exercise.wrappedCategory)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            Button(action: {
                                showingNotes = true
                            }) {
                                Image(systemName: "note.text")
                                    .foregroundColor(.blue)
                            }
                        }
                        
                        if !exercise.wrappedNotes.isEmpty {
                            Text(exercise.wrappedNotes)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .padding(.top, 4)
                        }
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
                    
                    // Previous workout data
                    if let previousSets = exercise.lastWorkoutData, !previousSets.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Previous Workout")
                                .font(.headline)
                                .padding(.horizontal)
                                .padding(.top)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 12) {
                                    ForEach(previousSets, id: \.wrappedId) { set in
                                        VStack(spacing: 4) {
                                            Text("Set \(set.setOrder)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                            
                                            Text("\(String(format: "%.1f", set.weight))")
                                                .font(.headline)
                                            
                                            Text("× \(set.reps)")
                                                .font(.subheadline)
                                        }
                                        .padding(.vertical, 8)
                                        .padding(.horizontal, 12)
                                        .background(Color(UIColor.tertiarySystemBackground))
                                        .cornerRadius(8)
                                    }
                                }
                                .padding(.horizontal)
                            }
                            .padding(.bottom)
                        }
                    }
                    
                    // Current sets list
                    List {
                        ForEach(setData.indices, id: \.self) { index in
                            VStack(spacing: 12) {
                                // Set header
                                HStack {
                                    Text("Set \(index + 1)")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                    
                                    Spacer()
                                    
                                    // Rest Timer button
                                    Button(action: {
                                        startRestTimer()
                                    }) {
                                        Image(systemName: "timer")
                                            .foregroundColor(.blue)
                                            .font(.title3)
                                    }
                                    .buttonStyle(BorderlessButtonStyle())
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
                                                if setData[index].weight > 2.5 {
                                                    setData[index].weight -= 2.5
                                                }
                                            }) {
                                                Image(systemName: "minus.circle.fill")
                                                    .foregroundColor(.red)
                                                    .font(.title2)
                                            }
                                            .buttonStyle(BorderlessButtonStyle())
                                            
                                            Text(String(format: "%.1f kg", setData[index].weight))
                                                .font(.headline)
                                                .fontWeight(.semibold)
                                                .frame(minWidth: 70)
                                                .multilineTextAlignment(.center)
                                            
                                            Button(action: {
                                                setData[index].weight += 2.5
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
                                                if setData[index].reps > 1 {
                                                    setData[index].reps -= 1
                                                }
                                            }) {
                                                Image(systemName: "minus.circle.fill")
                                                    .foregroundColor(.red)
                                                    .font(.title2)
                                            }
                                            .buttonStyle(BorderlessButtonStyle())
                                            
                                            Text("\(setData[index].reps)")
                                                .font(.headline)
                                                .fontWeight(.semibold)
                                                .frame(minWidth: 50)
                                                .multilineTextAlignment(.center)
                                            
                                            Button(action: {
                                                setData[index].reps += 1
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
                            .padding(.vertical, 8)
                            .swipeActions {
                                Button("Delete", role: .destructive) {
                                    setData.remove(at: index)
                                }
                            }
                        }
                    }
                    
                    // Action buttons
                    HStack {
                        Button(action: {
                            saveSets()
                            onComplete()
                            presentationMode.wrappedValue.dismiss()
                        }) {
                            Text("Save & Complete")
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.green)
                                .cornerRadius(10)
                        }
                        .disabled(setData.isEmpty)
                        
                        Button(action: {
                            addSet()
                        }) {
                            Text("Add Set")
                                .foregroundColor(.white)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
                }
                
                // Rest timer overlay
                if restTimerActive {
                    ZStack {
                        Color.black.opacity(0.7)
                            .edgesIgnoringSafeArea(.all)
                        
                        VStack(spacing: 20) {
                            Text("Rest Timer")
                                .font(.title2)
                                .foregroundColor(.white)
                            
                            Text("\(restTimeRemaining)")
                                .font(.system(size: 70, design: .monospaced))
                                .foregroundColor(.white)
                            
                            Button(action: {
                                cancelRestTimer()
                            }) {
                                Text("Cancel")
                                    .foregroundColor(.white)
                                    .padding(.vertical, 12)
                                    .padding(.horizontal, 30)
                                    .background(Color.red)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(40)
                        .background(Color(UIColor.darkGray).opacity(0.8))
                        .cornerRadius(20)
                    }
                    .transition(.opacity)
                }
                
                // Notes overlay
                if showingNotes {
                    ZStack {
                        Color.black.opacity(0.7)
                            .edgesIgnoringSafeArea(.all)
                            .onTapGesture {
                                showingNotes = false
                            }
                        
                        VStack(spacing: 16) {
                            Text("Notes")
                                .font(.headline)
                            
                            TextEditor(text: $notes)
                                .frame(height: 200)
                                .padding(4)
                                .background(Color(UIColor.systemBackground))
                                .cornerRadius(8)
                            
                            Button(action: {
                                showingNotes = false
                            }) {
                                Text("Done")
                                    .foregroundColor(.white)
                                    .padding(.vertical, 10)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.blue)
                                    .cornerRadius(8)
                            }
                        }
                        .padding()
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(16)
                        .padding(.horizontal, 40)
                    }
                    .transition(.opacity)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        if setData.isEmpty {
                            presentationMode.wrappedValue.dismiss()
                        } else {
                            alertTitle = "Save Sets?"
                            alertMessage = "Do you want to save your sets before leaving?"
                            showingAlert = true
                        }
                    }) {
                        Text("Back")
                    }
                }
            }
            .alert(isPresented: $showingAlert) {
                Alert(
                    title: Text(alertTitle),
                    message: Text(alertMessage),
                    primaryButton: .default(Text("Save")) {
                        saveSets()
                        onComplete()
                        presentationMode.wrappedValue.dismiss()
                    },
                    secondaryButton: .destructive(Text("Discard")) {
                        presentationMode.wrappedValue.dismiss()
                    }
                )
            }
            .onAppear {
                // Load any existing sets for this exercise in this session
                loadExistingSets()
                
                // Load existing notes
                notes = exercise.wrappedNotes
            }
            .onDisappear {
                cancelRestTimer()
            }
        }
    }
    
    private func loadExistingSets() {
        // Get all sets from this workout session that belong to this exercise
        let existingSets = session.exerciseSetsArray.filter { $0.exercise == exercise }
        
        print("🔍 Loading existing sets for \(exercise.wrappedName)")
        print("   Session has \(session.exerciseSetsArray.count) total sets")
        print("   Found \(existingSets.count) sets for this exercise")
        
        if !existingSets.isEmpty {
            // Sort by set order and convert to SetData
            setData = existingSets.sorted { $0.setOrder < $1.setOrder }.map { set in
                SetData(
                    id: set.id ?? UUID(),
                    weight: set.weight,
                    reps: set.reps,
                    setOrder: set.setOrder
                )
            }
            print("   Loaded \(setData.count) existing sets")
        } else {
            // Initialize with one empty set
            print("   No existing sets found, adding initial set")
            addSet()
        }
    }
    
    private func addSet() {
        // Determine starting weight based on previous sets or exercise history
        let startingWeight: Double
        
        if let lastSet = setData.last {
            // Use the weight from the previous set
            startingWeight = lastSet.weight
        } else if let previousSet = exercise.lastWorkoutData?.first {
            // Use the weight from the previous workout
            startingWeight = previousSet.weight
        } else {
            // Default starting weight
            startingWeight = 45.0
        }
        
        print("➕ Adding new set with weight: \(startingWeight)")
        
        // Create new SetData (lightweight, no Core Data)
        let newSetData = SetData(
            id: UUID(),
            weight: startingWeight,
            reps: 10,
            setOrder: Int16(setData.count + 1)
        )
        
        // Add to local array
        setData.append(newSetData)
        print("   Total sets now: \(setData.count)")
    }
    
    private func startRestTimer() {
        restTimerActive = true
        restTimeRemaining = defaultRestTimerDuration
        
        // Cancel any existing timer
        cancelRestTimer()
        
        // Create a new timer
        restTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            if restTimeRemaining > 0 {
                restTimeRemaining -= 1
            } else {
                cancelRestTimer()
            }
        }
    }
    
    private func cancelRestTimer() {
        restTimer?.invalidate()
        restTimer = nil
        restTimerActive = false
    }
    
    private func saveSets() {
        print("💾 Saving \(setData.count) sets for \(exercise.wrappedName)")
        
        // Log each set being saved
        for (index, set) in setData.enumerated() {
            print("   Set \(index + 1): \(set.weight)kg x \(set.reps) reps")
        }
        
        // Update exercise personal record if needed
        updatePersonalRecord()
        
        // Use the same context as the session to avoid context mismatch
        guard let sessionContext = session.managedObjectContext else {
            print("❌ No managed object context found for session")
            return
        }
        
        // Convert SetData to ExerciseSet objects using session's context
        let exerciseSets = setData.map { data in
            let set = ExerciseSet(context: sessionContext)
            set.id = UUID() // Generate fresh UUID for each set
            set.weight = data.weight
            set.reps = data.reps
            set.setOrder = data.setOrder
            set.exercise = exercise
            set.workoutSession = session
            set.date = Date()
            return set
        }
        
        print("🔧 Created \(exerciseSets.count) ExerciseSet objects in session context")
        
        // Use WorkoutSessionManager to save sets
        workoutManager.saveExerciseSets(exerciseSets, for: exercise)
        
        print("✅ Save operation completed")
    }
    
    private func updatePersonalRecord() {
        // Find max weight used in this workout
        guard let maxWeightSet = setData.max(by: { $0.weight < $1.weight }) else { return }
        
        // Update personal record if needed
        if maxWeightSet.weight > exercise.personalRecordWeight {
            // Can't directly set this as it's not a stored property, would need to update in ModelExtensions
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create a sample exercise
    let exercise = Exercise(context: context)
    exercise.id = UUID()
    exercise.name = "Bench Press"
    exercise.category = "Chest"
    exercise.notes = "Barbell exercise focusing on chest, shoulders, and triceps"
    
    // Create a sample workout session
    let session = WorkoutSession(context: context)
    session.id = UUID()
    session.date = Date()
    session.isCompleted = false
    
    return LogExerciseView(
        exercise: exercise,
        session: session,
        isCompleted: false,
        onComplete: {}
    ).environment(\.managedObjectContext, context)
} 
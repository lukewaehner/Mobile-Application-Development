import SwiftUI

struct ManageWorkoutSplitsView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSplit.order, ascending: true)],
        animation: .default)
    private var workoutSplits: FetchedResults<WorkoutSplit>
    
    @State private var showingAddSplit = false
    @State private var editMode: EditMode = .inactive
    
    var body: some View {
        List {
            if workoutSplits.isEmpty {
                Text("No workout splits")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ForEach(workoutSplits) { split in
                    NavigationLink(destination: WorkoutSplitDetailView(workoutSplit: split)) {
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
                    }
                }
                .onDelete(perform: deleteWorkoutSplits)
                .onMove(perform: moveWorkoutSplits)
            }
        }
        .navigationTitle("Workout Splits")
        .navigationBarItems(
            leading: EditButton(),
            trailing: Button(action: {
                showingAddSplit = true
            }) {
                Label("Add Split", systemImage: "plus")
            }
        )
        .environment(\.editMode, $editMode)
        .sheet(isPresented: $showingAddSplit) {
            CreateWorkoutSplitView(isPresented: $showingAddSplit)
        }
    }
    
    private func deleteWorkoutSplits(offsets: IndexSet) {
        withAnimation {
            offsets.map { workoutSplits[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                print("Error deleting workout split: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    private func moveWorkoutSplits(from source: IndexSet, to destination: Int) {
        // Update the order of workout splits
        var splits = workoutSplits.map { $0 }
        splits.move(fromOffsets: source, toOffset: destination)
        
        // Update order values in Core Data
        for (index, split) in splits.enumerated() {
            split.order = Int16(index)
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error reordering workout splits: \(nsError), \(nsError.userInfo)")
        }
    }
}

struct WorkoutSplitDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    let workoutSplit: WorkoutSplit
    
    @State private var name: String
    @State private var notes: String
    @State private var showingExerciseSelector = false
    @State private var selectedExercises: Set<Exercise> = []
    
    init(workoutSplit: WorkoutSplit) {
        self.workoutSplit = workoutSplit
        _name = State(initialValue: workoutSplit.wrappedName)
        _notes = State(initialValue: workoutSplit.wrappedNotes)
        
        // Initialize selected exercises
        var exercises = Set<Exercise>()
        for exercise in workoutSplit.exercisesArray {
            exercises.insert(exercise)
        }
        _selectedExercises = State(initialValue: exercises)
    }
    
    var body: some View {
        Form {
            Section(header: Text("Split Details")) {
                TextField("Name", text: $name)
                    .onChange(of: name) {
                        updateSplit()
                    }
                
                TextEditor(text: $notes)
                    .frame(height: 100)
                    .onChange(of: notes) {
                        updateSplit()
                    }
            }
            
            Section(header: Text("Exercises")) {
                ForEach(Array(selectedExercises), id: \.wrappedId) { exercise in
                    HStack {
                        Text(exercise.wrappedName)
                        Spacer()
                        Button(action: {
                            removeExercise(exercise)
                        }) {
                            Image(systemName: "minus.circle")
                                .foregroundColor(.red)
                        }
                    }
                }
                
                Button(action: {
                    showingExerciseSelector = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add Exercises")
                    }
                }
            }
            
            Section {
                Button(action: {
                    deleteSplit()
                }) {
                    HStack {
                        Spacer()
                        Text("Delete Workout Split")
                            .foregroundColor(.red)
                        Spacer()
                    }
                }
            }
        }
        .navigationTitle(workoutSplit.wrappedName)
        .sheet(isPresented: $showingExerciseSelector) {
            ExerciseSelectorView(
                selectedExercises: $selectedExercises,
                isPresented: $showingExerciseSelector
            )
            .onDisappear {
                updateExercises()
            }
        }
    }
    
    private func updateSplit() {
        workoutSplit.name = name
        workoutSplit.notes = notes
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error updating workout split: \(nsError), \(nsError.userInfo)")
        }
    }
    
    private func updateExercises() {
        // Remove all exercises
        for exercise in workoutSplit.exercisesArray {
            workoutSplit.removeFromExercises(exercise)
        }
        
        // Add selected exercises
        for exercise in selectedExercises {
            workoutSplit.addToExercises(exercise)
        }
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error updating workout split exercises: \(nsError), \(nsError.userInfo)")
        }
    }
    
    private func removeExercise(_ exercise: Exercise) {
        selectedExercises.remove(exercise)
        workoutSplit.removeFromExercises(exercise)
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error removing exercise from split: \(nsError), \(nsError.userInfo)")
        }
    }
    
    private func deleteSplit() {
        viewContext.delete(workoutSplit)
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            let nsError = error as NSError
            print("Error deleting workout split: \(nsError), \(nsError.userInfo)")
        }
    }
}

#Preview {
    NavigationView {
        ManageWorkoutSplitsView()
    }
    .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
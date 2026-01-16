import SwiftUI
import CoreData

struct AddExerciseToWorkoutView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    let workoutSession: WorkoutSession
    let onExerciseAdded: (Exercise) -> Void
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Exercise.name, ascending: true)],
        animation: .default
    ) private var allExercises: FetchedResults<Exercise>
    
    @State private var searchText = ""
    @State private var selectedCategory = "All"
    
    private var categories: [String] {
        let allCategories = Set(allExercises.map { $0.wrappedCategory })
        return ["All"] + Array(allCategories).sorted()
    }
    
    private var filteredExercises: [Exercise] {
        var exercises = Array(allExercises)
        
        // Filter by category
        if selectedCategory != "All" {
            exercises = exercises.filter { $0.wrappedCategory == selectedCategory }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            exercises = exercises.filter { 
                $0.wrappedName.localizedCaseInsensitiveContains(searchText) ||
                $0.wrappedCategory.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Exclude exercises already in this workout
        let existingExercises = Set(workoutSession.exerciseSetsArray.compactMap { $0.exercise })
        exercises = exercises.filter { !existingExercises.contains($0) }
        
        return exercises
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                    .padding(.top)
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(categories, id: \.self) { category in
                            CategoryChip(
                                title: category,
                                isSelected: selectedCategory == category
                            ) {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                // Exercises list
                List(filteredExercises, id: \.wrappedId) { exercise in
                    ExerciseSelectionRow(exercise: exercise) {
                        addExerciseToWorkout(exercise)
                    }
                }
                .listStyle(PlainListStyle())
                
                if filteredExercises.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(.secondary)
                        
                        Text("No exercises found")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        if !searchText.isEmpty {
                            Text("Try adjusting your search or category filter")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding()
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
    
    private func addExerciseToWorkout(_ exercise: Exercise) {
        onExerciseAdded(exercise)
        presentationMode.wrappedValue.dismiss()
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search exercises...", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(10)
    }
}

struct CategoryChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue : Color(UIColor.systemGray5))
                .cornerRadius(20)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct ExerciseSelectionRow: View {
    let exercise: Exercise
    let onSelect: () -> Void
    
    var body: some View {
        Button(action: onSelect) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.wrappedName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(exercise.wrappedCategory)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if !exercise.wrappedNotes.isEmpty {
                        Text(exercise.wrappedNotes)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
                
                Spacer()
                
                Image(systemName: "plus.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    
    // Create sample exercises
    let exercise1 = Exercise(context: context)
    exercise1.id = UUID()
    exercise1.name = "Squat"
    exercise1.category = "Legs"
    
    let exercise2 = Exercise(context: context)
    exercise2.id = UUID()
    exercise2.name = "Deadlift"
    exercise2.category = "Back"
    
    // Create sample workout session
    let session = WorkoutSession(context: context)
    session.id = UUID()
    session.date = Date()
    session.isCompleted = true
    
    return AddExerciseToWorkoutView(
        workoutSession: session,
        onExerciseAdded: { _ in }
    )
    .environment(\.managedObjectContext, context)
} 
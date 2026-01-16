import SwiftUI

struct CreateWorkoutSplitView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var isPresented: Bool
    
    @State private var name = ""
    @State private var notes = ""
    @State private var showingExerciseSelector = false
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Exercise.name, ascending: true)],
        animation: .default)
    private var exercises: FetchedResults<Exercise>
    
    @State private var selectedExercises: Set<Exercise> = []
    
    // Validation
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Workout Split Details")) {
                    TextField("Name", text: $name)
                        .autocapitalization(.words)
                    
                    TextEditor(text: $notes)
                        .frame(height: 80)
                }
                
                Section(header: Text("Exercises")) {
                    if selectedExercises.isEmpty {
                        Button(action: {
                            showingExerciseSelector = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle")
                                Text("Add Exercises")
                            }
                        }
                    } else {
                        ForEach(Array(selectedExercises), id: \.wrappedId) { exercise in
                            HStack {
                                Text(exercise.wrappedName)
                                Spacer()
                                Button(action: {
                                    selectedExercises.remove(exercise)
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
                                Text("Add More Exercises")
                            }
                        }
                    }
                }
            }
            .navigationTitle("Create Workout Split")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    saveWorkoutSplit()
                }
                .disabled(!isFormValid)
            )
            .sheet(isPresented: $showingExerciseSelector) {
                ExerciseSelectorView(
                    selectedExercises: $selectedExercises,
                    isPresented: $showingExerciseSelector
                )
            }
        }
    }
    
    private func saveWorkoutSplit() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !trimmedName.isEmpty {
            _ = DataManager.shared.createWorkoutSplit(
                name: trimmedName,
                notes: trimmedNotes,
                exercises: Array(selectedExercises),
                context: viewContext
            )
            
            isPresented = false
        }
    }
}

struct ExerciseSelectorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var selectedExercises: Set<Exercise>
    @Binding var isPresented: Bool
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Exercise.name, ascending: true)],
        animation: .default)
    private var exercises: FetchedResults<Exercise>
    
    @State private var searchText = ""
    @State private var selectedCategory: String?
    
    // Get unique categories from exercises
    private var categories: [String] {
        let categoriesSet = Set(exercises.compactMap { $0.category })
        return Array(categoriesSet).sorted()
    }
    
    // Filter exercises based on search text and selected category
    private var filteredExercises: [Exercise] {
        var filtered = Array(exercises)
        
        if let selectedCategory = selectedCategory {
            filtered = filtered.filter { $0.wrappedCategory == selectedCategory }
        }
        
        if searchText.isEmpty {
            return filtered
        } else {
            return filtered.filter { 
                $0.wrappedName.localizedCaseInsensitiveContains(searchText) ||
                $0.wrappedCategory.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Category selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        CategoryButton(
                            name: "All",
                            isSelected: selectedCategory == nil,
                            action: { selectedCategory = nil }
                        )
                        
                        ForEach(categories, id: \.self) { category in
                            CategoryButton(
                                name: category,
                                isSelected: selectedCategory == category,
                                action: { 
                                    if selectedCategory == category {
                                        selectedCategory = nil
                                    } else {
                                        selectedCategory = category 
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical, 8)
                
                if exercises.isEmpty {
                    VStack(spacing: 20) {
                        Text("No exercises available")
                            .font(.headline)
                        
                        Text("Add exercises first before creating a workout split")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Spacer()
                    }
                    .padding()
                } else if filteredExercises.isEmpty {
                    VStack(spacing: 20) {
                        Text("No matching exercises")
                            .font(.headline)
                        
                        Text("Try a different search term or category")
                            .font(.body)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                    .padding()
                } else {
                    List {
                        ForEach(filteredExercises) { exercise in
                            Button(action: {
                                toggleExerciseSelection(exercise)
                            }) {
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(exercise.wrappedName)
                                            .font(.headline)
                                        
                                        Text(exercise.wrappedCategory)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    if selectedExercises.contains(exercise) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.blue)
                                    } else {
                                        Image(systemName: "circle")
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search exercises")
            .navigationTitle("Select Exercises")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Done") {
                    isPresented = false
                }
            )
        }
    }
    
    private func toggleExerciseSelection(_ exercise: Exercise) {
        if selectedExercises.contains(exercise) {
            selectedExercises.remove(exercise)
        } else {
            selectedExercises.insert(exercise)
        }
    }
}

#Preview {
    CreateWorkoutSplitView(isPresented: .constant(true))
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
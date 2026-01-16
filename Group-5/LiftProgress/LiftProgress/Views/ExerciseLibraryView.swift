import SwiftUI

struct ExerciseLibraryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Exercise.name, ascending: true)],
        animation: .default)
    private var exercises: FetchedResults<Exercise>
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \WorkoutSplit.order, ascending: true)],
        animation: .default)
    private var workoutSplits: FetchedResults<WorkoutSplit>
    
    @State private var searchText = ""
    @State private var showingAddExercise = false
    @State private var showingCreateSplit = false
    @State private var selectedCategory: String?
    @State private var selectedTab = 0 // 0 for Exercises, 1 for Splits
    @State private var selectedSplit: WorkoutSplit?
    @State private var readyForWorkout = false
    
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
    
    // Filter splits based on search text
    private var filteredSplits: [WorkoutSplit] {
        if searchText.isEmpty {
            return Array(workoutSplits)
        } else {
            return workoutSplits.filter {
                $0.wrappedName.localizedCaseInsensitiveContains(searchText) ||
                $0.wrappedNotes.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tab selector
                Picker("View", selection: $selectedTab) {
                    Text("Exercises").tag(0)
                    Text("Splits").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .padding(.top, 8)
                
                if selectedTab == 0 {
                    // Exercise View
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
                        
                        if filteredExercises.isEmpty {
                            emptyStateView
                        } else {
                            exerciseList
                        }
                    }
                } else {
                    // Splits View
                    VStack {
                        if filteredSplits.isEmpty {
                            emptySplitsView
                        } else {
                            splitsList
                        }
                    }
                }
            }
            .searchable(text: $searchText, prompt: selectedTab == 0 ? "Search exercises" : "Search splits")
            .navigationTitle(selectedTab == 0 ? "Exercise Library" : "Workout Splits")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if selectedTab == 0 {
                        Button(action: {
                            showingAddExercise = true
                        }) {
                            Label("Add Exercise", systemImage: "plus")
                        }
                    } else {
                        Button(action: {
                            showingCreateSplit = true
                        }) {
                            Label("Create Split", systemImage: "plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddExercise) {
                AddExerciseView(isPresented: $showingAddExercise)
            }
            .sheet(isPresented: $showingCreateSplit) {
                CreateWorkoutSplitView(isPresented: $showingCreateSplit)
            }
            .fullScreenCover(item: $selectedSplit) { split in
                HomeWorkoutStartView(workoutSplit: split)
                    .interactiveDismissDisabled()
            }
            .onChange(of: selectedSplit) { newValue in
                // Reset the ready flag when split changes to nil
                if newValue == nil {
                    readyForWorkout = false
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "dumbbell")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
            
            if !searchText.isEmpty {
                Text("No matching exercises")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Text("Try a different search term")
                    .font(.body)
                    .foregroundColor(.secondary)
            } else if selectedCategory != nil {
                Text("No exercises in this category")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Button("Add Exercise") {
                    showingAddExercise = true
                }
                .buttonStyle(.bordered)
                .tint(.blue)
            } else {
                Text("No Exercises")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Add exercises to start tracking your progress")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button("Add Exercise") {
                    showingAddExercise = true
                }
                .buttonStyle(.bordered)
                .tint(.blue)
                .controlSize(.large)
                .padding(.top)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var emptySplitsView: some View {
        VStack(spacing: 20) {
            Image(systemName: "rectangle.grid.1x2")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 100)
                .foregroundColor(.gray)
            
            if !searchText.isEmpty {
                Text("No matching splits")
                    .font(.title3)
                    .fontWeight(.medium)
                
                Text("Try a different search term")
                    .font(.body)
                    .foregroundColor(.secondary)
            } else {
                Text("No Workout Splits")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Create workout splits to organize your exercises")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button("Create Workout Split") {
                    showingCreateSplit = true
                }
                .buttonStyle(.bordered)
                .tint(.blue)
                .controlSize(.large)
                .padding(.top)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var exerciseList: some View {
        List {
            ForEach(filteredExercises) { exercise in
                NavigationLink(destination: ExerciseDetailView(exercise: exercise)) {
                    VStack(alignment: .leading) {
                        Text(exercise.wrappedName)
                            .font(.headline)
                        
                        Text(exercise.wrappedCategory)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        if exercise.personalRecordWeight > 0 {
                            Text("PR: \(String(format: "%.1f", exercise.personalRecordWeight))")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .onDelete(perform: deleteExercises)
        }
    }
    
    private var splitsList: some View {
        List {
            ForEach(filteredSplits) { split in
                Button(action: {
                    selectedSplit = split
                    readyForWorkout = true
                }) {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(split.wrappedName)
                                .font(.headline)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                        }
                        
                        if !split.wrappedNotes.isEmpty {
                            Text(split.wrappedNotes)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        HStack {
                            Text("\(split.exercisesArray.count) exercises")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Spacer()
                            
                            if let lastWorkout = split.lastWorkoutDate {
                                Text("Last: \(lastWorkout, formatter: dateFormatter)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }
    
    private func deleteExercises(offsets: IndexSet) {
        withAnimation {
            offsets.map { filteredExercises[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                print("Error deleting exercise: \(nsError), \(nsError.userInfo)")
            }
        }
    }
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }()
}

struct CategoryButton: View {
    let name: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(name)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                .foregroundColor(isSelected ? .blue : .primary)
                .cornerRadius(20)
        }
    }
}

#Preview {
    ExerciseLibraryView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
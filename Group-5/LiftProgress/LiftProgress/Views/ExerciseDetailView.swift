import SwiftUI

struct ExerciseDetailView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.presentationMode) var presentationMode
    
    @ObservedObject var exercise: Exercise
    
    @State private var name: String
    @State private var category: String
    @State private var notes: String
    @State private var isEditing = false
    @State private var showDeleteConfirmation = false
    
    init(exercise: Exercise) {
        self.exercise = exercise
        _name = State(initialValue: exercise.wrappedName)
        _category = State(initialValue: exercise.wrappedCategory)
        _notes = State(initialValue: exercise.wrappedNotes)
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Exercise Details Section
                VStack(alignment: .leading, spacing: 12) {
                    if isEditing {
                        TextField("Exercise Name", text: $name)
                            .font(.title)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                        TextField("Category", text: $category)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    } else {
                        Text(exercise.wrappedName)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text(exercise.wrappedCategory)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                
                // Personal Records Section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Personal Records")
                        .font(.headline)
                    
                    Divider()
                    
                    if exercise.personalRecordWeight > 0 {
                        HStack {
                            Text("Weight")
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(String(format: "%.1f", exercise.personalRecordWeight))")
                                .fontWeight(.semibold)
                                .foregroundColor(.green)
                        }
                    } else {
                        Text("No personal records yet")
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                
                // Notes Section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes")
                        .font(.headline)
                    
                    Divider()
                    
                    if isEditing {
                        TextEditor(text: $notes)
                            .frame(minHeight: 100)
                            .background(Color(UIColor.systemBackground))
                            .cornerRadius(8)
                    } else {
                        if exercise.wrappedNotes.isEmpty {
                            Text("No notes")
                                .foregroundColor(.secondary)
                        } else {
                            Text(exercise.wrappedNotes)
                        }
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                
                // Recent Workouts Section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Recent Workouts")
                        .font(.headline)
                    
                    Divider()
                    
                    if let lastWorkout = exercise.lastWorkoutData, !lastWorkout.isEmpty {
                        ForEach(lastWorkout, id: \.wrappedId) { set in
                            HStack {
                                if let date = set.date {
                                    Text(date, style: .date)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("\(String(format: "%.1f", set.weight)) × \(set.reps)")
                                    .font(.subheadline)
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("No recent workout data")
                            .foregroundColor(.secondary)
                    }
                }
                .padding()
                .background(Color(UIColor.secondarySystemBackground))
                .cornerRadius(12)
                
                if isEditing {
                    Button(action: {
                        showDeleteConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Delete Exercise")
                                .foregroundColor(.white)
                            Spacer()
                        }
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                    }
                    .alert(isPresented: $showDeleteConfirmation) {
                        Alert(
                            title: Text("Delete Exercise"),
                            message: Text("Are you sure you want to delete this exercise? This action cannot be undone."),
                            primaryButton: .destructive(Text("Delete")) {
                                deleteExercise()
                            },
                            secondaryButton: .cancel()
                        )
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Exercise Details")
        .navigationBarItems(
            trailing: Button(action: {
                if isEditing {
                    saveChanges()
                }
                isEditing.toggle()
            }) {
                Text(isEditing ? "Done" : "Edit")
            }
        )
    }
    
    private func saveChanges() {
        exercise.name = name
        exercise.category = category
        exercise.notes = notes
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            print("Error updating exercise: \(nsError), \(nsError.userInfo)")
        }
    }
    
    private func deleteExercise() {
        viewContext.delete(exercise)
        
        do {
            try viewContext.save()
            presentationMode.wrappedValue.dismiss()
        } catch {
            let nsError = error as NSError
            print("Error deleting exercise: \(nsError), \(nsError.userInfo)")
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let exercise = context.registeredObjects.first(where: { $0 is Exercise }) as! Exercise
    
    NavigationView {
        ExerciseDetailView(exercise: exercise)
    }
    .environment(\.managedObjectContext, context)
} 
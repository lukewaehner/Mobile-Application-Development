import SwiftUI

struct AddExerciseView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Binding var isPresented: Bool
    
    @State private var name = ""
    @State private var category = ""
    @State private var notes = ""
    @State private var showingCategories = false
    
    // Common exercise categories
    private let categories = [
        "Chest", "Back", "Legs", "Shoulders", "Arms", 
        "Core", "Cardio", "Olympic", "Compound", "Other"
    ]
    
    // Validation
    private var isFormValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !category.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Exercise Details")) {
                    TextField("Exercise Name", text: $name)
                        .autocapitalization(.words)
                    
                    HStack {
                        Text("Category")
                        Spacer()
                        Text(category.isEmpty ? "Select Category" : category)
                            .foregroundColor(category.isEmpty ? .secondary : .primary)
                            .onTapGesture {
                                showingCategories = true
                            }
                    }
                    
                    if showingCategories {
                        List {
                            ForEach(categories, id: \.self) { cat in
                                Button(action: {
                                    category = cat
                                    showingCategories = false
                                }) {
                                    HStack {
                                        Text(cat)
                                        Spacer()
                                        if category == cat {
                                            Image(systemName: "checkmark")
                                                .foregroundColor(.blue)
                                        }
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                            
                            Button(action: {
                                // Custom category input
                                showingCategories = false
                                category = "Custom"
                            }) {
                                Text("Other...")
                                    .foregroundColor(.blue)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    
                    if category == "Custom" {
                        TextField("Custom Category", text: $category)
                            .autocapitalization(.words)
                    }
                }
                
                Section(header: Text("Notes (Optional)")) {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Exercise")
            .navigationBarItems(
                leading: Button("Cancel") {
                    isPresented = false
                },
                trailing: Button("Save") {
                    saveExercise()
                }
                .disabled(!isFormValid)
            )
        }
    }
    
    private func saveExercise() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedCategory = category.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !trimmedName.isEmpty && !trimmedCategory.isEmpty {
            _ = DataManager.shared.createExercise(
                name: trimmedName,
                category: trimmedCategory,
                notes: trimmedNotes,
                context: viewContext
            )
            
            isPresented = false
        }
    }
}

#Preview {
    AddExerciseView(isPresented: .constant(true))
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
} 
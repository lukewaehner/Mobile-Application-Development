import SwiftUI
import CoreData

struct SettingsView: View {
    @AppStorage("userName") private var userName: String = ""
    @AppStorage("userWeight") private var userWeight: Double = 0
    @AppStorage("userAge") private var userAge: Int = 0
    @AppStorage("userHeight") private var userHeight: Double = 0
    @AppStorage("useMetric") private var useMetric: Bool = false
    @AppStorage("restTimerDuration") private var restTimerDuration: Int = 90
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @AppStorage("appFirstLaunch") private var appFirstLaunch: Bool = true
    
    @State private var showingResetAlert = false
    @State private var showingExportAlert = false
    @State private var showingImportAlert = false
    @State private var showingAuthentication = false
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        NavigationView {
            Form {
                // User Profile Section
                Section(header: Text("User Profile")) {
                    Button(action: {
                        showingAuthentication = true
                    }) {
                        HStack {
                            Image(systemName: "person.circle.fill")
                                .foregroundColor(.blue)
                            Text("Log In / Sign Up")
                                .foregroundColor(.blue)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                                .font(.caption)
                        }
                    }
                    
                    Toggle("Use Metric System", isOn: $useMetric)
                }
                
                // Workout Preferences
                Section(header: Text("Workout Preferences")) {
                    Stepper(value: $restTimerDuration, in: 15...300, step: 15) {
                        HStack {
                            Text("Rest Timer")
                            Spacer()
                            Text("\(restTimerDuration) seconds")
                        }
                    }
                }
                
                // App Preferences
                Section(header: Text("App Preferences")) {
                    Toggle("Dark Mode", isOn: $darkModeEnabled)
                        .onChange(of: darkModeEnabled) { _ in
                            updateAppearance()
                        }
                }
                
                // Data Management
                Section(header: Text("Data Management")) {
                    Button("Export Workout Data") {
                        showingExportAlert = true
                    }
                    .foregroundColor(.blue)
                    
                    Button("Import Workout Data") {
                        showingImportAlert = true
                    }
                    .foregroundColor(.blue)
                    
                    Button("Recreate Exercise Library") {
                        recreateExerciseLibrary()
                    }
                    .foregroundColor(.orange)
                    
                    Button("Reset All Data") {
                        showingResetAlert = true
                    }
                    .foregroundColor(.red)
                }
                
                // About
                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.appVersionAndBuild)
                            .foregroundColor(.secondary)
                    }
                    
                    Link("Privacy Policy", destination: URL(string: "https://www.example.com/privacy")!)
                    
                    Link("Terms of Use", destination: URL(string: "https://www.example.com/terms")!)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .alert("Reset All Data?", isPresented: $showingResetAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    resetAllData()
                }
            } message: {
                Text("This will reset all your workout data, progress, and settings. This action cannot be undone.")
            }
            .alert("Export Data", isPresented: $showingExportAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Feature coming soon.")
            }
            .alert("Import Data", isPresented: $showingImportAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Feature coming soon.")
            }
            .sheet(isPresented: $showingAuthentication) {
                AuthenticationView()
            }
            .onAppear {
                // First time setup
                if appFirstLaunch {
                    setDefaultValues()
                    appFirstLaunch = false
                }
            }
        }
    }
    
    private func setDefaultValues() {
        if userName.isEmpty {
            userName = "User"
        }
        
        if userWeight == 0 {
            userWeight = useMetric ? 70 : 154
        }
        
        if userAge == 0 {
            userAge = 25
        }
        
        if userHeight == 0 {
            userHeight = useMetric ? 175 : 69 // 175 cm or 69 inches (5'9")
        }
        
        if restTimerDuration == 0 {
            restTimerDuration = 90
        }
    }
    
    private func resetAllData() {
        print("🔄 Resetting workout history and analytics data...")
        
        // Delete workout sessions (this will clear analytics data)
        let sessionRequest: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        do {
            let sessions = try viewContext.fetch(sessionRequest)
            for session in sessions {
                viewContext.delete(session)
            }
            print("🗑️ Deleted \(sessions.count) workout sessions")
        } catch {
            print("❌ Error deleting workout sessions: \(error)")
        }
        
        // Delete exercise sets (individual set records)
        let setRequest: NSFetchRequest<ExerciseSet> = ExerciseSet.fetchRequest()
        do {
            let sets = try viewContext.fetch(setRequest)
            for set in sets {
                viewContext.delete(set)
            }
            print("🗑️ Deleted \(sets.count) exercise sets")
        } catch {
            print("❌ Error deleting exercise sets: \(error)")
        }
        
        // Save all deletions
        do {
            try viewContext.save()
            print("✅ Successfully reset workout history and analytics data")
        } catch {
            print("❌ Error saving context after reset: \(error)")
        }
        
        // Note: User profile settings (name, weight, units) are preserved
        // Note: Exercise library and workout splits are preserved
    }
    
    private func updateAppearance() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.overrideUserInterfaceStyle = darkModeEnabled ? .dark : .light
            }
        }
    }
    
    private func recreateExerciseLibrary() {
        print("🔄 Recreating exercise library...")
        
        // Delete all existing exercises
        let request: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        do {
            let exercises = try viewContext.fetch(request)
            for exercise in exercises {
                viewContext.delete(exercise)
            }
            
            // Save deletion
            try viewContext.save()
            print("🗑️ Deleted \(exercises.count) existing exercises")
            
            // Recreate the exercise library
            DataManager.shared.createCleanExerciseLibrary(context: viewContext)
            print("✅ Exercise library recreated successfully")
            
        } catch {
            print("❌ Error recreating exercise library: \(error)")
        }
    }
}

extension Bundle {
    var appVersion: String {
        return infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }
    
    var buildNumber: String {
        return infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }
    
    var appVersionAndBuild: String {
        return "\(appVersion) (\(buildNumber))"
    }
}

extension UserDefaults {
    func reset() {
        let defaults = UserDefaults.standard
        let dictionary = defaults.dictionaryRepresentation()
        dictionary.keys.forEach { key in
            defaults.removeObject(forKey: key)
        }
        defaults.synchronize()
    }
}

#Preview {
    SettingsView()
} 
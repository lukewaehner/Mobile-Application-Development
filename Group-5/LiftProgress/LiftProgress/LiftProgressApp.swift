//
//  LiftProgressApp.swift
//  LiftProgress
//
//  Created by Luke Waehner on 5/21/25.
//

import SwiftUI
import CoreData

@main
struct LiftProgressApp: App {
    let persistenceController = PersistenceController.shared
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @AppStorage("hasCreatedSampleData") private var hasCreatedSampleData: Bool = false

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
                .accentColor(.blue)
                .onAppear {
                    updateAppearance()
                    
                    // Create sample data on first launch
                    if !hasCreatedSampleData {
                        createSampleDataForApp()
                        hasCreatedSampleData = true
                    }
                    
                    // Check for incomplete workouts on app launch
                    WorkoutSessionManager.shared.checkForIncompleteWorkouts(
                        context: persistenceController.container.viewContext
                    )
                }
        }
    }
    
    private func updateAppearance() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            windowScene.windows.forEach { window in
                window.overrideUserInterfaceStyle = darkModeEnabled ? .dark : .light
            }
        }
    }
    
    private func createSampleDataForApp() {
        let context = persistenceController.container.viewContext
        
        // Check if exercises already exist
        let exerciseRequest = NSFetchRequest<Exercise>(entityName: "Exercise")
        do {
            let existingExercises = try context.fetch(exerciseRequest)
            if existingExercises.isEmpty {
                print("🎯 Creating exercise library for app...")
                DataManager.shared.createCleanExerciseLibrary(context: context)
                print("✅ Exercise library created successfully")
            } else {
                print("📚 Exercise library already exists (\(existingExercises.count) exercises)")
            }
        } catch {
            print("❌ Error checking for existing exercises: \(error)")
            // Create exercise library anyway
            DataManager.shared.createCleanExerciseLibrary(context: context)
        }
    }
}

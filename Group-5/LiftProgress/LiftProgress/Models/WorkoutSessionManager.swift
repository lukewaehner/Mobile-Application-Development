import Foundation
import CoreData
import SwiftUI

class WorkoutSessionManager: ObservableObject {
    static let shared = WorkoutSessionManager()
    
    @Published var activeSession: WorkoutSession?
    @Published var startTime: Date?
    @Published var elapsedTime: TimeInterval = 0
    @Published var completedExercises = Set<UUID>()
    @Published var isTimerRunning = false
    
    private var timer: Timer?
    private var viewContext: NSManagedObjectContext?
    private var hasCheckedForIncompleteWorkouts = false
    
    private init() {}
    
    func startWorkout(with split: WorkoutSplit, context: NSManagedObjectContext) {
        // Only end existing workout if there is one and it's not completed
        if let existingSession = activeSession, !existingSession.isCompleted {
            pauseWorkout() // Just pause instead of ending
        }
        
        // Create new workout session
        let session = WorkoutSession(context: context)
        session.id = UUID()
        session.date = Date()
        session.duration = 0
        session.workoutSplit = split
        session.totalVolume = 0
        session.isCompleted = false
        
        // Save initial state
        do {
            try context.save()
            
            // Set up manager state
            self.activeSession = session
            self.startTime = Date()
            self.elapsedTime = 0
            self.completedExercises.removeAll()
            self.viewContext = context
            
            // Start timer
            startTimer()
            
        } catch {
            print("Error creating workout session: \(error)")
        }
    }
    
    func resumeWorkout(session: WorkoutSession, context: NSManagedObjectContext) {
        self.activeSession = session
        self.startTime = session.date ?? Date()
        self.elapsedTime = session.duration
        self.viewContext = context
        
        // Load completed exercises from existing sets
        let existingSets = session.exerciseSetsArray
        let exerciseIds = Set(existingSets.compactMap { $0.exercise?.wrappedId })
        self.completedExercises = exerciseIds
        
        // Start timer
        startTimer()
    }
    
    func pauseWorkout() {
        stopTimer()
        saveCurrentState()
    }
    
    func endWorkout() {
        guard let session = activeSession else { 
            DebugManager.shared.logWorkout("endWorkout: No active session found")
            return 
        }
        
        DebugManager.shared.logWorkout("Ending workout...")
        DebugManager.shared.execute(category: .workout) {
            print("   Session ID: \(session.wrappedId)")
            print("   Current set count: \(session.setCount)")
            print("   Current exercise count: \(session.exerciseCount)")
            print("   Completed exercises: \(completedExercises.count)")
        }
        
        stopTimer()
        
        // Save final state
        session.duration = elapsedTime
        session.isCompleted = true
        
        // Calculate and save total volume
        calculateTotalVolume(for: session)
        DebugManager.shared.logWorkout("Total volume calculated: \(session.totalVolume)")
        
        // Save context
        if let context = viewContext {
            do {
                try context.save()
                DebugManager.shared.logWorkout("Workout session saved successfully")
                
                // Print final stats
                DebugManager.shared.execute(category: .workout) {
                    print("Final workout stats:")
                    print(" Sets: \(session.setCount)")
                    print(" Exercises: \(session.exerciseCount)")
                    print(" Duration: \(session.formattedDuration)")
                    print(" Volume: \(session.totalVolume)")
                }
                
                // Post notification to refresh UI
                DispatchQueue.main.async {
                    NotificationCenter.default.post(name: .workoutDataChanged, object: nil)
                }
                
            } catch {
                DebugManager.shared.logWorkout("Error saving workout session: \(error)")
            }
        } else {
            DebugManager.shared.logWorkout("No view context available")
        }
        
        // Clear active session
        clearActiveSession()
        DebugManager.shared.logWorkout("Active session cleared")
    }
    
    func discardWorkout() {
        guard let session = activeSession, let context = viewContext else { return }
        
        stopTimer()
        
        // Delete the session
        context.delete(session)
        
        do {
            try context.save()
        } catch {
            print("Error discarding workout: \(error)")
        }
        
        // Clear active session
        clearActiveSession()
    }
    
    func markExerciseCompleted(_ exerciseId: UUID, autoSave: Bool = true) {
        completedExercises.insert(exerciseId)
        print("🔧 markExerciseCompleted called for exercise: \(exerciseId)")
        print("   Completed exercises count: \(completedExercises.count)")
        
        // Only auto-save if requested (skip when called from saveExerciseSets)
        if autoSave {
            saveCurrentState()
        }
    }
    
    func markExerciseIncomplete(_ exerciseId: UUID, autoSave: Bool = true) {
        completedExercises.remove(exerciseId)
        print("markExerciseIncomplete called for exercise: \(exerciseId)")
        
        // Only auto-save if requested (skip when called from saveExerciseSets)
        if autoSave {
            saveCurrentState()
        }
    }
    
    // Add method to save exercise sets to the active session
    func saveExerciseSets(_ sets: [ExerciseSet], for exercise: Exercise) {
        guard let session = activeSession else { 
            print("saveExerciseSets: No active session found")
            return 
        }
        
        // Use the context from the session (which should be the same as the sets)
        guard let context = session.managedObjectContext else {
            print("saveExerciseSets: No managed object context found")
            return
        }
        
        print("saveExerciseSets: Saving \(sets.count) sets for exercise: \(exercise.wrappedName)")
        print(" Session before: \(session.setCount) sets, \(session.exerciseCount) exercises")
        print(" Session context: \(context)")
        print(" Sets contexts: \(sets.map { $0.managedObjectContext?.description ?? "nil" })")
        
        // CRITICAL: Pause timer to prevent context conflicts during save
        let wasTimerRunning = isTimerRunning
        if wasTimerRunning {
            stopTimer()
            print("Temporarily paused timer for save operation")
        }
        
        // Remove any existing sets for this exercise in this session
        // CRITICAL: Only remove sets that are already persisted (not newly created ones)
        let existingSets = session.exerciseSetsArray.filter { existingSet in
            existingSet.exercise == exercise && !existingSet.isInserted
        }
        print("Removing \(existingSets.count) existing persisted sets for this exercise")
        for existingSet in existingSets {
            session.removeFromExerciseSets(existingSet)
            context.delete(existingSet)
        }
        
        // CRITICAL: Keep strong reference to sets to prevent deallocation
        var strongSetReferences = [ExerciseSet]()
        
        // Add the new sets to the session
        for (index, set) in sets.enumerated() {
            // Ensure the set is properly configured BEFORE adding to session
            set.setOrder = Int16(index + 1)
            set.date = Date()
            
            print("Configuring set \(index + 1):")
            print(" - Set ID: \(set.id?.uuidString ?? "nil")")
            print(" - Weight: \(set.weight)")
            print(" - Reps: \(set.reps)")
            
            // CRITICAL: Set relationships in correct order
            set.exercise = exercise
            set.workoutSession = session
            
            print("   - Exercise assigned: \(set.exercise?.wrappedName ?? "nil")")
            print("   - Session assigned: \(set.workoutSession?.wrappedId.uuidString ?? "nil")")
            
            // Add to session's relationship AFTER setting the inverse relationship
            session.addToExerciseSets(set)
            
            // Keep strong reference
            strongSetReferences.append(set)
            
            print("Added set \(index + 1): \(set.weight)kg x \(set.reps) reps")
            print(" Set context: \(set.managedObjectContext?.description ?? "nil")")
            print(" Set->Session relationship: \(set.workoutSession == session)")
            print(" Set->Exercise relationship: \(set.exercise == exercise)")
            
            // Verify the relationship was actually set
            let sessionSetsAfterAdd = session.exerciseSetsArray.count
            print("   Session sets count after adding this set: \(sessionSetsAfterAdd)")
        }
        
        // DON'T call processPendingChanges() - it may be clearing the objects
        // context.processPendingChanges()
        
        // Debug: Check raw relationships before save using our strong references
        print("🔍 DEBUG: Checking relationships before context save:")
        print("   Session.exerciseSets NSSet count: \(session.exerciseSets?.count ?? 0)")
        print("   Session.exerciseSetsArray count: \(session.exerciseSetsArray.count)")
        
        // Check individual set relationships using strong references
        for (i, set) in strongSetReferences.enumerated() {
            print(" Set \(i+1) relationships:")
            print("   - Has exercise: \(set.exercise != nil)")
            print("   - Has workoutSession: \(set.workoutSession != nil)")
            print("   - Set ID: \(set.id?.uuidString ?? "nil")")
            print("   - Context: \(set.managedObjectContext?.description ?? "nil")")
            print("   - Is deleted: \(set.isDeleted)")
            print("   - Is inserted: \(set.isInserted)")
            print("   - Is updated: \(set.isUpdated)")
        }
        
        // Save the context
        do {
            try context.save()
            print("Context saved successfully")
            
            // CRITICAL: Force refresh the session object from the context
            context.refresh(session, mergeChanges: true)
            print("Session refreshed from context")
            
            // Check immediate post-save state
            print("IMMEDIATE post-save verification:")
            print(" Session.exerciseSets NSSet count: \(session.exerciseSets?.count ?? 0)")
            print(" Session.exerciseSetsArray count: \(session.exerciseSetsArray.count)")
            
            // Try direct Core Data fetch to verify persistence
            let fetchRequest: NSFetchRequest<ExerciseSet> = ExerciseSet.fetchRequest()
            fetchRequest.predicate = NSPredicate(format: "workoutSession == %@", session)
            
            do {
                let fetchedSets = try context.fetch(fetchRequest)
                print("Direct Core Data fetch result: \(fetchedSets.count) sets")
                for (i, set) in fetchedSets.enumerated() {
                    print("   Fetched Set \(i+1): \(set.weight)kg x \(set.reps) reps, Exercise: \(set.exercise?.wrappedName ?? "nil")")
                }
            } catch {
                print("Error fetching sets: \(error)")
            }
            
        } catch {
            print("Error saving exercise sets: \(error)")
            // Restart timer even if save failed
            if wasTimerRunning {
                startTimer()
                print("Restarted timer after save error")
            }
            return
        }
        
        // Update completion status
        if !sets.isEmpty {
            markExerciseCompleted(exercise.wrappedId, autoSave: false)
            print("Exercise marked as completed")
        } else {
            markExerciseIncomplete(exercise.wrappedId, autoSave: false)
            print("Exercise marked as incomplete")
        }
        
        // Print final debug info (without refreshing)
        let finalSetCount = session.exerciseSetsArray.count
        let finalExerciseCount = Set(session.exerciseSetsArray.compactMap { $0.exercise }).count
        print("Session final counts: \(finalSetCount) sets, \(finalExerciseCount) exercises")
        print(" Session relationship count: \(session.exerciseSets?.count ?? 0)")
        print(" Completed exercises: \(completedExercises.count)")
        
        // Manually verify sets are actually in the session
        let allSetsInSession = session.exerciseSetsArray
        print("All sets in session: \(allSetsInSession.count)")
        for (i, set) in allSetsInSession.enumerated() {
            print(" Set \(i+1): \(set.weight)kg x \(set.reps) reps, Exercise: \(set.exercise?.wrappedName ?? "nil")")
        }
        
        // CRITICAL: Restart timer after successful save
        if wasTimerRunning {
            startTimer()
            print("Restarted timer after successful save")
        }
    }
    
    private func startTimer() {
        isTimerRunning = true
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            self.elapsedTime += 1
            self.saveCurrentState()
        }
    }
    
    private func stopTimer() {
        isTimerRunning = false
        timer?.invalidate()
        timer = nil
    }
    
    private func saveCurrentState() {
        guard let session = activeSession else { 
            print("saveCurrentState: No active session")
            return 
        }
        
        print("saveCurrentState called")
        print(" Session set count before: \(session.setCount)")
        print(" Session exercise count before: \(session.exerciseCount)")
        
        session.duration = elapsedTime
        
        // Use the session's context instead of viewContext to avoid context conflicts
        guard let sessionContext = session.managedObjectContext else {
            print("   No session context available")
            return
        }
        
        if sessionContext.hasChanges {
            print("   Session context has changes, saving...")
            print("   Session context: \(sessionContext)")
            do {
                try sessionContext.save()
                print("   saveCurrentState: Session context saved")
                print("   Session set count after: \(session.setCount)")
                print("   Session exercise count after: \(session.exerciseCount)")
            } catch {
                print("Error saving workout state: \(error)")
            }
        } else {
            print("   No session context changes to save")
        }
    }
    
    private func calculateTotalVolume(for session: WorkoutSession) {
        let sets = session.exerciseSetsArray
        let totalVolume = sets.reduce(0.0) { $0 + ($1.weight * Double($1.reps)) }
        session.totalVolume = totalVolume
    }
    
    private func clearActiveSession() {
        activeSession = nil
        startTime = nil
        elapsedTime = 0
        completedExercises.removeAll()
        isTimerRunning = false
        viewContext = nil
        hasCheckedForIncompleteWorkouts = false
    }
    
    func formatElapsedTime() -> String {
        let hours = Int(elapsedTime) / 3600
        let minutes = (Int(elapsedTime) % 3600) / 60
        let seconds = Int(elapsedTime) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    var hasActiveWorkout: Bool {
        return activeSession != nil && !(activeSession?.isCompleted ?? true)
    }
    
    // Check for incomplete workout sessions on app launch
    func checkForIncompleteWorkouts(context: NSManagedObjectContext) {
        if hasCheckedForIncompleteWorkouts { return }
        
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == NO")
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)]
        request.fetchLimit = 1
        
        do {
            let incompleteSessions = try context.fetch(request)
            if let session = incompleteSessions.first {
                // Only resume if the session has actual exercise sets (not just an empty session)
                if !session.exerciseSetsArray.isEmpty {
                    resumeWorkout(session: session, context: context)
                } else {
                    // Delete empty incomplete sessions
                    context.delete(session)
                    try context.save()
                }
            }
        } catch {
            print("Error checking for incomplete workouts: \(error)")
        }
        
        hasCheckedForIncompleteWorkouts = true
    }
} 

import Foundation
import CoreData
import SwiftUI
import WidgetKit

class DataManager {
    static let shared = DataManager()
    
    // MARK: - Core Data Container Access
    private var persistentContainer: NSPersistentContainer {
        return PersistenceController.shared.container
    }
    
    // MARK: - Exercise Management
    func createExercise(
        name: String,
        category: String,
        notes: String = "",
        context: NSManagedObjectContext
    ) -> Exercise {
        let exercise = Exercise(context: context)
        exercise.id = UUID()
        exercise.name = name
        exercise.category = category
        exercise.notes = notes
        
        saveContext(context)
        return exercise
    }
    
    func deleteExercise(_ exercise: Exercise, context: NSManagedObjectContext) {
        context.delete(exercise)
        saveContext(context)
    }
    
    // MARK: - Workout Split Management
    func createWorkoutSplit(
        name: String,
        notes: String = "",
        order: Int16 = 0,
        exercises: [Exercise] = [],
        context: NSManagedObjectContext
    ) -> WorkoutSplit {
        let split = WorkoutSplit(context: context)
        split.id = UUID()
        split.name = name
        split.notes = notes
        split.order = order
        
        for exercise in exercises {
            split.addToExercises(exercise)
        }
        
        saveContext(context)
        return split
    }
    
    func deleteWorkoutSplit(_ split: WorkoutSplit, context: NSManagedObjectContext) {
        context.delete(split)
        saveContext(context)
    }
    
    // MARK: - Workout Session Management
    func createWorkoutSession(
        date: Date = Date(),
        split: WorkoutSplit,
        context: NSManagedObjectContext
    ) -> WorkoutSession {
        let session = WorkoutSession(context: context)
        session.id = UUID()
        session.date = date
        session.isCompleted = false
        session.workoutSplit = split
        
        saveContext(context)
        return session
    }
    
    func deleteWorkoutSession(_ session: WorkoutSession, context: NSManagedObjectContext) {
        context.delete(session)
        saveContext(context)
    }
    
    // MARK: - Exercise Set Management
    func createExerciseSet(
        exercise: Exercise,
        session: WorkoutSession,
        weight: Double,
        reps: Int16,
        setOrder: Int16,
        notes: String = "",
        date: Date = Date(),
        context: NSManagedObjectContext
    ) -> ExerciseSet {
        let set = ExerciseSet(context: context)
        set.id = UUID()
        set.exercise = exercise
        set.workoutSession = session
        set.weight = weight
        set.reps = reps
        set.setOrder = setOrder
        set.notes = notes
        set.date = date
        
        saveContext(context)
        return set
    }
    
    func deleteExerciseSet(_ set: ExerciseSet, context: NSManagedObjectContext) {
        context.delete(set)
        saveContext(context)
    }
    
    // MARK: - User Settings
    func createDefaultUserSettings(context: NSManagedObjectContext) -> UserSettings {
        let settings = UserSettings(context: context)
        settings.id = UUID()
        settings.useMetricSystem = false
        settings.defaultRestTime = 60
        
        saveContext(context)
        return settings
    }
    
    func getUserSettings(context: NSManagedObjectContext) -> UserSettings {
        let request: NSFetchRequest<UserSettings> = UserSettings.fetchRequest()
        
        do {
            let settings = try context.fetch(request)
            if let existingSettings = settings.first {
                return existingSettings
            } else {
                return createDefaultUserSettings(context: context)
            }
        } catch {
            print("Error fetching user settings: \(error)")
            return createDefaultUserSettings(context: context)
        }
    }
    
    // MARK: - Utilities
    private func saveContext(_ context: NSManagedObjectContext) {
        if context.hasChanges {
            do {
                try context.save()
                // Update widget data whenever we save workout-related changes
                updateWidgetData()
            } catch {
                print("Error saving context: \(error)")
            }
        }
    }
    
    // MARK: - Sample Data for Preview
    func createSampleData(context: NSManagedObjectContext) {
        // Create comprehensive exercise library
        createPrebundledExercises(context: context)
        
        // Create sample workout splits using some of the prebundled exercises
        createSampleWorkoutSplits(context: context)
        
        // Create sample workout sessions with data
        createSampleWorkoutSessions(context: context)
    }
    
    // MARK: - Clean Exercise Library (No Sample Data)
    func createCleanExerciseLibrary(context: NSManagedObjectContext) {
        // Only create the prebundled exercise library
        createPrebundledExercises(context: context)
        
        // Save context to ensure exercises are persisted
        saveContext(context)
        
        print("Created clean exercise library with \(getAllExerciseCount(context: context)) exercises")
    }
    
    private func createPrebundledExercises(context: NSManagedObjectContext) {
        // Biceps Exercises
        _ = createExercise(name: "Seated Hammer Curls", category: "Biceps", notes: "Dumbbell exercise targeting the brachialis and biceps", context: context)
        _ = createExercise(name: "EZ Bar Curls", category: "Biceps", notes: "Barbell variation reducing wrist strain", context: context)
        _ = createExercise(name: "Brachial Curls", category: "Biceps", notes: "Targets the brachialis muscle", context: context)
        
        // Triceps Exercises
        _ = createExercise(name: "Bodyweight Dips", category: "Triceps", notes: "Compound movement for triceps and chest", context: context)
        _ = createExercise(name: "V-Bar Pushdown", category: "Triceps", notes: "Cable exercise for triceps isolation", context: context)
        _ = createExercise(name: "Dumbbell Skull Crushers", category: "Triceps", notes: "Lying triceps extension with dumbbells", context: context)
        
        // Shoulder Exercises
        _ = createExercise(name: "Lateral Raises (Machine)", category: "Shoulders", notes: "Machine-based lateral deltoid isolation", context: context)
        _ = createExercise(name: "Overhead Press (Neutral Grip)", category: "Shoulders", notes: "Dumbbell press with neutral grip", context: context)
        _ = createExercise(name: "Face Pulls", category: "Shoulders", notes: "Cable exercise for rear delts and postural support", context: context)
        
        // Back Exercises
        _ = createExercise(name: "Lat Pulldown", category: "Back", notes: "Cable exercise targeting latissimus dorsi", context: context)
        _ = createExercise(name: "Isometric Row (Single-Arm)", category: "Back", notes: "Single-arm rowing movement", context: context)
        _ = createExercise(name: "Isometric Row (Machine)", category: "Back", notes: "Machine-based rowing exercise", context: context)
        _ = createExercise(name: "Barbell Row", category: "Back", notes: "Compound pulling movement with barbell", context: context)
        _ = createExercise(name: "Straight Arm Pulldown", category: "Back", notes: "Cable exercise for lat isolation", context: context)
        
        // Chest Exercises
        _ = createExercise(name: "Flat Barbell Bench Press", category: "Chest", notes: "Classic compound chest exercise", context: context)
        _ = createExercise(name: "Incline Dumbbell Press", category: "Chest", notes: "Upper chest focused pressing movement", context: context)
        _ = createExercise(name: "Machine Chest Fly", category: "Chest", notes: "Isolation exercise for chest", context: context)
        _ = createExercise(name: "Cable Crossover (Low to High)", category: "Chest", notes: "Cable fly variation targeting upper chest", context: context)
        _ = createExercise(name: "Push-ups (Close Grip)", category: "Chest", notes: "Bodyweight exercise with triceps emphasis", context: context)
        _ = createExercise(name: "Push-ups (Deficit)", category: "Chest", notes: "Elevated push-ups for increased range of motion", context: context)
        
        // Leg Exercises
        _ = createExercise(name: "Hack Squat", category: "Legs", notes: "Machine-based squatting movement", context: context)
        _ = createExercise(name: "Romanian Dumbbell Deadlifts", category: "Legs", notes: "Hip-hinge movement targeting hamstrings", context: context)
        _ = createExercise(name: "Walking Dumbbell Lunges", category: "Legs", notes: "Dynamic single-leg exercise", context: context)
        _ = createExercise(name: "Seated Leg Curl", category: "Legs", notes: "Hamstring isolation exercise", context: context)
        _ = createExercise(name: "Leg Extension", category: "Legs", notes: "Quadriceps isolation exercise", context: context)
        _ = createExercise(name: "Standing Calf Raise", category: "Legs", notes: "Calf muscle development", context: context)
        _ = createExercise(name: "Cable Abduction", category: "Legs", notes: "Hip abductor strengthening", context: context)
        _ = createExercise(name: "Abduction Machine", category: "Legs", notes: "Machine-based hip abductor exercise", context: context)
        
        // Core/Abs Exercises
        _ = createExercise(name: "Weighted Decline Sit-ups", category: "Core", notes: "Decline bench sit-ups with added weight", context: context)
        _ = createExercise(name: "Hanging Leg Raises", category: "Core", notes: "Hanging exercise for lower abs", context: context)
        _ = createExercise(name: "Cable Crunches", category: "Core", notes: "Cable-based abdominal exercise", context: context)
        _ = createExercise(name: "Russian Twists", category: "Core", notes: "Rotational core exercise", context: context)
        _ = createExercise(name: "Plank with Shoulder Taps", category: "Core", notes: "Plank variation with stability challenge", context: context)
        _ = createExercise(name: "Ab Wheel Rollouts", category: "Core", notes: "Advanced core strengthening exercise", context: context)
        _ = createExercise(name: "Stability Ball Rollouts", category: "Core", notes: "Core exercise using stability ball", context: context)
        _ = createExercise(name: "Mountain Climbers", category: "Core", notes: "Dynamic core and cardio exercise", context: context)
        
        // Save context to ensure all exercises are persisted
        saveContext(context)
        
        // Log exercise count by category for debugging
        logExerciseCountsByCategory(context: context)
        
        print(" Created prebundled exercise library with \(getAllExerciseCount(context: context)) exercises")
    }
    
    private func logExerciseCountsByCategory(context: NSManagedObjectContext) {
        let categories = ["Biceps", "Triceps", "Shoulders", "Back", "Chest", "Legs", "Core"]
        
        for category in categories {
            let request: NSFetchRequest<Exercise> = Exercise.fetchRequest()
            request.predicate = NSPredicate(format: "category == %@", category)
            
            do {
                let count = try context.count(for: request)
                print("\(category): \(count) exercises")
            } catch {
                print("Error counting \(category) exercises: \(error)")
            }
        }
    }
    
    private func createSampleWorkoutSplits(context: NSManagedObjectContext) {
        // Fetch some exercises for sample splits
        let exerciseRequest: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        
        do {
            let allExercises = try context.fetch(exerciseRequest)
            
            // Create Push Split
            let pushExercises = allExercises.filter { exercise in
                ["Chest", "Shoulders", "Triceps"].contains(exercise.wrappedCategory)
            }
            
            if !pushExercises.isEmpty {
                _ = createWorkoutSplit(
                    name: "Push",
                    notes: "Chest, shoulders, and triceps",
                    exercises: Array(pushExercises.prefix(6)),
                    context: context
                )
            }
            
            // Create Pull Split
            let pullExercises = allExercises.filter { exercise in
                ["Back", "Biceps"].contains(exercise.wrappedCategory)
            }
            
            if !pullExercises.isEmpty {
                _ = createWorkoutSplit(
                    name: "Pull",
                    notes: "Back and biceps",
                    exercises: Array(pullExercises.prefix(6)),
                    context: context
                )
            }
            
            // Create Legs Split
            let legExercises = allExercises.filter { exercise in
                exercise.wrappedCategory == "Legs"
            }
            
            if !legExercises.isEmpty {
                _ = createWorkoutSplit(
                    name: "Legs",
                    notes: "All leg exercises",
                    exercises: Array(legExercises.prefix(6)),
                    context: context
                )
            }
            
            // Create Core Circuit
            let coreExercises = allExercises.filter { exercise in
                exercise.wrappedCategory == "Core"
            }
            
            if !coreExercises.isEmpty {
                _ = createWorkoutSplit(
                    name: "Core Circuit",
                    notes: "Post-workout core routine",
                    exercises: Array(coreExercises.prefix(5)),
                    context: context
                )
            }
            
        } catch {
            print("Error creating sample workout splits: \(error)")
        }
    }
    
    private func createSampleWorkoutSessions(context: NSManagedObjectContext) {
        // Get workout splits
        let splitRequest: NSFetchRequest<WorkoutSplit> = WorkoutSplit.fetchRequest()
        
        do {
            let splits = try context.fetch(splitRequest)
            guard let pushSplit = splits.first(where: { $0.wrappedName == "Push" }) else { return }
            
            // Create sample workout sessions
            let calendar = Calendar.current
            let today = Date()
            let lastWeek = calendar.date(byAdding: .day, value: -7, to: today)!
            let twoWeeksAgo = calendar.date(byAdding: .day, value: -14, to: today)!
            
            let pushSession1 = createWorkoutSession(date: twoWeeksAgo, split: pushSplit, context: context)
            pushSession1.isCompleted = true
            
            let pushSession2 = createWorkoutSession(date: lastWeek, split: pushSplit, context: context)
            pushSession2.isCompleted = true
            
            // Create sample exercise sets for the sessions
            if let benchPress = pushSplit.exercisesArray.first(where: { $0.wrappedName.contains("Bench Press") }) {
                // Two weeks ago session
                _ = createExerciseSet(exercise: benchPress, session: pushSession1, weight: 135, reps: 10, setOrder: 1, date: twoWeeksAgo, context: context)
                _ = createExerciseSet(exercise: benchPress, session: pushSession1, weight: 135, reps: 8, setOrder: 2, date: twoWeeksAgo, context: context)
                _ = createExerciseSet(exercise: benchPress, session: pushSession1, weight: 135, reps: 7, setOrder: 3, date: twoWeeksAgo, context: context)
                
                // Last week session
                _ = createExerciseSet(exercise: benchPress, session: pushSession2, weight: 145, reps: 8, setOrder: 1, date: lastWeek, context: context)
                _ = createExerciseSet(exercise: benchPress, session: pushSession2, weight: 145, reps: 7, setOrder: 2, date: lastWeek, context: context)
                _ = createExerciseSet(exercise: benchPress, session: pushSession2, weight: 145, reps: 6, setOrder: 3, date: lastWeek, context: context)
            }
            
        } catch {
            print("Error creating sample workout sessions: \(error)")
        }
    }
    
    private func getAllExerciseCount(context: NSManagedObjectContext) -> Int {
        let request: NSFetchRequest<Exercise> = Exercise.fetchRequest()
        do {
            return try context.count(for: request)
        } catch {
            return 0
        }
    }
    
    // MARK: - Widget Data Sharing
    func updateWidgetData() {
        let context = persistentContainer.viewContext
        
        // Update workout count
        let sessionRequest: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        let workoutCount = (try? context.count(for: sessionRequest)) ?? 0
        UserDefaults.standard.set(workoutCount, forKey: "widget_workout_count")
        
        // Update last workout
        sessionRequest.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)]
        sessionRequest.fetchLimit = 1
        let lastSession = try? context.fetch(sessionRequest).first
        let lastWorkout = lastSession?.workoutSplit?.wrappedName ?? "No workouts yet"
        UserDefaults.standard.set(lastWorkout, forKey: "widget_last_workout")
        
        // Update streak
        let streak = calculateWorkoutStreak()
        UserDefaults.standard.set(streak, forKey: "widget_streak")
        
        // Tell the widget to refresh
        WidgetCenter.shared.reloadAllTimelines()
        
        print("Widget data updated: \(workoutCount) workouts, streak: \(streak), last: \(lastWorkout)")
    }
    
    private func calculateWorkoutStreak() -> Int {
        let context = persistentContainer.viewContext
        let request: NSFetchRequest<WorkoutSession> = WorkoutSession.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \WorkoutSession.date, ascending: false)]
        request.fetchLimit = 30 // Look at last 30 workouts
        
        guard let sessions = try? context.fetch(request) else { return 0 }
        
        var streak = 0
        let calendar = Calendar.current
        var currentDate = calendar.startOfDay(for: Date())
        
        for session in sessions {
            guard let sessionDate = session.date else { continue }
            let sessionDay = calendar.startOfDay(for: sessionDate)
            
            if calendar.isDate(sessionDay, inSameDayAs: currentDate) {
                streak += 1
                currentDate = calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
            } else if sessionDay < currentDate {
                break
            }
        }
        
        return streak
    }
} 

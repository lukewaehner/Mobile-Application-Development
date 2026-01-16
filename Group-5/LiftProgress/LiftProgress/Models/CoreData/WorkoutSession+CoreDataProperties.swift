import Foundation
import CoreData

extension WorkoutSession {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<WorkoutSession> {
        return NSFetchRequest<WorkoutSession>(entityName: "WorkoutSession")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var date: Date?
    @NSManaged public var duration: Double
    @NSManaged public var notes: String?
    @NSManaged public var totalVolume: Double
    @NSManaged public var isCompleted: Bool
    @NSManaged public var exerciseSets: NSSet?
    @NSManaged public var workoutSplit: WorkoutSplit?
    
    public var wrappedId: UUID {
        id ?? UUID()
    }
    
    public var wrappedDate: Date {
        date ?? Date()
    }
    
    public var wrappedNotes: String {
        notes ?? ""
    }
    
    public var exerciseSetsArray: [ExerciseSet] {
        let setArray = exerciseSets as? Set<ExerciseSet> ?? []
        return setArray.sorted {
            $0.wrappedId.uuidString < $1.wrappedId.uuidString
        }
    }
    
    // Group exercise sets by exercise
    public var exerciseSetsByExercise: [Exercise: [ExerciseSet]] {
        let sets = exerciseSetsArray
        let grouped = Dictionary(grouping: sets) { $0.exercise! }
        return grouped
    }
    
    // New computed properties for analytics
    public var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    public var exerciseCount: Int {
        let sets = exerciseSetsArray
        let exercises = Set(sets.compactMap { $0.exercise })
        return exercises.count
    }
    
    public var setCount: Int {
        return exerciseSetsArray.count
    }
    
    public var averageWeightPerExercise: [String: Double] {
        let sets = exerciseSetsArray
        var results = [String: (totalWeight: Double, count: Int)]()
        
        for set in sets {
            guard let exercise = set.exercise else { continue }
            let name = exercise.wrappedName
            
            let currentResult = results[name] ?? (totalWeight: 0, count: 0)
            results[name] = (
                totalWeight: currentResult.totalWeight + set.weight,
                count: currentResult.count + 1
            )
        }
        
        var averages = [String: Double]()
        for (name, result) in results {
            averages[name] = result.totalWeight / Double(result.count)
        }
        
        return averages
    }
}

// MARK: Generated accessors for exerciseSets
extension WorkoutSession {

    @objc(addExerciseSetsObject:)
    @NSManaged public func addToExerciseSets(_ value: ExerciseSet)

    @objc(removeExerciseSetsObject:)
    @NSManaged public func removeFromExerciseSets(_ value: ExerciseSet)

    @objc(addExerciseSets:)
    @NSManaged public func addToExerciseSets(_ values: NSSet)

    @objc(removeExerciseSets:)
    @NSManaged public func removeFromExerciseSets(_ values: NSSet)

} 
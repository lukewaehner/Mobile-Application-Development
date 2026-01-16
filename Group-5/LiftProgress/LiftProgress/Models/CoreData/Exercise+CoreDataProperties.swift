import Foundation
import CoreData

extension Exercise {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Exercise> {
        return NSFetchRequest<Exercise>(entityName: "Exercise")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var category: String?
    @NSManaged public var notes: String?
    @NSManaged public var exerciseSets: NSSet?
    @NSManaged public var workoutSplits: NSSet?
    
    public var wrappedId: UUID {
        id ?? UUID()
    }
    
    public var wrappedName: String {
        name ?? "Unknown Exercise"
    }
    
    public var wrappedCategory: String {
        category ?? "Uncategorized"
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
    
    public var workoutSplitsArray: [WorkoutSplit] {
        let splitArray = workoutSplits as? Set<WorkoutSplit> ?? []
        return splitArray.sorted {
            $0.wrappedName < $1.wrappedName
        }
    }
    
    // Get the most recent workout data for this exercise
    public var lastWorkoutData: [ExerciseSet]? {
        let sets = exerciseSetsArray
        guard !sets.isEmpty else { return nil }
        
        // Group sets by date
        let groupedSets = Dictionary(grouping: sets) { $0.date?.startOfDay ?? Date.distantPast }
        
        // Find the most recent date
        if let mostRecentDate = groupedSets.keys.sorted(by: >).first {
            return groupedSets[mostRecentDate]?.sorted(by: { $0.setOrder < $1.setOrder })
        }
        
        return nil
    }
    
    // Get current personal record for weight
    public var personalRecordWeight: Double {
        exerciseSetsArray.max(by: { $0.weight < $1.weight })?.weight ?? 0
    }
}

// MARK: Generated accessors for exerciseSets
extension Exercise {

    @objc(addExerciseSetsObject:)
    @NSManaged public func addToExerciseSets(_ value: ExerciseSet)

    @objc(removeExerciseSetsObject:)
    @NSManaged public func removeFromExerciseSets(_ value: ExerciseSet)

    @objc(addExerciseSets:)
    @NSManaged public func addToExerciseSets(_ values: NSSet)

    @objc(removeExerciseSets:)
    @NSManaged public func removeFromExerciseSets(_ values: NSSet)

}

// MARK: Generated accessors for workoutSplits
extension Exercise {

    @objc(addWorkoutSplitsObject:)
    @NSManaged public func addToWorkoutSplits(_ value: WorkoutSplit)

    @objc(removeWorkoutSplitsObject:)
    @NSManaged public func removeFromWorkoutSplits(_ value: WorkoutSplit)

    @objc(addWorkoutSplits:)
    @NSManaged public func addToWorkoutSplits(_ values: NSSet)

    @objc(removeWorkoutSplits:)
    @NSManaged public func removeFromWorkoutSplits(_ values: NSSet)

} 
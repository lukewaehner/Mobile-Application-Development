import Foundation
import CoreData

extension WorkoutSplit {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<WorkoutSplit> {
        return NSFetchRequest<WorkoutSplit>(entityName: "WorkoutSplit")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var notes: String?
    @NSManaged public var order: Int16
    @NSManaged public var exercises: NSSet?
    @NSManaged public var workoutSessions: NSSet?
    
    public var wrappedId: UUID {
        id ?? UUID()
    }
    
    public var wrappedName: String {
        name ?? "Unknown Split"
    }
    
    public var wrappedNotes: String {
        notes ?? ""
    }
    
    public var exercisesArray: [Exercise] {
        let exerciseArray = exercises as? Set<Exercise> ?? []
        return exerciseArray.sorted {
            $0.wrappedName < $1.wrappedName
        }
    }
    
    public var workoutSessionsArray: [WorkoutSession] {
        let sessionArray = workoutSessions as? Set<WorkoutSession> ?? []
        return sessionArray.sorted {
            $0.wrappedDate > $1.wrappedDate
        }
    }
    
    public var lastWorkoutDate: Date? {
        workoutSessionsArray.first?.date
    }

}

// MARK: Generated accessors for exercises
extension WorkoutSplit {

    @objc(addExercisesObject:)
    @NSManaged public func addToExercises(_ value: Exercise)

    @objc(removeExercisesObject:)
    @NSManaged public func removeFromExercises(_ value: Exercise)

    @objc(addExercises:)
    @NSManaged public func addToExercises(_ values: NSSet)

    @objc(removeExercises:)
    @NSManaged public func removeFromExercises(_ values: NSSet)

}

// MARK: Generated accessors for workoutSessions
extension WorkoutSplit {

    @objc(addWorkoutSessionsObject:)
    @NSManaged public func addToWorkoutSessions(_ value: WorkoutSession)

    @objc(removeWorkoutSessionsObject:)
    @NSManaged public func removeFromWorkoutSessions(_ value: WorkoutSession)

    @objc(addWorkoutSessions:)
    @NSManaged public func addToWorkoutSessions(_ values: NSSet)

    @objc(removeWorkoutSessions:)
    @NSManaged public func removeFromWorkoutSessions(_ values: NSSet)

} 
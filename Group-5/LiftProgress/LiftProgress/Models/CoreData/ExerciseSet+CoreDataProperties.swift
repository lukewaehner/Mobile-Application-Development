import Foundation
import CoreData

extension ExerciseSet {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<ExerciseSet> {
        return NSFetchRequest<ExerciseSet>(entityName: "ExerciseSet")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var weight: Double
    @NSManaged public var reps: Int16
    @NSManaged public var setOrder: Int16
    @NSManaged public var notes: String?
    @NSManaged public var date: Date?
    @NSManaged public var exercise: Exercise?
    @NSManaged public var workoutSession: WorkoutSession?
    
    public var wrappedId: UUID {
        id ?? UUID()
    }
    
    public var wrappedNotes: String {
        notes ?? ""
    }
    
    public var wrappedDate: Date {
        date ?? Date()
    }
    
    // Computed properties
    public var volume: Double {
        return weight * Double(reps)
    }
    
    public var oneRepMax: Double {
        // Brzycki formula: 1RM = weight * (36 / (37 - reps))
        if reps < 1 { return 0 }
        if reps == 1 { return weight }
        return weight * (36.0 / (37.0 - Double(reps)))
    }
} 
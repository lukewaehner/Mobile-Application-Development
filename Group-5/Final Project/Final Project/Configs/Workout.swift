//
//  Workout.swift
//  Final Project
//
//  Created by Waverly Hassman on 11/11/25.
//

import Foundation

// Data structure to represent a Workout
struct Workout: Codable {
    var user: User // Which user the workout belongs to
    var date: Date // Date of workout
    var splitName: String // Workout split ("Upper", "Push", etc.)
    var splitNotes: String? // Optional notes
    var isCompleted: Bool // Completed yet? Can have uncompleted workout
    var exercises: [WorkoutExercise] // List of exercies in the workout
    var duration: TimeInterval? // Duration
    var caption: String? // Caption for workout - social feat
    var workoutPhotoURL: String? // Optional photo URL for workout image

    init(user: User, date: Date, splitName: String, splitNotes: String? = nil, isCompleted: Bool, exercises: [WorkoutExercise], duration: TimeInterval, caption: String? = nil, workoutPhotoURL: String? = nil) {
        self.user = user
        self.date = date
        self.splitName = splitName
        self.splitNotes = splitNotes
        self.isCompleted = isCompleted
        self.exercises = exercises
        self.duration = duration
        self.caption = caption
        self.workoutPhotoURL = workoutPhotoURL
    }

    // Helper to get a formatted date string
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    // Get exercise summary - shorthand display
    var exerciseSummary: String {
        let exerciseNames = exercises.map { $0.name }
        if exerciseNames.isEmpty {
            return "No exercises"
        } else if exerciseNames.count <= 3 {
            return exerciseNames.joined(separator: ", ")
        } else {
            return exerciseNames.prefix(3).joined(separator: ", ") + " +\(exerciseNames.count - 3) more"
        }
    }

    // Helper to get total sets
    var totalSets: Int {
        return exercises.reduce(0) { $0 + $1.sets.count }
    }
}

// Data structure for exercises within a workout
struct WorkoutExercise: Codable {
    var name: String // Name of exercise
    var category: String // Category (e.g. "Chest", "Legs")
    var notes: String? // Optional notes for the exercise
    var sets: [WorkoutSet] // List of sets for the exercise

    init(name: String, category: String, notes: String? = nil, sets: [WorkoutSet]) {
        self.name = name
        self.category = category
        self.notes = notes
        self.sets = sets
    }
}

// Data structure for sets within an exercise
struct WorkoutSet: Codable {
    var weight: Double
    var reps: Int
    var setOrder: Int // Which set this is (1, 2, 3, etc.)
    var notes: String?
    var date: Date

    init(weight: Double, reps: Int, setOrder: Int, notes: String? = nil, date: Date) {
        self.weight = weight
        self.reps = reps
        self.setOrder = setOrder
        self.notes = notes
        self.date = date
    }
}

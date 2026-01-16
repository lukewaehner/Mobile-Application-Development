//
//  WorkoutFirebaseManager.swift
//  Final Project
//
//  Created by Luke Waehner on 11/12/25.
//

import Foundation

// NOTE: For now all the methods are stubs, will create logic later
// Set MockWorkoutDataProvider.useMockData = true to use mock data for UI testing
class WorkoutFirebaseManager {
    static let shared = WorkoutFirebaseManager()

    private let mockProvider = MockWorkoutDataProvider.shared

    private init() {}

    // Get recent workouts for current user - home page recents
    func fetchRecentWorkouts(limit: Int = 5) async throws -> [Workout] {
        if MockWorkoutDataProvider.useMockData {
            // Return mock data sorted by date
            let allWorkouts = mockProvider.generateMockWorkouts()
            // Slice out those that are not in the limit (for display rendering)
            return Array(allWorkouts.sorted { $0.date > $1.date }.prefix(limit))
        }
        // NOTE: Implement actual Firebase fetch
        return []
    }

    // Get all workouts for current user - analytics / history
    func fetchAllWorkouts() async throws -> [Workout] {
        if MockWorkoutDataProvider.useMockData {
            // Return all mock workouts sorted by date
            return mockProvider.generateMockWorkouts().sorted { $0.date > $1.date }
        }
        // NOTE: Implement actual Firebase fetch
        return []
    }

    // Get a specific workout by ID
    func fetchWorkout(byId _: String) async throws -> Workout? {
        if MockWorkoutDataProvider.useMockData {
            // Only return first workout
            return mockProvider.generateMockWorkouts().first
        }
        // NOTE: Implement actual Firebase fetch
        return nil
    }

    // Create a new workout
    func createWorkout(_: Workout) async throws -> String {
        if MockWorkoutDataProvider.useMockData {
            // Just return a mock ID in case
            return UUID().uuidString
        }
        // NOTE: Implement actual Firebase create
        return UUID().uuidString
    }

    // Update an existing workout
    func updateWorkout(_: Workout) async throws {
        if MockWorkoutDataProvider.useMockData {
            // Just return nothing
            return
        }
        // NOTE: Implement actual Firebase update
    }

    // Delete a workout by Id
    func deleteWorkout(workoutId _: String) async throws {
        if MockWorkoutDataProvider.useMockData {
            // Just return nothing
            return
        }
        // NOTE: Implement actual Firebase delete
    }

    // Search workouts w/ q string
    func searchWorkouts(query: String) async throws -> [Workout] {
        if MockWorkoutDataProvider.useMockData {
            // Replicates search logic within mock data
            return mockProvider.searchMockWorkouts(query: query)
        }
        // NOTE: Implement actual Firebase search
        return []
    }
}

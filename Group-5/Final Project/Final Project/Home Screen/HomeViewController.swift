//
//  HomeViewController.swift
//  Final Project
//
//  Created by Luke Waehner on 11/11/25.
//

import UIKit

class HomeViewController: UIViewController {
    let homeView = HomeView()

    private let firebaseManager = WorkoutFirebaseManager.shared

    override func loadView() {
        view = homeView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        loadRecentWorkouts()

        // Setup observer to track changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(workoutDataChanged),
            name: NSNotification.Name("workoutDataChanged"),
            object: nil
        )

        // Push login page on profile button press
        homeView.profileButton.addTarget(self, action: #selector(goToUserSettingsPage), for: .touchUpInside)
    }

    // NOTE: Swap to a user settings page down the line
    @objc private func goToUserSettingsPage() {
        let userSettingsPage = RegisterViewController()

        navigationController?.pushViewController(userSettingsPage, animated: true)
    }

    @objc private func workoutDataChanged() {
        loadRecentWorkouts()
    }

    // Get 5 most recent workouts for display
    private func loadRecentWorkouts() {
        Task { @MainActor [weak self] in
            do {
                let workouts = try await self?.firebaseManager.fetchRecentWorkouts(limit: 5)
                self?.displayWorkouts(workouts?.filter { $0.isCompleted } ?? [])
            } catch {
                print("Error fetching recent workouts: \(error)")
            }
        }
    }

    // Create a WorkoutCard for each item
    private func displayWorkouts(_ workouts: [Workout]) {
        homeView.clearWorkoutCards()

        for (index, workout) in workouts.enumerated() {
            let card = WorkoutCardView()
            card.configure(from: workout, showEditButton: true)
            card.onEdit = { [] in
                // NOTE: Change if we want editing on home screen?
            }
            homeView.addWorkoutCard(card)

            // Add dividers between cards except after last one
            if (index < workouts.count - 1){
                let divider = DividerView()
                homeView.addDivider(divider)
            }
        }
    }
}

//
//  WorkoutHistoryViewController.swift
//  Final Project
//
//  Created by Luke Waehner on 11/12/25.
//

import UIKit

class WorkoutHistoryViewController: UIViewController {
    let workoutHistoryView = WorkoutHistoryView()
    var completedWorkouts: [Workout] = []
    var filteredWorkouts: [Workout] = []
    var selectedWorkout: Workout?
    private let firebaseManager = WorkoutFirebaseManager.shared

    override func loadView() {
        view = workoutHistoryView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationController?.navigationBar.prefersLargeTitles = true
        title = "History"

        // Search bar + table view asetup
        workoutHistoryView.searchBar.delegate = self
        workoutHistoryView.tableView.delegate = self
        workoutHistoryView.tableView.dataSource = self
        workoutHistoryView.tableView.register(
            WorkoutHistoryTableViewCell.self, forCellReuseIdentifier: "WorkoutHistoryCell")
        workoutHistoryView.tableView.rowHeight = UITableView.automaticDimension
        workoutHistoryView.tableView.estimatedRowHeight = 150

        // Load workouts
        loadWorkouts()

        // Setup observer to track changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(workoutDataChanged),
            name: NSNotification.Name("workoutDataChanged"),
            object: nil
        )
    }

    // Reload workouts when data changes
    @objc private func workoutDataChanged() {
        loadWorkouts()
    }

    // Load workouts from Firebase
    private func loadWorkouts() {
        Task { @MainActor [weak self] in
            do {
                let workouts = try await self?.firebaseManager.fetchAllWorkouts()
                self?.completedWorkouts = workouts?.filter { $0.isCompleted } ?? []
                self?.completedWorkouts.sort { $0.date > $1.date }
                self?.filteredWorkouts = self?.completedWorkouts ?? []
                self?.workoutHistoryView.tableView.reloadData()
                self?.updateEmptyState()
            } catch {
                print("Error fetching workouts: \(error)")
            }
        }
    }

    // Filter workouts by search text
    private func filterWorkouts(searchText: String) {
        if searchText.isEmpty {
            filteredWorkouts = completedWorkouts
            workoutHistoryView.tableView.reloadData()
            updateEmptyState()
        } else {
            Task { @MainActor [weak self] in
                do {
                    let workouts = try await self?.firebaseManager.searchWorkouts(query: searchText)
                    self?.filteredWorkouts = workouts?.filter { $0.isCompleted } ?? []
                    self?.updateEmptyState()
                } catch {
                    print("Error searching workouts: \(error)")
                }
                self?.workoutHistoryView.tableView.reloadData()
            }
        }
    }

    // Swap between empty state and table view
    private func updateEmptyState() {
        workoutHistoryView.emptyStateView.isHidden = !filteredWorkouts.isEmpty
        workoutHistoryView.tableView.isHidden = filteredWorkouts.isEmpty
    }

    // Format duration for display
    private func formatDuration(_ seconds: TimeInterval?) -> String {
        guard let seconds = seconds else {
            return "N/A"
        }
        let hours = Int(seconds) / 3600
        let minutes = (Int(seconds) % 3600) / 60

        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}

// Search bar delegate
extension WorkoutHistoryViewController: UISearchBarDelegate {
    func searchBar(_: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // Default display all completed
            filteredWorkouts = completedWorkouts
            // Reload table view
            workoutHistoryView.tableView.reloadData()
            updateEmptyState()
        } else {
            // Filter workouts by searched text
            filterWorkouts(searchText: searchText)
        }
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// Table view delegate and data source
extension WorkoutHistoryViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_: UITableView, numberOfRowsInSection _: Int) -> Int {
        return filteredWorkouts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell =
            tableView.dequeueReusableCell(withIdentifier: "WorkoutHistoryCell", for: indexPath)
            as! WorkoutHistoryTableViewCell
        let workout = filteredWorkouts[indexPath.row]
        cell.configure(with: workout, durationFormatter: formatDuration)
        cell.onEdit = { [weak self] in
            self?.handleEditWorkout(workout)
        }
        return cell
    }

    private func handleEditWorkout(_ workout: Workout) {
        selectedWorkout = workout
    }

    // Update workout in Firebase
    func updateWorkout(_ workout: Workout) {
        Task { @MainActor [weak self] in
            do {
                try await self?.firebaseManager.updateWorkout(workout)
                NotificationCenter.default.post(
                    name: NSNotification.Name("workoutDataChanged"), object: nil)
            } catch {
                print("Error updating workout: \(error)")
            }
        }
    }

    // Delete workout from Firebase
    func deleteWorkout(workoutId: String) {
        Task { @MainActor [weak self] in
            do {
                try await self?.firebaseManager.deleteWorkout(workoutId: workoutId)
                NotificationCenter.default.post(
                    name: NSNotification.Name("workoutDataChanged"), object: nil)
            } catch {
                print("Error deleting workout: \(error)")
            }
        }
    }
}

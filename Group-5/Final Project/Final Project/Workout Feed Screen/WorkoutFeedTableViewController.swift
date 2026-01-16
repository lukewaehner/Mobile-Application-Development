//
//  WorkoutFeedTableViewController.swift
//  Final Project
//
//  Created by Waverly Hassman on 11/11/25.
//
import UIKit

extension WorkoutFeedViewController: UITableViewDelegate, UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return workouts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell =
            tableView.dequeueReusableCell(withIdentifier: "WorkoutFeedCell", for: indexPath)
            as! WorkoutFeedTableViewCell
        let workout = workouts[indexPath.row]
        cell.configure(with: workout)
        cell.selectionStyle = .none
        return cell
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath)
        -> CGFloat
    {
        return 400
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Handle workout selection (navigate to detail view, etc.)
        let workout = workouts[indexPath.row]
        print("Selected workout: \(workout.splitName)")
    }
}

//
//  WorkoutFeedViewController.swift
//  Final Project
//
//  Created by Waverly Hassman on 11/11/25.
//

import UIKit

class WorkoutFeedViewController: UIViewController {

    let workoutFeedView = WorkoutFeedView()
    var workouts: [Workout] = []

    override func loadView() {
        view = workoutFeedView
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationController?.navigationBar.prefersLargeTitles = true
        title = "Feed"

        // Setup table view
        workoutFeedView.workoutFeedTable.delegate = self
        workoutFeedView.workoutFeedTable.dataSource = self
    }
}

//
//  AnalyticsDashboardViewController.swift
//  Final Project
//
//  Created by Andrew Kenny on 11/13/25.
//
import UIKit
class AnalyticsViewController: UIViewController {
    private let analyticsView = AnalyticsDashboardView()

    override func loadView() {
        view = analyticsView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.prefersLargeTitles = true
        title = "Analytics"
    }

}

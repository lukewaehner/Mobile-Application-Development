//
//  AnalyticsDashboardView.swift
//  Final Project
//
//  Created by Andrew Kenny on 11/13/25.
//
import UIKit
class AnalyticsDashboardView: UIView {

    // MARK: - Subviews

    let filterControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["1D", "1W", "1M", "1Y"])
        control.selectedSegmentIndex = 1
        return control
    }()

    private let scrollView = UIScrollView()
    private let contentStackView: UIStackView = {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 12
        return stack
    }()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupLayout()
        setupCards()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
        setupLayout()
        setupCards()
    }

    // MARK: - Setup

    private func setupView() {
        backgroundColor = .systemBackground

        addSubview(filterControl)
        addSubview(scrollView)
        scrollView.addSubview(contentStackView)

        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = true
    }

    private func setupLayout() {
        filterControl.translatesAutoresizingMaskIntoConstraints = false
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            filterControl.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 12),
            filterControl.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            filterControl.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            scrollView.topAnchor.constraint(equalTo: filterControl.bottomAnchor, constant: 12),
            scrollView.leadingAnchor.constraint(equalTo: leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -12),

            contentStackView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -32)
        ])
    }

    private func setupCards() {
        // Helper to create a row with two cards
        func makeRow(leftTitle: String, rightTitle: String) -> UIStackView {
            let row = UIStackView()
            row.axis = .horizontal
            row.distribution = .fillEqually
            row.spacing = 12

            let leftCard = StatCardView(title: leftTitle)
            let rightCard = StatCardView(title: rightTitle)

            row.addArrangedSubview(leftCard)
            row.addArrangedSubview(rightCard)

            return row
        }

        // Rows of 2 cards
        let row1 = makeRow(leftTitle: "Total Volume", rightTitle: "Workouts")
        let row2 = makeRow(leftTitle: "Avg Duration", rightTitle: "Total Sets")
        let row3 = makeRow(leftTitle: "Best Volume Day", rightTitle: "Consistency")
        let row4 = makeRow(leftTitle: "Avg Sets/Workout", rightTitle: "Most Active Day")

        // Full-width cards
        let volumeCard = StatCardView(title: "Volume")
        let durationCard = StatCardView(title: "Workout Duration")
        let frequencyCard = StatCardView(title: "Workout Frequency")

        // Add to vertical stack
        [row1, row2, row3, row4,
         volumeCard, durationCard, frequencyCard].forEach {
            contentStackView.addArrangedSubview($0)
        }
    }
}

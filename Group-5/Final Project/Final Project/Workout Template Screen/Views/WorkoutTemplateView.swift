//
//  WorkoutTemplateView.swift
//  Final Project
//
//  Created by Andrew Kenny on 11/13/25.
//
import UIKit
class WorkoutTemplatesView: UIView {

    // Stored templates section
    let templatesTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Workout Templates"
        label.font = .preferredFont(forTextStyle: .headline)
        return label
    }()

    let templatesContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.6)
        view.layer.cornerRadius = 12
        view.layer.masksToBounds = true
        return view
    }()

    let createTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Create Template"
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    let createButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("New Template", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        return button
    }()

    let templateFormView = WorkoutTemplateFormView()

    // MARK: - Init

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
        setupLayout()
    }


    private func setupView() {
        backgroundColor = .systemBackground

        addSubview(templatesTitleLabel)
        addSubview(templatesContainerView)

        addSubview(createTitleLabel)
        addSubview(createButton)
        addSubview(templateFormView)

        // Optional: start with form hidden if you want to show it on button tap
        // templateFormView.isHidden = true
    }

    private func setupLayout() {
        templatesTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        templatesContainerView.translatesAutoresizingMaskIntoConstraints = false
        createTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        createButton.translatesAutoresizingMaskIntoConstraints = false
        templateFormView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            templatesTitleLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            templatesTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            templatesTitleLabel.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -16),

            templatesContainerView.topAnchor.constraint(equalTo: templatesTitleLabel.bottomAnchor, constant: 8),
            templatesContainerView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            templatesContainerView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            templatesContainerView.heightAnchor.constraint(equalToConstant: 200),

            createTitleLabel.topAnchor.constraint(equalTo: templatesContainerView.bottomAnchor, constant: 24),
            createTitleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),

            createButton.centerYAnchor.constraint(equalTo: createTitleLabel.centerYAnchor),
            createButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),

            templateFormView.topAnchor.constraint(equalTo: createTitleLabel.bottomAnchor, constant: 12),
            templateFormView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            templateFormView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            templateFormView.heightAnchor.constraint(greaterThanOrEqualToConstant: 130)
        ])
    }
}

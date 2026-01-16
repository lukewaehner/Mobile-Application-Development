//
//  WorkoutFeedTableViewCell.swift
//  Final Project
//
//  Created by Waverly Hassman on 11/11/25.
//

import UIKit

class WorkoutFeedTableViewCell: UITableViewCell {
    var wrapperCellView: UIView!
    var profileImageView: UIImageView!
    var userNameLabel: UILabel!
    var dateLabel: UILabel!
    var workoutPhotoView: UIImageView!
    var splitNameLabel: UILabel!
    var exerciseSummaryLabel: UILabel!
    var captionLabel: UILabel!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        setupWrapperCellView()
        setupProfileImageView()
        setupUserNameLabel()
        setupDateLabel()
        setupWorkoutPhotoView()
        setupSplitNameLabel()
        setupExerciseSummaryLabel()
        setupCaptionLabel()

        initConstraints()
    }

    func setupWrapperCellView() {
        wrapperCellView = UIView()
        wrapperCellView.backgroundColor = .white
        wrapperCellView.layer.cornerRadius = 8.0
        wrapperCellView.layer.shadowColor = UIColor.gray.cgColor
        wrapperCellView.layer.shadowOffset = .zero
        wrapperCellView.layer.shadowRadius = 4.0
        wrapperCellView.layer.shadowOpacity = 0.4
        wrapperCellView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(wrapperCellView)
    }

    func setupProfileImageView() {
        profileImageView = UIImageView()
        profileImageView.contentMode = .scaleAspectFill
        profileImageView.clipsToBounds = true
        profileImageView.layer.cornerRadius = 20
        profileImageView.backgroundColor = .systemGray5
        profileImageView.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(profileImageView)
    }

    func setupUserNameLabel() {
        userNameLabel = UILabel()
        userNameLabel.font = Design.Typog.body
        userNameLabel.textColor = .black
        userNameLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(userNameLabel)
    }

    func setupDateLabel() {
        dateLabel = UILabel()
        dateLabel.font = Design.Typog.subtext
        dateLabel.textColor = .systemGray
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(dateLabel)
    }

    func setupWorkoutPhotoView() {
        workoutPhotoView = UIImageView()
        workoutPhotoView.contentMode = .scaleAspectFill
        workoutPhotoView.clipsToBounds = true
        workoutPhotoView.layer.cornerRadius = 8.0
        workoutPhotoView.backgroundColor = .systemGray6
        workoutPhotoView.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(workoutPhotoView)
    }

    func setupSplitNameLabel() {
        splitNameLabel = UILabel()
        splitNameLabel.font = Design.Typog.title
        splitNameLabel.textColor = .black
        splitNameLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(splitNameLabel)
    }

    func setupExerciseSummaryLabel() {
        exerciseSummaryLabel = UILabel()
        exerciseSummaryLabel.font = Design.Typog.body
        exerciseSummaryLabel.textColor = .systemGray
        exerciseSummaryLabel.numberOfLines = 2
        exerciseSummaryLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(exerciseSummaryLabel)
    }

    func setupCaptionLabel() {
        captionLabel = UILabel()
        captionLabel.font = Design.Typog.body
        captionLabel.textColor = .darkGray
        captionLabel.numberOfLines = 0
        captionLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(captionLabel)
    }

    func initConstraints() {
        let gap: CGFloat = Design.Space.xs

        NSLayoutConstraint.activate([
            // Wrapper cell view
            wrapperCellView.topAnchor.constraint(equalTo: topAnchor, constant: gap),
            wrapperCellView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: gap),
            wrapperCellView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -gap),
            wrapperCellView.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -gap),

            // Profile image (top left)
            profileImageView.topAnchor.constraint(equalTo: wrapperCellView.topAnchor, constant: Design.Space.sm),
            profileImageView.leadingAnchor.constraint(equalTo: wrapperCellView.leadingAnchor, constant: Design.Space.sm),
            profileImageView.widthAnchor.constraint(equalToConstant: 40),
            profileImageView.heightAnchor.constraint(equalToConstant: 40),

            // User name (next to profile image)
            userNameLabel.topAnchor.constraint(equalTo: profileImageView.topAnchor),
            userNameLabel.leadingAnchor.constraint(equalTo: profileImageView.trailingAnchor, constant: Design.Space.sm),
            userNameLabel.trailingAnchor.constraint(equalTo: wrapperCellView.trailingAnchor, constant: -Design.Space.sm),

            // Date label (below user name)
            dateLabel.topAnchor.constraint(equalTo: userNameLabel.bottomAnchor, constant: 2),
            dateLabel.leadingAnchor.constraint(equalTo: userNameLabel.leadingAnchor),
            dateLabel.trailingAnchor.constraint(equalTo: userNameLabel.trailingAnchor),

            // Workout photo (below profile section)
            workoutPhotoView.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: Design.Space.sm),
            workoutPhotoView.leadingAnchor.constraint(equalTo: wrapperCellView.leadingAnchor, constant: Design.Space.sm),
            workoutPhotoView.trailingAnchor.constraint(equalTo: wrapperCellView.trailingAnchor, constant: -Design.Space.sm),
            workoutPhotoView.heightAnchor.constraint(equalToConstant: 200),

            // Split name (below workout photo)
            splitNameLabel.topAnchor.constraint(equalTo: workoutPhotoView.bottomAnchor, constant: Design.Space.sm),
            splitNameLabel.leadingAnchor.constraint(equalTo: wrapperCellView.leadingAnchor, constant: Design.Space.sm),
            splitNameLabel.trailingAnchor.constraint(equalTo: wrapperCellView.trailingAnchor, constant: -Design.Space.sm),

            // Exercise summary (below split name)
            exerciseSummaryLabel.topAnchor.constraint(equalTo: splitNameLabel.bottomAnchor, constant: Design.Space.xs),
            exerciseSummaryLabel.leadingAnchor.constraint(equalTo: splitNameLabel.leadingAnchor),
            exerciseSummaryLabel.trailingAnchor.constraint(equalTo: splitNameLabel.trailingAnchor),

            // Caption (below exercise summary)
            captionLabel.topAnchor.constraint(equalTo: exerciseSummaryLabel.bottomAnchor, constant: Design.Space.sm),
            captionLabel.leadingAnchor.constraint(equalTo: splitNameLabel.leadingAnchor),
            captionLabel.trailingAnchor.constraint(equalTo: splitNameLabel.trailingAnchor),
            captionLabel.bottomAnchor.constraint(equalTo: wrapperCellView.bottomAnchor, constant: -Design.Space.sm),
        ])
    }

    // Configure cell with workout data
    func configure(with workout: Workout) {
        userNameLabel.text = workout.user.name
        dateLabel.text = workout.formattedDate
        splitNameLabel.text = workout.splitName
        exerciseSummaryLabel.text = "\(workout.totalSets) sets • \(workout.exerciseSummary)"
        captionLabel.text = workout.caption ?? ""

        // Load profile image
        if let profilePhotoURL = workout.user.profilePhotoURL,
           let url = URL(string: profilePhotoURL)
        {
            loadImage(from: url, into: profileImageView)
        } else {
            profileImageView.image = UIImage(systemName: "person.circle.fill")
            profileImageView.tintColor = .systemGray3
        }

        // Load workout photo
        if let workoutPhotoURL = workout.workoutPhotoURL,
           let url = URL(string: workoutPhotoURL)
        {
            loadImage(from: url, into: workoutPhotoView)
        } else {
            workoutPhotoView.image = UIImage(systemName: "dumbbell.fill")
            workoutPhotoView.tintColor = .systemGray4
        }
    }

    // Simple image loading helper
    private func loadImage(from url: URL, into imageView: UIImageView) {
        Task { @MainActor in
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                imageView.image = UIImage(data: data)
            } catch {
                // NOTE: Figure how to handle later
            }
        }
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

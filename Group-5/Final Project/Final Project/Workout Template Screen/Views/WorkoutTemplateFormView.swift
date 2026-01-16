import UIKit

final class WorkoutTemplateFormView: UIView {

    let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Create Template"
        label.font = .preferredFont(forTextStyle: .headline)
        return label
    }()

    let nameLabel: UILabel = {
        let label = UILabel()
        label.text = "Template Name"
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    let nameTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = "Push Day, Upper Body, etc."
        return tf
    }()

    let notesLabel: UILabel = {
        let label = UILabel()
        label.text = "Notes"
        label.font = .preferredFont(forTextStyle: .subheadline)
        return label
    }()

    let notesTextField: UITextField = {
        let tf = UITextField()
        tf.borderStyle = .roundedRect
        tf.placeholder = "Optional description"
        return tf
    }()

    let addExercisesButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Add Exercises", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 16, weight: .semibold)
        button.setTitleColor(.white, for: .normal)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 10
        button.contentEdgeInsets = UIEdgeInsets(top: 10, left: 16, bottom: 10, right: 16)
        return button
    }()

    let exercisesSummaryLabel: UILabel = {
        let label = UILabel()
        label.text = "0 exercises added"
        label.font = .systemFont(ofSize: 12)
        label.textColor = .secondaryLabel
        return label
    }()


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
        backgroundColor = .secondarySystemBackground
        layer.cornerRadius = 12
        layer.masksToBounds = true
    }

    private func setupLayout() {
        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            nameLabel,
            nameTextField,
            notesLabel,
            notesTextField,
            addExercisesButton,
            exercisesSummaryLabel
        ])
        stack.axis = .vertical
        stack.spacing = 8
        stack.alignment = .fill

        addSubview(stack)
        stack.translatesAutoresizingMaskIntoConstraints = false
        addExercisesButton.heightAnchor.constraint(greaterThanOrEqualToConstant: 44).isActive = true

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16)
        ])
    }

    func updateExercisesSummary(count: Int) {
        exercisesSummaryLabel.text = "\(count) exercise\(count == 1 ? "" : "s") added"
    }
}

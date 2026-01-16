import UIKit

class ExerciseSelectionView: UIView {
    var exercisesTableView: ExercisesTableView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupExercisesTableView()
        // add constraints with your title + button
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupExercisesTableView()
    }

    func setupExercisesTableView() {
        exercisesTableView = ExercisesTableView()
        exercisesTableView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(exercisesTableView)
        // layout relative to title / add button
    }
}

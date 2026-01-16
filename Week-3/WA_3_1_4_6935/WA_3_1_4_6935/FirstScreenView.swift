//
//  FirstScreenView.swift
//  WA_3_1_4_6935
//
//  Created by Luke Waehner on 9/25/25.
//

import UIKit

class FirstScreenView: UIView {

    // Row 1
    var button1: UIButton!

    // Row 2
    var textField1: UITextField!
    var textField2: UITextField!

    // Row 3
    var label1: UILabel!

    // Row 4
    var textField3: UITextField!
    var textField4: UITextField!

    // Row 5
    var button2: UIButton!

    // Spacing
    var globalSize: CGFloat = 24.0
    var marginSize: CGFloat = 32.0
    var rowGapSize: CGFloat = 48.0

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white
        initVariables()
        initConstraints()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Mass init variables
    func initVariables() {
        // Buttons
        button1 = setUpButton()
        button2 = setUpButton()

        // TextFields
        textField1 = setUpTextField()
        textField2 = setUpTextField()

        textField3 = setUpTextField()
        textField4 = setUpTextField()

        // Label
        label1 = setUpLabel()

        // Add to view
        self.addSubview(button1)

        self.addSubview(textField1)
        self.addSubview(textField2)

        self.addSubview(label1)

        self.addSubview(textField3)
        self.addSubview(textField4)

        self.addSubview(button2)
    }

    // MARK: Setup Variable Functions
    func setUpButton() -> UIButton {
        let retButton = UIButton(type: .system)
        retButton.translatesAutoresizingMaskIntoConstraints = false
        retButton.setTitle("Button", for: .normal)
        retButton.titleLabel?.font = UIFont.systemFont(ofSize: globalSize)
        return retButton
    }

    func setUpLabel() -> UILabel {
        let retLabel = UILabel()
        retLabel.translatesAutoresizingMaskIntoConstraints = false
        retLabel.text = "Label"
        retLabel.font = UIFont.systemFont(ofSize: globalSize)
        return retLabel
    }

    func setUpTextField() -> UITextField {
        let retTextField = UITextField()
        retTextField.translatesAutoresizingMaskIntoConstraints = false
        retTextField.placeholder = "Aa"
        retTextField.borderStyle = .roundedRect
        return retTextField
    }

    func initConstraints() {
        let innerGap = marginSize / 2.0
        NSLayoutConstraint.activate([
            button1.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: (2 * rowGapSize)
            ),
            button1.centerXAnchor.constraint(
                equalTo: safeAreaLayoutGuide.centerXAnchor
            ),

            // MARK: Row 2
            textField1.topAnchor.constraint(
                equalTo: button1.bottomAnchor,
                constant: (2 * rowGapSize)
            ),
            textField1.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: marginSize
            ),
            textField1.widthAnchor.constraint(equalToConstant: 48),
            textField2.centerYAnchor.constraint(equalTo: textField1.centerYAnchor),
            textField2.leadingAnchor.constraint(equalTo: textField1.trailingAnchor, constant: innerGap),
            textField2.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -marginSize),
            
            // MARK: Row 3
            label1.topAnchor.constraint(equalTo: textField1.bottomAnchor, constant: (rowGapSize)),
            label1.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            
            
            // MARK: Row 4
            // Push it up from bottom button
            textField3.topAnchor.constraint(equalTo: label1.topAnchor, constant: (6*rowGapSize)),
            // Give left side margin
            textField3.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: marginSize),
            // Set width
            textField4.widthAnchor.constraint(equalToConstant: 48),
            // Give right side margin
            textField4.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -marginSize),
            // Set equal to the left side that fills
            textField4.centerYAnchor.constraint(equalTo: textField3.centerYAnchor),
            // Fill the left side
            textField3.trailingAnchor.constraint(equalTo: textField4.leadingAnchor, constant: -innerGap),
            
            // MARK: Row 5
            button2.topAnchor.constraint(equalTo: textField3.bottomAnchor, constant: rowGapSize),
            button2.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
        ])
    }
}

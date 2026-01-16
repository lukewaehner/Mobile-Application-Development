//
//  FirstScreenView.swift
//  WA_3_1_3_6935
//
//  Created by Luke Waehner on 9/25/25.
//

import UIKit

class FirstScreenView: UIView {

    // Row 1
    var textField1: UITextField!

    // Row 2
    var label1: UILabel!
    var label2: UILabel!
    var label3: UILabel!

    // Half Helix:
    var button1: UIButton!
    var button2: UIButton!
    var button3: UIButton!
    var button4: UIButton!
    var button5: UIButton!

    // Row 4:
    var label4: UILabel!

    // Row 5:
    var button6: UIButton!
    var textField2: UITextField!

    var globalSize: CGFloat = 24.0
    var marginSize: CGFloat = 32.0
    var rowGapSize: CGFloat = 24.0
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
        textField1 = UITextField()
        textField1.placeholder = "Aa"
        textField1.borderStyle = .roundedRect
        textField1.translatesAutoresizingMaskIntoConstraints = false

        label1 = setUpLabel()
        label2 = setUpLabel()
        label3 = setUpLabel()

        // Half Helix:
        button1 = setUpButton()
        button2 = setUpButton()
        button3 = setUpButton()
        button4 = setUpButton()
        button5 = setUpButton()

        // Row 4:
        label4 = setUpLabel()

        // Row 5:
        button6 = setUpButton()

        textField2 = UITextField()
        textField2.placeholder = "Aa"
        textField2.borderStyle = .roundedRect
        textField2.translatesAutoresizingMaskIntoConstraints = false

        self.addSubview(textField1)
        self.addSubview(label1)
        self.addSubview(label2)
        self.addSubview(label3)
        self.addSubview(button1)
        self.addSubview(button2)
        self.addSubview(button3)
        self.addSubview(button4)
        self.addSubview(button5)
        self.addSubview(label4)
        self.addSubview(button6)
        self.addSubview(textField2)
    }

    // MARK: Setup Variable Functions
    func setUpButton() -> UIButton {
        let buttonRet = UIButton(type: .system)
        buttonRet.translatesAutoresizingMaskIntoConstraints = false
        buttonRet.setTitle("Button", for: .normal)
        buttonRet.titleLabel?.font = UIFont.systemFont(ofSize: 24)
        return buttonRet
    }

    func setUpLabel() -> UILabel {
        let labelRet = UILabel()
        labelRet.text = "Label"
        labelRet.translatesAutoresizingMaskIntoConstraints = false
        labelRet.font = UIFont.systemFont(ofSize: 24)
        return labelRet
    }

    func initConstraints() {
        NSLayoutConstraint.activate([
            // MARK: Row 1
            // Text field is <rowGapSize> from the top
            // And <<marginSize>> spacing on both sides
            textField1.topAnchor.constraint(
                equalTo: safeAreaLayoutGuide.topAnchor,
                constant: rowGapSize
            ),
            textField1.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: marginSize
            ),
            textField1.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -marginSize
            ),

            // MARK: Row 2 - Triple label
            // gap size from the top
            label1.topAnchor.constraint(
                equalTo: textField1.bottomAnchor,
                constant: rowGapSize
            ),
            // leading anchor = margin size
            label1.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: marginSize
            ),
            // centerY to label 1
            label2.centerYAnchor.constraint(equalTo: label1.centerYAnchor),
            // centerX to screen
            label2.centerXAnchor.constraint(
                equalTo: safeAreaLayoutGuide.centerXAnchor
            ),
            // centerY to label 1
            label3.centerYAnchor.constraint(equalTo: label1.centerYAnchor),
            // right side margin set
            label3.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -marginSize
            ),

            // MARK: Half helix - 5 Buttons
            // This row starts twice as far (it looks bigger in the wireframe)
            button1.topAnchor.constraint(
                equalTo: label1.bottomAnchor,
                constant: (2.0 * rowGapSize)
            ),
            // Same margin as always
            button1.leadingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.leadingAnchor,
                constant: marginSize
            ),

            // Center to the button above
            button2.topAnchor.constraint(
                equalTo: button1.bottomAnchor,
                constant: rowGapSize
            ),
            button2.centerXAnchor.constraint(equalTo: button1.centerXAnchor),

            // Centered lone button
            button3.topAnchor.constraint(
                equalTo: button2.bottomAnchor,
                constant: (2.0 * rowGapSize)
            ),
            button3.centerXAnchor.constraint(
                equalTo: safeAreaLayoutGuide.centerXAnchor
            ),

            // same idea but on the right
            button4.topAnchor.constraint(
                equalTo: button3.bottomAnchor,
                constant: (2.0 * rowGapSize)
            ),
            // Same margin as always
            button4.trailingAnchor.constraint(
                equalTo: safeAreaLayoutGuide.trailingAnchor,
                constant: -marginSize
            ),

            // Center to the button above
            button5.topAnchor.constraint(
                equalTo: button4.bottomAnchor,
                constant: rowGapSize
            ),
            button5.centerXAnchor.constraint(equalTo: button4.centerXAnchor),

            // MARK: ROW 4
            // row gapping
            label4.topAnchor.constraint(
                equalTo: button5.bottomAnchor,
                constant: (2*rowGapSize)
            ),
            // center it
            label4.centerXAnchor.constraint(
                equalTo: safeAreaLayoutGuide.centerXAnchor
            ),

            // MARK: Row 5
            button6.topAnchor.constraint(
                equalTo: label4.bottomAnchor,
                constant: (2*rowGapSize)
            ),
            button6.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: (marginSize)),
            button6.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            textField2.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -marginSize),
            textField2.centerYAnchor.constraint(equalTo: button6.centerYAnchor),
            textField2.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor)

        ])
    }
}

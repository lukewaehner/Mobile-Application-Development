//
//  FirstScreenView.swift
//  WA_3_1_1_6935
//
//  Created by Luke Waehner on 9/23/25.
//

import UIKit

class FirstScreenView: UIView {

    // Row 1
    var label1: UILabel!
    var textField1: UITextField!

    // Row 2
    var button1: UIButton!

    // Row 3
    var textField2: UITextField!
    var textField3: UITextField!

    // Row 4
    var button2: UIButton!

    // Row 5
    var textField4: UITextField!

    var rowSpacing: CGFloat = (64)

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white

        setupRow1()
        setupRow2()
        setupRow3()
        setupRow4()
        setupRow5()
        initConstraints()

    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Setup Variable Functions
    func setupRow1() {
        label1 = UILabel()
        label1.text = "Label"
        label1.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(label1)
        textField1 = UITextField()
        textField1.placeholder = "Aa"
        textField1.borderStyle = .roundedRect
        textField1.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(textField1)
    }

    func setupRow2() {
        button1 = UIButton(type: .system)
        button1.setTitle("Button", for: .normal)
        button1.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(button1)
    }

    func setupRow3() {
        textField2 = UITextField()
        textField2.placeholder = "Aa"
        textField2.borderStyle = .roundedRect
        textField2.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(textField2)

        textField3 = UITextField()
        textField3.placeholder = "Aa"
        textField3.borderStyle = .roundedRect
        textField3.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(textField3)
    }

    func setupRow4() {
        button2 = UIButton(type: .system)
        button2.setTitle("Button", for: .normal)
        button2.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(button2)
    }

    func setupRow5() {
        textField4 = UITextField()
        textField4.placeholder = "Aa"
        textField4.borderStyle = .roundedRect
        textField4.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(textField4)
    }

    func initConstraints() {
        NSLayoutConstraint.activate(
            [
                // MARK: Row 1:
                // Set the textField to be 32 pts from the top of safe area
                textField1.topAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.topAnchor,
                    constant: 32
                ),

                // 16 from left
                textField1.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: 16
                ),

                // label = textField height
                label1.centerYAnchor.constraint(
                    equalTo: textField1.centerYAnchor
                ),
                
                // MARK: Trying this
                label1.widthAnchor.constraint(equalToConstant: 80),


                // 16 from right
                label1.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -16
                ),

                // MARK: This does not do anything for some reason. I will try setting a fixed width.
                // Expand text field to take all rest of space
                textField1.trailingAnchor.constraint(
                    equalTo: label1.leadingAnchor,
                    constant: -16
                ),

                // MARK: Row 2:
                // 32 from bottom of row 1 (can chane later)
                button1.topAnchor.constraint(
                    equalTo: textField1.bottomAnchor,
                    constant: rowSpacing  // row spacing
                ),
                // center it
                button1.centerXAnchor.constraint(equalTo: self.centerXAnchor),

                // MARK: Row 3:
                textField2.topAnchor.constraint(
                    equalTo: button1.bottomAnchor,
                    constant: rowSpacing
                ),
                textField2.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: 24
                ),

                textField3.centerYAnchor.constraint(
                    equalTo: textField2.centerYAnchor
                ),
                textField3.trailingAnchor.constraint(
                    equalTo: self.trailingAnchor,
                    constant: -24
                ),
                textField3.widthAnchor.constraint(equalToConstant: 64),
                textField2.trailingAnchor.constraint(
                    equalTo: textField3.leadingAnchor,
                    constant: -8
                ),

                // Row 4:
                button2.topAnchor.constraint(
                    equalTo: textField3.bottomAnchor,
                    constant: rowSpacing
                ),
                button2.trailingAnchor.constraint(
                    equalTo: self.trailingAnchor,
                    constant: -24
                ),

                // Row 5:
                textField4.topAnchor.constraint(
                    equalTo: button2.bottomAnchor,
                    constant: rowSpacing
                ),
                textField4.leadingAnchor.constraint(
                    equalTo: self.leadingAnchor,
                    constant: 24
                ),
                textField4.trailingAnchor.constraint(
                    equalTo: self.trailingAnchor,
                    constant: -24
                ),
            ])
    }

}

//
//  DisplayScreenView.swift
//  App10
//
//  Created by Luke Waehner on 10/16/25.
//

import UIKit

class DisplayScreenView: UIView {
    // Setup display info
    var scrollView: UIScrollView!

    var nameLabel: UILabel!
    var emailLabel: UILabel!
    var phoneLabel: UILabel!

    var nameTextField: UITextField!
    var emailTextField: UITextField!
    var phoneTextField: UITextField!
    
    var saveButton: UIButton!

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .white

        setupScreen()
    }

    func setupScreen() {
        setupScrollable()
        setupLabels()
        setupTextFields()
        initConstraints()
    }

    func setupScrollable() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(scrollView)
    }

    func setupLabels() {
        nameLabel = UILabel()
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.isHidden = false

        emailLabel = UILabel()
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        emailLabel.isHidden = false

        phoneLabel = UILabel()
        phoneLabel.translatesAutoresizingMaskIntoConstraints = false
        phoneLabel.isHidden = false

        scrollView.addSubview(nameLabel)
        scrollView.addSubview(emailLabel)
        scrollView.addSubview(phoneLabel)
    }

    func setupTextFields(){
        nameTextField = UITextField()
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.isHidden = true

        emailTextField = UITextField()
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.isHidden = true

        phoneTextField = UITextField()
        phoneTextField.translatesAutoresizingMaskIntoConstraints = false
        phoneTextField.isHidden = true

        scrollView.addSubview(nameTextField)
        scrollView.addSubview(emailTextField)
        scrollView.addSubview(phoneTextField)
    }

    func initConstraints() {
        // Local only constraints
        let rowGap: CGFloat = 32
        let margin: CGFloat = 16
        NSLayoutConstraint.activate([
            // MARK: Scrollable
            scrollView.topAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.bottomAnchor
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.trailingAnchor
            ),

            // MARK: Setup labels
            nameLabel.topAnchor.constraint(
                equalTo: scrollView.topAnchor,
                constant: rowGap
            ),
            nameLabel.centerXAnchor.constraint(
                equalTo: scrollView.centerXAnchor
            ),
            nameLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: scrollView.leadingAnchor,
                constant: margin
            ),
            nameLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: scrollView.trailingAnchor,
                constant: -margin
            ),

            nameTextField.topAnchor.constraint(equalTo: nameLabel.topAnchor),
            nameTextField.centerXAnchor.constraint(
                equalTo: nameLabel.centerXAnchor
            ),

            phoneLabel.topAnchor.constraint(
                equalTo: nameLabel.bottomAnchor,
                constant: rowGap
            ),
            phoneLabel.centerXAnchor.constraint(
                equalTo: scrollView.centerXAnchor
            ),
            phoneLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: scrollView.leadingAnchor,
                constant: margin
            ),
            phoneLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: scrollView.trailingAnchor,
                constant: -margin
            ),

            phoneTextField.topAnchor.constraint(equalTo: phoneLabel.topAnchor),
            phoneTextField.centerXAnchor.constraint(
                equalTo: phoneLabel.centerXAnchor
            ),

            emailLabel.topAnchor.constraint(
                equalTo: phoneLabel.bottomAnchor,
                constant: rowGap
            ),
            emailLabel.centerXAnchor.constraint(
                equalTo: scrollView.centerXAnchor
            ),
            emailLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: scrollView.leadingAnchor,
                constant: margin
            ),
            emailLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: scrollView.trailingAnchor,
                constant: -margin
            ),

            emailTextField.topAnchor.constraint(equalTo: emailLabel.topAnchor),
            emailTextField.centerXAnchor.constraint(
                equalTo: emailLabel.centerXAnchor
            ),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

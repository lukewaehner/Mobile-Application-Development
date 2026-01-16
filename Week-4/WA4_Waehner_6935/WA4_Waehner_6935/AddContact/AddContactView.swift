//
//  AddContactView.swift
//  WA4_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import UIKit

class AddContactView: UIView {

    // First screen variables
    var addNewContactLabel: UILabel!
    var nameTextField: UITextField!
    var emailTextField: UITextField!
    var addPhoneLabel: UILabel!
    var phoneTypePicker: UIPickerView!
    var phoneNumberField: UITextField!
    var addressField: UITextField!
    var cityStateField: UITextField!
    var zipField: UITextField!

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white

        setUpUI()

        initConstraints()
    }

    // Setup UI elements
    func setUpUI() {
        addNewContactLabel = UILabel()
        addNewContactLabel.text = "Add New Contact"
        addNewContactLabel.font = UIFont.systemFont(ofSize: 30)
        addNewContactLabel.translatesAutoresizingMaskIntoConstraints = false
        
        nameTextField = UITextField()
        nameTextField.placeholder = "Name"
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        nameTextField.borderStyle = .roundedRect

        emailTextField = UITextField()
        emailTextField.placeholder = "Email"
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.borderStyle = .roundedRect
        emailTextField.keyboardType = .emailAddress

        addPhoneLabel = UILabel()
        addPhoneLabel.text = "Add Phone"
        addPhoneLabel.font = UIFont.systemFont(ofSize: 30)
        addPhoneLabel.translatesAutoresizingMaskIntoConstraints = false

        phoneTypePicker = UIPickerView()
        phoneTypePicker.translatesAutoresizingMaskIntoConstraints = false

        phoneNumberField = UITextField()
        phoneNumberField.placeholder = "Phone Number"
        phoneNumberField.translatesAutoresizingMaskIntoConstraints = false
        phoneNumberField.borderStyle = .roundedRect
        phoneNumberField.keyboardType = .phonePad

        addressField = UITextField()
        addressField.placeholder = "Address"
        addressField.translatesAutoresizingMaskIntoConstraints = false
        addressField.borderStyle = .roundedRect

        cityStateField = UITextField()
        cityStateField.placeholder = "City, State"
        cityStateField.translatesAutoresizingMaskIntoConstraints = false
        cityStateField.borderStyle = .roundedRect

        zipField = UITextField()
        zipField.placeholder = "Zip"
        zipField.translatesAutoresizingMaskIntoConstraints = false
        zipField.borderStyle = .roundedRect
        zipField.keyboardType = .numberPad

        self.addSubview(addNewContactLabel)
        self.addSubview(nameTextField)
        self.addSubview(emailTextField)
        self.addSubview(addPhoneLabel)
        self.addSubview(phoneTypePicker)
        self.addSubview(phoneNumberField)
        self.addSubview(addressField)
        self.addSubview(cityStateField)
        self.addSubview(zipField)
    }

    // add Constraints
    func initConstraints() {
        let margin: CGFloat = 24
        let rowGap: CGFloat = 24
        NSLayoutConstraint.activate(
            [
                addNewContactLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: rowGap),
                addNewContactLabel.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: rowGap),
                addNewContactLabel.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -rowGap),
                
                // Set name text field
                nameTextField.topAnchor.constraint(
                    equalTo: addNewContactLabel.bottomAnchor,
                    constant: rowGap
                ),
                nameTextField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                nameTextField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                // Set email
                emailTextField.topAnchor.constraint(
                    equalTo: nameTextField.bottomAnchor,
                    constant: rowGap
                ),
                emailTextField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                emailTextField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                // Add phone label
                addPhoneLabel.topAnchor.constraint(
                    equalTo: emailTextField.bottomAnchor,
                    constant: rowGap
                ),
                addPhoneLabel.centerXAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.centerXAnchor
                ),

                // Picker wheel
                phoneTypePicker.topAnchor.constraint(
                    equalTo: addPhoneLabel.bottomAnchor
                ),
                phoneTypePicker.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                phoneTypePicker.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),
                phoneTypePicker.heightAnchor.constraint(equalToConstant: 120),

                phoneNumberField.topAnchor.constraint(
                    equalTo: phoneTypePicker.bottomAnchor,
                    constant: (rowGap / 3)
                ),
                phoneNumberField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                phoneNumberField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                addressField.topAnchor.constraint(
                    equalTo: phoneNumberField.bottomAnchor,
                    constant: (rowGap)
                ),
                addressField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                addressField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                cityStateField.topAnchor.constraint(
                    equalTo: addressField.bottomAnchor,
                    constant: (rowGap)
                ),
                cityStateField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                cityStateField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                zipField.topAnchor.constraint(
                    equalTo: cityStateField.bottomAnchor,
                    constant: (rowGap)
                ),
                zipField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                zipField.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),
            ]
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

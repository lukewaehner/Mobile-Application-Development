//
//  AddContactView.swift
//  WA6_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import UIKit

class AddContactView: UIView {

    // First screen variables
    var addNewContactLabel: UILabel!
    var nameTextField: UITextField!
    var photoPickerButton: UIButton!
    var emailTextField: UITextField!
    var phoneTypeButton: UIButton!
    var phoneNumberField: UITextField!
    var addressField: UITextField!
    var cityStateField: UITextField!
    var zipField: UITextField!
    var saveButton: UIButton!
    var textFields: [UITextField] = []

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white

        setUpUI()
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
        textFields.append(nameTextField)

        photoPickerButton = UIButton(type: .system)
        photoPickerButton.setTitle("", for: .normal)
        photoPickerButton.setImage(
            UIImage(systemName: "camera.fill"),
            for: .normal
        )
        photoPickerButton.contentHorizontalAlignment = .fill
        photoPickerButton.contentVerticalAlignment = .fill
        photoPickerButton.imageView?.contentMode = .scaleAspectFit
        photoPickerButton.showsMenuAsPrimaryAction = true
        photoPickerButton.translatesAutoresizingMaskIntoConstraints = false

        emailTextField = UITextField()
        emailTextField.placeholder = "Email"
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        emailTextField.borderStyle = .roundedRect
        emailTextField.keyboardType = .emailAddress
        textFields.append(emailTextField)

        phoneTypeButton = UIButton(type: .system)
        phoneTypeButton.setTitle(Utilities.phoneTypes[0], for: .normal)
        phoneTypeButton.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        phoneTypeButton.showsMenuAsPrimaryAction = true
        phoneTypeButton.translatesAutoresizingMaskIntoConstraints = false

        phoneNumberField = UITextField()
        phoneNumberField.placeholder = "Phone Number"
        phoneNumberField.translatesAutoresizingMaskIntoConstraints = false
        phoneNumberField.borderStyle = .roundedRect
        phoneNumberField.keyboardType = .phonePad
        textFields.append(phoneNumberField)

        addressField = UITextField()
        addressField.placeholder = "Address"
        addressField.translatesAutoresizingMaskIntoConstraints = false
        addressField.borderStyle = .roundedRect
        textFields.append(addressField)

        cityStateField = UITextField()
        cityStateField.placeholder = "City, State"
        cityStateField.translatesAutoresizingMaskIntoConstraints = false
        cityStateField.borderStyle = .roundedRect
        textFields.append(cityStateField)

        zipField = UITextField()
        zipField.placeholder = "Zip"
        zipField.translatesAutoresizingMaskIntoConstraints = false
        zipField.borderStyle = .roundedRect
        zipField.keyboardType = .numberPad
        textFields.append(zipField)

        saveButton = UIButton(type: .system)
        saveButton.setTitle("Save", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        self.addSubview(addNewContactLabel)
        self.addSubview(nameTextField)
        self.addSubview(photoPickerButton)
        self.addSubview(emailTextField)
        self.addSubview(phoneTypeButton)
        self.addSubview(phoneNumberField)
        self.addSubview(addressField)
        self.addSubview(cityStateField)
        self.addSubview(zipField)
        self.addSubview(saveButton)

        initConstraints()
    }

    // add Constraints
    func initConstraints() {
        let margin: CGFloat = 24
        let rowGap: CGFloat = 24
        NSLayoutConstraint.activate(
            [
                addNewContactLabel.topAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.topAnchor,
                    constant: rowGap
                ),
                addNewContactLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: rowGap
                ),
                addNewContactLabel.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -rowGap
                ),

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

                //
                photoPickerButton.topAnchor.constraint(
                    equalTo: nameTextField.bottomAnchor,
                    constant: rowGap
                ),
                photoPickerButton.centerXAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.centerXAnchor
                ),
                photoPickerButton.heightAnchor.constraint(equalToConstant: 100),
                photoPickerButton.widthAnchor.constraint(equalToConstant: 100),

                // Set email
                emailTextField.topAnchor.constraint(
                    equalTo: photoPickerButton.bottomAnchor,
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

                //
                phoneNumberField.topAnchor.constraint(
                    equalTo: emailTextField.bottomAnchor,
                    constant: (rowGap / 3)
                ),
                phoneNumberField.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),

                // phone type butotn
                phoneTypeButton.centerYAnchor.constraint(
                    equalTo: phoneNumberField.centerYAnchor
                ),
                phoneTypeButton.leadingAnchor.constraint(
                    equalTo: phoneNumberField.trailingAnchor,
                    constant: 8
                ),

                phoneTypeButton.trailingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.trailingAnchor,
                    constant: -margin
                ),

                //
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

                //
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

                //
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

                //
                saveButton.topAnchor.constraint(
                    equalTo: zipField.bottomAnchor,
                    constant: (rowGap)
                ),
                saveButton.centerXAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.centerXAnchor
                ),
            ]
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

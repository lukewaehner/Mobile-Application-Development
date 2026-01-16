//
//  ViewController.swift
//  WA3_Waehner_6935
//
//  Created by Luke Waehner on 9/28/25.
//

import UIKit

class ViewController: UIViewController {

    // Set first screen constant
    let firstScreen = FirstScreenView()
    // Defines types for phones -> MARK: Must be same as image file names
    let phoneTypes: [String] = ["Cell", "Home", "Work"]
    // Set a default
    var selectedPhoneType: String = "Cell"
    // An the index
    var phoneIndex = 0

    // A Struct to wrap all necessary data and pass through
    public struct Profile {
        var name: String?
        var email: String?
        var phoneNumber: String?
        var phoneType: String?
        var address: String?
        var stateCity: String?
        var zipCode: String?

        init(
            name: String? = nil,
            email: String? = nil,
            phoneNumber: String? = nil,
            phoneType: String? = nil,
            address: String? = nil,
            stateCity: String? = nil,
            zipCode: String? = nil
        ) {
            self.name = name
            self.email = email
            self.phoneNumber = phoneNumber
            self.phoneType = phoneType
            self.address = address
            self.stateCity = stateCity
            self.zipCode = zipCode
        }

    }

    // Override Functions
    override func loadView() {
        view = firstScreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        
        // Set title + boost font to match wireframe
        self.navigationItem.title = "Create Profile"
        self.navigationController?.navigationBar.titleTextAttributes = [
            .font: UIFont.systemFont(ofSize: 30)
        ]

        // Phone picker setups
        firstScreen.phoneTypePicker.delegate = self
        firstScreen.phoneTypePicker.dataSource = self

        // Button functionality to move to next screen
        firstScreen.showProfileButton.addTarget(
            self,
            action: #selector(showProfile),
            for: .touchUpInside
        )
    }

    // Push second screen w/ information
    @objc func showProfile() {
        // Make sure all inputs can go through before we send to second screen
        // validateInputs sends an optional back, and nil + error on improper profile constraints
        // thus we will wait to show second screen until all alerts are addressed
        if let profile = validateInputs() {
            // success, pass the second view and throw the profile to it
            let secondView = ShowViewController()
            secondView.receivedProfile = profile
            navigationController?.pushViewController(secondView, animated: true)
        } else {
            // return nothing on a bad profile moving through
            return
        }
    }

    // Hold invariants to the profile so data is properly sent through
    // Returns either a profile, or nil to signal upstream the profile is invalid
    func validateInputs() -> Profile? {
        // phoneType is not optional, the selector always has a defaulted value
        let phoneType = selectedPhoneType

        // unwrap all variables from the textFields, and check that they are not empty ("" != nil)
        guard
            let name = firstScreen.nameTextField.text, !name.isEmpty,
            let email = firstScreen.emailTextField.text, !email.isEmpty,
            let phoneNumber = firstScreen.phoneNumberField.text,
            !phoneNumber.isEmpty,
            let address = firstScreen.addressField.text, !address.isEmpty,
            let cityState = firstScreen.cityStateField.text, !cityState.isEmpty,
            let zipCode = firstScreen.zipField.text, !zipCode.isEmpty
        else {
            // Not all fields are complete, send alert
            showAlert(title: "Error", message: "Please fill all fields")
            return nil
        }

        // Validate email: {*a*.*}
        if !isValidEmail(email) {
            showAlert(title: "Error", message: "Please enter a valid email")
            return nil
        }

        // Validate phone number - 10 digit (or 11 e.g 1-123-456-7890)
        if !isValidPhoneNumber(phoneNumber) {
            showAlert(
                title: "Error",
                message: "Please enter a valid phone number"
            )
            return nil
        }

        // Validate zip code - 00001 -> 99950
        if !isValidZip(zipCode) {
            showAlert(title: "Error", message: "Please enter a valid zip code")
            return nil
        }
        
        // Set profile to return, confirmed valid
        let profile: Profile = Profile(
            name: name,
            email: email,
            phoneNumber: phoneNumber,
            phoneType: phoneType,
            address: address,
            stateCity: cityState,
            zipCode: zipCode
        )
        return profile
    }

    // Regex from assignment desc.
    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"

        let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }

    // Checks that a zip is valid
    // MARK: 5 != 00005, but int casting removes leading 0s
    func isValidZip(_ zip: String) -> Bool {
        // returns a collection, so we can check that 0s are included through collection sizing
        let digits = zip.filter { $0.isNumber }
        // if we have 5 digits, we can cast to int, since now 00001 turning into 1 doesn't matter since we have 5 digits confirmed as a invariant
        guard digits.count == 5, let value = Int(zip) else { return false }
        // Is it in the range of 1 -> 99950
        return (1...99950).contains(value)
    }

    func isValidPhoneNumber(_ num: String) -> Bool {
        let digits = num.filter { $0.isNumber }
        if digits.count == 10 {
            // normal 123-456-7890 format
            return true
        } else if digits.count == 11, digits.first == "1" {
            // country code, so 11 is valid
            return true
        } else {
            // invalid amount of digits
            return false
        }
    }
}

// Setting UIPicker functionality here
extension ViewController: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(
        _ pickerView: UIPickerView,
        numberOfRowsInComponent compontent: Int
    ) -> Int {
        return phoneTypes.count
    }

    func pickerView(
        _ pickerView: UIPickerView,
        titleForRow row: Int,
        forComponent component: Int
    ) -> String? {
        selectedPhoneType = phoneTypes[row]
        return phoneTypes[row]
    }
}

// Adding in my alert func snippet
extension ViewController {
    func showAlert(title: String = "Notice", message: String) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

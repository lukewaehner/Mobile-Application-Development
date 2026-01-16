//
//  AddContactViewController.swift
//  WA4_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import UIKit

class AddContactViewController: UIViewController {

    let addContactScreen = AddContactView()
    var selectedType = "cell"
    var delegate: ViewController!

    override func loadView() {
        view = addContactScreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        addContactScreen.phoneTypePicker.delegate = self
        addContactScreen.phoneTypePicker.dataSource = self

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save,
            target: self,
            action: #selector(saveContact)
        )
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(hideKeyboardOnTap))
            tapRecognizer.cancelsTouchesInView = false
            view.addGestureRecognizer(tapRecognizer)
    }

    @objc func saveContact() {
        guard let sendContact = validateInputs() else {
            // No need to double alert this
            return
        }
        // call back to delegate
        self.delegate.addContact(sendContact)
        navigationController?.popViewController(animated: true)
    }
    
    @objc func hideKeyboardOnTap(){
        view.endEditing(true)
    }
}

extension AddContactViewController: UIPickerViewDelegate,
    UIPickerViewDataSource
{
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(
        _ pickerView: UIPickerView,
        numberOfRowsInComponent component: Int
    ) -> Int {
        return Utilities.phoneTypes.count
    }

    func pickerView(
        _ pickerView: UIPickerView,
        titleForRow row: Int,
        forComponent component: Int
    ) -> String? {
        selectedType = Utilities.phoneTypes[row]
        return Utilities.phoneTypes[row]
    }
}

extension AddContactViewController {
    // Hold invariants to the profile so data is properly sent through
    // Returns either a profile, or nil to signal upstream the profile is invalid
    func validateInputs() -> Contact? {
        // unwrap all variables from the textFields, and check that they are not empty ("" != nil)
        guard
            let name = addContactScreen.nameTextField.text, !name.isEmpty,
            let email = addContactScreen.emailTextField.text,
            !email.isEmpty,
            let phoneNumber = addContactScreen.phoneNumberField.text,
            !phoneNumber.isEmpty,
            let address = addContactScreen.addressField.text,
            !address.isEmpty,
            let cityState = addContactScreen.cityStateField.text,
            !cityState.isEmpty,
            let zipCode = addContactScreen.zipField.text, !zipCode.isEmpty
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
            showAlert(
                title: "Error",
                message: "Please enter a valid zip code"
            )
            return nil
        }

        let addressCombined =
            """
            \(address)
            \(cityState)
            \(zipCode)
            """
        
        debugPrint(addressCombined)

        // Set profile to return, confirmed valid
        let contact: Contact = Contact(
            name: name,
            email: email,
            phone: phoneNumber,
            type: selectedType,
            address: addressCombined,

        )
        return contact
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

// Adding in my alert func snippet
extension AddContactViewController {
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

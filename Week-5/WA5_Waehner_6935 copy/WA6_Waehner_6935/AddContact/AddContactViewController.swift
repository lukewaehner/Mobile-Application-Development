//
//  AddContactViewController.swift
//  WA6_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import PhotosUI
import UIKit

class AddContactViewController: UIViewController {

    let addContactScreen = AddContactView()
    var selectedType = "Cell"
    var delegate: ViewController!

    var pickedImage: UIImage?

    override func loadView() {
        view = addContactScreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        addContactScreen.saveButton.addTarget(
            self,
            action: #selector(saveContact),
            for: .touchUpInside
        )

        addContactScreen.saveButton.isEnabled = false
        addContactScreen.saveButton.alpha = 0.5
        addContactScreen.saveButton.tintColor = .gray
        addContactScreen.textFields.forEach {
            $0.addTarget(
                self,
                action: #selector(textFieldDidChange),
                for: .editingChanged
            )
        }

        // Setup menu for phone select type button
        addContactScreen.phoneTypeButton.menu = getMenuTypes()
        addContactScreen.photoPickerButton.menu = getPhotoPickerMenu()

        // Hide KB
        let tapRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(hideKeyboardOnTap)
        )
        tapRecognizer.cancelsTouchesInView = false
        view.addGestureRecognizer(tapRecognizer)
    }

    @objc func saveContact() {
        guard let sendContact = validateInputs() else {
            // No need to double alert this
            return
        }
        let statusCode = isDuplicate(sendContact)
        if statusCode > 0 {
            switch statusCode {
            case 1:
                showAlert(message: "Duplicate Phone Number")
                return
            case 2:
                showAlert(message: "Duplicate Email")
                return
            default:
                showAlert(message: "Unknown Error")
                return
            }
        }
        // call back to delegate
        self.delegate.addContact(sendContact)
        navigationController?.popViewController(animated: true)
    }

    func isDuplicate(_ contact: Contact) -> Int {
        // go check the table
        return self.delegate.checkDuplicate(contact)
    }

    @objc func textFieldDidChange() {
        let filled = addContactScreen.textFields.allSatisfy {$0.text!.isEmpty}
        if filled {
            addContactScreen.saveButton.isEnabled = false
            addContactScreen.saveButton.alpha = 0.5
            addContactScreen.saveButton.tintColor = .gray
        } else {
            addContactScreen.saveButton.isEnabled = true
            addContactScreen.saveButton.alpha = 1.0
            addContactScreen.saveButton.tintColor = .blue
        }
    }

    func getMenuTypes() -> UIMenu {
        var menuItems = [UIAction]()

        // Grab all the types of phoneTypes
        for type in Utilities.phoneTypes {
            // Set up a menu item
            let menuItem = UIAction(
                title: type,
                handler: { (_) in
                    self.selectedType = type
                    self.addContactScreen.phoneTypeButton.setTitle(
                        self.selectedType,
                        for: .normal
                    )
                }
            )
            // Add it to the menu
            menuItems.append(menuItem)
        }
        // REturn the mnu
        return UIMenu(title: "Select type", children: menuItems)
    }

    func getPhotoPickerMenu() -> UIMenu {
        let menuItems = [
            UIAction(title: "Camera", handler: { _ in self.pickUsingCamera() }),
            UIAction(
                title: "Gallery",
                handler: { _ in self.pickFromLibrary() }
            ),
        ]
        return UIMenu(title: "", children: menuItems)
    }

    func pickUsingCamera() {

        let cameraController = UIImagePickerController()
        cameraController.sourceType = .camera
        cameraController.allowsEditing = true
        cameraController.delegate = self
        present(cameraController, animated: true, completion: nil)

    }

    func pickFromLibrary() {
        var configuration = PHPickerConfiguration()
        configuration.filter = PHPickerFilter.any(of: [.images])
        configuration.selectionLimit = 1

        let photoPicker = PHPickerViewController(configuration: configuration)

        photoPicker.delegate = self
        present(photoPicker, animated: true, completion: nil)
    }

    @objc func hideKeyboardOnTap() {
        view.endEditing(true)
    }
}

extension AddContactViewController: UINavigationControllerDelegate,
    UIImagePickerControllerDelegate
{
    func imagePickerController(
        _ picker: UIImagePickerController,
        didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey:
            Any]
    ) {
        picker.dismiss(animated: true)

        if let image = info[.editedImage] as? UIImage {
            self.addContactScreen.photoPickerButton.setImage(
                image.withRenderingMode(.alwaysOriginal),
                for: .normal
            )
            self.pickedImage = image
        } else {

        }
    }
}

// Gallery
extension AddContactViewController: PHPickerViewControllerDelegate {
    func picker(
        _ picker: PHPickerViewController,
        didFinishPicking results: [PHPickerResult]
    ) {
        dismiss(animated: true)

        print(results)

        let itemprovider = results.map(\.itemProvider)

        for item in itemprovider {
            if item.canLoadObject(ofClass: UIImage.self) {
                item.loadObject(
                    ofClass: UIImage.self,
                    completionHandler: { (image, error) in
                        DispatchQueue.main.async {
                            if let uwImage = image as? UIImage {
                                self.addContactScreen.photoPickerButton
                                    .setImage(
                                        uwImage.withRenderingMode(
                                            .alwaysOriginal
                                        ),
                                        for: .normal
                                    )
                                self.pickedImage = uwImage
                            }
                        }
                    }
                )
            }
        }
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
            image: pickedImage ?? (UIImage(systemName: "person.fill"))!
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

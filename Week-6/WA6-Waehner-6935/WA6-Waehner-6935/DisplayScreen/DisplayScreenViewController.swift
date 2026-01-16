//
//  DisplayScreenViewController.swift
//  App10
//
//  Created by Luke Waehner on 10/16/25.
//

import Alamofire
import UIKit

class DisplayScreenViewController: UIViewController {

    var receivedContact: Contact?

    var displayScreen: DisplayScreenView?
    let notificationCenter = NotificationCenter.default
    var editMode: Bool = false

    override func loadView() {
        displayScreen = DisplayScreenView()
        self.view = displayScreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        // Attempt to unpack shown contact
        tryUnpackContact(contact: receivedContact)

        setupButtons()
    }

    func tryUnpackContact(contact: Contact?) {
        guard let contact = contact else {
            return
        }

        displayScreen?.nameLabel.text = contact.name
        displayScreen?.emailLabel.text = contact.email
        displayScreen?.phoneLabel.text = String(contact.phone)
    }

    func setupButtons() {
        let actions = UIMenu(children: [
            UIAction(title: "Edit", image: UIImage(systemName: "pencil")) {
                (_) in self.startEditing()
            },

            UIAction(
                title: "Delete",
                image: UIImage(systemName: "trash"),
                attributes: .destructive
            ) {
                (_) in
                Task {
                    if await self.awaitConfirmation() {
                        await self.handleDelete()
                    }
                }
            },
        ])

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: nil,
            image: UIImage(systemName: "ellipsis.circle"),
            primaryAction: nil,
            menu: actions
        )
    }

    func startEditing() {
        // Set text field placeholders to current labels
        if displayScreen?.nameTextField.text?.trimmingCharacters(
            in: .whitespacesAndNewlines
        ) == "" {
            // Pre load from the contact we got
            guard let contact = receivedContact else { return }
            displayScreen?.nameTextField.text = contact.name
            displayScreen?.phoneTextField.text = String(contact.phone)
            displayScreen?.emailTextField.text = contact.email
        } else {
            // Pre load current values, swap to editing mode
            displayScreen?.nameTextField.text = displayScreen?.nameLabel.text
            displayScreen?.phoneTextField.text = displayScreen?.phoneLabel.text
            displayScreen?.emailTextField.text = displayScreen?.emailLabel.text
        }

        swapEditingUI(editing: true)
        addEditButtons()
    }

    // Swap the buttons from edit / delete menu to save / cancel bar buttons
    func addEditButtons() {
        var barButtonItems = [UIBarButtonItem]()
        let saveButton: UIBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save,
            target: self,
            action: #selector(saveEdit)
        )
        let cancelButton: UIBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelEdit)
        )
        barButtonItems = [saveButton, cancelButton]
        navigationItem.rightBarButtonItems = barButtonItems
    }

    @objc func cancelEdit() {
        // Restore labels
        swapEditingUI(editing: false)
        // Restore buttons
        navigationItem.rightBarButtonItems = nil
        setupButtons()

    }

    @objc func saveEdit() {
        guard let uploadContact = saveContact() else { return }
        print(uploadContact)
        Task {
            do {
                _ = try await request(
                    "add",
                    method: .post,
                    params: [
                        "name": uploadContact.name,
                        "email": uploadContact.email,
                        "phone": uploadContact.phone,
                    ],
                    encoding: URLEncoding.httpBody,
                )

                // Delete after the add
                try await deleteItem()

                await MainActor.run {
                    print("good edit")
                    // Send update, to refresh data on main screen before return
                    notificationCenter.post(
                        name: .sendUpdateNotification,
                        object: nil
                    )
                    // Revert UI states back, and such
                    editModeCleanup()
                    swapEditingUI(editing: false)
                    navigationItem.rightBarButtonItems = nil
                    setupButtons()

                }
            } catch {
                print(error)
            }
        }
    }

    func handleDelete() async {
        Task {
            do {
                try await deleteItem()
                await MainActor.run {
                    // Return to main screen, where we handle removing from contactNames local arr
                    navigationController?.popViewController(animated: true)
                }
            } catch {
                await MainActor.run {
                    let ac = UIAlertController(
                        title: "Error",
                        message: "Failed to delete",
                        preferredStyle: .alert
                    )
                    ac.addAction(UIAlertAction(title: "OK", style: .default))
                    self.present(ac, animated: true)
                }
            }
        }
    }

    func deleteItem() async throws {
        guard
            let name = displayScreen?.nameLabel.text?
                .trimmingCharacters(in: .whitespacesAndNewlines)
        else { return }
        // Send the request
        let _ = try await request(
            "delete",
            method: .get,
            params: ["name": name],
            encoding: URLEncoding.queryString,
        )
        // When the request finishes:
        await MainActor.run {
            // Post that it deleted
            notificationCenter.post(
                name: .sendDeleteNotification,
                object: name
            )
        }
    }
}

// Add alert confirmation
extension DisplayScreenViewController {
    @MainActor
    func awaitConfirmation() async -> Bool {
        // Wait on the response to continue
        await withCheckedContinuation { continuation in
            let alertController = UIAlertController(
                title: "Confirm Delete",
                message: "Are you sure you want to proceed with this action?",
                preferredStyle: .alert
            )

            let confirmAction = UIAlertAction(title: "Confirm", style: .default)
            {
                _ in
                // User chooses to continue
                continuation.resume(returning: true)

            }
            alertController.addAction(confirmAction)

            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) {
                _ in
                // User does not want to continue
                continuation.resume(returning: false)
            }
            alertController.addAction(cancelAction)

            present(alertController, animated: true)
        }
    }
}

extension DisplayScreenViewController {
    private func validateInputs() -> Bool {
        guard
            let name = displayScreen?.nameTextField.text?.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            let email = displayScreen?.emailTextField.text?.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            let phone = displayScreen?.phoneTextField.text?.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            !name.isEmpty, !email.isEmpty, !phone.isEmpty,
            isValidEmail(email),
            isValidPhoneNumber(phone)
        else { return true }
        return false
    }

    func saveContact() -> Contact? {
        guard validateInputs(),
            let name = displayScreen?.nameTextField.text?.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            let email = displayScreen?.emailTextField.text?.trimmingCharacters(
                in: .whitespacesAndNewlines
            ),
            let phoneStr = displayScreen?.phoneTextField.text?.filter(
                \.isNumber
            ),
            let phone = Int(phoneStr)
        else {
            return nil
        }
        return Contact(name: name, email: email, phone: phone)
    }

    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format: "SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }

    private func isValidPhoneNumber(_ num: String) -> Bool {
        let digits = num.filter { $0.isNumber }
        if digits.count == 10 {
            return true  // 123-456-7890
        } else if digits.count == 11, digits.first == "1" {
            return true  // 1-123-456-7890
        } else {
            return false
        }
    }

    func swapEditingUI(editing: Bool) {
        // Swap visibility back and forth of labels + text fields
        displayScreen?.nameLabel.isHidden = editing
        displayScreen?.phoneLabel.isHidden = editing
        displayScreen?.emailLabel.isHidden = editing

        displayScreen?.nameTextField.isHidden = !editing
        displayScreen?.phoneTextField.isHidden = !editing
        displayScreen?.emailTextField.isHidden = !editing

    }

    func editModeCleanup() {
        // Save labels here
        displayScreen?.nameLabel.text = (displayScreen?.nameTextField.text)
        displayScreen?.phoneLabel.text = (displayScreen?.phoneTextField.text)
        displayScreen?.emailLabel.text = (displayScreen?.emailTextField.text)
    }
}

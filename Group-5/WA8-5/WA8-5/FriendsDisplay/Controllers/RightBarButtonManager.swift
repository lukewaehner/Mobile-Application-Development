//
//  RightBarButtonManager.swift
//  WA8-5
//
//  Created by Luke Waehner on 10/29/25.
//

import FirebaseAuth
import Foundation
import UIKit

extension FriendsDisplayViewController {
    func setupRightBarButton(isLoggedin: Bool) {
        if isLoggedin {
            // MARK: user is logged in...

            let barIcon = UIBarButtonItem(
                image: UIImage(
                    systemName: "rectangle.portrait.and.arrow.forward"
                ),
                style: .plain,
                target: self,
                action: #selector(onLogOutBarButtonTapped)
            )
            let barText = UIBarButtonItem(
                title: "Logout",
                style: .plain,
                target: self,
                action: #selector(onLogOutBarButtonTapped)
            )

            navigationItem.rightBarButtonItems = [barIcon]

        } else {
            // MARK: not logged in...

            let barIcon = UIBarButtonItem(
                image: UIImage(systemName: "person.fill.questionmark"),
                style: .plain,
                target: self,
                action: #selector(onSignInBarButtonTapped)
            )
            let barText = UIBarButtonItem(
                title: "Sign in",
                style: .plain,
                target: self,
                action: #selector(onSignInBarButtonTapped)
            )

            navigationItem.rightBarButtonItems = [barIcon]
        }
    }

    @objc func onSignInBarButtonTapped() {
        let signInAlert = UIAlertController(
            title: "Sign In / Register",
            message: "Please sign in to continue.",
            preferredStyle: .alert
        )

        // MARK: setting up email textField in the alert...

        signInAlert.addTextField { textField in
            textField.placeholder = "Enter email"
            textField.contentMode = .center
            textField.keyboardType = .emailAddress
        }

        // MARK: setting up password textField in the alert...

        signInAlert.addTextField { textField in
            textField.placeholder = "Enter password"
            textField.contentMode = .center
            textField.isSecureTextEntry = true
        }

        // MARK: Sign In Action...

        let signInAction = UIAlertAction(
            title: "Sign In",
            style: .default,
            handler: { _ in
                if let email = signInAlert.textFields![0].text,
                    let password = signInAlert.textFields![1].text
                {
                    // MARK: sign-in logic for Firebase...

                    // Check email + password are not empty
                    if email.isEmpty || password.isEmpty {
                        self.showAlert(
                            title: "Error",
                            message: "Email and password are required."
                        )
                        return
                    }

                    // Attempt sign in
                    Auth.auth().signIn(withEmail: email, password: password) {
                        _,
                        error in
                        if let error = error {
                            // Failed with this error
                            self.showAlert(
                                title: "Sign In Failed",
                                message: error.localizedDescription
                            )
                            return
                        }

                        // Success
                        signInAlert.dismiss(animated: true)
                    }
                }
            }
        )

        // MARK: Register Action...

        let registerAction = UIAlertAction(
            title: "Register",
            style: .default,
            handler: { _ in
                let registerViewController = RegisterViewController()
                self.navigationController?.pushViewController(
                    registerViewController,
                    animated: true
                )
            }
        )

        // MARK: action buttons...

        signInAlert.addAction(signInAction)
        signInAlert.addAction(registerAction)

        present(
            signInAlert,
            animated: true,
            completion: { () in
                // MARK: hide the alerton tap outside...

                signInAlert.view.superview?.isUserInteractionEnabled = true
                signInAlert.view.superview?.addGestureRecognizer(
                    UITapGestureRecognizer(
                        target: self,
                        action: #selector(self.onTapOutsideAlert)
                    )
                )
            }
        )
    }

    @objc func onTapOutsideAlert() {
        dismiss(animated: true)
    }

    @objc func onLogOutBarButtonTapped() {
        let logoutAlert = UIAlertController(
            title: "Logging out!",
            message: "Are you sure want to log out?",
            preferredStyle: .actionSheet
        )
        logoutAlert.addAction(
            UIAlertAction(
                title: "Yes, log out!",
                style: .default,
                handler: { _ in
                    do {
                        try Auth.auth().signOut()
                    } catch {
                        print("Error occured!")
                    }
                }
            )
        )
        logoutAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel))

        present(logoutAlert, animated: true)
    }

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

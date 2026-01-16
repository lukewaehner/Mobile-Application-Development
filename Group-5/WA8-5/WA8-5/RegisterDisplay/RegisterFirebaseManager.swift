//
//  RegisterFirebaseManager.swift
//  App12
//
//  Created by Sakib Miazi on 6/2/23.
//

import FirebaseAuth
import FirebaseFirestore
import Foundation
import UIKit

extension RegisterViewController {
    
    
    func registerNewAccount() {
        //MARK: create a Firebase user with email and password...
        if let name = registerView.textFieldName.text,
           let email = registerView.textFieldEmail.text,
           let password = registerView.textFieldPassword.text
        {
            // Basic validations before attempting registration
            if name.isEmpty || email.isEmpty || password.isEmpty {
                showAlert(title: "Error", message: "All fields are required.")
                return
            }
            
            //MARK: display the progress indicator only when starting the network call
            showActivityIndicator()
            
            Auth.auth().createUser(
                withEmail: email,
                password: password,
                completion: { result, error in
                    if let error = error {
                        //MARK: there is an error creating the user...
                        self.hideActivityIndicator()
                        self.showAlert(
                            title: "Registration Failed",
                            message: error.localizedDescription
                        )
                        return
                    }
                    
                    //MARK: the user creation is successful...
                    self.setNameOfTheUserInFirebaseAuth(name: name)
                    // MARK: Goes to database
                    self.saveUserToDatabase(name: name, email: email)
                    
                    
                }
            )
        } else {
            showAlert(title: "Error", message: "Please fill all fields.")
        }
    }
    
    //MARK: We set the name of the user after we create the account...
    func setNameOfTheUserInFirebaseAuth(name: String) {
        let changeRequest = Auth.auth().currentUser?
            .createProfileChangeRequest()
        changeRequest?.displayName = name
        changeRequest?.commitChanges(completion: { (error) in
            if error == nil {
                //MARK: the profile update is successful...
                
                //MARK: hide the progress indicator...
                self.hideActivityIndicator()
                
                //MARK: pop the current controller...
                self.navigationController?.popViewController(animated: true)
            } else {
                //MARK: there was an error updating the profile...
                self.hideActivityIndicator()
                self.showAlert(
                    title: "Profile Update Failed",
                    message: error?.localizedDescription ?? "Unknown error"
                )
            }
        })
    }
    
    // Push user to DB
    func saveUserToDatabase(name: String, email: String) {
        db.collection("users").document(email).setData([
            "name": name,
            "email": email
        ]) { error in
            if let error = error {
                print("Error saving user: \(error.localizedDescription)")
            } else {
                print("User successfully saved with email as document ID")
                
            }
            
        }
    }
}

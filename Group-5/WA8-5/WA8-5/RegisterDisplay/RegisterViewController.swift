//
//  RegisterViewController.swift
//  App12
//
//  Created by Sakib Miazi on 6/2/23.
//

import FirebaseAuth
import FirebaseFirestore
import UIKit

class RegisterViewController: UIViewController {

    let registerView = RegisterView()

    let childProgressView = ProgressSpinnerViewController()

    override func loadView() {
        view = registerView
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.prefersLargeTitles = true
        registerView.buttonRegister.addTarget(
            self,
            action: #selector(onRegisterTapped),
            for: .touchUpInside
        )
        title = "Register"
    }

    @objc func onRegisterTapped() {
        //MARK: creating a new user on Firebase...
        // Check the user confirmed same password
        if registerView.textFieldPassword.text
            == registerView.textFieldPasswordConf.text
        {
            registerNewAccount()
        } else {
            showAlert(title: "Error", message: "Passwords do not match.")
            return
        }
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

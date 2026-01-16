//
//  ViewController.swift
//  WA5_Waehner_6935
//
//  Created by Luke Waehner on 9/30/25.
//

import UIKit

class ViewController: UIViewController {

    var contacts: [Contact] = []

    let contactTableScreen = ContactTableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        navigationItem.title = "My Contacts"

        // Add button
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )
        
        contactTableScreen.contactTable.separatorStyle = .none
        
        contactTableScreen.contactTable.delegate = self
        contactTableScreen.contactTable.dataSource = self
        
        let tapRecognizer = UITapGestureRecognizer(target: self, action: #selector(hideKeyboardOnTap))
            tapRecognizer.cancelsTouchesInView = false
            view.addGestureRecognizer(tapRecognizer)
    }

    override func loadView() {
        view = contactTableScreen
    }

    @objc func addTapped() {
        let addController = AddContactViewController()
        addController.delegate = self
        navigationController?.pushViewController(addController, animated: true)
    }
    
    func addContact(_ contact: Contact) {
        contacts.append(contact)
        contactTableScreen.contactTable.reloadData()
    }
    
    @objc func hideKeyboardOnTap(){
        view.endEditing(true)
    }

}

extension ViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        return contacts.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: "contact",
                for: indexPath
            ) as! TableViewContactCell
        cell.nameLabel.text = contacts[indexPath.row].name
        if let email = contacts[indexPath.row].email {
            cell.emailLabel.text = email
        }
        if let phone = contacts[indexPath.row].phone {
            cell.phoneLabel.text = phone
        }
        if let phoneType = contacts[indexPath.row].type {
            cell.typeLabel.text = phoneType
        }
        if let uwImage = contacts[indexPath.row].image{
            cell.contactPhoto.image = uwImage
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let contact = contacts[indexPath.row]
        let displayScreen = DisplayContactController()
        displayScreen.displayContact = contact
        navigationController?.pushViewController(displayScreen, animated: true)
        
    }
}

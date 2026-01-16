//
//  ViewController.swift
//  WA6-Waehner-6935
//
//  Created by Luke Waehner on 10/20/25.
//

import Alamofire
import UIKit

class ViewController: UIViewController {

    let mainScreen = MainScreenView()
    let notificationCenter = NotificationCenter.default

    //MARK: list to display the contact names in the TableView...
    var contactNames = [String]()

    override func loadView() {
        view = mainScreen
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Contacts JSON API"

        mainScreen.tableViewContacts.dataSource = self
        mainScreen.tableViewContacts.delegate = self
        mainScreen.tableViewContacts.separatorStyle = .none

        //get all contact names when the main screen loads...
        getAllContacts()

        //MARK: add action to Add Contact button...
        mainScreen.buttonAdd.addTarget(
            self,
            action: #selector(onButtonAddTapped),
            for: .touchUpInside
        )

        notificationCenter.addObserver(
            self,
            selector: #selector(contactDeleted(notification:)),
            name: .sendDeleteNotification,
            object: nil
        )
        
        notificationCenter.addObserver(
            forName: .sendUpdateNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.getAllContacts()
        }
    }

    @objc func onButtonAddTapped() {
        //do the validations...
        if let name = mainScreen.textFieldAddName.text,
            let email = mainScreen.textFieldAddEmail.text,
            let phoneText = mainScreen.textFieldAddPhone.text
        {

            if let phone = Int(phoneText) {
                //The String 'phoneText' is successfully converted to an Int...
                let contact = Contact(name: name, email: email, phone: phone)

                //MARK: call add a new contact API endpoint...
                addANewContact(contact: contact)
            } else {
                //alert...
            }
        } else {
            //alert....
        }
    }

    func clearAddViewFields() {
        mainScreen.textFieldAddName.text = ""
        mainScreen.textFieldAddEmail.text = ""
        mainScreen.textFieldAddPhone.text = ""
    }

    func showDetailsInAlert(data: String) {
        let parts = data.components(separatedBy: ",")
        print(parts)

        //MARK: trim the whitespaces from the strings, and show alert...
        let name = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
        let email = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
        if let phone = Int(
            parts[2].trimmingCharacters(in: .whitespacesAndNewlines)
        ) {
            //MARK: show alert...
            let message = """
                name: \(name)
                email: \(email)
                phone: \(phone)
                """
            let alert = UIAlertController(
                title: "Selected Contact",
                message: message,
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }

    }

    func showDetailScreen(data: String) {
        let parts = data.components(separatedBy: ",")
        let name = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
        let email = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
        if let phone = Int(
            parts[2].trimmingCharacters(in: .whitespacesAndNewlines)
        ) {
            let pushToScreen = DisplayScreenViewController()
            let assembledContact = Contact(
                name: name,
                email: email,
                phone: phone
            )
            pushToScreen.receivedContact = assembledContact
            navigationController?.pushViewController(
                pushToScreen,
                animated: true
            )

        }

    }

    func addANewContact(contact: Contact) {
        Task {
            do {
                _ = try await request(
                    "add",
                    method: .post,
                    params: [
                        "name": contact.name, "email": contact.email,
                        "phone": contact.phone,
                    ],
                    encoding: URLEncoding.httpBody,
                )
                await MainActor.run {
                    self.getAllContacts()
                    self.clearAddViewFields()
                }
            } catch {
                print(error)
            }
        }
    }

    func getAllContacts() {
        Task {
            do {
                // Await the request's return
                let body = try await request("getall", method: .get)
                // Split names by newline delimiter
                let names = body.components(separatedBy: "\n")
                await MainActor.run {
                    // Set names up
                    self.contactNames = names
                    self.contactNames.removeLast()
                    self.mainScreen.tableViewContacts.reloadData()
                }
            } catch {
                print(error)
            }
        }
    }

    func getContactDetails(name: String) {
        Task {
            do {
                // Grab the body
                let body = try await request(
                    "details",
                    method: .get,
                    params: ["name": name],
                    encoding: URLEncoding.queryString
                )
                await MainActor.run {
                    // MARK: Does not need to be converted to contact before call
                    self.showDetailScreen(data: body)
                }
            } catch {
                print(error)
            }
        }
    }
    
    // Pops from the contacts
    @objc func contactDeleted(notification: Notification) {
        // Unpack the name, and remove it, only if it exists
        if let idx = self.contactNames.firstIndex(of: notification.object as! String) {
            self.contactNames.remove(at: idx)
        }
        
        // Reload data to see refresh
        self.mainScreen.tableViewContacts.reloadData()
    }
}

extension ViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        return contactNames.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: "names",
                for: indexPath
            ) as! ContactsTableViewCell
        cell.labelName.text = contactNames[indexPath.row]
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        getContactDetails(name: self.contactNames[indexPath.row])
    }
}

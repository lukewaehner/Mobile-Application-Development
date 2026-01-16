//
//  ViewController.swift
//  WA6_Waehner_6935
//
//  Created by Luke Waehner on 9/30/25.
//

import UIKit

class ViewController: UIViewController {

    var contacts: [Contact] = []
    var filtered: [Contact] = []
    var selectedFilter: String? = nil

    let contactTableScreen = ContactTableView()

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        navigationItem.title = "My Contacts"

        filtered = contacts

        // Add contact button
        let addButton = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )

        // Filter table button
        let filterSymbol = UIImage(
            systemName: "line.3.horizontal.decrease.circle.fill"
        )
        let filterButton = UIBarButtonItem(
            image: filterSymbol,
            style: .plain,
            target: nil,
            action: nil,
        )

        // Add filter button menu
        filterButton.menu = buildFilterMenu()

        navigationItem.rightBarButtonItems = [addButton, filterButton]

        contactTableScreen.contactTable.separatorStyle = .none

        contactTableScreen.contactTable.delegate = self
        contactTableScreen.contactTable.dataSource = self

        let tapRecognizer = UITapGestureRecognizer(
            target: self,
            action: #selector(hideKeyboardOnTap)
        )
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

    // Toggle the states for check next to the selected filter
    func buildFilterMenu() -> UIMenu {
        let all = UIAction(
            title: "All", // All filter
            state: selectedFilter == nil ? .on : .off
        ) { (_) in
            self.setFilter(nil) // don't pass a filter type to show we set for all
        }
        let items = Utilities.phoneTypes.map { t in
            UIAction(
                title: t, // grab each title
                state: selectedFilter == t ? .on : .off // check if it's the current filter
            ) { (_) in
                self.setFilter(t) // set the filter
            }
        }
        return UIMenu(title: "Filter by Type", children: [all] + items)
    }

    func setFilter(_ type: String?) {
        selectedFilter = type // update filter type
        navigationItem.rightBarButtonItems?[1].menu = buildFilterMenu() // update menu to show checkmarks
        applyFilter() // attach filter
    }

    func applyFilter() {
        if let t = selectedFilter {
            filtered = contacts.filter {
                $0.type?.lowercased() == t.lowercased() // lowercase comp
            }
        } else {
            filtered = contacts // returned nill -> set all
        }
        contactTableScreen.contactTable.reloadData() // refresh table
    }

    func addContact(_ contact: Contact) {
        contacts.append(contact)
        applyFilter()  // Refresh table
    }
    
    func checkDuplicate(_ contact: Contact) -> Int {
        // Duplicate phone #
        if contacts.filter({$0.phone == contact.phone }).count > 0 {
            return 1
        }
        // Duplicate emails
        if contacts.filter ({$0.email == contact.email }).count > 0 {
            return 2
        }
        // Send normal status code
        return 0
    }

    @objc func hideKeyboardOnTap() {
        view.endEditing(true)
    }
}

extension ViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int)
        -> Int
    {
        return filtered.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: "contact",
                for: indexPath
            ) as! TableViewContactCell
        let c = filtered[indexPath.row]

        cell.nameLabel.text = c.name
        if let email = c.email {
            cell.emailLabel.text = email
        }
        if let phone = c.phone {
            cell.phoneLabel.text = phone
        }
        if let phoneType = c.type {
            cell.typeLabel.text = phoneType
        }
        if let uwImage = c.image {
            cell.contactPhoto.image = uwImage
        }
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        let contact = filtered[indexPath.row]
        let displayScreen = DisplayContactController()
        displayScreen.displayContact = contact
        navigationController?.pushViewController(displayScreen, animated: true)

    }
}

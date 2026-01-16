//
//  ContactTableView.swift
//  WA6_Waehner_6935
//
//  Created by Luke Waehner on 9/30/25.
//

import UIKit

class ContactTableView: UIView {

    var contactTable: UITableView!

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white

        setupContactTable()
        initConstraints()
    }

    // Add the table to view
    func setupContactTable() {
        contactTable = UITableView()
        contactTable.register(TableViewContactCell.self, forCellReuseIdentifier: "contact")
        contactTable.translatesAutoresizingMaskIntoConstraints = false
        contactTable.separatorStyle = .none // Disable the separator lines, since we have a border already
        self.addSubview(contactTable)
    }

    // setup constraints
    func initConstraints() {
        NSLayoutConstraint.activate([
            contactTable.topAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.topAnchor,
                constant: 12
            ),
            contactTable.bottomAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.bottomAnchor,
                constant: -12
            ),
            contactTable.leadingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.leadingAnchor,
                constant: 12
            ),
            contactTable.trailingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.trailingAnchor,
                constant: -12
            ),
            
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

}

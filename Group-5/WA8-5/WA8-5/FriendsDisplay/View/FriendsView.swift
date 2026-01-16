//
//  FriendsView.swift
//  WA8-5
//
//  Created by Luke Waehner on 10/28/25.
//

import UIKit

class FriendsView: UIView {
    // Setup necessary items
    var friendsTable: UITableView!
    var labelText: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .white
        
        setupTableViewFriends()
        setupLabelText()
        initConstraints()
    }
    
    // Setup the required table view to support friends
    func setupTableViewFriends() {
        friendsTable = UITableView()
        friendsTable.register(FriendsTableViewCell.self, forCellReuseIdentifier: Configs.TableViewFriendsID)
        friendsTable.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(friendsTable)
    }
    
    func setupLabelText() {
        labelText = UILabel()
        labelText.text = ""
        labelText.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(labelText)
    }
    
    // Initialize constraints for UI elements
    func initConstraints() {
        NSLayoutConstraint.activate([
            labelText.topAnchor.constraint(equalTo: self.safeAreaLayoutGuide.topAnchor, constant: Design.Space.md),
            labelText.leadingAnchor.constraint(equalTo: self.safeAreaLayoutGuide.leadingAnchor, constant: Design.Space.md),
            
            friendsTable.topAnchor.constraint(equalTo: labelText.topAnchor, constant: Design.Space.md),
            friendsTable.leadingAnchor.constraint(equalTo: self.safeAreaLayoutGuide.leadingAnchor, constant: Design.Space.md),
            friendsTable.trailingAnchor.constraint(equalTo: self.safeAreaLayoutGuide.trailingAnchor, constant: -Design.Space.md),
            friendsTable.bottomAnchor.constraint(equalTo: self.safeAreaLayoutGuide.bottomAnchor, constant: -Design.Space.md),
        ])
        
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

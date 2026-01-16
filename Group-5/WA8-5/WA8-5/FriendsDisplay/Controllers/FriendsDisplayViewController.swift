//
//  FriendsDisplayViewController.swift
//  WA8-5
//
//  Created by Luke Waehner on 10/28/25.
//

import FirebaseAuth
import FirebaseFirestore
import UIKit

class FriendsDisplayViewController: UIViewController {
    // Initialize a array of Friends to display for the table
    var friendsList = [Friend]()

    let viewFriends = FriendsView()

    // Auth setup
    var handleAuth: AuthStateDidChangeListenerHandle?
    var currentUser: FirebaseAuth.User?
    var database = Firestore.firestore()

    override func loadView() {
        view = viewFriends
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        // Setup Auth Listener
        handleAuth = Auth.auth().addStateDidChangeListener { _, user in
            if let user = user {
                // User signed in
                self.currentUser = user
                self.viewFriends.labelText.text =
                    "Welcome, \(user.displayName ?? "User")."
                // NOTE: Enable / disable any actions here
                self.setupRightBarButton(isLoggedin: true)

                self.database.collection("users")
                    .addSnapshotListener(
                        includeMetadataChanges: false,
                        listener: { querySnapshot, _ in
                            if let documents = querySnapshot?.documents {
                                self.friendsList.removeAll()
                                for document in documents {
                                    do {
                                        let friend = try document.data(
                                            as: Friend.self
                                        )
                                        if friend.email.trimmingCharacters(
                                            in: .whitespacesAndNewlines
                                        ).lowercased()
                                            != self.currentUser?.email?
                                            .trimmingCharacters(
                                                in: .whitespacesAndNewlines
                                            ).lowercased()
                                        {
                                            self.friendsList.append(friend)
                                        }
                                    } catch {
                                        print("caught error")
                                    }
                                }
                                self.friendsList.sort(by: { $0.name < $1.name })
                                self.viewFriends.friendsTable.reloadData()
                            }
                        }
                    )
            } else {
                // Not signed in
                self.currentUser = nil
                self.viewFriends.labelText.text =
                    "Please sign in to view your chats."
                // NOTE: Other actions like enable / disable buttons here
                self.friendsList.removeAll()
                self.viewFriends.friendsTable.reloadData()
                self.setupRightBarButton(isLoggedin: false)
            }
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "My Chats"
        navigationController?.navigationBar.prefersLargeTitles = true  // Not needed, but can have?

        viewFriends.friendsTable.delegate = self
        viewFriends.friendsTable.dataSource = self
        viewFriends.friendsTable.separatorStyle = .none
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        Auth.auth().removeStateDidChangeListener(handleAuth!)
    }
}

extension FriendsDisplayViewController: UITableViewDelegate,
    UITableViewDataSource
{
    func tableView(_: UITableView, numberOfRowsInSection _: Int)
        -> Int
    {
        return friendsList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath)
        -> UITableViewCell
    {
        let cell =
            tableView.dequeueReusableCell(
                withIdentifier: Configs.TableViewFriendsID,
                for: indexPath
            ) as! FriendsTableViewCell
        cell.friendName.text = friendsList[indexPath.row].name
        // NOTE: If we add more elements to the table cell, set data  here
        // cell.<element>.text = friendsList[indexPath.row].email
        // cell.<element>.text = "\(friendsList[indexPath.row].phone)"
        return cell
    }

    func tableView(
        _ tableView: UITableView,
        didSelectRowAt indexPath: IndexPath
    ) {
        tableView.deselectRow(at: indexPath, animated: true)
        let friend = friendsList[indexPath.row]
        let vc = ChatDisplayViewController()
        vc.currentUser = Auth.auth().currentUser
        vc.friend = friend
        navigationController?.pushViewController(vc, animated: true)
    }
}

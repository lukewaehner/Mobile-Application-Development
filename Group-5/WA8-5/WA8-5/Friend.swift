//
//  Friend.swift
//  WA8-5
//
//  Created by Luke Waehner on 10/28/25.
//

import Foundation


// Data structure to represent a "Friend" (User) in FB
struct Friend: Codable {
    var name: String
    var email: String

    init(name: String, email: String) {
        self.name = name
        self.email = email
    }
}

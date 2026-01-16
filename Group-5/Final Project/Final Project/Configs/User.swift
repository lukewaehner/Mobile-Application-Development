//
//  User.swift
//  Final Project
//
//  Created by Waverly Hassman on 11/11/25.
//

import Foundation

// Data structure to represent a User in the app
struct User: Codable {
    var name: String
    var email: String
    var profilePhotoURL: String?
    
    init(name: String, email: String, profilePhotoURL: String? = nil) {
        self.name = name
        self.email = email
        self.profilePhotoURL = profilePhotoURL
    }
}

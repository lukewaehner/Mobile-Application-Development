//
//  Contact.swift
//  WA6-Waehner-6935
//
//  Created by Luke Waehner on 10/20/25.
//

import Foundation

struct Contact {
    var name: String
    var email: String
    var phone: Int

    init(name: String, email: String, phone: Int) {
        self.name = name
        self.email = email
        self.phone = phone
    }
}

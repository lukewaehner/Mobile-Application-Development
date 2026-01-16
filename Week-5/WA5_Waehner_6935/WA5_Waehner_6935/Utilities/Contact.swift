//
//  Contact.swift
//  WA5_Waehner_6935
//
//  Created by Luke Waehner on 9/30/25.
//

import Foundation
import UIKit

struct Contact {
    var name: String?
    var email: String?
    var phone: String?
    var type: String?
    var address: String?
    var image: UIImage?
    
    init(name: String? = nil, email: String? = nil, phone: String? = nil, type: String? = nil, address: String? = nil, image: UIImage? = nil) {
        self.name = name
        self.email = email
        self.phone = phone
        self.type = type
        self.address = address
        self.image = image
    }
}

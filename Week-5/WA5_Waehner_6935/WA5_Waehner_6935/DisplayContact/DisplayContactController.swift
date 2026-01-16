//
//  DisplayContactController.swift
//  WA5_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import UIKit

class DisplayContactController: UIViewController {

    let displayContactView = DisplayContact()
    var displayContact: Contact?
    
    override func loadView() {
        view = displayContactView
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        guard let displayContact else { return }
        displayContactView.nameLabel.text = displayContact.name!
        displayContactView.emailLabel.text = "Email: \(displayContact.email!)"
        displayContactView.phoneLabel.text = "Phone: \(displayContact.phone!) (\(displayContact.type!))"
        displayContactView.addressInputLabel.text = displayContact.address!
        displayContactView.contactPhoto.image = displayContact.image!
    }
}


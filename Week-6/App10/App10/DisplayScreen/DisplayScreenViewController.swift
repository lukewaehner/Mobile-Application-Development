//
//  DisplayScreenViewController.swift
//  App10
//
//  Created by Luke Waehner on 10/16/25.
//

import UIKit

class DisplayScreenViewController: UIViewController {

    var receivedContact: Contact?
    var displayScreen: DisplayScreenView?
    
    override func loadView() {
        displayScreen = DisplayScreenView()
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Attempt to unpack shown contact
        tryUnpackContact(contact: receivedContact)
    }
    
    func tryUnpackContact(contact: Contact?) {
        guard let contact = contact else {
            return
        }
        
        displayScreen?.nameLabel.text = contact.name
        displayScreen?.emailLabel.text = contact.email
        displayScreen?.phoneLabel.text = String(contact.phone)
    }
}

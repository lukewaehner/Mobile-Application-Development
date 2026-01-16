//
//  DisplayContact.swift
//  WA5_Waehner_6935
//
//  Created by Luke Waehner on 10/2/25.
//

import UIKit

class DisplayContact: UIView {

    var nameLabel: UILabel!
    var emailLabel: UILabel!
    var phoneLabel: UILabel!
    var addressLabel: UILabel!
    var addressInputLabel: UILabel!
    var contactPhoto: UIImageView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .white
        
        initElements()
        initConstraints()
    }
    
    func initElements() {
        nameLabel = UILabel()
        nameLabel.font = UIFont.boldSystemFont(ofSize: 32)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        emailLabel = UILabel()
        emailLabel.font = UIFont.systemFont(ofSize: 24)
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        
        phoneLabel = UILabel()
        phoneLabel.font = UIFont.systemFont(ofSize: 24)
        phoneLabel.translatesAutoresizingMaskIntoConstraints = false
        
        contactPhoto = UIImageView()
        contactPhoto.translatesAutoresizingMaskIntoConstraints = false
        contactPhoto.layer.cornerRadius = 12
        contactPhoto.clipsToBounds = true
        
        addressLabel = UILabel()
        addressLabel.text = "Address:"
        addressLabel.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        addressLabel.translatesAutoresizingMaskIntoConstraints = false
        
        addressInputLabel = UILabel()
        addressInputLabel.font = UIFont.systemFont(ofSize: 24)
        addressInputLabel.translatesAutoresizingMaskIntoConstraints = false
        addressInputLabel.numberOfLines = 0 // No max lines
        addressInputLabel.lineBreakMode = .byWordWrapping // Word wrap for breaks (shouldn't be necessary but)
        
        
        self.addSubview(nameLabel)
        self.addSubview(emailLabel)
        self.addSubview(phoneLabel)
        self.addSubview(addressLabel)
        self.addSubview(addressInputLabel)
        self.addSubview(contactPhoto)
    }
    
    func initConstraints() {
        let rowGap: CGFloat = 32.0
        let margin: CGFloat = 16.0
        NSLayoutConstraint.activate([
            contactPhoto.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: rowGap),
            contactPhoto.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            contactPhoto.widthAnchor.constraint(equalToConstant: 48*2),
            contactPhoto.heightAnchor.constraint(equalToConstant: 48*2),
            
            nameLabel.topAnchor.constraint(equalTo: contactPhoto.bottomAnchor, constant: rowGap),
            nameLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: rowGap),
            emailLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            phoneLabel.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: rowGap),
            phoneLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            addressLabel.topAnchor.constraint(equalTo: phoneLabel.bottomAnchor, constant: rowGap),
            addressLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            addressInputLabel.topAnchor.constraint(equalTo: addressLabel.bottomAnchor, constant: 8),
            addressInputLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

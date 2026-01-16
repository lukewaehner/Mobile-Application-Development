//
//  DisplayContact.swift
//  WA4_Waehner_6935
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
    }
    
    func initConstraints() {
        let rowGap: CGFloat = 32.0
        let margin: CGFloat = 16.0
        NSLayoutConstraint.activate([
            nameLabel.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: rowGap),
            nameLabel.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: rowGap),
            emailLabel.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: margin),
            emailLabel.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -margin),
            
            phoneLabel.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: rowGap),
            phoneLabel.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: margin),
            phoneLabel.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -margin),
            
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

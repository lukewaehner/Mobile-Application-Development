//
//  TableViewContactCellTableViewCell.swift
//  WA5_Waehner_6935
//
//  Created by Luke Waehner on 9/30/25.
//

import UIKit

class TableViewContactCell: UITableViewCell {
    var wrapperCellView: UIView!
    var nameLabel: UILabel!
    var emailLabel: UILabel!
    // MARK: Maybe we switch to # label + type label
    var contactPhoto: UIImageView!
    var phoneLabel: UILabel!
    var typeLabel: UILabel!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .white
        setupWrapperCellView()
        setupLabels()
        setupImage()
        initConstraints()
    }

    func setupWrapperCellView() {
        wrapperCellView = UITableViewCell()
        wrapperCellView.translatesAutoresizingMaskIntoConstraints = false
        // Round borders
        wrapperCellView.layer.cornerRadius = 10
        wrapperCellView.layer.borderWidth = 1
        wrapperCellView.layer.masksToBounds = true
        wrapperCellView.layer.borderColor = UIColor.gray.cgColor
        wrapperCellView.backgroundColor = .white
        self.addSubview(wrapperCellView)
    }

    func setupLabels() {
        nameLabel = UILabel()
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        nameLabel.font = UIFont.boldSystemFont(ofSize: 18)
        wrapperCellView.addSubview(nameLabel)

        emailLabel = UILabel()
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(emailLabel)

        phoneLabel = UILabel()
        phoneLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(phoneLabel)

        typeLabel = UILabel()
        typeLabel.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(typeLabel)
    }
    
    func setupImage() {
        contactPhoto = UIImageView()
        contactPhoto.image = UIImage(systemName: "photo")
        contactPhoto.contentMode = .scaleToFill
        contactPhoto.clipsToBounds = true
        contactPhoto.layer.cornerRadius = 12
        contactPhoto.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(contactPhoto)
        
    }
    func initConstraints() {
        NSLayoutConstraint.activate([
            wrapperCellView.topAnchor.constraint(
                equalTo: self.topAnchor,
                constant: 8
            ),
            wrapperCellView.leadingAnchor.constraint(
                equalTo: self.leadingAnchor,
                constant: 12
            ),
            wrapperCellView.trailingAnchor.constraint(
                equalTo: self.trailingAnchor,
                constant: -12
            ),
            wrapperCellView.bottomAnchor.constraint(
                equalTo: self.bottomAnchor,
                constant: -8
            ),
            
            // Setup image
            contactPhoto.centerYAnchor.constraint(equalTo: wrapperCellView.centerYAnchor),
            contactPhoto.leadingAnchor.constraint(equalTo: wrapperCellView.leadingAnchor, constant: 12),
//            contactPhoto.heightAnchor.constraint(equalTo: wrapperCellView.heightAnchor, constant: -12),
//            contactPhoto.widthAnchor.constraint(equalTo: wrapperCellView.heightAnchor, constant: -12),
            contactPhoto.heightAnchor.constraint(equalToConstant: 48),
            contactPhoto.widthAnchor.constraint(equalToConstant: 48),
            
            // Setup Labels

            nameLabel.topAnchor.constraint(
                equalTo: wrapperCellView.topAnchor,
                constant: 4
            ),
            nameLabel.leadingAnchor.constraint(
                equalTo: contactPhoto.trailingAnchor,
                constant: 8
            ),
//            nameLabel.heightAnchor.constraint(equalToConstant: 30),

            emailLabel.topAnchor.constraint(
                equalTo: nameLabel.bottomAnchor,
                constant: 4
            ),
            emailLabel.leadingAnchor.constraint(
                equalTo: nameLabel.leadingAnchor
            ),
//            emailLabel.heightAnchor.constraint(equalToConstant: 20),

            phoneLabel.topAnchor.constraint(
                equalTo: emailLabel.bottomAnchor,
                constant: 4
            ),
            phoneLabel.leadingAnchor.constraint(
                equalTo: nameLabel.leadingAnchor
            ),
            phoneLabel.bottomAnchor.constraint(equalTo: wrapperCellView.bottomAnchor, constant: -8),
//            phoneLabel.heightAnchor.constraint(equalToConstant: 20),

            typeLabel.centerYAnchor.constraint(
                equalTo: phoneLabel.centerYAnchor
            ),
            typeLabel.leadingAnchor.constraint(
                equalTo: phoneLabel.trailingAnchor,
                constant: 4
            ),
            
            
//            typeLabel.heightAnchor.constraint(equalToConstant: 20),
//            wrapperCellView.heightAnchor.constraint(equalToConstant: 120.0)
        ])
        
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}

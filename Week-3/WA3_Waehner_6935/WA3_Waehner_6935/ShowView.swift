//
//  ShowView.swift
//  WA3_Waehner_6935
//
//  Created by Luke Waehner on 9/28/25.
//

import UIKit

class ShowView: UIView {

    var nameLabel: UILabel!
    var emailLabel: UILabel!
    var phoneLabel: UILabel!
    var addressLabel: UILabel!
    var cityLabel: UILabel!
    var zipLabel: UILabel!
    var phoneTypeImage: UIImageView!

    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white

        initUI()
        initConstraints()
    }

    func initUI() {
        nameLabel = UILabel()
        nameLabel.text = "Name: "
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        emailLabel = UILabel()
        emailLabel.text = "Email: "
        emailLabel.translatesAutoresizingMaskIntoConstraints = false
        phoneLabel = UILabel()
        phoneLabel.text = "Phone: "
        phoneLabel.translatesAutoresizingMaskIntoConstraints = false
        addressLabel = UILabel()
        addressLabel.text = "Address: "
        addressLabel.translatesAutoresizingMaskIntoConstraints = false
        cityLabel = UILabel()
        cityLabel.text = ""
        cityLabel.translatesAutoresizingMaskIntoConstraints = false
        zipLabel = UILabel()
        zipLabel.text = "Zip: "
        zipLabel.translatesAutoresizingMaskIntoConstraints = false
        phoneTypeImage = UIImageView()
        phoneTypeImage.translatesAutoresizingMaskIntoConstraints = false
        phoneTypeImage.contentMode = .scaleAspectFit

        self.addSubview(nameLabel)
        self.addSubview(emailLabel)
        self.addSubview(phoneLabel)
        self.addSubview(addressLabel)
        self.addSubview(cityLabel)
        self.addSubview(zipLabel)
        self.addSubview(phoneTypeImage)

    }

    func initConstraints() {
        let margin: CGFloat = 24
        let rowGap: CGFloat = 24
        NSLayoutConstraint.activate(
            [
                nameLabel.topAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.topAnchor,
                    constant: 2 * rowGap
                ),
                nameLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                emailLabel.topAnchor.constraint(
                    equalTo: nameLabel.bottomAnchor,
                    constant: rowGap
                ),
                emailLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                phoneLabel.topAnchor.constraint(
                    equalTo: emailLabel.bottomAnchor,
                    constant: rowGap
                ),
                phoneLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                addressLabel.topAnchor.constraint(
                    equalTo: phoneLabel.bottomAnchor,
                    constant: rowGap
                ),
                addressLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                cityLabel.topAnchor.constraint(
                    equalTo: addressLabel.bottomAnchor,
                    constant: rowGap
                ),
                cityLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                zipLabel.topAnchor.constraint(
                    equalTo: cityLabel.bottomAnchor,
                    constant: rowGap
                ),
                zipLabel.leadingAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.leadingAnchor,
                    constant: margin
                ),
                phoneTypeImage.topAnchor.constraint(
                    equalTo: zipLabel.bottomAnchor,
                    constant: 2 * rowGap
                ),
                phoneTypeImage.centerXAnchor.constraint(
                    equalTo: safeAreaLayoutGuide.centerXAnchor
                ),
                phoneTypeImage.widthAnchor.constraint(equalToConstant: 50),
                phoneTypeImage.heightAnchor.constraint(equalToConstant: 50),
            ]
        )
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */

}

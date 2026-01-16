//
//  DisplayScreenView.swift
//  App10
//
//  Created by Luke Waehner on 10/16/25.
//

import UIKit

class DisplayScreenView: UIView {
    // Setup display info
    var scrollView: UIScrollView!

    var nameLabel: UILabel!
    var emailLabel: UILabel!
    var phoneLabel: UILabel!

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.backgroundColor = .white

        setupScrollable()
        initConstraints()
    }

    func setupScrollable() {
        scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(scrollView)

        displayLabels()
    }

    func displayLabels() {
        nameLabel = UILabel()
        nameLabel.translatesAutoresizingMaskIntoConstraints = false

        emailLabel = UILabel()
        emailLabel.translatesAutoresizingMaskIntoConstraints = false

        phoneLabel = UILabel()
        phoneLabel.translatesAutoresizingMaskIntoConstraints = false

        scrollView.addSubview(nameLabel)
        scrollView.addSubview(emailLabel)
        scrollView.addSubview(phoneLabel)
    }

    func initConstraints() {
        let rowGap: CGFloat = 32
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.topAnchor
            ),
            scrollView.bottomAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.bottomAnchor
            ),
            scrollView.leadingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.leadingAnchor
            ),
            scrollView.trailingAnchor.constraint(
                equalTo: self.safeAreaLayoutGuide.trailingAnchor
            ),
            
            // Setup labels
            nameLabel.topAnchor.constraint(
                equalTo: scrollView.topAnchor,
                constant: rowGap
            ),
            nameLabel.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            
            phoneLabel.topAnchor.constraint(
                equalTo: nameLabel.bottomAnchor,
                constant: rowGap
            ),
            phoneLabel.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
            
            emailLabel.topAnchor.constraint(
                equalTo: phoneLabel.bottomAnchor,
                constant: rowGap
            ),
            emailLabel.centerXAnchor.constraint(equalTo: scrollView.centerXAnchor),
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

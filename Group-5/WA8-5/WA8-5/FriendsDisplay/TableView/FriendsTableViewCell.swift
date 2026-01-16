//
//  FriendsViewTableViewCell.swift
//  WA8-5
//
//  Created by Luke Waehner on 10/28/25.
//

import UIKit

class FriendsTableViewCell: UITableViewCell {
    var wrapperCellView: UIView!
    var friendName: UILabel!
    // NOTE: Potential others cell dispays
    // var lastChatDate: UILabel!
    // var friendEmail: UILabel!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)

        setupWrapperCellView()
        setupNameLabel()

        initConstraints()
    }

    func setupWrapperCellView() {
        wrapperCellView = UIView()
        wrapperCellView.backgroundColor = .white
        wrapperCellView.layer.cornerRadius = 6.0
        wrapperCellView.layer.shadowColor = UIColor.gray.cgColor
        wrapperCellView.layer.shadowOffset = .zero
        wrapperCellView.layer.shadowRadius = 4.0
        wrapperCellView.layer.shadowOpacity = 0.4
        wrapperCellView.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(wrapperCellView)
    }

    func setupNameLabel() {
        friendName = UILabel()
        friendName.font = Design.Typog.body  // Call to custom UIConfig kit @GROUP
        friendName.translatesAutoresizingMaskIntoConstraints = false
        wrapperCellView.addSubview(friendName)
    }

    func initConstraints() {
        let gap: CGFloat = Design.Space.xs
        NSLayoutConstraint.activate([
            // Setup wrapper constraints
            wrapperCellView.topAnchor.constraint(
                equalTo: self.topAnchor,
                constant: gap
            ),
            wrapperCellView.leadingAnchor.constraint(
                equalTo: self.leadingAnchor,
                constant: gap
            ),
            wrapperCellView.trailingAnchor.constraint(
                equalTo: self.trailingAnchor,
                constant: -gap
            ),
            wrapperCellView.bottomAnchor.constraint(
                equalTo: self.bottomAnchor,
                constant: -gap
            ),

            // Start with name @ top left
            friendName.topAnchor.constraint(
                equalTo: wrapperCellView.topAnchor,
                constant: Design.Space.xs
            ),
            friendName.leadingAnchor.constraint(
                equalTo: wrapperCellView.leadingAnchor,
                constant: Design.Space.xs
            ),
            friendName.heightAnchor.constraint(
                equalToConstant: Design.Space.lg
            ),
            friendName.widthAnchor.constraint(lessThanOrEqualTo: wrapperCellView.widthAnchor),
            
            // NOTE: Whatever else we may need, photo, phone #, email, etc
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

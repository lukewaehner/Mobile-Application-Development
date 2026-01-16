//
//  SelfChatTableViewCell.swift
//  WA8-5
//
//  Created by Waverly Hassman on 11/5/25.
//

import UIKit

class SelfChatTableViewCell: BaseChatTableViewCell {
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        wrapper.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.15)
        initConstraints()
    }
    required init?(coder: NSCoder) { fatalError() }
    
    private func initConstraints() {
        NSLayoutConstraint.activate([
            // Wrapper constraints (right-aligned for self)
            wrapper.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            wrapper.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            wrapper.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            wrapper.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 80),
            wrapper.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.75),
            
            // Name label
            labelName.topAnchor.constraint(equalTo: wrapper.topAnchor, constant: 8),
            labelName.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 10),
            labelName.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor, constant: -10),
            
            // Text label
            labelText.topAnchor.constraint(equalTo: labelName.bottomAnchor, constant: 4),
            labelText.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 10),
            labelText.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor, constant: -10),
            
            // Time label
            labelTime.topAnchor.constraint(equalTo: labelText.bottomAnchor, constant: 4),
            labelTime.leadingAnchor.constraint(equalTo: wrapper.leadingAnchor, constant: 10),
            labelTime.trailingAnchor.constraint(equalTo: wrapper.trailingAnchor, constant: -10),
            labelTime.bottomAnchor.constraint(equalTo: wrapper.bottomAnchor, constant: -8)
        ])
    }
}

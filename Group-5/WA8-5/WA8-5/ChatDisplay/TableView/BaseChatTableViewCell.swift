//
//  BaseChatTableViewCell.swift
//  WA8-5
//
//  Created by Waverly Hassman on 11/5/25.
//

import UIKit

class BaseChatTableViewCell: UITableViewCell {
    var wrapper: UIView!
    var labelName: UILabel!
    var labelText: UILabel!
    var labelTime: UILabel!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear
        setupWrapper()
        setupLabels()
    }
    required init?(coder: NSCoder) { fatalError() }
    
    private func setupWrapper() {
        wrapper = UIView()
        wrapper.layer.cornerRadius = 12
        wrapper.clipsToBounds = true
        wrapper.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(wrapper)
    }
    
    private func setupLabels() {
        labelName = UILabel()
        labelName.font = .boldSystemFont(ofSize: 13)
        labelName.textColor = .secondaryLabel
        labelName.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(labelName)
        
        labelText = UILabel()
        labelText.font = .systemFont(ofSize: 16)
        labelText.numberOfLines = 0
        labelText.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(labelText)
        
        labelTime = UILabel()
        labelTime.font = .systemFont(ofSize: 11)
        labelTime.textColor = .secondaryLabel
        labelTime.translatesAutoresizingMaskIntoConstraints = false
        wrapper.addSubview(labelTime)
    }
}

//
//  ChatDisplayView.swift
//  WA8-5
//
//  Created by Waverly Hassman on 11/5/25.
//

import UIKit

class ChatDisplayView: UIView {
    var tableView: UITableView!
    var textFieldMessage: UITextField!
    var buttonSend: UIButton!
    private var inputContainer: UIView!
    private var inputBottomConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .white
        
        setupTableView()
        setupInputArea()
        initConstraints()
        setupKeyboardObservers()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func setupTableView() {
        tableView = UITableView()
        tableView.separatorStyle = .none
        tableView.backgroundColor = .white
        tableView.keyboardDismissMode = .interactive
        tableView.register(SelfChatTableViewCell.self, forCellReuseIdentifier: Configs.TableViewSelfChatID)
        tableView.register(FriendChatTableViewCell.self, forCellReuseIdentifier: Configs.TableViewFriendChatID)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(tableView)
    }
    
    func setupInputArea() {
        inputContainer = UIView()
        inputContainer.backgroundColor = .secondarySystemBackground
        inputContainer.layer.borderWidth = 0.5
        inputContainer.layer.borderColor = UIColor.separator.cgColor
        inputContainer.translatesAutoresizingMaskIntoConstraints = false
        self.addSubview(inputContainer)
        
        textFieldMessage = UITextField()
        textFieldMessage.placeholder = "Type a message..."
        textFieldMessage.borderStyle = .roundedRect
        textFieldMessage.font = .systemFont(ofSize: 16)
        textFieldMessage.translatesAutoresizingMaskIntoConstraints = false
        inputContainer.addSubview(textFieldMessage)
        
        buttonSend = UIButton(type: .system)
        buttonSend.setTitle("Send", for: .normal)
        buttonSend.titleLabel?.font = .boldSystemFont(ofSize: 16)
        buttonSend.setTitleColor(.systemBlue, for: .normal)
        buttonSend.translatesAutoresizingMaskIntoConstraints = false
        inputContainer.addSubview(buttonSend)
    }
    
    func initConstraints() {
        // Store the bottom constraint so we can animate it with keyboard
        inputBottomConstraint = inputContainer.bottomAnchor.constraint(equalTo: self.safeAreaLayoutGuide.bottomAnchor)
        
        NSLayoutConstraint.activate([
            // Table view fills space above input
            tableView.topAnchor.constraint(equalTo: self.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: inputContainer.topAnchor),
            
            // Input container at bottom
            inputContainer.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            inputContainer.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            inputBottomConstraint,
            inputContainer.heightAnchor.constraint(equalToConstant: 60),
            
            // Text field inside input container
            textFieldMessage.leadingAnchor.constraint(equalTo: inputContainer.leadingAnchor, constant: 12),
            textFieldMessage.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            textFieldMessage.heightAnchor.constraint(equalToConstant: 36),
            
            // Send button
            buttonSend.leadingAnchor.constraint(equalTo: textFieldMessage.trailingAnchor, constant: 8),
            buttonSend.trailingAnchor.constraint(equalTo: inputContainer.trailingAnchor, constant: -12),
            buttonSend.centerYAnchor.constraint(equalTo: inputContainer.centerYAnchor),
            buttonSend.widthAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    func setupKeyboardObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect,
              let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        // Move input container up by keyboard height
        inputBottomConstraint.constant = -keyboardFrame.height
        
        UIView.animate(withDuration: duration) {
            self.layoutIfNeeded()
        }
    }
    
    @objc func keyboardWillHide(_ notification: Notification) {
        guard let duration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? Double else {
            return
        }
        
        // Return input container to bottom
        inputBottomConstraint.constant = 0
        
        UIView.animate(withDuration: duration) {
            self.layoutIfNeeded()
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

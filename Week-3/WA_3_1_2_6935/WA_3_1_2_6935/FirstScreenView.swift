//
//  FirstScreenView.swift
//  WA_3_1_2_6935
//
//  Created by Luke Waehner on 9/24/25.
//

import UIKit

class FirstScreenView: UIView {

    
    // Row 1
    var button1: UIButton!
    var button2: UIButton!
    // Row 2
    var button3: UIButton!
    // Row 3
    var button4: UIButton!
    var button5: UIButton!
    // Row 4
    var button6: UIButton!
    var button7: UIButton!
    // Row 5
    var button8: UIButton!
    
    var globalSize: CGFloat = 24.0
    override init(frame: CGRect) {
        super.init(frame: frame)

        self.backgroundColor = .white

        setupButtons()
        initConstraints()

    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: Setup Variable Functions
    func setupButtons() {
        button1 = setUpButton(globalSize)
        button2 = setUpButton(globalSize)
        button3 = setUpButton((globalSize * 0.65))
        button4 = setUpButton((globalSize * 0.65))
        button5 = setUpButton((globalSize * 0.65))
        button6 = setUpButton((globalSize * 0.8))
        button7 = setUpButton((globalSize * 0.8))
        button8 = setUpButton((globalSize))
        
        self.addSubview(button1)
        self.addSubview(button2)
        self.addSubview(button3)
        self.addSubview(button4)
        self.addSubview(button5)
        self.addSubview(button6)
        self.addSubview(button7)
        self.addSubview(button8)
    }

    func setUpButton(_ fontSize: CGFloat) -> UIButton {
        let buttonRet = UIButton(type: .system)
        buttonRet.translatesAutoresizingMaskIntoConstraints = false
        buttonRet.setTitle("Button", for: .normal)
        buttonRet.titleLabel?.font = UIFont.systemFont(ofSize: fontSize)
        return buttonRet
    }
    
    func initConstraints() {
        NSLayoutConstraint.activate([
            // MARK: Row 1
            button1.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 48.0),
            button2.centerYAnchor.constraint(equalTo: button1.centerYAnchor),
            
            button1.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 24.0),
            button2.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -24.0),
            
            // MARK: Row 2
            
            button3.topAnchor.constraint(equalTo: button1.bottomAnchor, constant: 32), // row spacing
            button3.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor),
            
            // MARK: Row 3
            
            button4.topAnchor.constraint(equalTo: button3.bottomAnchor, constant: 32.0), // row spacing
            button5.centerYAnchor.constraint(equalTo: button4.centerYAnchor),
            
            button4.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 24.0),
            button5.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -24.0),
            
            
            // MARK: Row 4
            
            button6.topAnchor.constraint(equalTo: button4.bottomAnchor, constant: 32.0), // row spacing
            button7.centerYAnchor.constraint(equalTo: button6.centerYAnchor),
            
            button6.leadingAnchor.constraint(equalTo: safeAreaLayoutGuide.leadingAnchor, constant: 48.0),
            button7.trailingAnchor.constraint(equalTo: safeAreaLayoutGuide.trailingAnchor, constant: -48.0),
            
            // MARK: Row 5
            button8.topAnchor.constraint(equalTo: button6.bottomAnchor, constant: 32.0),
            button8.centerXAnchor.constraint(equalTo: safeAreaLayoutGuide.centerXAnchor)
        ])
    }
}

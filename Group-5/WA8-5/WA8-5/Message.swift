//
//  Message.swift
//  WA8-5
//
//  Created by Waverly Hassman on 11/5/25.
//

import Foundation

struct Message: Codable {
   var senderEmail: String
   var senderName: String
   var text: String
   var timestamp: Date
    
    init(senderEmail: String, senderName: String, text: String) {
        self.senderEmail = senderEmail
        self.senderName = senderName
        self.text = text
        self.timestamp = Date()
    }
}

//
//  User.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData

/// User model for authentication and user data
@Model
final class User {
    var id: UUID
    var email: String
    var username: String
    var passwordHash: String // In production, use proper hashing
    var createdAt: Date
    var profileImageURL: String?
    @Relationship(deleteRule: .cascade)
    var links: [LinkItem]?
    
    init(email: String, username: String, passwordHash: String) {
        self.id = UUID()
        self.email = email
        self.username = username
        self.passwordHash = passwordHash
        self.createdAt = Date()
        self.links = []
    }
}


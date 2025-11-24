//
//  LinkItem.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData

/// LinkItem model representing a saved link with metadata
@Model
final class LinkItem {
    var id: UUID
    var url: String
    var title: String
    var notes: String?
    var createdAt: Date
    @Relationship(deleteRule: .nullify)
    var tags: [Tag]?
    @Relationship(deleteRule: .nullify, inverse: \Category.links)
    var category: Category?
    @Relationship(deleteRule: .nullify)
    var user: User?
    
    init(url: String, title: String, notes: String? = nil, category: Category? = nil, tags: [Tag] = [], user: User? = nil) {
        self.id = UUID()
        self.url = url
        self.title = title
        self.notes = notes
        self.createdAt = Date()
        self.category = category
        self.tags = tags
        self.user = user
    }
}


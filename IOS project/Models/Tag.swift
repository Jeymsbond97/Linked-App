//
//  Tag.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData

/// Tag model for categorizing links
@Model
final class Tag {
    var id: UUID
    var name: String
    var createdAt: Date
    @Relationship(deleteRule: .nullify, inverse: \LinkItem.tags)
    var links: [LinkItem]?
    
    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.links = []
    }
}


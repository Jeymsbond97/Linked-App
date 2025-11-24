//
//  Category.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData

/// Category model for organizing links
@Model
final class Category {
    var id: UUID
    var name: String
    var createdAt: Date
    var links: [LinkItem]?
    
    init(name: String) {
        self.id = UUID()
        self.name = name
        self.createdAt = Date()
        self.links = []
    }
}


//
//  TagsViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for managing tags
@MainActor
class TagsViewModel: ObservableObject {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Creates a new tag
    func createTag(name: String) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return false }
        
        // Check if tag already exists - fetch all and filter in Swift
        let descriptor = FetchDescriptor<Tag>()
        
        if let allTags = try? modelContext.fetch(descriptor) {
            let existingTag = allTags.first { $0.name == trimmedName }
            if existingTag != nil {
                return false // Tag already exists
            }
        }
        
        let tag = Tag(name: trimmedName)
        modelContext.insert(tag)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes a tag
    func deleteTag(_ tag: Tag) {
        modelContext.delete(tag)
        try? modelContext.save()
    }
    
    /// Renames a tag
    func renameTag(_ tag: Tag, newName: String) -> Bool {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return false }
        
        // Check if another tag with this name exists (excluding current tag)
        // Fetch all tags and filter in Swift to avoid predicate issues
        let descriptor = FetchDescriptor<Tag>()
        
        if let allTags = try? modelContext.fetch(descriptor) {
            let tagId = tag.id
            let otherTagWithSameName = allTags.first { existingTag in
                existingTag.id != tagId && existingTag.name == trimmedName
            }
            if otherTagWithSameName != nil {
                return false // Tag name already exists
            }
        }
        
        tag.name = trimmedName
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}


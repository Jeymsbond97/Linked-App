//
//  CategoriesViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for managing categories
@MainActor
class CategoriesViewModel: ObservableObject {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Creates a new category
    func createCategory(name: String) -> Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return false }
        
        // Check if category already exists - fetch all and filter in Swift
        let descriptor = FetchDescriptor<Category>()
        
        if let allCategories = try? modelContext.fetch(descriptor) {
            let existingCategory = allCategories.first { $0.name == trimmedName }
            if existingCategory != nil {
                return false // Category already exists
            }
        }
        
        let category = Category(name: trimmedName)
        modelContext.insert(category)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes a category
    func deleteCategory(_ category: Category) {
        modelContext.delete(category)
        try? modelContext.save()
    }
    
    /// Renames a category
    func renameCategory(_ category: Category, newName: String) -> Bool {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return false }
        
        // Check if another category with this name exists (excluding current category)
        // Fetch all categories and filter in Swift to avoid predicate issues
        let descriptor = FetchDescriptor<Category>()
        
        if let allCategories = try? modelContext.fetch(descriptor) {
            let categoryId = category.id
            let otherCategoryWithSameName = allCategories.first { existingCategory in
                existingCategory.id != categoryId && existingCategory.name == trimmedName
            }
            if otherCategoryWithSameName != nil {
                return false // Category name already exists
            }
        }
        
        category.name = trimmedName
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}


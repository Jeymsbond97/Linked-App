//
//  LinksViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for managing links list, search, filtering, and sorting
@MainActor
class LinksViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var selectedTag: Tag? = nil
    @Published var selectedCategory: Category? = nil
    @Published var sortOption: SortOption = .newestFirst
    
    enum SortOption: String, CaseIterable {
        case newestFirst = "Newest First"
        case alphabetical = "Alphabetical"
    }
    
    /// Filters and sorts links based on current search and filter criteria
    func filteredAndSortedLinks(from links: [LinkItem]) -> [LinkItem] {
        // Start with all links
        var filtered: [LinkItem] = links
        
        // Filter by search text
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            filtered = filtered.filter { item in
                item.title.lowercased().contains(query) ||
                item.url.lowercased().contains(query) ||
                (item.notes?.lowercased().contains(query) ?? false)
            }
        }
        
        // Filter by tag
        if let tag = selectedTag {
            filtered = filtered.filter { item in
                guard let itemTags = item.tags else { return false }
                return itemTags.contains(tag)
            }
        }
        
        // Filter by category
        if let category = selectedCategory {
            let targetCategoryId = category.id
            filtered = filtered.filter { item in
                guard let itemCategory = item.category else { return false }
                return itemCategory.id == targetCategoryId
            }
        }
        
        // Sort
        let sorted: [LinkItem]
        switch sortOption {
        case .newestFirst:
            sorted = filtered.sorted { item1, item2 in
                item1.createdAt > item2.createdAt
            }
        case .alphabetical:
            sorted = filtered.sorted { item1, item2 in
                item1.title < item2.title
            }
        }
        
        return sorted
    }
    
    /// Clears all filters
    func clearFilters() {
        selectedTag = nil
        selectedCategory = nil
        searchText = ""
    }
}


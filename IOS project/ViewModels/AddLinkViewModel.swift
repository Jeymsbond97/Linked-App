//
//  AddLinkViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for adding and editing links
@MainActor
class AddLinkViewModel: ObservableObject {
    @Published var urlString: String = ""
    @Published var title: String = ""
    @Published var notes: String = ""
    @Published var selectedTags: Set<Tag> = []
    @Published var selectedCategory: Category? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    
    private var modelContext: ModelContext
    var currentUser: User? = nil
    
    init(modelContext: ModelContext, user: User? = nil) {
        self.modelContext = modelContext
        self.currentUser = user
    }
    
    /// Validates URL string
    func isValidURL() -> Bool {
        guard !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        return URL(string: urlString.trimmingCharacters(in: .whitespacesAndNewlines)) != nil
    }
    
    /// Extracts title from URL using LinkPreviewService
    func extractTitleFromURL() async {
        guard isValidURL() else { return }
        
        isLoading = true
        errorMessage = nil
        
        let trimmedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if let extractedTitle = await LinkPreviewService.extractTitle(from: trimmedURL) {
            title = extractedTitle
        } else {
            // Fallback to URL if extraction fails
            if let url = URL(string: trimmedURL) {
                title = url.host ?? trimmedURL
            }
        }
        
        isLoading = false
    }
    
    /// Saves the link to SwiftData
    func saveLink() -> Bool {
        guard isValidURL() else {
            errorMessage = "Please enter a valid URL"
            return false
        }
        
        let trimmedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty else {
            errorMessage = "Please enter a title"
            return false
        }
        
        let notesText = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalNotes = notesText.isEmpty ? nil : notesText
        
        let linkItem = LinkItem(
            url: trimmedURL,
            title: trimmedTitle,
            notes: finalNotes,
            category: selectedCategory,
            tags: Array(selectedTags),
            user: currentUser
        )
        
        modelContext.insert(linkItem)
        
        do {
            try modelContext.save()
            return true
        } catch {
            errorMessage = "Failed to save link: \(error.localizedDescription)"
            return false
        }
    }
    
    /// Resets the form
    func reset() {
        urlString = ""
        title = ""
        notes = ""
        selectedTags = []
        selectedCategory = nil
        errorMessage = nil
    }
}


//
//  UserViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for managing current user session
@MainActor
class UserViewModel: ObservableObject {
    @Published var currentUser: User? = nil
    @Published var isAuthenticated: Bool = false
    
    var modelContext: ModelContext?
    
    init(modelContext: ModelContext? = nil) {
        self.modelContext = modelContext
        // Check for saved session (in production, use secure storage)
        loadSavedUser()
    }
    
    /// Loads saved user session
    private func loadSavedUser() {
        // In production, load from secure storage
        // For now, we'll check if any user exists (demo mode)
    }
    
    /// Sets the current user
    func setUser(_ user: User) {
        currentUser = user
        isAuthenticated = true
    }
    
    /// Logs out the current user
    func logout() {
        currentUser = nil
        isAuthenticated = false
    }
    
    /// Gets user's links count
    func getUserLinksCount() -> Int {
        currentUser?.links?.count ?? 0
    }
}


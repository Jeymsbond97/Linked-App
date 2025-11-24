//
//  ProfileViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for editing user profile
@MainActor
class ProfileViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var email: String = ""
    @Published var currentPassword: String = ""
    @Published var newPassword: String = ""
    @Published var confirmPassword: String = ""
    #if os(iOS)
    @Published var profileImage: UIImage? = nil
    #else
    @Published var profileImage: NSImage? = nil
    #endif
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false
    
    private var modelContext: ModelContext
    private var user: User
    
    init(modelContext: ModelContext, user: User) {
        self.modelContext = modelContext
        self.user = user
        self.username = user.username
        self.email = user.email
    }
    
    /// Validates email format
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    /// Validates password strength
    func isValidPassword() -> Bool {
        newPassword.count >= 6
    }
    
    /// Validates passwords match
    func passwordsMatch() -> Bool {
        newPassword == confirmPassword
    }
    
    /// Simple password hashing (for demo - use proper hashing in production)
    private func hashPassword(_ password: String) -> String {
        return password.data(using: .utf8)?.base64EncodedString() ?? ""
    }
    
    /// Updates user profile
    func updateProfile() -> Bool {
        guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Username cannot be empty"
            return false
        }
        
        guard isValidEmail() else {
            errorMessage = "Please enter a valid email"
            return false
        }
        
        // Check if email is already taken by another user
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { $0.email == email }
        )
        
        if let existingUsers = try? modelContext.fetch(descriptor),
           let existingUser = existingUsers.first,
           existingUser.id != user.id {
            errorMessage = "Email already taken"
            return false
        }
        
        // Update basic info
        user.username = username.trimmingCharacters(in: .whitespacesAndNewlines)
        user.email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Update password if provided
        if !newPassword.isEmpty {
            guard !currentPassword.isEmpty else {
                errorMessage = "Please enter current password"
                return false
            }
            
            // Verify current password
            let currentPasswordHash = hashPassword(currentPassword)
            guard user.passwordHash == currentPasswordHash else {
                errorMessage = "Current password is incorrect"
                return false
            }
            
            guard isValidPassword() else {
                errorMessage = "New password must be at least 6 characters"
                return false
            }
            
            guard passwordsMatch() else {
                errorMessage = "New passwords do not match"
                return false
            }
            
            user.passwordHash = hashPassword(newPassword)
        }
        
        // Save profile image if provided
        #if os(iOS)
        if let image = profileImage {
            saveProfileImage(image)
        }
        #else
        if let image = profileImage {
            saveProfileImage(image)
        }
        #endif
        
        do {
            try modelContext.save()
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Failed to update profile: \(error.localizedDescription)"
            return false
        }
    }
    
    /// Saves profile image locally (in production, upload to server)
    #if os(iOS)
    private func saveProfileImage(_ image: UIImage) {
        // Save to documents directory
        if let imageData = image.jpegData(compressionQuality: 0.8) {
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let imagePath = documentsPath.appendingPathComponent("profile_\(user.id.uuidString).jpg")
            
            try? imageData.write(to: imagePath)
            user.profileImageURL = imagePath.path
        }
    }
    #else
    private func saveProfileImage(_ image: NSImage) {
        // Save to documents directory
        if let tiffData = image.tiffRepresentation,
           let bitmapImage = NSBitmapImageRep(data: tiffData),
           let imageData = bitmapImage.representation(using: .jpeg, properties: [.compressionFactor: 0.8]) {
            let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            let imagePath = documentsPath.appendingPathComponent("profile_\(user.id.uuidString).jpg")
            
            try? imageData.write(to: imagePath)
            user.profileImageURL = imagePath.path
        }
    }
    #endif
}

#if os(iOS)
import UIKit
#else
import AppKit
#endif


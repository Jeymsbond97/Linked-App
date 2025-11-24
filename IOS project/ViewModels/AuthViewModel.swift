//
//  AuthViewModel.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation
import SwiftData
import SwiftUI

/// ViewModel for authentication (login/signup)
@MainActor
class AuthViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var confirmPassword: String = ""
    @Published var isSignUp: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isLoading: Bool = false
    
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Validates email format
    func isValidEmail() -> Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: email)
    }
    
    /// Validates password strength
    func isValidPassword() -> Bool {
        password.count >= 6
    }
    
    /// Validates passwords match
    func passwordsMatch() -> Bool {
        password == confirmPassword
    }
    
    /// Simple password hashing (for demo - use proper hashing in production)
    private func hashPassword(_ password: String) -> String {
        // In production, use proper hashing like bcrypt
        return password.data(using: .utf8)?.base64EncodedString() ?? ""
    }
    
    /// Signs up a new user
    func signUp() -> User? {
        guard !email.isEmpty, !username.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields"
            return nil
        }
        
        guard isValidEmail() else {
            errorMessage = "Please enter a valid email"
            return nil
        }
        
        guard isValidPassword() else {
            errorMessage = "Password must be at least 6 characters"
            return nil
        }
        
        guard passwordsMatch() else {
            errorMessage = "Passwords do not match"
            return nil
        }
        
        // Check if user already exists
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { $0.email == email }
        )
        
        if let existingUsers = try? modelContext.fetch(descriptor), !existingUsers.isEmpty {
            errorMessage = "Email already registered"
            return nil
        }
        
        let user = User(
            email: email,
            username: username,
            passwordHash: hashPassword(password)
        )
        
        modelContext.insert(user)
        
        do {
            try modelContext.save()
            errorMessage = nil
            return user
        } catch {
            errorMessage = "Failed to create account: \(error.localizedDescription)"
            return nil
        }
    }
    
    /// Logs in a user
    func login() -> User? {
        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter email and password"
            return nil
        }
        
        let passwordHash = hashPassword(password)
        let descriptor = FetchDescriptor<User>(
            predicate: #Predicate<User> { $0.email == email && $0.passwordHash == passwordHash }
        )
        
        if let users = try? modelContext.fetch(descriptor), let user = users.first {
            errorMessage = nil
            return user
        } else {
            errorMessage = "Invalid email or password"
            return nil
        }
    }
    
    /// Resets the form
    func reset() {
        email = ""
        username = ""
        password = ""
        confirmPassword = ""
        errorMessage = nil
    }
}


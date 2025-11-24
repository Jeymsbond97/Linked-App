//
//  AuthView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

/// Beautiful authentication screen with login and signup
struct AuthView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var viewModel: AuthViewModel
    @ObservedObject var userViewModel: UserViewModel
    @State private var showPassword = false
    
    init(modelContext: ModelContext, userViewModel: UserViewModel) {
        _viewModel = StateObject(wrappedValue: AuthViewModel(modelContext: modelContext))
        self.userViewModel = userViewModel
    }
    
    var body: some View {
        ZStack {
            // Beautiful gradient background
            AppTheme.primaryGradient
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                Spacer()
                
                // App Logo/Title
                VStack(spacing: 16) {
                    Image(systemName: "link.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    Text("LinkJeyms")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
                    
                    Text(viewModel.isSignUp ? "Create your account" : "Welcome back")
                        .font(.title3)
                        .foregroundColor(.white.opacity(0.9))
                }
                .padding(.bottom, 50)
                
                // Auth Form Card
                VStack(spacing: 24) {
                    // Toggle between Login and Signup
                    Picker("Mode", selection: $viewModel.isSignUp) {
                        Text("Login").tag(false)
                        Text("Sign Up").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    // Form Fields
                    VStack(spacing: 20) {
                        // Email Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Email")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                            
                            HStack {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(AppTheme.accentColor)
                                    .frame(width: 20)
                                
                                TextField("your@email.com", text: $viewModel.email)
                                    .textContentType(.emailAddress)
                                    #if os(iOS)
                                    .keyboardType(.emailAddress)
                                    .autocapitalization(.none)
                                    #endif
                                    .foregroundColor(AppTheme.textPrimary)
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(viewModel.isValidEmail() || viewModel.email.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                            )
                        }
                        
                        // Username Field (Signup only)
                        if viewModel.isSignUp {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Username")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                HStack {
                                    Image(systemName: "person.fill")
                                        .foregroundColor(AppTheme.accentColor)
                                        .frame(width: 20)
                                    
                                    TextField("username", text: $viewModel.username)
                                        .textContentType(.username)
                                        #if os(iOS)
                                        .autocapitalization(.none)
                                        #endif
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                            }
                        }
                        
                        // Password Field
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Password")
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(AppTheme.accentColor)
                                    .frame(width: 20)
                                
                                if showPassword {
                                    TextField("Password", text: $viewModel.password)
                                        .textContentType(viewModel.isSignUp ? .newPassword : .password)
                                        .foregroundColor(AppTheme.textPrimary)
                                } else {
                                    SecureField("Password", text: $viewModel.password)
                                        .textContentType(viewModel.isSignUp ? .newPassword : .password)
                                }
                                
                                Button {
                                    showPassword.toggle()
                                } label: {
                                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(viewModel.isValidPassword() || viewModel.password.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                            )
                        }
                        
                        // Confirm Password (Signup only)
                        if viewModel.isSignUp {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirm Password")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                HStack {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(AppTheme.accentColor)
                                        .frame(width: 20)
                                    
                                    if showPassword {
                                        TextField("Confirm Password", text: $viewModel.confirmPassword)
                                            .textContentType(.newPassword)
                                            .foregroundColor(AppTheme.textPrimary)
                                    } else {
                                        SecureField("Confirm Password", text: $viewModel.confirmPassword)
                                            .textContentType(.newPassword)
                                    }
                                }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(viewModel.passwordsMatch() || viewModel.confirmPassword.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                                )
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(AppTheme.error)
                            .padding(.horizontal)
                    }
                    
                    // Submit Button
                    Button {
                        if viewModel.isSignUp {
                            if let user = viewModel.signUp() {
                                userViewModel.setUser(user)
                            }
                        } else {
                            if let user = viewModel.login() {
                                userViewModel.setUser(user)
                            }
                        }
                    } label: {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text(viewModel.isSignUp ? "Create Account" : "Sign In")
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [AppTheme.primaryBlue, AppTheme.primaryPurple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(12)
                        .shadow(color: AppTheme.primaryBlue.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                    .disabled(viewModel.isLoading)
                }
                .background(AppTheme.backgroundSecondary)
                #if os(iOS)
                .cornerRadius(30, corners: [.topLeft, .topRight])
                #else
                .cornerRadius(30)
                #endif
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -5)
            }
        }
    }
}

// Extension for custom corner radius
#if os(iOS)
import UIKit

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners
    
    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
#endif


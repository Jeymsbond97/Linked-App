//
//  ProfileEditView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData
#if os(iOS)
import UIKit
import PhotosUI
#endif

/// Beautiful profile edit screen
struct ProfileEditView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var userViewModel: UserViewModel
    
    @StateObject private var viewModel: ProfileViewModel
    @State private var showingImagePicker = false
    #if os(iOS)
    @State private var selectedPhoto: PhotosPickerItem? = nil
    #endif
    
    init(userViewModel: UserViewModel, modelContext: ModelContext) {
        guard let user = userViewModel.currentUser else {
            fatalError("User must be logged in")
        }
        _viewModel = StateObject(wrappedValue: ProfileViewModel(modelContext: modelContext, user: user))
        self.userViewModel = userViewModel
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Image Section
                        VStack(spacing: 16) {
                            ZStack {
                                #if os(iOS)
                                if let image = viewModel.profileImage {
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                } else if let imageURL = userViewModel.currentUser?.profileImageURL,
                                          !imageURL.isEmpty {
                                    let url = URL(fileURLWithPath: imageURL)
                                    if let imageData = try? Data(contentsOf: url),
                                       let uiImage = UIImage(data: imageData) {
                                        Image(uiImage: uiImage)
                                            .resizable()
                                            .scaledToFill()
                                    } else {
                                        Circle()
                                            .fill(AppTheme.primaryGradient)
                                        
                                        Text(userViewModel.currentUser?.username.prefix(1).uppercased() ?? "U")
                                            .font(.system(size: 50, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                } else {
                                    Circle()
                                        .fill(AppTheme.primaryGradient)
                                    
                                    Text(userViewModel.currentUser?.username.prefix(1).uppercased() ?? "U")
                                        .font(.system(size: 50, weight: .bold))
                                        .foregroundColor(.white)
                                }
                                #else
                                Circle()
                                    .fill(AppTheme.primaryGradient)
                                
                                Text(userViewModel.currentUser?.username.prefix(1).uppercased() ?? "U")
                                    .font(.system(size: 50, weight: .bold))
                                    .foregroundColor(.white)
                                #endif
                            }
                            .frame(width: 120, height: 120)
                            .clipShape(Circle())
                            .shadow(color: AppTheme.primaryBlue.opacity(0.5), radius: 15, x: 0, y: 5)
                            
                            #if os(iOS)
                            Button {
                                showingImagePicker = true
                            } label: {
                                HStack {
                                    Image(systemName: "photo.fill")
                                    Text("Change Photo")
                                }
                                .font(.subheadline)
                                .foregroundColor(AppTheme.accentColor)
                                .padding()
                                .background(AppTheme.accentColor.opacity(0.2))
                                .cornerRadius(12)
                            }
                            .photosPicker(
                                isPresented: $showingImagePicker,
                                selection: $selectedPhoto,
                                matching: .images
                            )
                            .onChange(of: selectedPhoto) { _, newValue in
                                Task {
                                    if let data = try? await newValue?.loadTransferable(type: Data.self),
                                       let image = UIImage(data: data) {
                                        viewModel.profileImage = image
                                    }
                                }
                            }
                            #endif
                        }
                        .padding(.top, 20)
                        
                        // Username Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Username", systemImage: "person.fill")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            TextField("Username", text: $viewModel.username)
                                .foregroundColor(AppTheme.textPrimary)
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Email Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Email", systemImage: "envelope.fill")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            TextField("Email", text: $viewModel.email)
                                #if os(iOS)
                                .keyboardType(.emailAddress)
                                .autocapitalization(.none)
                                #endif
                                .foregroundColor(AppTheme.textPrimary)
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(viewModel.isValidEmail() || viewModel.email.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                                )
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Password Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Change Password", systemImage: "lock.fill")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            VStack(spacing: 12) {
                                SecureField("Current Password", text: $viewModel.currentPassword)
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding()
                                    .background(AppTheme.backgroundSecondary)
                                    .cornerRadius(12)
                                
                                SecureField("New Password", text: $viewModel.newPassword)
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding()
                                    .background(AppTheme.backgroundSecondary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(viewModel.isValidPassword() || viewModel.newPassword.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                                    )
                                
                                SecureField("Confirm New Password", text: $viewModel.confirmPassword)
                                    .foregroundColor(AppTheme.textPrimary)
                                    .padding()
                                    .background(AppTheme.backgroundSecondary)
                                    .cornerRadius(12)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(viewModel.passwordsMatch() || viewModel.confirmPassword.isEmpty ? Color.clear : AppTheme.error, lineWidth: 1)
                                    )
                            }
                            
                            Text("Leave blank to keep current password")
                                .font(.caption)
                                .foregroundColor(AppTheme.textTertiary)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Error Message
                        if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(AppTheme.error)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(AppTheme.error.opacity(0.1))
                                .cornerRadius(12)
                        }
                        
                        // Save Button
                        Button {
                            if viewModel.updateProfile() {
                                // Update userViewModel
                                if let updatedUser = userViewModel.currentUser {
                                    userViewModel.setUser(updatedUser)
                                }
                                dismiss()
                            }
                        } label: {
                            HStack {
                                Text("Save Changes")
                                    .font(.headline)
                                    .foregroundColor(.white)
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
                    }
                    .padding()
                }
            }
            .navigationTitle("Edit Profile")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.textSecondary)
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                #endif
            }
        }
    }
}


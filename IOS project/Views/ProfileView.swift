//
//  ProfileView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

/// Beautiful user profile page showing user info and statistics
struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @ObservedObject var userViewModel: UserViewModel
    @Query(sort: \LinkItem.createdAt, order: .reverse) private var allLinks: [LinkItem]
    @Query private var allTags: [Tag]
    @Query private var allCategories: [Category]
    @State private var showingLogoutAlert = false
    @State private var showingEditProfile = false
    
    var userLinks: [LinkItem] {
        guard let user = userViewModel.currentUser else { return [] }
        return allLinks.filter { $0.user?.id == user.id }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        VStack(spacing: 16) {
                            // Profile Image
                            ZStack {
                                #if os(iOS)
                                if let imageURL = userViewModel.currentUser?.profileImageURL,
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
                            
                            // User Info
                            VStack(spacing: 4) {
                                Text(userViewModel.currentUser?.username ?? "User")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(AppTheme.textPrimary)
                                
                                Text(userViewModel.currentUser?.email ?? "")
                                    .font(.subheadline)
                                    .foregroundColor(AppTheme.textSecondary)
                                
                                Text("Member since \(userViewModel.currentUser?.createdAt.formatted(date: .abbreviated, time: .omitted) ?? "")")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.textTertiary)
                            }
                        }
                        .padding(.top, 20)
                        
                        // Statistics Cards
                        HStack(spacing: 16) {
                            StatCard(
                                title: "Links",
                                value: "\(userLinks.count)",
                                icon: "link",
                                color: AppTheme.tagBlue
                            )
                            
                            StatCard(
                                title: "Tags",
                                value: "\(Set(userLinks.flatMap { $0.tags ?? [] }).count)",
                                icon: "tag.fill",
                                color: AppTheme.tagPurple
                            )
                            
                            StatCard(
                                title: "Categories",
                                value: "\(Set(userLinks.compactMap { $0.category }).count)",
                                icon: "folder.fill",
                                color: AppTheme.categoryOrange
                            )
                        }
                        .padding(.horizontal)
                        
                        // Quick Actions
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quick Actions")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                                .padding(.horizontal)
                            
                            VStack(spacing: 12) {
                                ActionRow(
                                    icon: "square.and.arrow.up",
                                    title: "Share App",
                                    color: AppTheme.tagGreen
                                ) {
                                    shareApp()
                                }
                                
                                ActionRow(
                                    icon: "pencil.circle.fill",
                                    title: "Edit Profile",
                                    color: AppTheme.accentColor
                                ) {
                                    showingEditProfile = true
                                }
                                
                                ActionRow(
                                    icon: "arrow.right.square",
                                    title: "Log Out",
                                    color: AppTheme.error
                                ) {
                                    showingLogoutAlert = true
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        Spacer(minLength: 20)
                    }
                }
            }
            .navigationTitle("My Profile")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingLogoutAlert = true
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(AppTheme.error)
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingLogoutAlert = true
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(AppTheme.error)
                    }
                }
                #endif
            }
            .alert("Log Out", isPresented: $showingLogoutAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Log Out", role: .destructive) {
                    userViewModel.logout()
                }
            } message: {
                Text("Are you sure you want to log out?")
            }
            .sheet(isPresented: $showingEditProfile) {
                ProfileEditView(userViewModel: userViewModel, modelContext: modelContext)
            }
        }
    }
    
    private func shareApp() {
        #if os(iOS)
        let activityVC = UIActivityViewController(
            activityItems: ["Check out LinkJeyms - the best link manager app!"],
            applicationActivities: nil
        )
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
        #endif
    }
}

// Statistics Card Component
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(AppTheme.textPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(AppTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

// Action Row Component
struct ActionRow: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                    .frame(width: 40, height: 40)
                    .background(color.opacity(0.15))
                    .cornerRadius(10)
                
                Text(title)
                    .font(.body)
                    .foregroundColor(AppTheme.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(AppTheme.textTertiary)
            }
            .padding()
            .background(AppTheme.cardBackground)
            .cornerRadius(12)
        }
    }
}

#if os(iOS)
import UIKit
#else
import AppKit
#endif


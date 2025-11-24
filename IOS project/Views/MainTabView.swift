//
//  MainTabView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

/// Main tab view containing Links, Tags & Categories, and Profile tabs
struct MainTabView: View {
    @Query(sort: \Tag.name) private var tags: [Tag]
    @Query(sort: \Category.name) private var categories: [Category]
    @StateObject private var linksViewModel = LinksViewModel()
    @EnvironmentObject var userViewModel: UserViewModel
    
    var body: some View {
        TabView {
            LinksListView()
                .environmentObject(linksViewModel)
                .environmentObject(userViewModel)
                .tabItem {
                    Label("Links", systemImage: "link")
                }
            
            TagsCategoriesView()
                .tabItem {
                    Label("Tags", systemImage: "tag")
                }
            
            ProfileView(userViewModel: userViewModel)
                .tabItem {
                    Label("Profile", systemImage: "person.circle.fill")
                }
        }
        .environment(\.tags, tags)
        .environment(\.categories, categories)
        .accentColor(AppTheme.primaryBlue)
    }
}

// Environment keys for passing tags and categories
private struct TagsEnvironmentKey: EnvironmentKey {
    static let defaultValue: [Tag] = []
}

private struct CategoriesEnvironmentKey: EnvironmentKey {
    static let defaultValue: [Category] = []
}

extension EnvironmentValues {
    var tags: [Tag] {
        get { self[TagsEnvironmentKey.self] }
        set { self[TagsEnvironmentKey.self] = newValue }
    }
    
    var categories: [Category] {
        get { self[CategoriesEnvironmentKey.self] }
        set { self[CategoriesEnvironmentKey.self] = newValue }
    }
}


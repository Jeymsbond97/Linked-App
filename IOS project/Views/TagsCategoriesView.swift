//
//  TagsCategoriesView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI

/// Container view for Tags and Categories management screens
struct TagsCategoriesView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    TagsManagementView()
                } label: {
                    Label("Tags", systemImage: "tag.fill")
                        .foregroundColor(.blue)
                }
                
                NavigationLink {
                    CategoriesManagementView()
                } label: {
                    Label("Categories", systemImage: "folder.fill")
                        .foregroundColor(.orange)
                }
            }
            .navigationTitle("Tags & Categories")
        }
    }
}


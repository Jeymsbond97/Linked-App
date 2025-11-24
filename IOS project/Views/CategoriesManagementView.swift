//
//  CategoriesManagementView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData
#if os(macOS)
import AppKit
#endif

/// Screen for managing categories: add, delete, and rename
struct CategoriesManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    
    @State private var viewModel: CategoriesViewModel?
    @State private var showingAddCategory = false
    @State private var newCategoryName = ""
    @State private var editingCategory: Category? = nil
    @State private var editingCategoryName = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if categories.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(categories) { category in
                            if let viewModel = viewModel {
                                CategoryRowView(
                                    category: category,
                                    viewModel: viewModel,
                                    editingCategory: $editingCategory,
                                    editingCategoryName: $editingCategoryName
                                )
                            }
                        }
                    }
                    #if os(iOS)
                    .listStyle(.insetGrouped)
                    #else
                    .listStyle(.sidebar)
                    #endif
                }
            }
            .navigationTitle("Categories")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .alert("New Category", isPresented: $showingAddCategory) {
                TextField("Category name", text: $newCategoryName)
                Button("Cancel", role: .cancel) {
                    newCategoryName = ""
                }
                Button("Create") {
                    createCategory()
                }
            } message: {
                Text("Enter a name for the new category")
            }
            .alert("Rename Category", isPresented: Binding(
                get: { editingCategory != nil },
                set: { if !$0 { editingCategory = nil; editingCategoryName = "" } }
            )) {
                TextField("Category name", text: $editingCategoryName)
                Button("Cancel", role: .cancel) {
                    editingCategory = nil
                    editingCategoryName = ""
                }
                Button("Save") {
                    if let category = editingCategory {
                        renameCategory(category)
                    }
                }
            } message: {
                Text("Enter a new name for the category")
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = CategoriesViewModel(modelContext: modelContext)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "folder")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No categories yet")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("Tap + to create your first category")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func createCategory() {
        let trimmedName = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let category = Category(name: trimmedName)
        modelContext.insert(category)
        newCategoryName = ""
        
        try? modelContext.save()
    }
    
    private func renameCategory(_ category: Category) {
        let trimmedName = editingCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        category.name = trimmedName
        editingCategory = nil
        editingCategoryName = ""
        
        try? modelContext.save()
    }
}

/// Individual category row view
struct CategoryRowView: View {
    let category: Category
    let viewModel: CategoriesViewModel
    @Binding var editingCategory: Category?
    @Binding var editingCategoryName: String
    
    var body: some View {
        HStack {
            Label(category.name, systemImage: "folder.fill")
                .foregroundColor(.orange)
            
            Spacer()
            
            if let links = category.links, !links.isEmpty {
                Text("\(links.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    #if os(iOS)
                    .background(Color(.systemGray5))
                    #else
                    .background(Color(NSColor.controlBackgroundColor))
                    #endif
                    .cornerRadius(8)
            }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                viewModel.deleteCategory(category)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                editingCategoryName = category.name
                editingCategory = category
            } label: {
                Label("Rename", systemImage: "pencil")
            }
            .tint(.blue)
        }
    }
}


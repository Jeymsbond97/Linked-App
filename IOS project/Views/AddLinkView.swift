//
//  AddLinkView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData
#if os(iOS)
import UIKit
#endif

/// Beautiful modern screen for adding a new link
struct AddLinkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var userViewModel: UserViewModel
    
    @Query(sort: \Tag.name) private var allTags: [Tag]
    @Query(sort: \Category.name) private var allCategories: [Category]
    
    @State private var viewModel: AddLinkViewModel?
    @State private var showingTagCreation = false
    @State private var showingCategoryCreation = false
    @State private var newTagName = ""
    @State private var newCategoryName = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // URL Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("URL", systemImage: "link")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            HStack {
                                TextField("https://example.com", text: Binding(
                                    get: { viewModel?.urlString ?? "" },
                                    set: { viewModel?.urlString = $0 }
                                ))
                                .textContentType(.URL)
                                #if os(iOS)
                                .autocapitalization(.none)
                                .keyboardType(.URL)
                                #endif
                                .autocorrectionDisabled()
                                .foregroundColor(AppTheme.textPrimary)
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                                
                                Button {
                                    pasteFromClipboard()
                                } label: {
                                    Image(systemName: "doc.on.clipboard.fill")
                                        .font(.title3)
                                        .foregroundColor(AppTheme.accentColor)
                                        .padding()
                                        .background(AppTheme.accentColor.opacity(0.2))
                                        .cornerRadius(12)
                                }
                            }
                            
                            if viewModel?.isLoading == true {
                                HStack {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.accentColor))
                                    Text("Extracting title...")
                                        .font(.caption)
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .padding(.leading)
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Title Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Title", systemImage: "text.bubble")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            TextField("Link title", text: Binding(
                                get: { viewModel?.title ?? "" },
                                set: { viewModel?.title = $0 }
                            ))
                            .foregroundColor(AppTheme.textPrimary)
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(12)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Notes Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Notes", systemImage: "note.text")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            TextEditor(text: Binding(
                                get: { viewModel?.notes ?? "" },
                                set: { viewModel?.notes = $0 }
                            ))
                            .foregroundColor(AppTheme.textPrimary)
                            .frame(minHeight: 120)
                            .padding(8)
                            .background(AppTheme.backgroundSecondary)
                            .cornerRadius(12)
                            .scrollContentBackground(.hidden)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Category Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Category", systemImage: "folder.fill")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            Menu {
                                Button("None") {
                                    viewModel?.selectedCategory = nil
                                }
                                ForEach(allCategories) { category in
                                    Button(category.name) {
                                        viewModel?.selectedCategory = category
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(viewModel?.selectedCategory?.name ?? "Select Category")
                                        .foregroundColor(viewModel?.selectedCategory != nil ? AppTheme.textPrimary : AppTheme.textSecondary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(AppTheme.textSecondary)
                                }
                                .padding()
                                .background(AppTheme.backgroundSecondary)
                                .cornerRadius(12)
                            }
                            
                            Button {
                                showingCategoryCreation = true
                            } label: {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("New Category")
                                }
                                .font(.subheadline)
                                .foregroundColor(AppTheme.categoryOrange)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(AppTheme.categoryOrange.opacity(0.2))
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Tags Section
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Tags", systemImage: "tag.fill")
                                .font(.headline)
                                .foregroundColor(AppTheme.textPrimary)
                            
                            if !allTags.isEmpty {
                                FlowLayout(spacing: 8) {
                                    ForEach(allTags) { tag in
                                        TagSelectionChip(
                                            tag: tag,
                                            isSelected: viewModel?.selectedTags.contains(tag) ?? false
                                        ) {
                                            if viewModel?.selectedTags.contains(tag) == true {
                                                viewModel?.selectedTags.remove(tag)
                                            } else {
                                                viewModel?.selectedTags.insert(tag)
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 8)
                            }
                            
                            Button {
                                showingTagCreation = true
                            } label: {
                                HStack {
                                    Image(systemName: "plus.circle.fill")
                                    Text("New Tag")
                                }
                                .font(.subheadline)
                                .foregroundColor(AppTheme.tagBlue)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(AppTheme.tagBlue.opacity(0.2))
                                .cornerRadius(12)
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Error Message
                        if let errorMessage = viewModel?.errorMessage {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(AppTheme.error)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(AppTheme.error.opacity(0.1))
                                .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Link")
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
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if let viewModel = viewModel, viewModel.saveLink() {
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(AppTheme.accentColor)
                    .disabled(!(viewModel?.isValidURL() ?? false) || (viewModel?.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true))
                }
                #else
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    Button("Save") {
                        if let viewModel = viewModel, viewModel.saveLink() {
                            dismiss()
                        }
                    }
                    .disabled(!(viewModel?.isValidURL() ?? false) || (viewModel?.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true))
                }
                #endif
            }
            .alert("New Tag", isPresented: $showingTagCreation) {
                TextField("Tag name", text: $newTagName)
                Button("Cancel", role: .cancel) {
                    newTagName = ""
                }
                Button("Create") {
                    createTag()
                }
            } message: {
                Text("Enter a name for the new tag")
            }
            .alert("New Category", isPresented: $showingCategoryCreation) {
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
            .onAppear {
                if viewModel == nil {
                    viewModel = AddLinkViewModel(modelContext: modelContext, user: userViewModel.currentUser)
                } else {
                    viewModel?.currentUser = userViewModel.currentUser
                }
            }
            .onChange(of: viewModel?.urlString ?? "") { _, newValue in
                if !newValue.isEmpty && (viewModel?.title.isEmpty ?? true) {
                    Task {
                        await viewModel?.extractTitleFromURL()
                    }
                }
            }
        }
    }
    
    private func createTag() {
        let trimmedName = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, let viewModel = viewModel else { return }
        
        let tag = Tag(name: trimmedName)
        modelContext.insert(tag)
        viewModel.selectedTags.insert(tag)
        newTagName = ""
        
        try? modelContext.save()
    }
    
    private func createCategory() {
        let trimmedName = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty, let viewModel = viewModel else { return }
        
        let category = Category(name: trimmedName)
        modelContext.insert(category)
        viewModel.selectedCategory = category
        newCategoryName = ""
        
        try? modelContext.save()
    }
    
    /// Pastes URL from clipboard if available
    private func pasteFromClipboard() {
        guard let viewModel = viewModel else { return }
        
        #if os(iOS)
        if let clipboardString = UIPasteboard.general.string,
           URL(string: clipboardString) != nil {
            viewModel.urlString = clipboardString
            Task {
                await viewModel.extractTitleFromURL()
            }
        }
        #endif
    }
}

// Tag Selection Chip Component
struct TagSelectionChip: View {
    let tag: Tag
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: "tag.fill")
                    .font(.caption2)
                Text(tag.name)
                    .font(.caption)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? AppTheme.tagBlue.opacity(0.3) : AppTheme.backgroundSecondary)
            .foregroundColor(isSelected ? AppTheme.tagBlue : AppTheme.textSecondary)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? AppTheme.tagBlue : Color.clear, lineWidth: 2)
            )
        }
    }
}

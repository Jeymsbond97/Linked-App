//
//  EditLinkView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

/// Beautiful edit link screen
struct EditLinkView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let link: LinkItem
    
    @Query(sort: \Tag.name) private var allTags: [Tag]
    @Query(sort: \Category.name) private var allCategories: [Category]
    
    @State private var title: String
    @State private var url: String
    @State private var notes: String
    @State private var selectedCategory: Category?
    @State private var selectedTags: Set<Tag>
    @State private var showingTagCreation = false
    @State private var showingCategoryCreation = false
    @State private var newTagName = ""
    @State private var newCategoryName = ""
    @State private var errorMessage: String? = nil
    
    init(link: LinkItem) {
        self.link = link
        _title = State(initialValue: link.title)
        _url = State(initialValue: link.url)
        _notes = State(initialValue: link.notes ?? "")
        _selectedCategory = State(initialValue: link.category)
        _selectedTags = State(initialValue: Set(link.tags ?? []))
    }
    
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
                            
                            TextField("https://example.com", text: $url)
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
                                .disabled(true) // URL cannot be changed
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
                            
                            TextField("Link title", text: $title)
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
                            
                            TextEditor(text: $notes)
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
                                    selectedCategory = nil
                                }
                                ForEach(allCategories) { category in
                                    Button(category.name) {
                                        selectedCategory = category
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedCategory?.name ?? "Select Category")
                                        .foregroundColor(selectedCategory != nil ? AppTheme.textPrimary : AppTheme.textSecondary)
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
                                            isSelected: selectedTags.contains(tag)
                                        ) {
                                            if selectedTags.contains(tag) {
                                                selectedTags.remove(tag)
                                            } else {
                                                selectedTags.insert(tag)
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
                        if let errorMessage = errorMessage {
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
                            saveLink()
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
            .navigationTitle("Edit Link")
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
        }
    }
    
    private func saveLink() {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Title cannot be empty"
            return
        }
        
        link.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        link.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes.trimmingCharacters(in: .whitespacesAndNewlines)
        link.category = selectedCategory
        link.tags = Array(selectedTags)
        
        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Failed to update link: \(error.localizedDescription)"
        }
    }
    
    private func createTag() {
        let trimmedName = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let tag = Tag(name: trimmedName)
        modelContext.insert(tag)
        selectedTags.insert(tag)
        newTagName = ""
        
        try? modelContext.save()
    }
    
    private func createCategory() {
        let trimmedName = newCategoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let category = Category(name: trimmedName)
        modelContext.insert(category)
        selectedCategory = category
        newCategoryName = ""
        
        try? modelContext.save()
    }
}


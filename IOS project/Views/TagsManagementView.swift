//
//  TagsManagementView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData
#if os(macOS)
import AppKit
#endif

/// Screen for managing tags: add, delete, and rename
struct TagsManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Tag.name) private var tags: [Tag]
    
    @State private var viewModel: TagsViewModel?
    @State private var showingAddTag = false
    @State private var newTagName = ""
    @State private var editingTag: Tag? = nil
    @State private var editingTagName = ""
    
    var body: some View {
        NavigationStack {
            Group {
                if tags.isEmpty {
                    emptyStateView
                } else {
                    List {
                        ForEach(tags) { tag in
                            if let viewModel = viewModel {
                                TagRowView(tag: tag, viewModel: viewModel, editingTag: $editingTag, editingTagName: $editingTagName)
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
            .navigationTitle("Tags")
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTag = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddTag = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .alert("New Tag", isPresented: $showingAddTag) {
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
            .alert("Rename Tag", isPresented: Binding(
                get: { editingTag != nil },
                set: { if !$0 { editingTag = nil; editingTagName = "" } }
            )) {
                TextField("Tag name", text: $editingTagName)
                Button("Cancel", role: .cancel) {
                    editingTag = nil
                    editingTagName = ""
                }
                Button("Save") {
                    if let tag = editingTag {
                        renameTag(tag)
                    }
                }
            } message: {
                Text("Enter a new name for the tag")
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = TagsViewModel(modelContext: modelContext)
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tag")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("No tags yet")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("Tap + to create your first tag")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private func createTag() {
        let trimmedName = newTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        let tag = Tag(name: trimmedName)
        modelContext.insert(tag)
        newTagName = ""
        
        try? modelContext.save()
    }
    
    private func renameTag(_ tag: Tag) {
        let trimmedName = editingTagName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        
        tag.name = trimmedName
        editingTag = nil
        editingTagName = ""
        
        try? modelContext.save()
    }
}

/// Individual tag row view
struct TagRowView: View {
    let tag: Tag
    let viewModel: TagsViewModel
    @Binding var editingTag: Tag?
    @Binding var editingTagName: String
    
    var body: some View {
        HStack {
            Label(tag.name, systemImage: "tag.fill")
                .foregroundColor(.blue)
            
            Spacer()
            
            if let links = tag.links, !links.isEmpty {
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
                viewModel.deleteTag(tag)
            } label: {
                Label("Delete", systemImage: "trash")
            }
            
            Button {
                editingTagName = tag.name
                editingTag = tag
            } label: {
                Label("Rename", systemImage: "pencil")
            }
            .tint(.blue)
        }
    }
}


//
//  LinksListView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData
#if os(macOS)
import AppKit
#endif

/// Main screen displaying list of saved links with modern design
struct LinksListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \LinkItem.createdAt, order: .reverse) private var links: [LinkItem]
    @Query private var tags: [Tag]
    @Query private var categories: [Category]
    @EnvironmentObject var userViewModel: UserViewModel
    
    @StateObject private var viewModel = LinksViewModel()
    @State private var showingAddLink = false
    @State private var selectedLink: LinkItem? = nil
    
    var userLinks: [LinkItem] {
        guard let user = userViewModel.currentUser else { return [] }
        return links.filter { $0.user?.id == user.id }
    }
    
    var body: some View {
        let filteredLinks = viewModel.filteredAndSortedLinks(from: userLinks)
        
        return NavigationStack {
            ZStack {
                // Modern background
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Search Bar
                    if !userLinks.isEmpty {
                        HStack {
                            Image(systemName: "magnifyingglass")
                                .foregroundColor(AppTheme.textSecondary)
                            
                            TextField("Search links...", text: $viewModel.searchText)
                                .foregroundColor(AppTheme.textPrimary)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(12)
                        .padding(.horizontal)
                        .padding(.top, 8)
                    }
                    
                    // Filter Chips
                    if viewModel.selectedTag != nil || viewModel.selectedCategory != nil {
                        filterBar
                    }
                    
                    // Links List
                    if filteredLinks.isEmpty {
                        emptyStateView
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredLinks) { link in
                                    ModernLinkCard(
                                        link: link,
                                        onTagTap: { tag in
                                            viewModel.selectedTag = tag
                                            viewModel.selectedCategory = nil
                                        },
                                        onCategoryTap: { category in
                                            viewModel.selectedCategory = category
                                            viewModel.selectedTag = nil
                                        },
                                        onTap: {
                                            selectedLink = link
                                        },
                                        onDelete: {
                                            modelContext.delete(link)
                                            try? modelContext.save()
                                        }
                                    )
                                }
                            }
                            .padding()
                        }
                    }
                }
            }
            .navigationTitle("My Links")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddLink = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppTheme.accentColor)
                    }
                }
                
                ToolbarItem(placement: .navigationBarLeading) {
                    Menu {
                        Picker("Sort", selection: $viewModel.sortOption) {
                            ForEach(LinksViewModel.SortOption.allCases, id: \.self) { option in
                                Text(option.rawValue).tag(option)
                            }
                        }
                        
                        Divider()
                        
                        Menu("Filter by Tag") {
                            Button("All Tags") {
                                viewModel.selectedTag = nil
                            }
                            ForEach(tags) { tag in
                                Button(tag.name) {
                                    viewModel.selectedTag = tag
                                    viewModel.selectedCategory = nil
                                }
                            }
                        }
                        
                        Menu("Filter by Category") {
                            Button("All Categories") {
                                viewModel.selectedCategory = nil
                            }
                            ForEach(categories) { category in
                                Button(category.name) {
                                    viewModel.selectedCategory = category
                                    viewModel.selectedTag = nil
                                }
                            }
                        }
                        
                        Divider()
                        
                        Button("Clear All Filters") {
                            viewModel.clearFilters()
                        }
                        .disabled(viewModel.selectedTag == nil && viewModel.selectedCategory == nil && viewModel.searchText.isEmpty)
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle.fill")
                            .foregroundColor(AppTheme.accentColor)
                    }
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingAddLink = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
                #endif
            }
            .sheet(isPresented: $showingAddLink) {
                AddLinkView()
            }
            .sheet(item: $selectedLink) { link in
                LinkDetailView(link: link)
            }
        }
    }
    
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                if let selectedTag = viewModel.selectedTag {
                    ModernFilterChip(
                        title: selectedTag.name,
                        icon: "tag.fill",
                        color: AppTheme.tagBlue
                    ) {
                        viewModel.selectedTag = nil
                    }
                }
                
                if let selectedCategory = viewModel.selectedCategory {
                    ModernFilterChip(
                        title: selectedCategory.name,
                        icon: "folder.fill",
                        color: AppTheme.categoryOrange
                    ) {
                        viewModel.selectedCategory = nil
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 120, height: 120)
                    .opacity(0.3)
                
                Image(systemName: "link.badge.plus")
                    .font(.system(size: 50))
                    .foregroundColor(AppTheme.accentColor)
            }
            
            VStack(spacing: 8) {
                Text(userLinks.isEmpty ? "No Links Yet" : "No Results")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(AppTheme.textPrimary)
                
                Text(userLinks.isEmpty ? "Start saving your favorite links" : "Try adjusting your search or filters")
                    .font(.subheadline)
                    .foregroundColor(AppTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
                
                if userLinks.isEmpty {
                    Button {
                        showingAddLink = true
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Add Your First Link")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .background(AppTheme.primaryGradient)
                        .cornerRadius(12)
                        .shadow(color: AppTheme.primaryBlue.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    .padding(.top, 16)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// Modern Link Card Component
struct ModernLinkCard: View {
    let link: LinkItem
    var onTagTap: ((Tag) -> Void)? = nil
    var onCategoryTap: ((Category) -> Void)? = nil
    var onTap: () -> Void
    var onDelete: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // Header
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(link.title)
                            .font(.headline)
                            .foregroundColor(AppTheme.textPrimary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        
                        Text(link.url)
                            .font(.caption)
                            .foregroundColor(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                    
                    Spacer()
                    
                    // Category Badge
                    if let category = link.category {
                        Button {
                            onCategoryTap?(category)
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "folder.fill")
                                    .font(.caption2)
                                Text(category.name)
                                    .font(.caption2)
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(AppTheme.categoryOrange.opacity(0.2))
                            .foregroundColor(AppTheme.categoryOrange)
                            .cornerRadius(8)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // Notes
                if let notes = link.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.subheadline)
                        .foregroundColor(AppTheme.textSecondary)
                        .lineLimit(2)
                }
                
                // Tags
                if let tags = link.tags, !tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(tags.enumerated()), id: \.element.id) { index, tag in
                                Button {
                                    onTagTap?(tag)
                                } label: {
                                    ModernTagChip(tag: tag, color: AppTheme.tagColor(for: index))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                
                // Footer
                HStack {
                    Text(link.createdAt, style: .relative)
                        .font(.caption2)
                        .foregroundColor(AppTheme.textTertiary)
                    
                    Spacer()
                    
                    Button {
                        onDelete()
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                            .foregroundColor(AppTheme.error.opacity(0.7))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(AppTheme.cardBackground)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.98 : 1.0)
            .animation(.spring(response: 0.3), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: 0, maximumDistance: .infinity, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// Modern Tag Chip Component
struct ModernTagChip: View {
    let tag: Tag
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: "tag.fill")
                .font(.caption2)
            Text(tag.name)
                .font(.caption)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(color.opacity(0.2))
        .foregroundColor(color)
        .cornerRadius(10)
    }
}

// Modern Filter Chip Component
struct ModernFilterChip: View {
    let title: String
    let icon: String
    let color: Color
    let onRemove: () -> Void
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
            Button {
                onRemove()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(color.opacity(0.2))
        .foregroundColor(color)
        .cornerRadius(20)
    }
}

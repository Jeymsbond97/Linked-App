//
//  LinkDetailView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
#if os(iOS)
import SafariServices
import UIKit
#endif

/// Beautiful detail view showing link metadata with modern design
struct LinkDetailView: View {
    let link: LinkItem
    @Environment(\.dismiss) private var dismiss
    @State private var showingSafari = false
    @State private var showingShareSheet = false
    @State private var showingEditLink = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                AppTheme.backgroundPrimary
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Card
                        VStack(alignment: .leading, spacing: 16) {
                            // Title
                            Text(link.title)
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(AppTheme.textPrimary)
                                .multilineTextAlignment(.leading)
                            
                            // URL with open button
                            Button {
                                showingSafari = true
                            } label: {
                                HStack {
                                    Image(systemName: "link")
                                        .foregroundColor(AppTheme.accentColor)
                                    
                                    Text(link.url)
                                        .font(.subheadline)
                                        .foregroundColor(AppTheme.accentColor)
                                        .lineLimit(1)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "arrow.up.right.square.fill")
                                        .foregroundColor(AppTheme.accentColor)
                                }
                                .padding()
                                .background(AppTheme.cardBackground)
                                .cornerRadius(12)
                            }
                            
                            // Quick Actions
                            VStack(spacing: 12) {
                                HStack(spacing: 12) {
                                    // Open in Safari
                                    ActionButton(
                                        icon: "safari.fill",
                                        title: "Open",
                                        color: AppTheme.tagBlue
                                    ) {
                                        showingSafari = true
                                    }
                                    
                                    // Share
                                    ActionButton(
                                        icon: "square.and.arrow.up.fill",
                                        title: "Share",
                                        color: AppTheme.tagGreen
                                    ) {
                                        showingShareSheet = true
                                    }
                                }
                                
                                // Edit Button (Full Width)
                                ActionButton(
                                    icon: "pencil.circle.fill",
                                    title: "Edit Link",
                                    color: AppTheme.tagPurple
                                ) {
                                    showingEditLink = true
                                }
                            }
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        
                        // Notes Section
                        if let notes = link.notes, !notes.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "note.text")
                                        .foregroundColor(AppTheme.tagPurple)
                                    Text("Notes")
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                
                                Text(notes)
                                    .font(.body)
                                    .foregroundColor(AppTheme.textSecondary)
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(AppTheme.backgroundSecondary)
                                    .cornerRadius(12)
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        }
                        
                        // Category Section
                        if let category = link.category {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "folder.fill")
                                        .foregroundColor(AppTheme.categoryOrange)
                                    Text("Category")
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                
                                HStack {
                                    Text(category.name)
                                        .font(.body)
                                        .foregroundColor(AppTheme.textPrimary)
                                    Spacer()
                                }
                                .padding()
                                .background(AppTheme.categoryOrange.opacity(0.2))
                                .foregroundColor(AppTheme.categoryOrange)
                                .cornerRadius(12)
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        }
                        
                        // Tags Section
                        if let tags = link.tags, !tags.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Image(systemName: "tag.fill")
                                        .foregroundColor(AppTheme.tagBlue)
                                    Text("Tags")
                                        .font(.headline)
                                        .foregroundColor(AppTheme.textPrimary)
                                }
                                
                                FlowLayout(spacing: 8) {
                                    ForEach(Array(tags.enumerated()), id: \.element.id) { index, tag in
                                        ModernTagChip(tag: tag, color: AppTheme.tagColor(for: index))
                                    }
                                }
                            }
                            .padding()
                            .background(AppTheme.cardBackground)
                            .cornerRadius(20)
                            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                        }
                        
                        // Metadata Section
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: "clock.fill")
                                    .foregroundColor(AppTheme.textTertiary)
                                Text("Created")
                                    .font(.headline)
                                    .foregroundColor(AppTheme.textPrimary)
                            }
                            
                            Text(link.createdAt.formatted(date: .long, time: .shortened))
                                .font(.subheadline)
                                .foregroundColor(AppTheme.textSecondary)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(AppTheme.backgroundSecondary)
                                .cornerRadius(12)
                        }
                        .padding()
                        .background(AppTheme.cardBackground)
                        .cornerRadius(20)
                        .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
                    }
                    .padding()
                }
            }
            .navigationTitle("Link Details")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                #if os(iOS)
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(AppTheme.accentColor)
                }
                #else
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
                #endif
            }
            #if os(iOS)
            .sheet(isPresented: $showingSafari) {
                if let url = URL(string: link.url) {
                    SafariView(url: url)
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(activityItems: [link.url, link.title])
            }
            .sheet(isPresented: $showingEditLink) {
                EditLinkView(link: link)
            }
            #endif
        }
    }
}

// Action Button Component
struct ActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [color, color.opacity(0.8)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 4)
        }
    }
}

// Flow Layout for Tags
struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(
            in: proposal.replacingUnspecifiedDimensions().width,
            subviews: subviews,
            spacing: spacing
        )
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(
            in: bounds.width,
            subviews: subviews,
            spacing: spacing
        )
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var size: CGSize = .zero
        var frames: [CGRect] = []
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var currentX: CGFloat = 0
            var currentY: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if currentX + size.width > maxWidth && currentX > 0 {
                    currentX = 0
                    currentY += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: currentX, y: currentY, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                currentX += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: currentY + lineHeight)
        }
    }
}

#if os(iOS)
/// Safari view wrapper
struct SafariView: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        return SFSafariViewController(url: url)
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {
        // No update needed
    }
}

/// Share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No update needed
    }
}
#endif

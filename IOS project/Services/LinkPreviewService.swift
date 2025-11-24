//
//  LinkPreviewService.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import Foundation

/// Service for extracting link preview information using OpenGraph metadata
@MainActor
class LinkPreviewService {
    
    /// Extracts title from URL using OpenGraph metadata or fallback methods
    /// - Parameter urlString: The URL string to extract title from
    /// - Returns: Extracted title or nil if extraction fails
    static func extractTitle(from urlString: String) async -> String? {
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            // Fetch the HTML content
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let html = String(data: data, encoding: .utf8) else { return nil }
            
            // Try to extract OpenGraph title
            if let ogTitle = extractOpenGraphTag(html: html, property: "og:title") {
                return ogTitle
            }
            
            // Try to extract standard title tag
            if let title = extractTitleTag(html: html) {
                return title
            }
            
            // Fallback: use domain name
            return url.host ?? urlString
        } catch {
            // If fetching fails, return domain name as fallback
            return url.host ?? urlString
        }
    }
    
    /// Extracts OpenGraph tag value from HTML
    private static func extractOpenGraphTag(html: String, property: String) -> String? {
        let pattern = "<meta\\s+property=[\"']\(property)[\"']\\s+content=[\"']([^\"']+)[\"']"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[range])
    }
    
    /// Extracts standard HTML title tag
    private static func extractTitleTag(html: String) -> String? {
        let pattern = "<title>([^<]+)</title>"
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              match.numberOfRanges > 1,
              let range = Range(match.range(at: 1), in: html) else {
            return nil
        }
        return String(html[range]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
}


//
//  AppTheme.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI

/// Modern app theme with beautiful colors
struct AppTheme {
    // Primary Colors
    static let primaryBlue = Color(red: 0.2, green: 0.4, blue: 0.9)
    static let primaryPurple = Color(red: 0.6, green: 0.3, blue: 0.9)
    static let accentColor = Color(red: 0.4, green: 0.7, blue: 1.0)
    
    // Gradient Colors
    static let gradientStart = Color(red: 0.3, green: 0.5, blue: 1.0)
    static let gradientEnd = Color(red: 0.6, green: 0.3, blue: 0.9)
    
    // Background Colors
    static let backgroundPrimary = Color(red: 0.05, green: 0.05, blue: 0.1)
    static let backgroundSecondary = Color(red: 0.1, green: 0.1, blue: 0.15)
    static let cardBackground = Color(red: 0.12, green: 0.12, blue: 0.18)
    static let cardBackgroundLight = Color(red: 0.15, green: 0.15, blue: 0.22)
    
    // Text Colors
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.7, green: 0.7, blue: 0.8)
    static let textTertiary = Color(red: 0.5, green: 0.5, blue: 0.6)
    
    // Tag Colors
    static let tagBlue = Color(red: 0.3, green: 0.6, blue: 1.0)
    static let tagPurple = Color(red: 0.7, green: 0.4, blue: 1.0)
    static let tagPink = Color(red: 1.0, green: 0.4, blue: 0.7)
    static let tagOrange = Color(red: 1.0, green: 0.6, blue: 0.3)
    static let tagGreen = Color(red: 0.3, green: 0.8, blue: 0.5)
    
    // Category Colors
    static let categoryOrange = Color(red: 1.0, green: 0.6, blue: 0.2)
    static let categoryTeal = Color(red: 0.2, green: 0.8, blue: 0.8)
    
    // Status Colors
    static let success = Color(red: 0.2, green: 0.8, blue: 0.4)
    static let error = Color(red: 1.0, green: 0.3, blue: 0.3)
    static let warning = Color(red: 1.0, green: 0.7, blue: 0.2)
    
    // Gradient
    static var primaryGradient: LinearGradient {
        LinearGradient(
            colors: [gradientStart, gradientEnd],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // Tag colors array for variety
    static let tagColors: [Color] = [tagBlue, tagPurple, tagPink, tagOrange, tagGreen]
    
    static func tagColor(for index: Int) -> Color {
        tagColors[index % tagColors.count]
    }
}


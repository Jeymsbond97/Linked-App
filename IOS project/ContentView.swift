//
//  ContentView.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

/// Root view that handles authentication and main app
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var userViewModel = UserViewModel()
    
    var body: some View {
        Group {
            if userViewModel.isAuthenticated {
                MainTabView()
                    .environmentObject(userViewModel)
            } else {
                AuthView(modelContext: modelContext, userViewModel: userViewModel)
            }
        }
        .onAppear {
            // Update userViewModel with correct modelContext
            userViewModel.modelContext = modelContext
        }
    }
}

//
//  IOS_projectApp.swift
//  IOS project
//
//  Created by Tokhirbek Aminjonov  on 11/24/25.
//

import SwiftUI
import SwiftData

@main
struct IOS_projectApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: [LinkItem.self, Tag.self, Category.self, User.self])
    }
}

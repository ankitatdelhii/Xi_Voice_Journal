//
//  Xi_Voice_JournalApp.swift
//  Xi_Voice_Journal
//
//  Created by Ankit Saxena on 28/09/25.
//

import SwiftUI
import SwiftData

@main
struct Xi_Voice_JournalApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}

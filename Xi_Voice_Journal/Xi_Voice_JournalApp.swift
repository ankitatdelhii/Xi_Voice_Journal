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
    private let designSystem: any DesignSystemProtocol = AppTheme.makeDesignSystem()
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
            UserProfile.self,
            JournalEntry.self,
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
            IntroductionRootView()
                .environment(\.designSystem, designSystem)
        }
        .modelContainer(sharedModelContainer)
    }
}

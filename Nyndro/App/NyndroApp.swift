//
//  NyndroApp.swift
//  Nyndro
//
//  Main app entry point
//

import SwiftUI
import SwiftData
import UserNotifications

@main
struct NyndroApp: App {
    
    // MARK: - SwiftData Container
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Practice.self,
            HistoryEntry.self,
            Reminder.self,
            UserSettings.self
        ])

        #if DEBUG
        if ScreenshotMode.isActive {
            return ScreenshotMode.makeContainer(schema: schema)
        }
        #endif

        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()
    
    // MARK: - Initialization
    
    init() {
        UNUserNotificationCenter.current().delegate = NotificationDelegate.shared
    }
    
    // MARK: - Body
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color.theme.accent)
        }
        .modelContainer(sharedModelContainer)
    }
}

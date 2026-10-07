//
//  NyndroApp.swift
//  Nyndro
//
//  Main app entry point
//

import SwiftUI
import SwiftData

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
        Self.configureAppearance()
    }
    
    // MARK: - Body
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .tint(Color.theme.accent)
        }
        .modelContainer(sharedModelContainer)
    }
    
    // MARK: - Appearance
    
    /// Serif navigation titles on a warm background give the app a calm, contemplative tone
    private static func configureAppearance() {
        let background = UIColor(ThemeColors.background)
        let titleColor = UIColor(ThemeColors.textPrimary)
        
        func serifFont(style: UIFont.TextStyle, weight: UIFont.Weight) -> UIFont {
            let base = UIFont.preferredFont(forTextStyle: style)
            let descriptor = base.fontDescriptor
                .addingAttributes([.traits: [UIFontDescriptor.TraitKey.weight: weight]])
                .withDesign(.serif) ?? base.fontDescriptor
            return UIFont(descriptor: descriptor, size: base.pointSize)
        }
        
        let navigationAppearance = UINavigationBarAppearance()
        navigationAppearance.configureWithOpaqueBackground()
        navigationAppearance.backgroundColor = background
        navigationAppearance.shadowColor = .clear
        navigationAppearance.largeTitleTextAttributes = [
            .font: serifFont(style: .largeTitle, weight: .semibold),
            .foregroundColor: titleColor
        ]
        navigationAppearance.titleTextAttributes = [
            .font: serifFont(style: .headline, weight: .semibold),
            .foregroundColor: titleColor
        ]
        UINavigationBar.appearance().standardAppearance = navigationAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationAppearance
        UINavigationBar.appearance().compactAppearance = navigationAppearance
        
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(ThemeColors.cardBackground)
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance
    }
}

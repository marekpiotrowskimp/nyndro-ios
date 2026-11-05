//
//  ScreenshotMode.swift
//  Nyndro
//
//  DEBUG-only helper for generating App Store screenshots.
//  Launch with: -screenshots -screenshotScreen <onboarding|practices|detail|counter|statistics|history>
//  Uses an in-memory store seeded with demo data, so real user data is never touched.
//

#if DEBUG
import Foundation
import SwiftData

enum ScreenshotMode {
    static var isActive: Bool {
        ProcessInfo.processInfo.arguments.contains("-screenshots")
    }

    /// Screen to open; read from the `-screenshotScreen` launch argument (via UserDefaults argument domain)
    static var screen: String {
        UserDefaults.standard.string(forKey: "screenshotScreen") ?? "practices"
    }

    /// Index of the practice shown on the detail / counter screens
    static let featuredPracticeOrder = 2

    static func makeContainer(schema: Schema) -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            seed(ModelContext(container))
            return container
        } catch {
            fatalError("Could not create screenshot ModelContainer: \(error)")
        }
    }

    private static func seed(_ context: ModelContext) {
        context.insert(UserSettings(hasCompletedOnboarding: screen != "onboarding"))

        // (template id, current progress, days of recent history)
        let plan: [(String, Int, Int)] = [
            ("refuge", 111_111, 60),
            ("bodhicitta", 111_111, 0),
            ("vajrasattva", 68_472, 120),
            ("mandala", 12_960, 45),
            ("guruyoga", 0, 0),
            ("chenrezig", 215_460, 90)
        ]
        let templates = PredefinedPracticesLoader.load()
        var rng = SeededGenerator(seed: 108)
        let calendar = Calendar.current
        let now = Date()

        for (order, item) in plan.enumerated() {
            guard let template = templates.first(where: { $0.id == item.0 }) else { continue }
            let practice = Practice.fromPredefined(template, order: order)
            practice.progress = item.1
            practice.createdAt = calendar.date(byAdding: .day, value: -400, to: now) ?? now
            context.insert(practice)

            guard item.2 > 0 else { continue }
            // Build history backwards from current progress
            var snapshot = item.1
            for dayOffset in 0..<item.2 {
                // Skip some days so the history looks natural
                if dayOffset > 0, Int.random(in: 0..<10, using: &rng) < 3 { continue }
                let malas = Int.random(in: 1...6, using: &rng)
                let added = malas * 108
                guard snapshot - added > 0 else { break }
                let hour = Int.random(in: 6...20, using: &rng)
                let day = calendar.date(byAdding: .day, value: -dayOffset, to: now) ?? now
                let date = calendar.date(bySettingHour: hour, minute: Int.random(in: 0...59, using: &rng), second: 0, of: day) ?? day
                context.insert(HistoryEntry(
                    practice: practice,
                    progressSnapshot: snapshot,
                    repetitionAdded: added,
                    practiceDate: min(date, now),
                    sessionDuration: TimeInterval(added * 6)
                ))
                snapshot -= added
            }
        }
        try? context.save()
    }
}

/// Deterministic RNG so screenshots are reproducible
private struct SeededGenerator: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed }
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}
#endif

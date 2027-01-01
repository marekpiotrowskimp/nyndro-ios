//
//  ReminderSchedulingTests.swift
//  NyndroTests
//
//  Verifies which stored reminders are turned into notifications
//

import XCTest
import SwiftData
@testable import Nyndro

@MainActor
final class ReminderSchedulingTests: XCTestCase {
    
    private var container: ModelContainer!
    private var context: ModelContext { container.mainContext }
    
    override func setUp() async throws {
        container = try ModelContainer(
            for: Practice.self, HistoryEntry.self, Reminder.self, UserSettings.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }
    
    override func tearDown() async throws {
        container = nil
    }
    
    func testActiveReminderIsScheduled() throws {
        let reminder = addReminder()
        XCTAssertEqual(try scheduledIDs(), [reminder.id])
    }
    
    func testReminderOfDeletedPracticeIsSkipped() throws {
        addReminder(practiceIsActive: false)
        XCTAssertEqual(try scheduledIDs(), [])
    }
    
    func testDisabledReminderIsSkipped() throws {
        addReminder(isActive: false)
        XCTAssertEqual(try scheduledIDs(), [])
    }
    
    func testPastReminderIsScheduledOnlyWhenRepeating() throws {
        let past = Date(timeIntervalSinceNow: -86_400)
        addReminder(date: past, repeatType: .none)
        let daily = addReminder(date: past, repeatType: .daily)
        XCTAssertEqual(try scheduledIDs(), [daily.id])
    }
    
    // MARK: - Helpers
    
    private func scheduledIDs() throws -> [UUID] {
        try NotificationService.shared.remindersToSchedule(in: context).map(\.id)
    }
    
    @discardableResult
    private func addReminder(
        practiceIsActive: Bool = true,
        isActive: Bool = true,
        date: Date = Date(timeIntervalSinceNow: 3_600),
        repeatType: RepeatType = .daily
    ) -> Reminder {
        let practice = Practice(name: "Test", isActive: practiceIsActive)
        context.insert(practice)
        let reminder = Reminder(practice: practice, scheduledDate: date, repeatType: repeatType, isActive: isActive)
        context.insert(reminder)
        return reminder
    }
}

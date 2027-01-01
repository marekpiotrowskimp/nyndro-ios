//
//  StreakCalculatorTests.swift
//  NyndroTests
//
//  Verifies counting of consecutive practice days
//

import XCTest
@testable import Nyndro

final class StreakCalculatorTests: XCTestCase {
    
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Warsaw")!
        return calendar
    }()
    
    func testStreakIncludesToday() {
        XCTAssertEqual(streak(daysAgo: [0, 1, 2]), Streak(current: 3, best: 3))
    }
    
    func testStreakHoldsBeforeTodaysPractice() {
        XCTAssertEqual(streak(daysAgo: [1, 2, 3]), Streak(current: 3, best: 3))
    }
    
    func testStreakEndsAfterWholeDayWithoutPractice() {
        XCTAssertEqual(streak(daysAgo: [2, 3, 4]), Streak(current: 0, best: 3))
    }
    
    func testGapSeparatesCurrentFromBest() {
        XCTAssertEqual(streak(daysAgo: [0, 1, 5, 6, 7, 8]), Streak(current: 2, best: 4))
    }
    
    func testManySessionsInOneDayCountOnce() {
        XCTAssertEqual(streak(daysAgo: [0, 0, 0]), Streak(current: 1, best: 1))
    }
    
    func testNoPractice() {
        XCTAssertEqual(streak(daysAgo: []), Streak(current: 0, best: 0))
    }
    
    func testStreakSurvivesClockChanges() {
        // Clocks change on 29 March and 25 October 2026
        XCTAssertEqual(streak(daysAgo: Array(1...4), month: 3, day: 31), Streak(current: 4, best: 4))
        XCTAssertEqual(streak(daysAgo: Array(1...4), month: 10, day: 27), Streak(current: 4, best: 4))
    }
    
    // MARK: - Helpers
    
    private func streak(daysAgo: [Int], month: Int = 6, day: Int = 15) -> Streak {
        let now = calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: 8))!
        let dates = daysAgo.map { calendar.date(byAdding: .day, value: -$0, to: now)! }
        return StreakCalculator(calendar: calendar).streak(practiceDates: dates, now: now)
    }
}

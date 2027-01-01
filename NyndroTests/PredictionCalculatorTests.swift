//
//  PredictionCalculatorTests.swift
//  NyndroTests
//
//  Verifies completion date predictions
//

import XCTest
@testable import Nyndro

final class PredictionCalculatorTests: XCTestCase {
    
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Warsaw")!
        return calendar
    }()
    
    private lazy var now = calendar.date(from: DateComponents(year: 2026, month: 6, day: 15, hour: 12))!
    
    func testDailyPracticeUsesDailyPace() throws {
        let prediction = try XCTUnwrap(predict(remaining: 10_800, practicedDaysAgo: Array(0..<40)))
        XCTAssertEqual(days(until: prediction.optimisticDate), 80)
        XCTAssertEqual(days(until: prediction.mostLikelyDate), 100)
        XCTAssertEqual(days(until: prediction.pessimisticDate), 134)
    }
    
    func testDaysWithoutPracticeDelayCompletion() throws {
        let everyThirdDay = Array(stride(from: 1, through: 88, by: 3))
        let prediction = try XCTUnwrap(predict(remaining: 54_000, practicedDaysAgo: everyThirdDay, repetitions: 1_080))
        let result = days(until: prediction.mostLikelyDate)
        XCTAssertTrue((140...155).contains(result), "expected about 150 days, got \(result)")
    }
    
    func testRecentDaysWeighMore() throws {
        let slowThenFast = (0..<60).map { session(daysAgo: $0, repetitions: $0 < 30 ? 200 : 100) }
        let prediction = try XCTUnwrap(calculator.predict(remaining: 15_000, sessions: slowThenFast, now: now))
        XCTAssertLessThan(days(until: prediction.mostLikelyDate), 100)
    }
    
    func testUnfinishedTodayDoesNotLowerPace() throws {
        let prediction = try XCTUnwrap(predict(remaining: 10_800, practicedDaysAgo: Array(1...20)))
        XCTAssertEqual(days(until: prediction.mostLikelyDate), 100)
    }
    
    func testManySessionsInOneDayAreNotEnough() {
        XCTAssertNil(predict(remaining: 10_800, practicedDaysAgo: Array(repeating: 0, count: 30)))
    }
    
    func testSixDaysAreNotEnoughButSevenAre() {
        XCTAssertNil(predict(remaining: 100, practicedDaysAgo: Array(0..<6)))
        XCTAssertEqual(predict(remaining: 100, practicedDaysAgo: Array(0..<7))?.confidence, .low)
    }
    
    func testPracticeBeforeLongBreakIsIgnored() throws {
        let sessions = (0..<10).map { session(daysAgo: $0, repetitions: 108) }
            + (300..<340).map { session(daysAgo: $0, repetitions: 5_000) }
        let prediction = try XCTUnwrap(calculator.predict(remaining: 10_800, sessions: sessions, now: now))
        XCTAssertEqual(days(until: prediction.mostLikelyDate), 100)
        XCTAssertEqual(prediction.confidence, .low)
    }
    
    func testAbandonedPracticeHasNoPrediction() {
        XCTAssertNil(predict(remaining: 100, practicedDaysAgo: Array(200..<240)))
    }
    
    func testConfidenceGrowsWithDaysAndRegularity() {
        XCTAssertEqual(predict(remaining: 100, practicedDaysAgo: Array(0..<20))?.confidence, .medium)
        XCTAssertEqual(predict(remaining: 100, practicedDaysAgo: Array(0..<31))?.confidence, .high)
        XCTAssertEqual(predict(remaining: 100, practicedDaysAgo: Array(25..<65))?.confidence, .medium)
    }
    
    func testCompletedPracticeIsPredictedForToday() throws {
        let prediction = try XCTUnwrap(predict(remaining: 0, practicedDaysAgo: Array(0..<10)))
        XCTAssertEqual(days(until: prediction.pessimisticDate), 0)
    }
    
    // MARK: - Helpers
    
    private var calculator: PredictionCalculator { PredictionCalculator(calendar: calendar) }
    
    private func predict(remaining: Int, practicedDaysAgo: [Int], repetitions: Int = 108) -> CompletionPrediction? {
        let sessions = practicedDaysAgo.map { session(daysAgo: $0, repetitions: repetitions) }
        return calculator.predict(remaining: remaining, sessions: sessions, now: now)
    }
    
    private func session(daysAgo: Int, repetitions: Int) -> PredictionCalculator.Session {
        .init(date: calendar.date(byAdding: .day, value: -daysAgo, to: now)!, repetitions: repetitions)
    }
    
    private func days(until date: Date) -> Int {
        calendar.dateComponents([.day], from: now, to: date).day!
    }
}

//
//  StreakCalculator.swift
//  Nyndro
//
//  Counts consecutive days of practice
//

import Foundation

struct Streak: Equatable {
    let current: Int
    let best: Int
}

struct StreakCalculator {
    
    var calendar: Calendar = .current
    
    /// The current streak lasts until a whole day passes without practice,
    /// so it also holds on a day when there was no practice yet.
    func streak(practiceDates: [Date], now: Date = Date()) -> Streak {
        let days = Set(practiceDates.map { calendar.startOfDay(for: $0) }).sorted()
        
        var best = 0
        var run = 0
        var previous: Date?
        for day in days {
            run = previous.map { daysBetween($0, day) } == 1 ? run + 1 : 1
            best = max(best, run)
            previous = day
        }
        
        guard let last = previous else { return Streak(current: 0, best: 0) }
        let isOngoing = daysBetween(last, calendar.startOfDay(for: now)) <= 1
        return Streak(current: isOngoing ? run : 0, best: best)
    }
    
    private func daysBetween(_ start: Date, _ end: Date) -> Int {
        calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}

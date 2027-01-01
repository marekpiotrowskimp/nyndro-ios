//
//  PredictionCalculator.swift
//  Nyndro
//
//  Predicts when a practice will be completed
//

import Foundation

/// Predicted completion dates with their reliability
struct CompletionPrediction: Equatable {
    let optimisticDate: Date
    let mostLikelyDate: Date
    let pessimisticDate: Date
    let confidence: ConfidenceLevel
}

/// Calculates completion dates from the pace of past practice.
/// Days without practice lower the pace, so irregular practice gives later dates.
struct PredictionCalculator {
    
    /// Repetitions added at a point in time
    struct Session {
        let date: Date
        let repetitions: Int
    }
    
    /// A longer break makes the earlier pace irrelevant
    static let maximumGapDays = 180
    
    /// Pace change assumed by the optimistic and pessimistic dates
    static let paceSpread = 0.25
    
    var calendar: Calendar = .current
    
    /// Returns nil when there are too few days of practice to predict from
    func predict(remaining: Int, sessions: [Session], now: Date = Date()) -> CompletionPrediction? {
        let totals = dailyTotalsSinceLastGap(sessions, now: now)
        guard totals.count >= Constants.minimumDaysForPrediction else { return nil }
        
        let pace = weightedDailyPace(totals)
        guard pace > 0,
              let optimistic = completionDate(remaining: remaining, pace: pace * (1 + Self.paceSpread), now: now),
              let mostLikely = completionDate(remaining: remaining, pace: pace, now: now),
              let pessimistic = completionDate(remaining: remaining, pace: pace * (1 - Self.paceSpread), now: now)
        else { return nil }
        
        return CompletionPrediction(
            optimisticDate: optimistic,
            mostLikelyDate: mostLikely,
            pessimisticDate: pessimistic,
            confidence: confidence(totals)
        )
    }
    
    // MARK: - Private Methods
    
    /// Repetitions per practiced day, keyed by how many days ago it was
    private func dailyTotalsSinceLastGap(_ sessions: [Session], now: Date) -> [Int: Int] {
        let today = calendar.startOfDay(for: now)
        var totals: [Int: Int] = [:]
        for session in sessions where session.repetitions > 0 && session.date <= now {
            let day = calendar.startOfDay(for: session.date)
            let daysAgo = calendar.dateComponents([.day], from: day, to: today).day ?? 0
            totals[daysAgo, default: 0] += session.repetitions
        }
        
        var recent: [Int: Int] = [:]
        var previous = 0
        for daysAgo in totals.keys.sorted() {
            if daysAgo - previous > Self.maximumGapDays { break }
            recent[daysAgo] = totals[daysAgo]
            previous = daysAgo
        }
        return recent
    }
    
    /// Average over all days since the first session, with recent days weighing more
    private func weightedDailyPace(_ totals: [Int: Int]) -> Double {
        guard let oldest = totals.keys.max() else { return 0 }
        // Today is not over yet, so it counts only once there was some practice
        let newest = totals[0] == nil ? 1 : 0
        
        var weightedRepetitions = 0.0
        var totalWeight = 0.0
        for daysAgo in newest...oldest {
            let weight = 1 / (1 + Double(daysAgo) / 30)
            weightedRepetitions += Double(totals[daysAgo] ?? 0) * weight
            totalWeight += weight
        }
        return weightedRepetitions / totalWeight
    }
    
    private func completionDate(remaining: Int, pace: Double, now: Date) -> Date? {
        let days = (Double(max(0, remaining)) / pace).rounded(.up)
        return calendar.date(byAdding: .day, value: Int(days), to: now)
    }
    
    private func confidence(_ totals: [Int: Int]) -> ConfidenceLevel {
        switch totals.count {
        case ..<7: return .insufficient
        case ..<15: return .low
        case ..<31: return .medium
        default:
            let recentDays = totals.keys.filter { $0 < 30 }.count
            return recentDays > 15 ? .high : .medium
        }
    }
}

//
//  Milestone.swift
//  Nyndro
//
//  Practice milestone types
//

import Foundation

// MARK: - Milestone Type

/// Types of milestones that can be achieved
enum MilestoneType: String, Codable {
    case personalBest = "personal_best"
    case streak7 = "streak_7"
    case streak21 = "streak_21"
    case streak30 = "streak_30"
    case streak100 = "streak_100"
    case streak365 = "streak_365"
    case progress25 = "progress_25"
    case progress50 = "progress_50"
    case progress75 = "progress_75"
    case progress90 = "progress_90"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .personalBest:
            return String(localized: "milestone.personal_best", defaultValue: "Your Most Devoted Day")
        case .streak7:
            return String(localized: "milestone.streak_7", defaultValue: "7 Days of Unbroken Practice")
        case .streak21:
            return String(localized: "milestone.streak_21", defaultValue: "21 Days of Unbroken Practice")
        case .streak30:
            return String(localized: "milestone.streak_30", defaultValue: "30 Days of Unbroken Practice")
        case .streak100:
            return String(localized: "milestone.streak_100", defaultValue: "100 Days of Unbroken Practice")
        case .streak365:
            return String(localized: "milestone.streak_365", defaultValue: "A Full Year of Practice")
        case .progress25:
            return String(localized: "milestone.progress_25", defaultValue: "A Quarter of the Path")
        case .progress50:
            return String(localized: "milestone.progress_50", defaultValue: "Halfway Along the Path")
        case .progress75:
            return String(localized: "milestone.progress_75", defaultValue: "Three Quarters of the Path")
        case .progress90:
            return String(localized: "milestone.progress_90", defaultValue: "The Goal Is Near")
        case .completed:
            return String(localized: "milestone.completed", defaultValue: "Practice Fulfilled")
        }
    }
    
    var icon: String {
        switch self {
        case .personalBest: return "icon_jewel"
        case .streak7, .streak21, .streak30, .streak100, .streak365: return "icon_dharma_wheel"
        case .progress25, .progress50, .progress75, .progress90: return "icon_lotus"
        case .completed: return "icon_stupa"
        }
    }
    
    /// Celebration level (1 = subtle, 2 = medium, 3 = full)
    var celebrationLevel: Int {
        switch self {
        case .personalBest: return 2
        case .streak7: return 2
        case .streak21: return 2
        case .streak30: return 3
        case .streak100: return 3
        case .streak365: return 3
        case .progress25: return 1
        case .progress50: return 3
        case .progress75: return 1
        case .progress90: return 2
        case .completed: return 3
        }
    }
}

// MARK: - Milestone Achievement

/// Represents an achieved milestone
struct MilestoneAchievement {
    let type: MilestoneType
    let practice: Practice
    let achievedAt: Date
    let value: Int? // e.g., streak count, percentage, etc.
    
    var displayValue: String? {
        guard let value = value else { return nil }
        
        switch type {
        case .personalBest:
            return "\(value.formatted()) \(L10n.Counter.repetitions)"
        case .streak7, .streak21, .streak30, .streak100, .streak365:
            return String(format: L10n.Milestone.days, value.formatted())
        case .progress25, .progress50, .progress75, .progress90, .completed:
            return "\(value)%"
        }
    }
}

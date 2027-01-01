//
//  ConfidenceLevel.swift
//  Nyndro
//
//  Confidence level of completion predictions
//

import Foundation

// MARK: - Confidence Level

/// Confidence level for predictions based on data availability
enum ConfidenceLevel: String, Codable {
    case insufficient = "insufficient"  // < 7 days of data
    case low = "low"                    // 7-14 days
    case medium = "medium"              // 15-30 days
    case high = "high"                  // > 30 days + regular practice
    
    var displayName: String {
        switch self {
        case .insufficient:
            return "statistics.confidence.insufficient".localized(default: "Insufficient data")
        case .low:
            return "statistics.confidence.low".localized(default: "Low confidence")
        case .medium:
            return "statistics.confidence.medium".localized(default: "Medium confidence")
        case .high:
            return "statistics.confidence.high".localized(default: "High confidence")
        }
    }
    
    var icon: String {
        switch self {
        case .insufficient: return "questionmark.circle"
        case .low: return "chart.bar.fill"
        case .medium: return "chart.bar.fill"
        case .high: return "checkmark.circle.fill"
        }
    }
}

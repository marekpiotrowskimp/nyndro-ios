//
//  HapticService.swift
//  Nyndro
//
//  Service for providing haptic feedback
//

import UIKit

/// Service responsible for haptic feedback
final class HapticService {
    
    // MARK: - Singleton
    
    static let shared = HapticService()
    
    // MARK: - Generators
    
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    
    // MARK: - Initialization
    
    private init() {
        // Prepare generators
        mediumGenerator.prepare()
        heavyGenerator.prepare()
        notificationGenerator.prepare()
    }
    
    // MARK: - Impact Feedback
    
    /// Medium impact for standard feedback
    func mediumImpact() {
        mediumGenerator.impactOccurred()
        mediumGenerator.prepare()
    }
    
    /// Heavy impact for strong feedback
    func heavyImpact() {
        heavyGenerator.impactOccurred()
        heavyGenerator.prepare()
    }
    
    // MARK: - Notification Feedback
    
    /// Success notification (e.g., task completed)
    func success() {
        notificationGenerator.notificationOccurred(.success)
        notificationGenerator.prepare()
    }
    
    // MARK: - Composite Feedback
    
    /// Milestone reached - strong celebratory feedback
    func milestoneReached(level: Int) {
        switch level {
        case 1:
            mediumImpact()
        case 2:
            heavyImpact()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.mediumImpact()
            }
        case 3:
            // Triple impact for major milestones
            heavyImpact()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                self?.heavyImpact()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.heavyImpact()
            }
        default:
            success()
        }
    }
}

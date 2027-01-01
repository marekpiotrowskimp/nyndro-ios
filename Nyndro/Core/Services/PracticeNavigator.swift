//
//  PracticeNavigator.swift
//  Nyndro
//
//  Passes requests to open a practice from outside the view hierarchy
//

import Foundation

/// Holds the request until the practice list handles it, so a notification that launches the app is not lost
@MainActor
final class PracticeNavigator: ObservableObject {
    
    static let shared = PracticeNavigator()
    
    @Published var requestedPracticeID: UUID?
    
    private init() {}
}

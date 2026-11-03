//
//  AppearanceMigration.swift
//  Nyndro
//
//  Updates practices saved by earlier versions to the current icons and color ids
//

import Foundation
import SwiftData

enum AppearanceMigration {
    
    /// SF Symbols used by version 1.0x mapped to the bundled Buddhist icons
    static let legacyIconMap: [String: String] = [
        "shield.fill": "icon_three_jewels",
        "heart.circle.fill": "icon_lotus",
        "drop.fill": "icon_vajra",
        "circle.hexagongrid.fill": "icon_mandala",
        "sun.max.fill": "icon_guru",
        "hands.clap.fill": "icon_jewel",
        "sparkles": "icon_amitabha",
        "plus.circle.fill": "icon_dharma_wheel"
    ]
    
    /// Color ids that were stored with a typo
    static let legacyColorIdMap: [String: String] = [
        "guruyoga": "guru_yoga"
    ]
    
    static func migrate(in context: ModelContext) {
        guard let practices = try? context.fetch(FetchDescriptor<Practice>()) else { return }
        
        var changed = false
        for practice in practices {
            if let icon = legacyIconMap[practice.imageName] {
                practice.imageName = icon
                changed = true
            }
            if let colorId = legacyColorIdMap[practice.colorId] {
                practice.colorId = colorId
                changed = true
            }
        }
        
        if changed {
            try? context.save()
        }
    }
}

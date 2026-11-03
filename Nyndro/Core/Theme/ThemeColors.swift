//
//  ThemeColors.swift
//  Nyndro
//
//  Main UI color palette with light/dark mode support
//

import SwiftUI

// MARK: - Theme Colors

struct ThemeColors {
    
    // MARK: - Backgrounds
    
    /// Main app background
    static let background = Color(
        lightHex: "#F6F1E7",
        darkHex: "#15121B"
    )
    
    /// Card and elevated surface background
    static let cardBackground = Color(
        lightHex: "#FFFCF6",
        darkHex: "#211C27"
    )
    
    /// Secondary background for groupings
    static let secondaryBackground = Color(
        lightHex: "#EFE7D8",
        darkHex: "#2A2431"
    )
    
    /// Tertiary background
    static let tertiaryBackground = Color(
        lightHex: "#E5DAC6",
        darkHex: "#362F3D"
    )
    
    // MARK: - Text
    
    /// Primary text color
    static let textPrimary = Color(
        lightHex: "#2B2118",
        darkHex: "#F3ECDF"
    )
    
    /// Secondary text color
    static let textSecondary = Color(
        lightHex: "#6E6052",
        darkHex: "#B5AA9A"
    )
    
    /// Tertiary/placeholder text color
    static let textTertiary = Color(
        lightHex: "#9C8F80",
        darkHex: "#7F7568"
    )
    
    // MARK: - Accent Colors
    
    /// Main accent color (deep saffron)
    static let accent = Color(
        lightHex: "#A9621B",
        darkHex: "#E8A24F"
    )
    
    /// Secondary accent (temple gold)
    static let accentSecondary = Color(
        lightHex: "#A9822F",
        darkHex: "#D9B865"
    )
    
    /// Monastic maroon - used sparingly for ritual accents
    static let maroon = Color(
        lightHex: "#7A2430",
        darkHex: "#C2535F"
    )
    
    // MARK: - Semantic Colors
    
    /// Success state
    static let success = Color(
        lightHex: "#5E7F4A",
        darkHex: "#8FB477"
    )
    
    /// Warning state
    static let warning = Color(
        lightHex: "#C27C2C",
        darkHex: "#E3A456"
    )
    
    /// Error state
    static let error = Color(
        lightHex: "#A8322D",
        darkHex: "#E06A5F"
    )
    
    /// Info state
    static let info = Color(
        lightHex: "#3F6E9A",
        darkHex: "#7FA8D1"
    )
    
    // MARK: - Progress Bar Specific
    
    /// Empty progress track
    static let progressEmpty = Color(
        lightHex: "#E6DCCB",
        darkHex: "#332D3A"
    )
    
    /// Lotus water background
    static let lotusWater = Color(
        lightHex: "#EAF0EE",
        darkHex: "#1A2230"
    )
    
    /// Lotus stem color
    static let lotusStem = Color(
        lightHex: "#5E7F4A",
        darkHex: "#7FA36A"
    )
    
    /// Lotus leaf color
    static let lotusLeaf = Color(
        lightHex: "#6B8C55",
        darkHex: "#8FB477"
    )
    
    // MARK: - Mala Specific
    
    /// Mala bead empty
    static let malaBeadEmpty = Color(
        lightHex: "#DDD2BF",
        darkHex: "#3A3440"
    )
    
    /// Mala guru bead color
    static let malaGuruBead = Color(
        lightHex: "#8B4513",
        darkHex: "#A0522D"
    )
    
    /// Mala string color
    static let malaString = Color(
        lightHex: "#8B4513",
        darkHex: "#A0522D"
    )
    
    // MARK: - Dividers & Borders
    
    /// Divider line
    static let divider = Color(
        lightHex: "#E4D9C6",
        darkHex: "#2F2A36"
    )
    
    /// Border color
    static let border = Color(
        lightHex: "#D8CBB4",
        darkHex: "#3E3746"
    )
    
    /// Hairline gold border around cards
    static let cardBorder = Color(
        lightHex: "#E6D6B4",
        darkHex: "#3A3242"
    )
    
    // MARK: - Shadows
    
    /// Card shadow color (warm, soft)
    static let shadow = Color(hex: "#5A3E1B").opacity(0.08)
}

// MARK: - Color Extension for Theme Access

extension Color {
    static let theme = ThemeColors.self
}

//
//  PracticeColors.swift
//  Nyndro
//
//  Colors for different Buddhist practices with light/dark mode support
//

import SwiftUI

// MARK: - Practice Color

struct PracticeColor {
    let light: Color
    let dark: Color
    
    init(lightHex: String, darkHex: String) {
        self.light = Color(hex: lightHex)
        self.dark = Color(hex: darkHex)
    }
    
    func color(for colorScheme: ColorScheme) -> Color {
        colorScheme == .dark ? dark : light
    }
    
    /// Adaptive color that automatically responds to color scheme
    var adaptive: Color {
        Color(light: light, dark: dark)
    }
}

// MARK: - Practice Colors

struct PracticeColors {
    
    // MARK: - All Practice Colors
    
    /// Refuge (Schronienie) - Lapis blue - the protection of the Three Jewels
    static let refuge = PracticeColor(
        lightHex: "#2F5D9B",
        darkHex: "#6E9BD6"
    )
    
    /// Bodhicitta - Lotus madder - love and compassion
    static let bodhicitta = PracticeColor(
        lightHex: "#B5485D",
        darkHex: "#E07B8F"
    )
    
    /// Vajrasattva (Wadżrasattwa) - Moonstone - his white, purifying light
    static let vajrasattva = PracticeColor(
        lightHex: "#5F7F9E",
        darkHex: "#A9C2D8"
    )
    
    /// Amitabha - Vermilion - the red buddha of limitless light
    static let amitabha = PracticeColor(
        lightHex: "#B83A2E",
        darkHex: "#E06B5C"
    )
    
    /// Mandala - Temple gold - offering, abundance
    static let mandala = PracticeColor(
        lightHex: "#A9822F",
        darkHex: "#E0B85A"
    )
    
    /// Guru Yoga - Saffron - blessing of the lineage
    static let guruYoga = PracticeColor(
        lightHex: "#C8741E",
        darkHex: "#EDA25A"
    )
    
    /// Chenrezig (Czenrezig) - Turquoise - compassion, peace
    static let chenrezig = PracticeColor(
        lightHex: "#2E8C87",
        darkHex: "#5FC2BB"
    )
    
    /// Custom practice - Warm stone
    static let custom = PracticeColor(
        lightHex: "#8A7A66",
        darkHex: "#B8A893"
    )
    
    // MARK: - Color by ID
    
    /// Get practice color by colorId string
    static func color(for colorId: String) -> PracticeColor {
        switch colorId {
        case "refuge":
            return refuge
        case "bodhicitta":
            return bodhicitta
        case "vajrasattva":
            return vajrasattva
        case "amitabha":
            return amitabha
        case "mandala":
            return mandala
        case "guru_yoga", "guruyoga":
            return guruYoga
        case "chenrezig":
            return chenrezig
        case "custom":
            return custom
        default:
            return custom
        }
    }
    
    /// Get adaptive color by colorId
    static func adaptiveColor(for colorId: String) -> Color {
        color(for: colorId).adaptive
    }
    
    // MARK: - All Colors List
    
    static let allColorIds: [String] = [
        "refuge",
        "bodhicitta",
        "vajrasattva",
        "amitabha",
        "mandala",
        "guru_yoga",
        "chenrezig",
        "custom"
    ]
    
    static let allColors: [(id: String, color: PracticeColor)] = [
        ("refuge", refuge),
        ("bodhicitta", bodhicitta),
        ("vajrasattva", vajrasattva),
        ("amitabha", amitabha),
        ("mandala", mandala),
        ("guru_yoga", guruYoga),
        ("chenrezig", chenrezig),
        ("custom", custom)
    ]
}

// MARK: - Practice Extension for Color

extension Practice {
    /// Get the adaptive color for this practice
    var color: Color {
        PracticeColors.adaptiveColor(for: colorId)
    }
    
    /// Get the practice color struct for this practice
    var practiceColor: PracticeColor {
        PracticeColors.color(for: colorId)
    }
}

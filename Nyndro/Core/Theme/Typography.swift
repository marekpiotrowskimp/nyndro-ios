//
//  Typography.swift
//  Nyndro
//
//  Typography system and text styles
//

import SwiftUI

// MARK: - Typography

struct Typography {
    
    // MARK: - Large Titles
    
    /// Large title for main screens
    static let largeTitle = Font.system(.largeTitle, design: .serif).weight(.semibold)
    
    /// Title 1
    static let title1 = Font.system(.title, design: .serif).weight(.semibold)
    
    /// Title 2
    static let title2 = Font.system(.title2, design: .serif).weight(.medium)
    
    /// Title 3
    static let title3 = Font.system(.title3, design: .serif).weight(.medium)
    
    // MARK: - Headlines
    
    /// Headline
    static let headline = Font.headline.weight(.semibold)
    
    /// Subheadline
    static let subheadline = Font.subheadline.weight(.medium)
    
    // MARK: - Body
    
    /// Body text
    static let body = Font.body
    
    /// Body emphasized
    static let bodyBold = Font.body.weight(.semibold)
    
    /// Callout
    static let callout = Font.callout
    
    // MARK: - Small
    
    /// Footnote
    static let footnote = Font.footnote
    
    /// Caption (alias for caption1)
    static let caption = Font.caption
    
    /// Caption 1
    static let caption1 = Font.caption
    
    /// Caption 2
    static let caption2 = Font.caption2
    
    // MARK: - Counter
    
    /// Large counter number
    static let counterLarge = Font.system(size: 72, weight: .light, design: .serif)
    
    /// Medium counter number
    static let counterMedium = Font.system(size: 48, weight: .light, design: .serif)
    
    /// Small counter number
    static let counterSmall = Font.system(size: 32, weight: .regular, design: .serif)
    
    // MARK: - Progress
    
    /// Progress percentage
    static let progressPercentage = Font.system(size: 24, weight: .regular, design: .serif)
    
    /// Progress numbers
    static let progressNumbers = Font.system(size: 16, weight: .medium, design: .rounded)
    
    // MARK: - Monospaced
    
    /// Monospaced for numbers alignment
    static let monospacedBody = Font.system(.body, design: .monospaced)
    
    /// Quotation from the Dharma
    static let quote = Font.system(.callout, design: .serif).italic()
    
    /// Monospaced caption
    static let monospacedCaption = Font.system(.caption, design: .monospaced)
}

// MARK: - View Extension for Typography

extension View {
    func typography(_ font: Font) -> some View {
        self.font(font)
    }
}

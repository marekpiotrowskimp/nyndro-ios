//
//  CardStyle.swift
//  Nyndro
//
//  Shared surface style for cards: warm background, hairline gold border, soft shadow
//

import SwiftUI

struct CardStyle: ViewModifier {
    var padding: CGFloat? = Spacing.cardPadding
    var shadowRadius: CGFloat = 6
    
    func body(content: Content) -> some View {
        content
            .padding(padding ?? 0)
            .background(Color.theme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: Spacing.cardRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Spacing.cardRadius, style: .continuous)
                    .strokeBorder(Color.theme.cardBorder, lineWidth: 1)
            )
            .shadow(color: Color.theme.shadow, radius: shadowRadius, x: 0, y: 2)
    }
}

extension View {
    /// Apply the standard card surface. Pass `padding: nil` when the content already has its own padding.
    func cardStyle(padding: CGFloat? = Spacing.cardPadding, shadowRadius: CGFloat = 6) -> some View {
        modifier(CardStyle(padding: padding, shadowRadius: shadowRadius))
    }
}

extension View {
    /// Lists and forms on the app's warm background instead of the system grouped gray
    func themedList() -> some View {
        self
            .scrollContentBackground(.hidden)
            .background(Color.theme.background)
    }
}

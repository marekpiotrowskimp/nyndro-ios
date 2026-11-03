//
//  IconImage.swift
//  Nyndro
//
//  Renders either an SF Symbol or a bundled template icon at a given size
//

import SwiftUI

/// Displays an icon by name. SF Symbols contain ".", bundled asset icons don't.
struct IconImage: View {
    let name: String
    let size: CGFloat
    var weight: Font.Weight = .medium
    
    init(_ name: String, size: CGFloat, weight: Font.Weight = .medium) {
        self.name = name
        self.size = size
        self.weight = weight
    }
    
    static func isSystemSymbol(_ name: String) -> Bool {
        name.contains(".")
    }
    
    var body: some View {
        if Self.isSystemSymbol(name) {
            Image(systemName: name)
                .font(.system(size: size, weight: weight))
        } else {
            // Rendering mode comes from the asset catalog: Buddhist icons are templates, mala_icon keeps its colors
            Image(name)
                .resizable()
                .scaledToFit()
                .frame(width: size * 1.3, height: size * 1.3)
        }
    }
}

#Preview {
    HStack(spacing: 16) {
        IconImage("icon_three_jewels", size: 24)
        IconImage("icon_lotus", size: 24)
        IconImage("icon_vajra", size: 24)
        IconImage("icon_mandala", size: 24)
        IconImage("bell.fill", size: 24)
    }
    .foregroundColor(Color.theme.accent)
    .padding()
}
